import { randomUUID } from 'node:crypto';
import type {
  PackingListInput,
  PackingListStatus,
  ReturnPackedItemsInput,
  TransferClothingInput,
} from '@my-wardrobe/api-contracts';
import type { DatabaseClient } from '../db/types.js';
import { AppError } from '../errors/app-error.js';
import type { ClothingItemEntity, WardrobeService } from '../wardrobe/wardrobe-service.js';
import type {
  ClothingMovementEntity,
  PackingItemEntity,
  PackingListEntity,
  PackingService,
} from './packing-service.js';

interface PackingListRow {
  id: string;
  user_id: string;
  name: string;
  destination: string | null;
  origin_location_id: string | null;
  destination_location_id: string | null;
  start_date: Date | string | null;
  end_date: Date | string | null;
  status: string;
  notes: string | null;
  version: number;
  created_at: Date | string;
  updated_at: Date | string;
  deleted_at: Date | string | null;
}

interface PackingItemRow {
  id: string;
  user_id: string;
  packing_list_id: string;
  clothing_item_id: string;
  is_packed: boolean;
  packed_at: Date | string | null;
  original_location_id: string | null;
  returned_at: Date | string | null;
}

interface MovementRow {
  id: string;
  user_id: string;
  clothing_item_id: string;
  clothing_item_name: string | null;
  from_location_id: string | null;
  from_location_name: string | null;
  to_location_id: string | null;
  to_location_name: string | null;
  packing_list_id: string | null;
  reason: string | null;
  moved_at: Date | string;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

function toNullableIso(value: Date | string | null): string | null {
  return value ? toIso(value) : null;
}

function toNullableDateOnly(value: Date | string | null): string | null {
  if (!value) return null;
  return value instanceof Date ? value.toISOString().slice(0, 10) : String(value).slice(0, 10);
}

function parseListStatus(status: string): PackingListStatus {
  if (status === 'draft' || status === 'completed') return status;
  return 'active';
}

function mapPackingItem(row: PackingItemRow): PackingItemEntity {
  return {
    id: row.id,
    userId: row.user_id,
    packingListId: row.packing_list_id,
    clothingItemId: row.clothing_item_id,
    isPacked: Boolean(row.is_packed),
    packedAt: toNullableIso(row.packed_at),
    originalLocationId: row.original_location_id,
    returnedAt: toNullableIso(row.returned_at),
  };
}

function mapPackingList(row: PackingListRow, items: PackingItemEntity[]): PackingListEntity {
  return {
    id: row.id,
    userId: row.user_id,
    name: row.name,
    destination: row.destination,
    originLocationId: row.origin_location_id,
    destinationLocationId: row.destination_location_id,
    startDate: toNullableDateOnly(row.start_date),
    endDate: toNullableDateOnly(row.end_date),
    status: parseListStatus(row.status),
    notes: row.notes,
    items,
    version: Number(row.version),
    createdAt: toIso(row.created_at),
    updatedAt: toIso(row.updated_at),
    deletedAt: toNullableIso(row.deleted_at),
  };
}

export class PostgresPackingService implements PackingService {
  constructor(
    private readonly db: DatabaseClient,
    private readonly wardrobeService: WardrobeService,
  ) {}

  private async loadPackingItems(userId: string, listId: string): Promise<PackingItemEntity[]> {
    const res = await this.db.query<PackingItemRow>(
      `SELECT id, user_id, packing_list_id, clothing_item_id, is_packed, packed_at,
              original_location_id, returned_at
       FROM packing_items
       WHERE user_id = $1 AND packing_list_id = $2
       ORDER BY created_at ASC`,
      [userId, listId],
    );
    return res.rows.map(mapPackingItem);
  }

  async listPackingLists(userId: string): Promise<PackingListEntity[]> {
    const res = await this.db.query<PackingListRow>(
      `SELECT id, user_id, name, destination, origin_location_id, destination_location_id,
              start_date, end_date, status, notes, version, created_at, updated_at, deleted_at
       FROM packing_lists
       WHERE user_id = $1 AND deleted_at IS NULL
       ORDER BY updated_at DESC`,
      [userId],
    );

    const lists: PackingListEntity[] = [];
    for (const row of res.rows) {
      const items = await this.loadPackingItems(userId, row.id);
      lists.push(mapPackingList(row, items));
    }
    return lists;
  }

