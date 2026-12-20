import { randomUUID } from 'node:crypto';
import type {
  CategoryInput,
  ClothingItemInput,
  ClothingStatus,
  ColorInput,
  LocationInput,
  WardrobeFilterQuery,
} from '@my-wardrobe/api-contracts';
import type { DatabaseClient } from '../db/types.js';
import { AppError } from '../errors/app-error.js';
import type { MediaRepository } from '../media/media-repository.js';
import {
  DEFAULT_CATEGORIES,
  DEFAULT_COLORS,
  DEFAULT_LOCATIONS,
  type CategoryEntity,
  type ClothingItemEntity,
  type ColorCatalogSummaryItem,
  type ColorEntity,
  type LocationEntity,
  type WardrobeDashboard,
  type WardrobeService,
} from './wardrobe-service.js';

interface LocationRow {
  id: string;
  user_id: string;
  name: string;
  description: string | null;
  sort_order: number;
  version: number;
  created_at: Date | string;
  updated_at: Date | string;
  deleted_at: Date | string | null;
}

interface CategoryRow {
  id: string;
  user_id: string;
  name: string;
  icon_name: string | null;
  sort_order: number;
  is_system: boolean;
  version: number;
  created_at: Date | string;
  updated_at: Date | string;
  deleted_at: Date | string | null;
}

