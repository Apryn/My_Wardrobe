import { randomUUID } from 'node:crypto';
import type {
  PackingListInput,
  PackingListStatus,
  ReturnPackedItemsInput,
  TransferClothingInput,
} from '@my-wardrobe/api-contracts';
import { AppError } from '../errors/app-error.js';
import type { ClothingItemEntity, WardrobeService } from '../wardrobe/wardrobe-service.js';

export interface PackingItemEntity {
  id: string;
  userId: string;
  packingListId: string;
  clothingItemId: string;
  isPacked: boolean;
  packedAt: string | null;
  originalLocationId: string | null;
  returnedAt: string | null;
}

export interface PackingListEntity {
  id: string;
  userId: string;
  name: string;
  destination: string | null;
  originLocationId: string | null;
  destinationLocationId: string | null;
  startDate: string | null;
  endDate: string | null;
  status: PackingListStatus;
  notes: string | null;
  items: PackingItemEntity[];
  version: number;
  createdAt: string;
  updatedAt: string;
  deletedAt: string | null;
}

export interface ClothingMovementEntity {
  id: string;
  userId: string;
  clothingItemId: string;
  clothingItemName: string;
  fromLocationId: string | null;
  fromLocationName: string | null;
  toLocationId: string | null;
  toLocationName: string | null;
  packingListId: string | null;
  reason: string | null;
  movedAt: string;
}

export class PackingService {
  private readonly lists = new Map<string, PackingListEntity>();
  private readonly movements: ClothingMovementEntity[] = [];

  constructor(private readonly wardrobeService: WardrobeService) {}

  listPackingLists(userId: string): PackingListEntity[] {
    return [...this.lists.values()]
      .filter((l) => l.userId === userId && l.deletedAt === null)
      .sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
  }

  getOwnedList(userId: string, listId: string): PackingListEntity {
    const list = this.lists.get(listId);
    if (!list || list.deletedAt !== null) {
      throw AppError.notFound('Packing list not found');
    }
    if (list.userId !== userId) {
      throw AppError.forbidden('Packing list belongs to another user');
    }
    return list;
  }

  createPackingList(userId: string, input: PackingListInput): PackingListEntity {
    if (input.originLocationId) {
      this.wardrobeService.getOwnedLocation(userId, input.originLocationId);
    }
    if (input.destinationLocationId) {
      this.wardrobeService.getOwnedLocation(userId, input.destinationLocationId);
    }

    const listId = input.id ?? randomUUID();
    const existing = this.lists.get(listId);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Packing list identifier belongs to another user');
    }

    const uniqueItemIds = [...new Set(input.clothingItemIds)];
    const packingItems: PackingItemEntity[] = uniqueItemIds.map((itemId) => {
      const item = this.wardrobeService.getOwnedItem(userId, itemId);
      return {
        id: randomUUID(),
        userId,
        packingListId: listId,
        clothingItemId: item.id,
        isPacked: false,
        packedAt: null,
        originalLocationId: item.locationId,
        returnedAt: null,
      };
    });