  async getOwnedList(userId: string, listId: string): Promise<PackingListEntity> {
    const res = await this.db.query<PackingListRow>(
      `SELECT id, user_id, name, destination, origin_location_id, destination_location_id,
              start_date, end_date, status, notes, version, created_at, updated_at, deleted_at
       FROM packing_lists
       WHERE id = $1 AND deleted_at IS NULL`,
      [listId],
    );
    const row = res.rows[0];
    if (!row) throw AppError.notFound('Packing list not found');
    if (row.user_id !== userId) throw AppError.forbidden('Packing list belongs to another user');
    const items = await this.loadPackingItems(userId, row.id);
    return mapPackingList(row, items);
  }

  async createPackingList(userId: string, input: PackingListInput): Promise<PackingListEntity> {
    if (input.originLocationId) {
      await this.wardrobeService.getOwnedLocation(userId, input.originLocationId);
    }
    if (input.destinationLocationId) {
      await this.wardrobeService.getOwnedLocation(userId, input.destinationLocationId);
    }

    const listId = input.id ?? randomUUID();
    const existingRes = await this.db.query<{ id: string; user_id: string }>(
      'SELECT id, user_id FROM packing_lists WHERE id = $1',
      [listId],
    );
    const existing = existingRes.rows[0];
    if (existing && existing.user_id !== userId) {
      throw AppError.forbidden('Packing list identifier belongs to another user');
    }

    const uniqueItemIds = [...new Set(input.clothingItemIds)];
    const ownedItems: ClothingItemEntity[] = [];
    for (const itemId of uniqueItemIds) {
      ownedItems.push(await this.wardrobeService.getOwnedItem(userId, itemId));
    }

    const { listRow, itemRows } = await this.db.withTransaction(async (tx) => {
      const lRes = existing
        ? await tx.query<PackingListRow>(
            `UPDATE packing_lists
             SET name = $3, destination = $4, origin_location_id = $5, destination_location_id = $6,
                 start_date = $7, end_date = $8, status = 'active', notes = $9,
                 version = version + 1, deleted_at = NULL, updated_at = NOW()
             WHERE id = $1 AND user_id = $2
             RETURNING id, user_id, name, destination, origin_location_id, destination_location_id,
                       start_date, end_date, status, notes, version, created_at, updated_at, deleted_at`,
            [
              listId,
              userId,
              input.name,
              input.destination ?? null,
              input.originLocationId ?? null,
              input.destinationLocationId ?? null,
              input.startDate ?? null,
              input.endDate ?? null,
              input.notes ?? null,
            ],
          )
        : await tx.query<PackingListRow>(
            `INSERT INTO packing_lists (
               id, user_id, name, destination, origin_location_id, destination_location_id,
               start_date, end_date, status, notes
             )
             VALUES ($1, $2, $3, $4, $5, $6, $7, $8, 'active', $9)
             RETURNING id, user_id, name, destination, origin_location_id, destination_location_id,
                       start_date, end_date, status, notes, version, created_at, updated_at, deleted_at`,
            [
              listId,
              userId,
              input.name,
              input.destination ?? null,
              input.originLocationId ?? null,
              input.destinationLocationId ?? null,
              input.startDate ?? null,
              input.endDate ?? null,
              input.notes ?? null,
            ],
          );

      await tx.query('DELETE FROM packing_items WHERE packing_list_id = $1 AND user_id = $2', [
        listId,
        userId,
      ]);
      const insertedItems: PackingItemRow[] = [];
      for (const item of ownedItems) {
        const piRes = await tx.query<PackingItemRow>(
          `INSERT INTO packing_items (
             id, user_id, packing_list_id, clothing_item_id, is_packed, original_location_id
           )
           VALUES ($1, $2, $3, $4, FALSE, $5)
           RETURNING id, user_id, packing_list_id, clothing_item_id, is_packed, packed_at,
                     original_location_id, returned_at`,
          [randomUUID(), userId, listId, item.id, item.locationId],
        );
        insertedItems.push(piRes.rows[0]!);
      }

      return { listRow: lRes.rows[0]!, itemRows: insertedItems };
    });

    this.wardrobeService.recordActivity(userId, 'packing', `Packing list dibuat: ${listRow.name}`);
    return mapPackingList(listRow, itemRows.map(mapPackingItem));
  }