interface ColorRow {
  id: string;
  user_id: string;
  name: string;
  hex_code: string;
  sort_order: number;
  is_system: boolean;
  version: number;
  created_at: Date | string;
  updated_at: Date | string;
  deleted_at: Date | string | null;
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

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

function toNullableIso(value: Date | string | null): string | null {
  return value ? toIso(value) : null;
}

function mapLocation(row: LocationRow): LocationEntity {
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    description: row.description,
    sortOrder: Number(row.sort_order),
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

function mapCategory(row: CategoryRow): CategoryEntity {
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    iconName: row.icon_name,
    sortOrder: Number(row.sort_order),
    isSystem: Boolean(row.is_system),
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

function mapColor(row: ColorRow): ColorEntity {
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    hexCode: row.hex_code,
    sortOrder: Number(row.sort_order),
    isSystem: Boolean(row.is_system),
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

function parseClothingStatus(status: string): ClothingStatus {
  if (
    status === 'available' ||
    status === 'worn' ||
    status === 'packed' ||
    status === 'laundry' ||
    status === 'archived'
  ) {
    return status;
  }
  return 'available';
}

function mapItem(row: ClothingItemRow): ClothingItemEntity {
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
    status: parseClothingStatus(row.status),
    isFavorite: Boolean(row.is_favorite),
    wearCount: Number(row.wear_count),
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

export class PostgresWardrobeService implements WardrobeService {
  private readonly activities = new Map<
    string,
    Array<{ type: string; summary: string; timestamp: string }>
  >();

  constructor(
    private readonly db: DatabaseClient,
    private readonly mediaRepository?: MediaRepository,
  ) {}

  async ensureSeeded(userId: string): Promise<void> {
    await this.db.withTransaction(async (tx) => {
      await tx.query("SELECT pg_advisory_xact_lock(hashtext('seed:' || $1))", [userId]);

      const [locCount, catCount, colCount] = await Promise.all([
        tx.query<{ cnt: string | number }>(
          'SELECT COUNT(*) AS cnt FROM locations WHERE user_id = $1',
          [userId],
        ),
        tx.query<{ cnt: string | number }>(
          'SELECT COUNT(*) AS cnt FROM categories WHERE user_id = $1',
          [userId],
        ),
        tx.query<{ cnt: string | number }>(
          'SELECT COUNT(*) AS cnt FROM colors WHERE user_id = $1',
          [userId],
        ),
      ]);

      const needLocations = Number(locCount.rows[0]?.cnt ?? 0) === 0;
      const needCategories = Number(catCount.rows[0]?.cnt ?? 0) === 0;
      const needColors = Number(colCount.rows[0]?.cnt ?? 0) === 0;

      if (!needLocations && !needCategories && !needColors) return;

      if (needLocations) {
        for (const loc of DEFAULT_LOCATIONS) {
          await tx.query(
            `INSERT INTO locations (id, user_id, name, description, sort_order)
             VALUES ($1, $2, $3, $4, $5)`,
            [randomUUID(), userId, loc.name, loc.description, loc.sortOrder],
          );
        }
      }
      if (needCategories) {
        for (const cat of DEFAULT_CATEGORIES) {
          await tx.query(
            `INSERT INTO categories (id, user_id, name, icon_name, sort_order, is_system)
             VALUES ($1, $2, $3, $4, $5, TRUE)`,
            [randomUUID(), userId, cat.name, cat.iconName, cat.sortOrder],
          );
        }
      }
      if (needColors) {
        for (const col of DEFAULT_COLORS) {
          await tx.query(
            `INSERT INTO colors (id, user_id, name, hex_code, sort_order, is_system)
             VALUES ($1, $2, $3, $4, $5, TRUE)`,
            [randomUUID(), userId, col.name, col.hexCode, col.sortOrder],
          );
        }
      }
    });
  }

  recordActivity(userId: string, type: string, summary: string): void {
    const list = this.activities.get(userId) ?? [];
    list.unshift({ type, summary, timestamp: new Date().toISOString() });
    if (list.length > 50) list.length = 50;
    this.activities.delete(userId);
    this.activities.set(userId, list);
    if (this.activities.size > 200) {
      const oldestKey = this.activities.keys().next().value;
      if (oldestKey) this.activities.delete(oldestKey);
    }
  }

  async listLocations(userId: string): Promise<LocationEntity[]> {
    await this.ensureSeeded(userId);
    const res = await this.db.query<LocationRow>(
      `SELECT id, user_id, name, description, sort_order, version, created_at, updated_at, deleted_at
       FROM locations
       WHERE user_id = $1 AND deleted_at IS NULL
       ORDER BY sort_order ASC, name ASC`,
      [userId],
    );
    return res.rows.map(mapLocation);
  }

  async getOwnedLocation(userId: string, id: string): Promise<LocationEntity> {
    await this.ensureSeeded(userId);
    const res = await this.db.query<LocationRow>(
      `SELECT id, user_id, name, description, sort_order, version, created_at, updated_at, deleted_at
       FROM locations
       WHERE id = $1 AND deleted_at IS NULL`,
      [id],
    );
    const row = res.rows[0];
    if (!row) throw AppError.notFound('Location not found');
    if (row.user_id !== userId) throw AppError.forbidden('Location belongs to another user');
    return mapLocation(row);
  }

  async createLocation(userId: string, input: LocationInput): Promise<LocationEntity> {
    await this.ensureSeeded(userId);
    const id = input.id ?? randomUUID();
    const existingRes = await this.db.query<LocationRow>(
      `SELECT id, user_id, name, description, sort_order, version, created_at, updated_at, deleted_at
       FROM locations WHERE id = $1`,
      [id],
    );
    const existing = existingRes.rows[0];
    if (existing && existing.user_id !== userId) {
      throw AppError.forbidden('Location identifier belongs to another user');
    }

    const res = existing
      ? await this.db.query<LocationRow>(
          `UPDATE locations
           SET name = $3, description = $4, sort_order = $5, version = version + 1, deleted_at = NULL, updated_at = NOW()
           WHERE id = $1 AND user_id = $2
           RETURNING id, user_id, name, description, sort_order, version, created_at, updated_at, deleted_at`,
          [id, userId, input.name, input.description ?? null, input.sortOrder],
        )
      : await this.db.query<LocationRow>(
          `INSERT INTO locations (id, user_id, name, description, sort_order)
           VALUES ($1, $2, $3, $4, $5)
           RETURNING id, user_id, name, description, sort_order, version, created_at, updated_at, deleted_at`,
          [id, userId, input.name, input.description ?? null, input.sortOrder],
        );
    const entity = mapLocation(res.rows[0]!);
    this.recordActivity(userId, 'location', `Lokasi ditambahkan: ${entity.name}`);
    return entity;
  }

  async updateLocation(userId: string, id: string, input: LocationInput): Promise<LocationEntity> {
    await this.getOwnedLocation(userId, id);
    const res = await this.db.query<LocationRow>(
      `UPDATE locations
       SET name = $3, description = $4, sort_order = $5, version = version + 1, updated_at = NOW()
       WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
       RETURNING id, user_id, name, description, sort_order, version, created_at, updated_at, deleted_at`,
      [id, userId, input.name, input.description ?? null, input.sortOrder],
    );
    const updated = mapLocation(res.rows[0]!);
    this.recordActivity(userId, 'location', `Lokasi diperbarui: ${updated.name}`);
    return updated;
  }

  async deleteLocation(userId: string, id: string): Promise<void> {
    const existing = await this.getOwnedLocation(userId, id);
    await this.db.withTransaction(async (tx) => {
      await tx.query(
        'UPDATE clothing_items SET location_id = NULL, updated_at = NOW() WHERE user_id = $1 AND location_id = $2',
        [userId, id],
      );
      await tx.query(
        'UPDATE locations SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1 AND user_id = $2',
        [id, userId],
      );
    });
    this.recordActivity(userId, 'location', `Lokasi dihapus: ${existing.name}`);
  }

  async listCategories(userId: string): Promise<CategoryEntity[]> {
    await this.ensureSeeded(userId);
    const res = await this.db.query<CategoryRow>(
      `SELECT id, user_id, name, icon_name, sort_order, is_system, version, created_at, updated_at, deleted_at
       FROM categories
       WHERE user_id = $1 AND deleted_at IS NULL
       ORDER BY sort_order ASC, name ASC`,
      [userId],
    );
    return res.rows.map(mapCategory);
  }

  async getOwnedCategory(userId: string, id: string): Promise<CategoryEntity> {
    await this.ensureSeeded(userId);
    const res = await this.db.query<CategoryRow>(
      `SELECT id, user_id, name, icon_name, sort_order, is_system, version, created_at, updated_at, deleted_at
       FROM categories
       WHERE id = $1 AND deleted_at IS NULL`,
      [id],
    );
    const row = res.rows[0];
    if (!row) throw AppError.notFound('Category not found');
    if (row.user_id !== userId) throw AppError.forbidden('Category belongs to another user');
    return mapCategory(row);
  }

  async createCategory(userId: string, input: CategoryInput): Promise<CategoryEntity> {
    await this.ensureSeeded(userId);
    const id = input.id ?? randomUUID();
    const existingRes = await this.db.query<CategoryRow>(
      'SELECT id, user_id FROM categories WHERE id = $1',
      [id],
    );
    const existing = existingRes.rows[0];
    if (existing && existing.user_id !== userId) {
      throw AppError.forbidden('Category identifier belongs to another user');
    }

    const res = existing
      ? await this.db.query<CategoryRow>(
          `UPDATE categories
           SET name = $3, icon_name = $4, sort_order = $5, version = version + 1, deleted_at = NULL, updated_at = NOW()
           WHERE id = $1 AND user_id = $2
           RETURNING id, user_id, name, icon_name, sort_order, is_system, version, created_at, updated_at, deleted_at`,
          [id, userId, input.name, input.iconName ?? null, input.sortOrder],
        )
      : await this.db.query<CategoryRow>(
          `INSERT INTO categories (id, user_id, name, icon_name, sort_order, is_system)
           VALUES ($1, $2, $3, $4, $5, FALSE)
           RETURNING id, user_id, name, icon_name, sort_order, is_system, version, created_at, updated_at, deleted_at`,
          [id, userId, input.name, input.iconName ?? null, input.sortOrder],
        );
    return mapCategory(res.rows[0]!);
  }

  async updateCategory(userId: string, id: string, input: CategoryInput): Promise<CategoryEntity> {
    await this.getOwnedCategory(userId, id);
    const res = await this.db.query<CategoryRow>(
      `UPDATE categories
       SET name = $3, icon_name = $4, sort_order = $5, version = version + 1, updated_at = NOW()
       WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
       RETURNING id, user_id, name, icon_name, sort_order, is_system, version, created_at, updated_at, deleted_at`,
      [id, userId, input.name, input.iconName ?? null, input.sortOrder],
    );
    return mapCategory(res.rows[0]!);
  }

  async deleteCategory(userId: string, id: string): Promise<void> {
    await this.getOwnedCategory(userId, id);
    await this.db.withTransaction(async (tx) => {
      await tx.query(
        'UPDATE clothing_items SET category_id = NULL, updated_at = NOW() WHERE user_id = $1 AND category_id = $2',
        [userId, id],
      );
      await tx.query(
        'UPDATE categories SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1 AND user_id = $2',
        [id, userId],
      );
    });
  }

  async listColors(userId: string): Promise<ColorEntity[]> {
    await this.ensureSeeded(userId);
    const res = await this.db.query<ColorRow>(
      `SELECT id, user_id, name, hex_code, sort_order, is_system, version, created_at, updated_at, deleted_at
       FROM colors
       WHERE user_id = $1 AND deleted_at IS NULL
       ORDER BY sort_order ASC, name ASC`,
      [userId],
    );
    return res.rows.map(mapColor);
  }

  async getOwnedColor(userId: string, id: string): Promise<ColorEntity> {
    await this.ensureSeeded(userId);
    const res = await this.db.query<ColorRow>(
      `SELECT id, user_id, name, hex_code, sort_order, is_system, version, created_at, updated_at, deleted_at
       FROM colors
       WHERE id = $1 AND deleted_at IS NULL`,
      [id],
    );
    const row = res.rows[0];
    if (!row) throw AppError.notFound('Color not found');
    if (row.user_id !== userId) throw AppError.forbidden('Color belongs to another user');
    return mapColor(row);
  }

  async createColor(userId: string, input: ColorInput): Promise<ColorEntity> {
    await this.ensureSeeded(userId);
    const id = input.id ?? randomUUID();
    const existingRes = await this.db.query<ColorRow>(
      'SELECT id, user_id FROM colors WHERE id = $1',
      [id],
    );
    const existing = existingRes.rows[0];
    if (existing && existing.user_id !== userId) {
      throw AppError.forbidden('Color identifier belongs to another user');
    }

    const res = existing
      ? await this.db.query<ColorRow>(
          `UPDATE colors
           SET name = $3, hex_code = $4, sort_order = $5, version = version + 1, deleted_at = NULL, updated_at = NOW()
           WHERE id = $1 AND user_id = $2
           RETURNING id, user_id, name, hex_code, sort_order, is_system, version, created_at, updated_at, deleted_at`,
          [id, userId, input.name, input.hexCode.toUpperCase(), input.sortOrder],
        )
      : await this.db.query<ColorRow>(
          `INSERT INTO colors (id, user_id, name, hex_code, sort_order, is_system)
           VALUES ($1, $2, $3, $4, $5, FALSE)
           RETURNING id, user_id, name, hex_code, sort_order, is_system, version, created_at, updated_at, deleted_at`,
          [id, userId, input.name, input.hexCode.toUpperCase(), input.sortOrder],
        );
    return mapColor(res.rows[0]!);
  }

  async deleteColor(userId: string, id: string): Promise<void> {
    await this.getOwnedColor(userId, id);
    await this.db.withTransaction(async (tx) => {
      await tx.query(
        'UPDATE clothing_items SET primary_color_id = NULL, updated_at = NOW() WHERE user_id = $1 AND primary_color_id = $2',
        [userId, id],
      );
      await tx.query(
        'UPDATE colors SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1 AND user_id = $2',
        [id, userId],
      );
    });
  }

  private async validateReferences(userId: string, input: ClothingItemInput): Promise<void> {
    if (input.categoryId) await this.getOwnedCategory(userId, input.categoryId);
    if (input.locationId) await this.getOwnedLocation(userId, input.locationId);
    if (input.primaryColorId) await this.getOwnedColor(userId, input.primaryColorId);
    if (input.primaryMediaId) {
      const media = this.mediaRepository
        ? await this.mediaRepository.findById(input.primaryMediaId)
        : await this.db
            .query<{ id: string; user_id: string }>(
              'SELECT id, user_id FROM media_assets WHERE id = $1 AND deleted_at IS NULL',
              [input.primaryMediaId],
            )
            .then((r) => (r.rows[0] ? { id: r.rows[0].id, userId: r.rows[0].user_id } : null));
      if (!media) {
        throw AppError.notFound('Primary media asset not found');
      }
      if (media.userId !== userId) {
        throw AppError.forbidden('Primary media asset belongs to another user');
      }
    }
  }

  async listItems(
    userId: string,
    query?: Partial<WardrobeFilterQuery>,
  ): Promise<ClothingItemEntity[]> {
    await this.ensureSeeded(userId);
    const conditions: string[] = ['user_id = $1', 'deleted_at IS NULL'];
    const params: unknown[] = [userId];

    if (query?.categoryId) {
      params.push(query.categoryId);
      conditions.push(`category_id = $${params.length}`);
    }
    if (query?.colorId) {
      params.push(query.colorId);
      conditions.push(`primary_color_id = $${params.length}`);
    }
    if (query?.locationId) {
      params.push(query.locationId);
      conditions.push(`location_id = $${params.length}`);
    }
    if (query?.status) {
      params.push(query.status);
      conditions.push(`status = $${params.length}`);
    }
    if (query?.search) {
      params.push(`%${query.search.toLowerCase()}%`);
      const p = `$${params.length}`;
      conditions.push(
        `(LOWER(name) LIKE ${p} OR LOWER(COALESCE(brand, '')) LIKE ${p} OR LOWER(COALESCE(notes, '')) LIKE ${p})`,
      );
    }

    const orderBy =
      query?.sort === 'alphabetical'
        ? 'name ASC'
        : query?.sort === 'oldest'
          ? 'created_at ASC'
          : 'created_at DESC';

    const res = await this.db.query<ClothingItemRow>(
      `SELECT id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
              primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at
       FROM clothing_items
       WHERE ${conditions.join(' AND ')}
       ORDER BY ${orderBy}`,
      params,
    );

    return res.rows.map(mapItem);
  }

  async getOwnedItem(userId: string, id: string): Promise<ClothingItemEntity> {
    const res = await this.db.query<ClothingItemRow>(
      `SELECT id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
              primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at
       FROM clothing_items
       WHERE id = $1 AND deleted_at IS NULL`,
      [id],
    );
    const row = res.rows[0];
    if (!row) throw AppError.notFound('Clothing item not found');
    if (row.user_id !== userId) throw AppError.forbidden('Clothing item belongs to another user');
    return mapItem(row);
  }

  async createItem(userId: string, input: ClothingItemInput): Promise<ClothingItemEntity> {
    await this.ensureSeeded(userId);
    await this.validateReferences(userId, input);
    const id = input.id ?? randomUUID();

    const existingRes = await this.db.query<{ id: string; user_id: string }>(
      'SELECT id, user_id FROM clothing_items WHERE id = $1',
      [id],
    );
    const existing = existingRes.rows[0];
    if (existing && existing.user_id !== userId) {
      throw AppError.forbidden('Clothing item identifier belongs to another user');
    }

    const res = existing
      ? await this.db.query<ClothingItemRow>(
          `UPDATE clothing_items
           SET name = $3, brand = $4, size = $5, notes = $6, category_id = $7, location_id = $8,
               primary_color_id = $9, primary_media_id = $10, status = $11, is_favorite = $12,
               wear_count = $13, version = version + 1, deleted_at = NULL, updated_at = NOW()
           WHERE id = $1 AND user_id = $2
           RETURNING id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
                     primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at`,
          [
            id,
            userId,
            input.name,
            input.brand ?? null,
            input.size ?? null,
            input.notes ?? null,
            input.categoryId ?? null,
            input.locationId ?? null,
            input.primaryColorId ?? null,
            input.primaryMediaId ?? null,
            input.status,
            input.isFavorite,
            input.wearCount,
          ],
        )
      : await this.db.query<ClothingItemRow>(
          `INSERT INTO clothing_items (
             id, user_id, name, brand, size, notes, category_id, location_id,
             primary_color_id, primary_media_id, status, is_favorite, wear_count
           )
           VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
           RETURNING id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
                     primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at`,
          [
            id,
            userId,
            input.name,
            input.brand ?? null,
            input.size ?? null,
            input.notes ?? null,
            input.categoryId ?? null,
            input.locationId ?? null,
            input.primaryColorId ?? null,
            input.primaryMediaId ?? null,
            input.status,
            input.isFavorite,
            input.wearCount,
          ],
        );
    const entity = mapItem(res.rows[0]!);
    this.recordActivity(userId, 'clothing_add', `Ditambahkan: ${entity.name}`);
    return entity;
  }

  async updateItem(
    userId: string,
    id: string,
    input: ClothingItemInput,
  ): Promise<ClothingItemEntity> {
    await this.getOwnedItem(userId, id);
    await this.validateReferences(userId, input);
    const res = await this.db.query<ClothingItemRow>(
      `UPDATE clothing_items
       SET name = $3, brand = $4, size = $5, notes = $6, category_id = $7, location_id = $8,
           primary_color_id = $9, primary_media_id = $10, status = $11, is_favorite = $12,
           wear_count = $13, version = version + 1, updated_at = NOW()
       WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
       RETURNING id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
                 primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at`,
      [
        id,
        userId,
        input.name,
        input.brand ?? null,
        input.size ?? null,
        input.notes ?? null,
        input.categoryId ?? null,
        input.locationId ?? null,
        input.primaryColorId ?? null,
        input.primaryMediaId ?? null,
        input.status,
        input.isFavorite,
        input.wearCount,
      ],
    );
    const updated = mapItem(res.rows[0]!);
    this.recordActivity(userId, 'clothing_edit', `Diperbarui: ${updated.name}`);
    return updated;
  }

  async patchItemLocationAndStatus(
    userId: string,
    id: string,
    patch: { locationId?: string | null; status?: ClothingStatus; incrementWear?: boolean },
  ): Promise<ClothingItemEntity> {
    const existing = await this.getOwnedItem(userId, id);
    if (patch.locationId) {
      await this.getOwnedLocation(userId, patch.locationId);
    }
    const nextLocationId = patch.locationId !== undefined ? patch.locationId : existing.locationId;
    const nextStatus = patch.status ?? existing.status;
    const nextWearCount = patch.incrementWear ? existing.wearCount + 1 : existing.wearCount;

    const res = await this.db.query<ClothingItemRow>(
      `UPDATE clothing_items
       SET location_id = $3, status = $4, wear_count = $5, version = version + 1, updated_at = NOW()
       WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL
       RETURNING id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
                 primary_media_id, status, is_favorite, wear_count, version, created_at, updated_at, deleted_at`,
      [id, userId, nextLocationId, nextStatus, nextWearCount],
    );
    return mapItem(res.rows[0]!);
  }

  async deleteItem(userId: string, id: string): Promise<void> {
    const existing = await this.getOwnedItem(userId, id);
    await this.db.query(
      'UPDATE clothing_items SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1 AND user_id = $2',
      [id, userId],
    );
    this.recordActivity(userId, 'clothing_delete', `Dihapus: ${existing.name}`);
  }

  async getColorSummary(userId: string): Promise<ColorCatalogSummaryItem[]> {
    const [colors, items] = await Promise.all([this.listColors(userId), this.listItems(userId)]);
    const countByColor = new Map<string, number>();
    for (const item of items) {
      if (item.primaryColorId) {
        countByColor.set(item.primaryColorId, (countByColor.get(item.primaryColorId) ?? 0) + 1);
      }
    }
    return colors.map((color) => {
      const count = countByColor.get(color.id) ?? 0;
      return { color, itemCount: count, owned: count > 0 };
    });
  }

  async getDashboard(userId: string): Promise<WardrobeDashboard> {
    const [locations, categories, items, colorSummary] = await Promise.all([
      this.listLocations(userId),
      this.listCategories(userId),
      this.listItems(userId, { sort: 'newest' }),
      this.getColorSummary(userId),
    ]);

    const countByLoc = new Map<string, number>();
    for (const item of items) {
      if (item.locationId) {
        countByLoc.set(item.locationId, (countByLoc.get(item.locationId) ?? 0) + 1);
      }
    }

    const locationCounts = locations.map((loc) => ({
      locationId: loc.id,
      name: loc.name,
      count: countByLoc.get(loc.id) ?? 0,
    }));

    const messCount = locationCounts
      .filter((l) => l.name.toLowerCase() === 'mess')
      .reduce((acc, l) => acc + l.count, 0);
    const rumahCount = locationCounts
      .filter((l) => l.name.toLowerCase() === 'rumah')
      .reduce((acc, l) => acc + l.count, 0);

    const inMemoryActivities = this.activities.get(userId) ?? [];
    const persistedActivities =
      inMemoryActivities.length > 0
        ? inMemoryActivities.slice(0, 10)
        : items.slice(0, 10).map((item) => ({
            type: 'clothing_add',
            summary: `Tersimpan: ${item.name}`,
            timestamp: item.updatedAt,
          }));

    return {
      totalClothingItems: items.length,
      messCount,
      rumahCount,
      locationCounts,
      categoryCount: categories.length,
      ownedColorCount: colorSummary.filter((c) => c.owned).length,
      unownedColorCount: colorSummary.filter((c) => !c.owned).length,
      colorSummary,
      recentItems: items.slice(0, 6),
      recentActivities: persistedActivities,
    };
  }

  async purgeUserData(userId: string): Promise<void> {
    this.activities.delete(userId);
    await this.db.withTransaction(async (tx) => {
      await tx.query('DELETE FROM media_assets WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM clothing_items WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM locations WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM categories WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM colors WHERE user_id = $1', [userId]);
    });
  }
}
