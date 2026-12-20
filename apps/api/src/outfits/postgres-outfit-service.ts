import { randomUUID } from 'node:crypto';
import type { OutfitInput, OutfitWearLogInput } from '@my-wardrobe/api-contracts';
import type { DatabaseClient } from '../db/types.js';
import { AppError } from '../errors/app-error.js';
import type { MediaRepository } from '../media/media-repository.js';
import type { ClothingItemEntity, WardrobeService } from '../wardrobe/wardrobe-service.js';
import type {
  OutfitEntity,
  OutfitService,
  OutfitWearLogEntity,
  OutfitWithItems,
} from './outfit-service.js';

interface OutfitRow {
  id: string;
  user_id: string;
  name: string;
  notes: string | null;
  occasion: string | null;
  reference_media_id: string | null;
  is_favorite: boolean;
  wear_count: number;
  last_worn_at: Date | string | null;
  version: number;
  created_at: Date | string;
  updated_at: Date | string;
  deleted_at: Date | string | null;
}

interface OutfitItemRow {
  outfit_id: string;
  clothing_item_id: string;
  sort_order: number;
}

interface OutfitLogRow {
  id: string;
  user_id: string;
  outfit_id: string;
  worn_date: Date | string;
  notes: string | null;
  weather_summary: string | null;
  created_at: Date | string;
  outfit_name?: string;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

function toNullableIso(value: Date | string | null): string | null {
  return value ? toIso(value) : null;
}

function toDateOnly(value: Date | string): string {
  return value instanceof Date ? value.toISOString().slice(0, 10) : String(value).slice(0, 10);
}

function mapOutfit(row: OutfitRow, clothingItemIds: string[]): OutfitEntity {
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    notes: row.notes,
    occasion: row.occasion,
    referenceMediaId: row.reference_media_id,
    isFavorite: Boolean(row.is_favorite),
    wearCount: Number(row.wear_count),
    lastWornAt: toNullableIso(row.last_worn_at),
    clothingItemIds,
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

interface ClothingItemRow {
  id: string;
  user_id: string;
  name: string;
  brand: string | null;
  size: string | null;
  notes: string | null;
  category_id: string | null;
  location_id: string | null;
  primary_color_id: string | null;
  primary_media_id: string | null;
  status: string;
  is_favorite: boolean;
  wear_count: number;
  version: number;
  created_at: Date | string;
  updated_at: Date | string;
  deleted_at: Date | string | null;
}

function mapClothingItemRow(row: ClothingItemRow): ClothingItemEntity {
  const status =
    row.status === 'available' ||
    row.status === 'worn' ||
    row.status === 'packed' ||
    row.status === 'laundry' ||
    row.status === 'archived'
      ? row.status
      : 'available';
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    brand: row.brand,
    size: row.size,
    notes: row.notes,
    categoryId: row.category_id,
    locationId: row.location_id,
    primaryColorId: row.primary_color_id,
    primaryMediaId: row.primary_media_id,
    status,
    isFavorite: Boolean(row.is_favorite),
    wearCount: Number(row.wear_count),
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

function inPlaceholders(startIndex: number, count: number): string {
  return Array.from({ length: count }, (_, i) => `$${startIndex + i}`).join(', ');
}

export class PostgresOutfitService implements OutfitService {
  constructor(
    private readonly db: DatabaseClient,
    private readonly wardrobeService: WardrobeService,
    private readonly mediaRepository?: MediaRepository,
  ) {}

  private async validateOwnedReferenceMedia(
    userId: string,
    referenceMediaId?: string | null,
  ): Promise<void> {
    if (!referenceMediaId) return;
    const media = this.mediaRepository
      ? await this.mediaRepository.findById(referenceMediaId)
      : await this.db
          .query<{ id: string; user_id: string }>(
            'SELECT id, user_id FROM media_assets WHERE id = $1 AND deleted_at IS NULL',
            [referenceMediaId],
          )
          .then((r) => (r.rows[0] ? { id: r.rows[0].id, userId: r.rows[0].user_id } : null));
    if (!media) {
      throw AppError.notFound('Reference media asset not found');
    }
    if (media.userId !== userId) {
      throw AppError.forbidden('Reference media asset belongs to another user');
    }
  }

  private async validateOwnedClothingItems(userId: string, itemIds: string[]): Promise<string[]> {
    const uniqueIds = [...new Set(itemIds)];
    if (uniqueIds.length === 0) return [];
    const res = await this.db.query<{ id: string; user_id: string }>(
      `SELECT id, user_id
       FROM clothing_items
       WHERE id IN (${inPlaceholders(1, uniqueIds.length)}) AND deleted_at IS NULL`,
      uniqueIds,
    );
    const byId = new Map(res.rows.map((r) => [r.id, r.user_id]));
    for (const itemId of uniqueIds) {
      const ownerId = byId.get(itemId);
      if (!ownerId) {
        throw AppError.notFound('Clothing item not found');
      }
      if (ownerId !== userId) {
        throw AppError.forbidden('Clothing item belongs to another user');
      }
    }
    return uniqueIds;
  }

  private async batchHydrateOutfits(
    userId: string,
    outfitRows: OutfitRow[],
  ): Promise<OutfitWithItems[]> {
    if (outfitRows.length === 0) return [];
    const outfitIds = outfitRows.map((o) => o.id);

    const linkRes = await this.db.query<OutfitItemRow>(
      `SELECT outfit_id, clothing_item_id, sort_order
       FROM outfit_items
       WHERE user_id = $1 AND outfit_id IN (${inPlaceholders(2, outfitIds.length)})
       ORDER BY sort_order ASC`,
      [userId, ...outfitIds],
    );

    const itemIdsByOutfit = new Map<string, string[]>();
    const allItemIds = new Set<string>();
    for (const link of linkRes.rows) {
      const list = itemIdsByOutfit.get(link.outfit_id) ?? [];
      list.push(link.clothing_item_id);
      itemIdsByOutfit.set(link.outfit_id, list);
      allItemIds.add(link.clothing_item_id);
    }

    const itemsById = new Map<string, ClothingItemEntity>();
    const itemIdList = [...allItemIds];
    if (itemIdList.length > 0) {
      const itemRes = await this.db.query<ClothingItemRow>(
        `SELECT id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
                primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at
         FROM clothing_items
         WHERE user_id = $1 AND id IN (${inPlaceholders(2, itemIdList.length)}) AND deleted_at IS NULL`,
        [userId, ...itemIdList],
      );
      for (const row of itemRes.rows) {
        itemsById.set(row.id, mapClothingItemRow(row));
      }
    }

    return outfitRows.map((row) => {
      const itemIds = itemIdsByOutfit.get(row.id) ?? [];
      const items = itemIds
        .map((id) => itemsById.get(id))
        .filter((item): item is ClothingItemEntity => item !== undefined);
      return {
        ...mapOutfit(row, itemIds),
        items,
      };
    });
  }

  async listOutfits(
    userId: string,
    filters?: { favoriteOnly?: boolean },
  ): Promise<OutfitWithItems[]> {
    const conditions = ['user_id = $1', 'deleted_at IS NULL'];
    if (filters?.favoriteOnly) {
      conditions.push('is_favorite = TRUE');
    }

    const res = await this.db.query<OutfitRow>(
      `SELECT id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
              last_worn_at, version, created_at, updated_at, deleted_at
       FROM outfits
       WHERE ${conditions.join(' AND ')}
       ORDER BY updated_at DESC`,
      [userId],
    );

    return this.batchHydrateOutfits(userId, res.rows);
  }

  async getOwnedOutfit(userId: string, id: string): Promise<OutfitWithItems> {
    const res = await this.db.query<OutfitRow>(
      `SELECT id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
              last_worn_at, version, created_at, updated_at, deleted_at
       FROM outfits
       WHERE id = $1 AND deleted_at IS NULL`,
      [id],
    );
    const row = res.rows[0];
    if (!row) throw AppError.notFound('Outfit not found');
    if (row.user_id !== userId) throw AppError.forbidden('Outfit belongs to another user');
    const [hydrated] = await this.batchHydrateOutfits(userId, [row]);
    return hydrated!;
  }

  async createOutfit(userId: string, input: OutfitInput): Promise<OutfitWithItems> {
    await this.validateOwnedReferenceMedia(userId, input.referenceMediaId);
    const itemIds = await this.validateOwnedClothingItems(userId, input.clothingItemIds);
    const id = input.id ?? randomUUID();

    const existingRes = await this.db.query<{ id: string; user_id: string }>(
      'SELECT id, user_id FROM outfits WHERE id = $1',
      [id],
    );
    const existing = existingRes.rows[0];
    if (existing && existing.user_id !== userId) {
      throw AppError.forbidden('Outfit identifier belongs to another user');
    }

    const row = await this.db.withTransaction(async (tx) => {
      const outfitRes = existing
        ? await tx.query<OutfitRow>(
            `UPDATE outfits
             SET name = $3, notes = $4, occasion = $5, reference_media_id = $6, is_favorite = $7,
                 version = version + 1, deleted_at = NULL, updated_at = NOW()
             WHERE id = $1 AND user_id = $2
             RETURNING id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
                       last_worn_at, version, created_at, updated_at, deleted_at`,
            [
              id,
              userId,
              input.name,
              input.notes ?? null,
              input.occasion ?? null,
              input.referenceMediaId ?? null,
              input.isFavorite,
            ],
          )
        : await tx.query<OutfitRow>(
            `INSERT INTO outfits (id, user_id, name, notes, occasion, reference_media_id, is_favorite)
             VALUES ($1, $2, $3, $4, $5, $6, $7)
             RETURNING id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
                       last_worn_at, version, created_at, updated_at, deleted_at`,
            [
              id,
              userId,
              input.name,
              input.notes ?? null,
              input.occasion ?? null,
              input.referenceMediaId ?? null,
              input.isFavorite,
            ],
          );

      await tx.query('DELETE FROM outfit_items WHERE outfit_id = $1 AND user_id = $2', [
        id,
        userId,
      ]);
      for (let i = 0; i < itemIds.length; i += 1) {
        await tx.query(
          `INSERT INTO outfit_items (id, user_id, outfit_id, clothing_item_id, sort_order)
           VALUES ($1, $2, $3, $4, $5)`,
          [randomUUID(), userId, id, itemIds[i]!, i],
        );
      }

      return outfitRes.rows[0]!;
    });

    this.wardrobeService.recordActivity(userId, 'outfit', `Outfit dibuat: ${row.name}`);
    const [hydrated] = await this.batchHydrateOutfits(userId, [row]);
    return hydrated!;
  }

  async updateOutfit(userId: string, id: string, input: OutfitInput): Promise<OutfitWithItems> {
    await this.getOwnedOutfit(userId, id);
    await this.validateOwnedReferenceMedia(userId, input.referenceMediaId);
    const itemIds = await this.validateOwnedClothingItems(userId, input.clothingItemIds);

    const row = await this.db.withTransaction(async (tx) => {
      const outfitRes = await tx.query<OutfitRow>(
        `UPDATE outfits
         SET name = $3, notes = $4, occasion = $5, reference_media_id = $6, is_favorite = $7,
             version = version + 1, updated_at = NOW()
         WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
         RETURNING id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
                   last_worn_at, version, created_at, updated_at, deleted_at`,
        [
          id,
          userId,
          input.name,
          input.notes ?? null,
          input.occasion ?? null,
          input.referenceMediaId ?? null,
          input.isFavorite,
        ],
      );
      await tx.query('DELETE FROM outfit_items WHERE outfit_id = $1 AND user_id = $2', [
        id,
        userId,
      ]);
      for (let i = 0; i < itemIds.length; i += 1) {
        await tx.query(
          `INSERT INTO outfit_items (id, user_id, outfit_id, clothing_item_id, sort_order)
           VALUES ($1, $2, $3, $4, $5)`,
          [randomUUID(), userId, id, itemIds[i]!, i],
        );
      }
      return outfitRes.rows[0]!;
    });

    const [hydrated] = await this.batchHydrateOutfits(userId, [row]);
    return hydrated!;
  }

  async toggleFavorite(userId: string, id: string): Promise<OutfitWithItems> {
    const current = await this.getOwnedOutfit(userId, id);
    const res = await this.db.query<OutfitRow>(
      `UPDATE outfits
       SET is_favorite = $3, version = version + 1, updated_at = NOW()
       WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
       RETURNING id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
                 last_worn_at, version, created_at, updated_at, deleted_at`,
      [id, userId, !current.isFavorite],
    );
    const [hydrated] = await this.batchHydrateOutfits(userId, [res.rows[0]!]);
    return hydrated!;
  }

  async deleteOutfit(userId: string, id: string): Promise<void> {
    await this.getOwnedOutfit(userId, id);
    await this.db.query(
      'UPDATE outfits SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1 AND user_id = $2',
      [id, userId],
    );
  }

  async logOutfitWorn(
    userId: string,
    outfitId: string,
    input: OutfitWearLogInput,
  ): Promise<{ log: OutfitWearLogEntity; outfit: OutfitWithItems }> {
    const outfit = await this.getOwnedOutfit(userId, outfitId);
    const logId = input.id ?? randomUUID();

    const { logRow, outfitRow } = await this.db.withTransaction(async (tx) => {
      const lRes = await tx.query<OutfitLogRow>(
        `INSERT INTO outfit_logs (id, user_id, outfit_id, worn_date, notes, weather_summary)
         VALUES ($1, $2, $3, $4, $5, $6)
         RETURNING id, user_id, outfit_id, worn_date, notes, weather_summary, created_at`,
        [
          logId,
          userId,
          outfitId,
          input.wornDate,
          input.notes ?? null,
          input.weatherSummary ?? null,
        ],
      );

      const oRes = await tx.query<OutfitRow>(
        `UPDATE outfits
         SET wear_count = wear_count + 1, last_worn_at = NOW(), version = version + 1, updated_at = NOW()
         WHERE id = $1 AND user_id = $2
         RETURNING id, user_id, name, notes, occasion, reference_media_id, is_favorite, wear_count,
                   last_worn_at, version, created_at, updated_at, deleted_at`,
        [outfitId, userId],
      );

      if (outfit.clothingItemIds.length > 0) {
        await tx.query(
          `UPDATE clothing_items
           SET wear_count = wear_count + 1, version = version + 1, updated_at = NOW()
           WHERE user_id = $1 AND id IN (${inPlaceholders(2, outfit.clothingItemIds.length)}) AND deleted_at IS NULL`,
          [userId, ...outfit.clothingItemIds],
        );
      }

      return { logRow: lRes.rows[0]!, outfitRow: oRes.rows[0]! };
    });

    this.wardrobeService.recordActivity(
      userId,
      'outfit_wear',
      `Outfit dipakai: ${outfit.name} (${input.wornDate})`,
    );

    const log: OutfitWearLogEntity = {
      id: logRow.id,
      userId: logRow.user_id,
      outfitId: logRow.outfit_id,
      wornDate: toDateOnly(logRow.worn_date),
      notes: logRow.notes,
      weatherSummary: logRow.weather_summary,
      createdAt: toIso(logRow.created_at),
    };

    const [hydrated] = await this.batchHydrateOutfits(userId, [outfitRow]);
    return {
      log,
      outfit: hydrated!,
    };
  }

  async getWearCalendar(
    userId: string,
  ): Promise<Array<OutfitWearLogEntity & { outfitName: string }>> {
    const res = await this.db.query<OutfitLogRow>(
      `SELECT l.id, l.user_id, l.outfit_id, l.worn_date, l.notes, l.weather_summary, l.created_at,
              o.name AS outfit_name
       FROM outfit_logs l
       LEFT JOIN outfits o ON o.id = l.outfit_id AND o.user_id = l.user_id
       WHERE l.user_id = $1
       ORDER BY l.worn_date DESC, l.created_at DESC`,
      [userId],
    );

    return res.rows.map((row) => ({
      id: row.id,
      userId: row.user_id,
      outfitId: row.outfit_id,
      wornDate: toDateOnly(row.worn_date),
      notes: row.notes,
      weatherSummary: row.weather_summary,
      createdAt: toIso(row.created_at),
      outfitName: row.outfit_name ?? 'Outfit',
    }));
  }

  async purgeUserData(userId: string): Promise<void> {
    await this.db.withTransaction(async (tx) => {
      await tx.query('DELETE FROM outfit_logs WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM outfit_items WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM outfits WHERE user_id = $1', [userId]);
    });
  }
}