  async toggleItemPacked(
    userId: string,
    listId: string,
    clothingItemId: string,
    isPacked: boolean,
  ): Promise<PackingListEntity> {
    const list = await this.getOwnedList(userId, listId);
    const entry = list.items.find((i) => i.clothingItemId === clothingItemId);
    if (!entry) {
      throw AppError.notFound('Item is not in this packing list');
    }

    const now = new Date().toISOString();
    await this.db.withTransaction(async (tx) => {
      await tx.query(
        `UPDATE packing_items
         SET is_packed = $4,
             packed_at = $5,
             returned_at = CASE WHEN $4 = TRUE THEN NULL ELSE returned_at END
         WHERE packing_list_id = $1 AND user_id = $2 AND clothing_item_id = $3`,
        [listId, userId, clothingItemId, isPacked, isPacked ? now : null],
      );
      await tx.query(
        `UPDATE packing_lists
         SET version = version + 1, updated_at = NOW()
         WHERE id = $1 AND user_id = $2`,
        [listId, userId],
      );
    });

    await this.wardrobeService.patchItemLocationAndStatus(userId, clothingItemId, {
      status: isPacked ? 'packed' : 'available',
    });

    return this.getOwnedList(userId, listId);
  }

  async transferClothing(
    userId: string,
    input: TransferClothingInput,
  ): Promise<{ items: ClothingItemEntity[]; movements: ClothingMovementEntity[] }> {
    const targetLocation = await this.wardrobeService.getOwnedLocation(userId, input.toLocationId);
    const movedItems: ClothingItemEntity[] = [];
    const createdMovements: ClothingMovementEntity[] = [];

    for (const itemId of [...new Set(input.clothingItemIds)]) {
      const current = await this.wardrobeService.getOwnedItem(userId, itemId);
      let fromLocation = null;
      if (current.locationId) {
        try {
          fromLocation = await this.wardrobeService.getOwnedLocation(userId, current.locationId);
        } catch {
          fromLocation = null;
        }
      }

      const updated = await this.wardrobeService.patchItemLocationAndStatus(userId, itemId, {
        locationId: targetLocation.id,
        status: 'available',
      });
      movedItems.push(updated);

      const moveId = randomUUID();
      const reason = input.reason ?? `Dipindahkan ke ${targetLocation.name}`;
      const mRes = await this.db.query<{ moved_at: Date | string }>(
        `INSERT INTO clothing_movements (
           id, user_id, clothing_item_id, from_location_id, to_location_id, packing_list_id, reason
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         RETURNING moved_at`,
        [
          moveId,
          userId,
          updated.id,
          fromLocation?.id ?? null,
          targetLocation.id,
          input.packingListId ?? null,
          reason,
        ],
      );

      createdMovements.push({
        id: moveId,
        userId,
        clothingItemId: updated.id,
        clothingItemName: updated.name,
        fromLocationId: fromLocation?.id ?? null,
        fromLocationName: fromLocation?.name ?? null,
        toLocationId: targetLocation.id,
        toLocationName: targetLocation.name,
        packingListId: input.packingListId ?? null,
        reason,
        movedAt: toIso(mRes.rows[0]!.moved_at),
      });

      this.wardrobeService.recordActivity(
        userId,
        'movement',
        `${updated.name}: ${fromLocation?.name ?? 'Tanpa lokasi'} → ${targetLocation.name}`,
      );
    }

    return { items: movedItems, movements: createdMovements };
  }

