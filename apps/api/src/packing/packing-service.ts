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

export interface PackingService {
  listPackingLists(userId: string): Promise<PackingListEntity[]>;
  getOwnedList(userId: string, listId: string): Promise<PackingListEntity>;
  createPackingList(userId: string, input: PackingListInput): Promise<PackingListEntity>;
  toggleItemPacked(
    userId: string,
    listId: string,
    clothingItemId: string,
    isPacked: boolean,
  ): Promise<PackingListEntity>;
  transferClothing(
    userId: string,
    input: TransferClothingInput,
  ): Promise<{ items: ClothingItemEntity[]; movements: ClothingMovementEntity[] }>;
  returnPackedItems(
    userId: string,
    listId: string,
    input: ReturnPackedItemsInput,
  ): Promise<{ list: PackingListEntity; movements: ClothingMovementEntity[] }>;
  listMovements(userId: string): Promise<ClothingMovementEntity[]>;
  deletePackingList(userId: string, listId: string): Promise<void>;
  purgeUserData(userId: string): Promise<void>;
}

export class InMemoryPackingService implements PackingService {
  private readonly lists = new Map<string, PackingListEntity>();
  private readonly movements: ClothingMovementEntity[] = [];

  constructor(private readonly wardrobeService: WardrobeService) {}

  async listPackingLists(userId: string): Promise<PackingListEntity[]> {
    return [...this.lists.values()]
      .filter((l) => l.userId === userId && l.deletedAt === null)
      .sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
  }

  async getOwnedList(userId: string, listId: string): Promise<PackingListEntity> {
    const list = this.lists.get(listId);
    if (!list || list.deletedAt !== null) {
      throw AppError.notFound('Packing list not found');
    }
    if (list.userId !== userId) {
      throw AppError.forbidden('Packing list belongs to another user');
    }
    return list;
  }

  async createPackingList(userId: string, input: PackingListInput): Promise<PackingListEntity> {
    if (input.originLocationId) {
      await this.wardrobeService.getOwnedLocation(userId, input.originLocationId);
    }
    if (input.destinationLocationId) {
      await this.wardrobeService.getOwnedLocation(userId, input.destinationLocationId);
    }

    const listId = input.id ?? randomUUID();
    const existing = this.lists.get(listId);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Packing list identifier belongs to another user');
    }

    const uniqueItemIds = [...new Set(input.clothingItemIds)];
    const packingItems: PackingItemEntity[] = [];
    for (const itemId of uniqueItemIds) {
      const item = await this.wardrobeService.getOwnedItem(userId, itemId);
      packingItems.push({
        id: randomUUID(),
        userId,
        packingListId: listId,
        clothingItemId: item.id,
        isPacked: false,
        packedAt: null,
        originalLocationId: item.locationId,
        returnedAt: null,
      });
    }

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
    entry.isPacked = isPacked;
    entry.packedAt = isPacked ? now : null;
    if (isPacked) {
      entry.returnedAt = null;
    }

    await this.wardrobeService.patchItemLocationAndStatus(userId, clothingItemId, {
      status: isPacked ? 'packed' : 'available',
    });

    list.version += 1;
    list.updatedAt = now;
    this.lists.set(listId, list);
    return list;
  }

  async transferClothing(
    userId: string,
    input: TransferClothingInput,
  ): Promise<{ items: ClothingItemEntity[]; movements: ClothingMovementEntity[] }> {
    const targetLocation = await this.wardrobeService.getOwnedLocation(userId, input.toLocationId);
    if (input.packingListId) {
      await this.getOwnedList(userId, input.packingListId);
    }
    const movedItems: ClothingItemEntity[] = [];
    const createdMovements: ClothingMovementEntity[] = [];
    const now = new Date().toISOString();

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

  async returnPackedItems(
    userId: string,
    listId: string,
    input: ReturnPackedItemsInput,
  ): Promise<{ list: PackingListEntity; movements: ClothingMovementEntity[] }> {
    const list = await this.getOwnedList(userId, listId);
    const createdMovements: ClothingMovementEntity[] = [];
    const now = new Date().toISOString();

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

  async listMovements(userId: string): Promise<ClothingMovementEntity[]> {
    return this.movements.filter((m) => m.userId === userId);
  }

  async deletePackingList(userId: string, listId: string): Promise<void> {
    const list = await this.getOwnedList(userId, listId);
    const now = new Date().toISOString();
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
    this.lists.set(listId, { ...list, deletedAt: now, updatedAt: now });
  }

  async purgeUserData(userId: string): Promise<void> {
    for (const [k, v] of this.lists) if (v.userId === userId) this.lists.delete(k);
    for (let i = this.movements.length - 1; i >= 0; i -= 1) {
      if (this.movements[i]?.userId === userId) this.movements.splice(i, 1);
    }
  }
}