    const now = new Date().toISOString();
    const entity: PackingListEntity = {
      id: listId,
      userId,
      name: input.name,
      destination: input.destination ?? null,
      originLocationId: input.originLocationId ?? null,
      destinationLocationId: input.destinationLocationId ?? null,
      startDate: input.startDate ?? null,
      endDate: input.endDate ?? null,
      status: 'active',
      notes: input.notes ?? null,
      items: packingItems,
      version: existing ? existing.version + 1 : 1,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
    };
    this.lists.set(listId, entity);
    this.wardrobeService.recordActivity(userId, 'packing', `Packing list dibuat: ${entity.name}`);
    return entity;
  }

  toggleItemPacked(
    userId: string,
    listId: string,
    clothingItemId: string,
    isPacked: boolean,
  ): PackingListEntity {
    const list = this.getOwnedList(userId, listId);
    const entry = list.items.find((i) => i.clothingItemId === clothingItemId);
    if (!entry) {
      throw AppError.notFound('Item is not in this packing list');
    }

    const now = new Date().toISOString();
    entry.isPacked = isPacked;
    entry.packedAt = isPacked ? now : null;
    if (isPacked) {
      entry.returnedAt = null;
    }

    this.wardrobeService.patchItemLocationAndStatus(userId, clothingItemId, {
      status: isPacked ? 'packed' : 'available',
    });

    list.version += 1;
    list.updatedAt = now;
    this.lists.set(listId, list);
    return list;
  }

  transferClothing(
    userId: string,
    input: TransferClothingInput,
  ): { items: ClothingItemEntity[]; movements: ClothingMovementEntity[] } {
    const targetLocation = this.wardrobeService.getOwnedLocation(userId, input.toLocationId);
    const movedItems: ClothingItemEntity[] = [];
    const createdMovements: ClothingMovementEntity[] = [];
    const now = new Date().toISOString();

    for (const itemId of [...new Set(input.clothingItemIds)]) {
      const current = this.wardrobeService.getOwnedItem(userId, itemId);
      const fromLocation = current.locationId
        ? (() => {
            try {
              return this.wardrobeService.getOwnedLocation(userId, current.locationId!);
            } catch {
              return null;
            }
          })()
        : null;

      const updated = this.wardrobeService.patchItemLocationAndStatus(userId, itemId, {
        locationId: targetLocation.id,
        status: 'available',
      });
      movedItems.push(updated);

      const movement: ClothingMovementEntity = {
        id: randomUUID(),
        userId,
        clothingItemId: updated.id,
        clothingItemName: updated.name,
        fromLocationId: fromLocation?.id ?? null,
        fromLocationName: fromLocation?.name ?? null,
        toLocationId: targetLocation.id,
        toLocationName: targetLocation.name,
        packingListId: input.packingListId ?? null,
        reason: input.reason ?? `Dipindahkan ke ${targetLocation.name}`,
        movedAt: now,
      };
      this.movements.unshift(movement);
      createdMovements.push(movement);

      this.wardrobeService.recordActivity(
        userId,
        'movement',
        `${updated.name}: ${fromLocation?.name ?? 'Tanpa lokasi'} → ${targetLocation.name}`,
      );
    }

    return { items: movedItems, movements: createdMovements };
  }

  returnPackedItems(
    userId: string,
    listId: string,
    input: ReturnPackedItemsInput,
  ): { list: PackingListEntity; movements: ClothingMovementEntity[] } {
    const list = this.getOwnedList(userId, listId);
    const createdMovements: ClothingMovementEntity[] = [];
    const now = new Date().toISOString();

    for (const itemId of [...new Set(input.clothingItemIds)]) {
      const entry = list.items.find((i) => i.clothingItemId === itemId);
      if (!entry) continue;

      const current = this.wardrobeService.getOwnedItem(userId, itemId);
      const targetLocId = entry.originalLocationId ?? list.originLocationId;
      const fromLoc = current.locationId
        ? (() => {
            try {
              return this.wardrobeService.getOwnedLocation(userId, current.locationId!);
            } catch {
              return null;
            }
          })()
        : null;
      const toLoc = targetLocId
        ? (() => {
            try {
              return this.wardrobeService.getOwnedLocation(userId, targetLocId);
            } catch {
              return null;
            }
          })()
        : null;

      this.wardrobeService.patchItemLocationAndStatus(userId, itemId, {
        locationId: toLoc?.id ?? current.locationId,
        status: 'available',
      });

      entry.isPacked = false;
      entry.returnedAt = now;

      const movement: ClothingMovementEntity = {
        id: randomUUID(),
        userId,
        clothingItemId: current.id,
        clothingItemName: current.name,
        fromLocationId: fromLoc?.id ?? null,
        fromLocationName: fromLoc?.name ?? null,
        toLocationId: toLoc?.id ?? null,
        toLocationName: toLoc?.name ?? null,
        packingListId: listId,
        reason: input.reason,
        movedAt: now,
      };
      this.movements.unshift(movement);
      createdMovements.push(movement);
    }

    if (list.items.every((i) => !i.isPacked)) {
      list.status = 'completed';
    }
    list.version += 1;
    list.updatedAt = now;
    this.lists.set(listId, list);
    return { list, movements: createdMovements };
  }

  listMovements(userId: string): ClothingMovementEntity[] {
    return this.movements.filter((m) => m.userId === userId);
  }

  deletePackingList(userId: string, listId: string): void {
    const list = this.getOwnedList(userId, listId);
    const now = new Date().toISOString();
    // Ensure packed items are safely returned to available status
    for (const item of list.items) {
      if (item.isPacked) {
        try {
          this.wardrobeService.patchItemLocationAndStatus(userId, item.clothingItemId, {
            status: 'available',
          });
        } catch {
          // Ignore deleted items
        }
      }
    }
    this.lists.set(listId, { ...list, deletedAt: now, updatedAt: now });
  }

  purgeUserData(userId: string): void {
    for (const [k, v] of this.lists) if (v.userId === userId) this.lists.delete(k);
    for (let i = this.movements.length - 1; i >= 0; i -= 1) {
      if (this.movements[i]?.userId === userId) this.movements.splice(i, 1);
    }
  }
}