  async returnPackedItems(
    userId: string,
    listId: string,
    input: ReturnPackedItemsInput,
  ): Promise<{ list: PackingListEntity; movements: ClothingMovementEntity[] }> {
    const list = await this.getOwnedList(userId, listId);
    const createdMovements: ClothingMovementEntity[] = [];

    for (const itemId of [...new Set(input.clothingItemIds)]) {
      const entry = list.items.find((i) => i.clothingItemId === itemId);
      if (!entry) continue;

      const current = await this.wardrobeService.getOwnedItem(userId, itemId);
      const targetLocId = entry.originalLocationId ?? list.originLocationId;
      let fromLoc = null;
      if (current.locationId) {
        try {
          fromLoc = await this.wardrobeService.getOwnedLocation(userId, current.locationId);
        } catch {
          fromLoc = null;
        }
      }
      let toLoc = null;
      if (targetLocId) {
        try {
          toLoc = await this.wardrobeService.getOwnedLocation(userId, targetLocId);
        } catch {
          toLoc = null;
        }
      }

      await this.wardrobeService.patchItemLocationAndStatus(userId, itemId, {
        locationId: toLoc?.id ?? current.locationId,
        status: 'available',
      });

      const moveId = randomUUID();
      const movedAt = await this.db.withTransaction(async (tx) => {
        await tx.query(
          `UPDATE packing_items
           SET is_packed = FALSE, returned_at = NOW()
           WHERE packing_list_id = $1 AND user_id = $2 AND clothing_item_id = $3`,
          [listId, userId, itemId],
        );

        const mRes = await tx.query<{ moved_at: Date | string }>(
          `INSERT INTO clothing_movements (
             id, user_id, clothing_item_id, from_location_id, to_location_id, packing_list_id, reason
           )
           VALUES ($1, $2, $3, $4, $5, $6, $7)
           RETURNING moved_at`,
          [
            moveId,
            userId,
            current.id,
            fromLoc?.id ?? null,
            toLoc?.id ?? null,
            listId,
            input.reason,
          ],
        );
        return mRes.rows[0]!.moved_at;
      });

      createdMovements.push({
        id: moveId,
        userId,
        clothingItemId: current.id,
        clothingItemName: current.name,
        fromLocationId: fromLoc?.id ?? null,
        fromLocationName: fromLoc?.name ?? null,
        toLocationId: toLoc?.id ?? null,
        toLocationName: toLoc?.name ?? null,
        packingListId: listId,
        reason: input.reason,
        movedAt: toIso(movedAt),
      });
    }

    const refreshedItems = await this.loadPackingItems(userId, listId);
    const nextStatus: PackingListStatus = refreshedItems.every((i) => !i.isPacked)
      ? 'completed'
      : list.status;

    await this.db.query(
      `UPDATE packing_lists
       SET status = $3, version = version + 1, updated_at = NOW()
       WHERE id = $1 AND user_id = $2`,
      [listId, userId, nextStatus],
    );

    const updatedList = await this.getOwnedList(userId, listId);
    return { list: updatedList, movements: createdMovements };
  }

  async listMovements(userId: string): Promise<ClothingMovementEntity[]> {
    const res = await this.db.query<MovementRow>(
      `SELECT m.id, m.user_id, m.clothing_item_id,
              ci.name AS clothing_item_name,
              m.from_location_id, fl.name AS from_location_name,
              m.to_location_id, tl.name AS to_location_name,
              m.packing_list_id, m.reason, m.moved_at
       FROM clothing_movements m
       LEFT JOIN clothing_items ci ON ci.id = m.clothing_item_id AND ci.user_id = m.user_id
       LEFT JOIN locations fl ON fl.id = m.from_location_id AND fl.user_id = m.user_id
       LEFT JOIN locations tl ON tl.id = m.to_location_id AND tl.user_id = m.user_id
       WHERE m.user_id = $1
       ORDER BY m.moved_at DESC`,
      [userId],
    );

    return res.rows.map((row) => ({
      id: row.id,
      userId: row.user_id,
      clothingItemId: row.clothing_item_id,
      clothingItemName: row.clothing_item_name ?? 'Item',
      fromLocationId: row.from_location_id,
      fromLocationName: row.from_location_name,
      toLocationId: row.to_location_id,
      toLocationName: row.to_location_name,
      packingListId: row.packing_list_id,
      reason: row.reason,
      movedAt: toIso(row.moved_at),
    }));
  }

  async deletePackingList(userId: string, listId: string): Promise<void> {
    const list = await this.getOwnedList(userId, listId);
    for (const item of list.items) {
      if (item.isPacked) {
        try {
          await this.wardrobeService.patchItemLocationAndStatus(userId, item.clothingItemId, {
            status: 'available',
          });
        } catch {
          // Ignore deleted items
        }
      }
    }
    await this.db.query(
      'UPDATE packing_lists SET deleted_at = NOW(), updated_at = NOW() WHERE id = $1 AND user_id = $2',
      [listId, userId],
    );
  }

  async purgeUserData(userId: string): Promise<void> {
    await this.db.withTransaction(async (tx) => {
      await tx.query('DELETE FROM clothing_movements WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM packing_items WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM packing_lists WHERE user_id = $1', [userId]);
    });
  }
}
