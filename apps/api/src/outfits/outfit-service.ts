import { randomUUID } from 'node:crypto';
import type { OutfitInput, OutfitWearLogInput } from '@my-wardrobe/api-contracts';
import { AppError } from '../errors/app-error.js';
import type { ClothingItemEntity, WardrobeService } from '../wardrobe/wardrobe-service.js';

export interface OutfitEntity {
  id: string;
  userId: string;
  name: string;
  notes: string | null;
  occasion: string | null;
  referenceMediaId: string | null;
  isFavorite: boolean;
  wearCount: number;
  lastWornAt: string | null;
  clothingItemIds: string[];
  version: number;
  createdAt: string;
  updatedAt: string;
  deletedAt: string | null;
}

export interface OutfitWithItems extends OutfitEntity {
  items: ClothingItemEntity[];
}

export interface OutfitWearLogEntity {
  id: string;
  userId: string;
  outfitId: string;
  wornDate: string;
  notes: string | null;
  weatherSummary: string | null;
  createdAt: string;
}

export class OutfitService {
  private readonly outfits = new Map<string, OutfitEntity>();
  private readonly logs = new Map<string, OutfitWearLogEntity>();

  constructor(private readonly wardrobeService: WardrobeService) {}

  private validateOwnedClothingItems(userId: string, itemIds: string[]): string[] {
    const uniqueIds = [...new Set(itemIds)];
    for (const itemId of uniqueIds) {
      // Throws 404 if missing or 403 if owned by another user!
      this.wardrobeService.getOwnedItem(userId, itemId);
    }
    return uniqueIds;
  }

  private hydrate(userId: string, outfit: OutfitEntity): OutfitWithItems {
    const items: ClothingItemEntity[] = [];
    for (const itemId of outfit.clothingItemIds) {
      try {
        items.push(this.wardrobeService.getOwnedItem(userId, itemId));
      } catch {
        // Ignore soft-deleted item references cleanly
      }
    }
    return { ...outfit, items };
  }

  listOutfits(userId: string, filters?: { favoriteOnly?: boolean }): OutfitWithItems[] {
    let list = [...this.outfits.values()].filter(
      (o) => o.userId === userId && o.deletedAt === null,
    );
    if (filters?.favoriteOnly) {
      list = list.filter((o) => o.isFavorite);
    }
    list.sort((a, b) => b.updatedAt.localeCompare(a.updatedAt));
    return list.map((o) => this.hydrate(userId, o));
  }

  getOwnedOutfit(userId: string, id: string): OutfitWithItems {
    const outfit = this.outfits.get(id);
    if (!outfit || outfit.deletedAt !== null) {
      throw AppError.notFound('Outfit not found');
    }
    if (outfit.userId !== userId) {
      throw AppError.forbidden('Outfit belongs to another user');
    }
    return this.hydrate(userId, outfit);
  }

  createOutfit(userId: string, input: OutfitInput): OutfitWithItems {
    const itemIds = this.validateOwnedClothingItems(userId, input.clothingItemIds);
    const id = input.id ?? randomUUID();
    const existing = this.outfits.get(id);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Outfit identifier belongs to another user');
    }
    const now = new Date().toISOString();
    const outfit: OutfitEntity = {
      id,
      userId,
      name: input.name,
      notes: input.notes ?? null,
      occasion: input.occasion ?? null,
      referenceMediaId: input.referenceMediaId ?? null,
      isFavorite: input.isFavorite,
      wearCount: existing?.wearCount ?? 0,
      lastWornAt: existing?.lastWornAt ?? null,
      clothingItemIds: itemIds,
      version: existing ? existing.version + 1 : 1,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
    };
    this.outfits.set(id, outfit);
    this.wardrobeService.recordActivity(userId, 'outfit', `Outfit dibuat: ${outfit.name}`);
    return this.hydrate(userId, outfit);
  }

  updateOutfit(userId: string, id: string, input: OutfitInput): OutfitWithItems {
    const current = this.getOwnedOutfit(userId, id);
    const itemIds = this.validateOwnedClothingItems(userId, input.clothingItemIds);
    const updated: OutfitEntity = {
      ...current,
      name: input.name,
      notes: input.notes ?? null,
      occasion: input.occasion ?? null,
      referenceMediaId: input.referenceMediaId ?? null,
      isFavorite: input.isFavorite,
      clothingItemIds: itemIds,
      version: current.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.outfits.set(id, updated);
    return this.hydrate(userId, updated);
  }

  toggleFavorite(userId: string, id: string): OutfitWithItems {
    const current = this.getOwnedOutfit(userId, id);
    const updated: OutfitEntity = {
      ...current,
      isFavorite: !current.isFavorite,
      version: current.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.outfits.set(id, updated);
    return this.hydrate(userId, updated);
  }

  deleteOutfit(userId: string, id: string): void {
    const current = this.getOwnedOutfit(userId, id);
    const now = new Date().toISOString();
    this.outfits.set(id, { ...current, deletedAt: now, updatedAt: now });
  }

  logOutfitWorn(
    userId: string,
    outfitId: string,
    input: OutfitWearLogInput,
  ): { log: OutfitWearLogEntity; outfit: OutfitWithItems } {
    const outfit = this.getOwnedOutfit(userId, outfitId);
    const now = new Date().toISOString();
    const log: OutfitWearLogEntity = {
      id: input.id ?? randomUUID(),
      userId,
      outfitId,
      wornDate: input.wornDate,
      notes: input.notes ?? null,
      weatherSummary: input.weatherSummary ?? null,
      createdAt: now,
    };
    this.logs.set(log.id, log);

    const updatedOutfit: OutfitEntity = {
      ...outfit,
      wearCount: outfit.wearCount + 1,
      lastWornAt: now,
      version: outfit.version + 1,
      updatedAt: now,
    };
    this.outfits.set(outfitId, updatedOutfit);

    for (const itemId of outfit.clothingItemIds) {
      try {
        this.wardrobeService.patchItemLocationAndStatus(userId, itemId, {
          incrementWear: true,
        });
      } catch {
        // Ignore deleted items
      }
    }

    this.wardrobeService.recordActivity(
      userId,
      'outfit_wear',
      `Outfit dipakai: ${outfit.name} (${input.wornDate})`,
    );
    return { log, outfit: this.hydrate(userId, updatedOutfit) };
  }

  getWearCalendar(userId: string): Array<OutfitWearLogEntity & { outfitName: string }> {
    return [...this.logs.values()]
      .filter((l) => l.userId === userId)
      .sort(
        (a, b) => b.wornDate.localeCompare(a.wornDate) || b.createdAt.localeCompare(a.createdAt),
      )
      .map((l) => ({
        ...l,
        outfitName: this.outfits.get(l.outfitId)?.name ?? 'Outfit',
      }));
  }

  purgeUserData(userId: string): void {
    for (const [k, v] of this.outfits) if (v.userId === userId) this.outfits.delete(k);
    for (const [k, v] of this.logs) if (v.userId === userId) this.logs.delete(k);
  }
}
