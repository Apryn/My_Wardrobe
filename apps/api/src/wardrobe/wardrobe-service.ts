import { randomUUID } from 'node:crypto';
import type {
  CategoryInput,
  ClothingItemInput,
  ClothingStatus,
  ColorInput,
  LocationInput,
  WardrobeFilterQuery,
} from '@my-wardrobe/api-contracts';
import { AppError } from '../errors/app-error.js';
import type { MediaRepository } from '../media/media-repository.js';

export interface LocationEntity {
  id: string;
  userId: string;
  name: string;
  description: string | null;
  sortOrder: number;
  version: number;
  createdAt: string;
  updatedAt: string;
  deletedAt: string | null;
}

export interface CategoryEntity {
  id: string;
  userId: string;
  name: string;
  iconName: string | null;
  sortOrder: number;
  isSystem: boolean;
  version: number;
  createdAt: string;
  updatedAt: string;
  deletedAt: string | null;
}

export interface ColorEntity {
  id: string;
  userId: string;
  name: string;
  hexCode: string;
  sortOrder: number;
  isSystem: boolean;
  version: number;
  createdAt: string;
  updatedAt: string;
  deletedAt: string | null;
}

export interface ClothingItemEntity {
  id: string;
  userId: string;
  name: string;
  brand: string | null;
  size: string | null;
  notes: string | null;
  categoryId: string | null;
  locationId: string | null;
  primaryColorId: string | null;
  primaryMediaId: string | null;
  status: ClothingStatus;
  isFavorite: boolean;
  wearCount: number;
  version: number;
  createdAt: string;
  updatedAt: string;
  deletedAt: string | null;
}

export interface ColorCatalogSummaryItem {
  color: ColorEntity;
  itemCount: number;
  owned: boolean;
}

export interface WardrobeDashboard {
  totalClothingItems: number;
  messCount: number;
  rumahCount: number;
  locationCounts: Array<{ locationId: string; name: string; count: number }>;
  categoryCount: number;
  ownedColorCount: number;
  unownedColorCount: number;
  colorSummary: ColorCatalogSummaryItem[];
  recentItems: ClothingItemEntity[];
  recentActivities: Array<{ type: string; summary: string; timestamp: string }>;
}

export const DEFAULT_LOCATIONS = [
  { name: 'Mess', description: 'Lemari & tempat penyimpanan di Mess', sortOrder: 0 },
  { name: 'Rumah', description: 'Lemari & tempat penyimpanan di Rumah', sortOrder: 1 },
] as const;

export const DEFAULT_CATEGORIES = [
  { name: 'Kaos', iconName: 'checkroom', sortOrder: 0 },
  { name: 'Kemeja', iconName: 'dry_cleaning', sortOrder: 1 },
  { name: 'Celana panjang', iconName: 'straighten', sortOrder: 2 },
  { name: 'Celana pendek', iconName: 'content_cut', sortOrder: 3 },
  { name: 'Jaket', iconName: 'layers', sortOrder: 4 },
  { name: 'Hoodie', iconName: 'hoodie', sortOrder: 5 },
  { name: 'Sweater', iconName: 'texture', sortOrder: 6 },
  { name: 'Sepatu', iconName: 'hiking', sortOrder: 7 },
  { name: 'Sandal', iconName: 'beach_access', sortOrder: 8 },
  { name: 'Topi', iconName: 'face', sortOrder: 9 },
  { name: 'Aksesori', iconName: 'watch', sortOrder: 10 },
  { name: 'Lainnya', iconName: 'category', sortOrder: 11 },
] as const;

export const DEFAULT_COLORS = [
  { name: 'Hitam', hexCode: '#18181B', sortOrder: 0 },
  { name: 'Putih', hexCode: '#F5F4F0', sortOrder: 1 },
  { name: 'Abu-abu', hexCode: '#71717A', sortOrder: 2 },
  { name: 'Navy', hexCode: '#1E293B', sortOrder: 3 },
  { name: 'Biru', hexCode: '#2563EB', sortOrder: 4 },
  { name: 'Cokelat', hexCode: '#78350F', sortOrder: 5 },
  { name: 'Beige', hexCode: '#D6C7B2', sortOrder: 6 },
  { name: 'Cream', hexCode: '#EFECE6', sortOrder: 7 },
  { name: 'Hijau Olive', hexCode: '#556B2F', sortOrder: 8 },
  { name: 'Hijau', hexCode: '#15803D', sortOrder: 9 },
  { name: 'Merah', hexCode: '#DC2626', sortOrder: 10 },
  { name: 'Maroon', hexCode: '#7F1D1D', sortOrder: 11 },
  { name: 'Kuning', hexCode: '#CA8A04', sortOrder: 12 },
  { name: 'Oranye', hexCode: '#EA580C', sortOrder: 13 },
  { name: 'Ungu', hexCode: '#7E22CE', sortOrder: 14 },
  { name: 'Pink', hexCode: '#DB2777', sortOrder: 15 },
] as const;

export interface WardrobeService {
  ensureSeeded(userId: string): Promise<void>;
  recordActivity(userId: string, type: string, summary: string): void;
  listLocations(userId: string): Promise<LocationEntity[]>;
  getOwnedLocation(userId: string, id: string): Promise<LocationEntity>;
  createLocation(userId: string, input: LocationInput): Promise<LocationEntity>;
  updateLocation(userId: string, id: string, input: LocationInput): Promise<LocationEntity>;
  deleteLocation(userId: string, id: string): Promise<void>;
  listCategories(userId: string): Promise<CategoryEntity[]>;
  getOwnedCategory(userId: string, id: string): Promise<CategoryEntity>;
  createCategory(userId: string, input: CategoryInput): Promise<CategoryEntity>;
  updateCategory(userId: string, id: string, input: CategoryInput): Promise<CategoryEntity>;
  deleteCategory(userId: string, id: string): Promise<void>;
  listColors(userId: string): Promise<ColorEntity[]>;
  getOwnedColor(userId: string, id: string): Promise<ColorEntity>;
  createColor(userId: string, input: ColorInput): Promise<ColorEntity>;
  deleteColor(userId: string, id: string): Promise<void>;
  listItems(userId: string, query?: Partial<WardrobeFilterQuery>): Promise<ClothingItemEntity[]>;
  getOwnedItem(userId: string, id: string): Promise<ClothingItemEntity>;
  createItem(userId: string, input: ClothingItemInput): Promise<ClothingItemEntity>;
  updateItem(userId: string, id: string, input: ClothingItemInput): Promise<ClothingItemEntity>;
  patchItemLocationAndStatus(
    userId: string,
    id: string,
    patch: { locationId?: string | null; status?: ClothingStatus; incrementWear?: boolean },
  ): Promise<ClothingItemEntity>;
  deleteItem(userId: string, id: string): Promise<void>;
  getColorSummary(userId: string): Promise<ColorCatalogSummaryItem[]>;
  getDashboard(userId: string): Promise<WardrobeDashboard>;
  purgeUserData(userId: string): Promise<void>;
}

export class InMemoryWardrobeService implements WardrobeService {
  private readonly seededUsers = new Set<string>();
  private readonly locations = new Map<string, LocationEntity>();
  private readonly categories = new Map<string, CategoryEntity>();
  private readonly colors = new Map<string, ColorEntity>();
  private readonly items = new Map<string, ClothingItemEntity>();
  private readonly activities = new Map<
    string,
    Array<{ type: string; summary: string; timestamp: string }>
  >();

  constructor(private readonly mediaRepository?: MediaRepository) {}

  async ensureSeeded(userId: string): Promise<void> {
    if (this.seededUsers.has(userId)) return;
    this.seededUsers.add(userId);
    const now = new Date().toISOString();

    for (const loc of DEFAULT_LOCATIONS) {
      const id = randomUUID();
      this.locations.set(id, {
        id,
        userId,
        name: loc.name,
        description: loc.description,
        sortOrder: loc.sortOrder,
        version: 1,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      });
    }

    for (const cat of DEFAULT_CATEGORIES) {
      const id = randomUUID();
      this.categories.set(id, {
        id,
        userId,
        name: cat.name,
        iconName: cat.iconName,
        sortOrder: cat.sortOrder,
        isSystem: true,
        version: 1,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      });
    }

    for (const col of DEFAULT_COLORS) {
      const id = randomUUID();
      this.colors.set(id, {
        id,
        userId,
        name: col.name,
        hexCode: col.hexCode,
        sortOrder: col.sortOrder,
        isSystem: true,
        version: 1,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
      });
    }
  }

  recordActivity(userId: string, type: string, summary: string): void {
    const list = this.activities.get(userId) ?? [];
    list.unshift({ type, summary, timestamp: new Date().toISOString() });
    if (list.length > 50) list.length = 50;
    this.activities.set(userId, list);
  }

  async listLocations(userId: string): Promise<LocationEntity[]> {
    await this.ensureSeeded(userId);
    return [...this.locations.values()]
      .filter((l) => l.userId === userId && l.deletedAt === null)
      .sort((a, b) => a.sortOrder - b.sortOrder || a.name.localeCompare(b.name));
  }

  async getOwnedLocation(userId: string, id: string): Promise<LocationEntity> {
    await this.ensureSeeded(userId);
    const loc = this.locations.get(id);
    if (!loc || loc.deletedAt !== null) {
      throw AppError.notFound('Location not found');
    }
    if (loc.userId !== userId) {
      throw AppError.forbidden('Location belongs to another user');
    }
    return loc;
  }

  async createLocation(userId: string, input: LocationInput): Promise<LocationEntity> {
    await this.ensureSeeded(userId);
    const now = new Date().toISOString();
    const id = input.id ?? randomUUID();
    const existing = this.locations.get(id);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Location identifier belongs to another user');
    }
    const entity: LocationEntity = {
      id,
      userId,
      name: input.name,
      description: input.description ?? null,
      sortOrder: input.sortOrder,
      version: existing ? existing.version + 1 : 1,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
    };
    this.locations.set(id, entity);
    this.recordActivity(userId, 'location', `Lokasi ditambahkan: ${entity.name}`);
    return entity;
  }

  async updateLocation(userId: string, id: string, input: LocationInput): Promise<LocationEntity> {
    const existing = await this.getOwnedLocation(userId, id);
    const updated: LocationEntity = {
      ...existing,
      name: input.name,
      description: input.description ?? null,
      sortOrder: input.sortOrder,
      version: existing.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.locations.set(id, updated);
    this.recordActivity(userId, 'location', `Lokasi diperbarui: ${updated.name}`);
    return updated;
  }

  async deleteLocation(userId: string, id: string): Promise<void> {
    const existing = await this.getOwnedLocation(userId, id);
    const now = new Date().toISOString();
    this.locations.set(id, { ...existing, deletedAt: now, updatedAt: now });
    for (const item of this.items.values()) {
      if (item.userId === userId && item.locationId === id) {
        this.items.set(item.id, { ...item, locationId: null, updatedAt: now });
      }
    }
    this.recordActivity(userId, 'location', `Lokasi dihapus: ${existing.name}`);
  }

  async listCategories(userId: string): Promise<CategoryEntity[]> {
    await this.ensureSeeded(userId);
    return [...this.categories.values()]
      .filter((c) => c.userId === userId && c.deletedAt === null)
      .sort((a, b) => a.sortOrder - b.sortOrder || a.name.localeCompare(b.name));
  }

  async getOwnedCategory(userId: string, id: string): Promise<CategoryEntity> {
    await this.ensureSeeded(userId);
    const cat = this.categories.get(id);
    if (!cat || cat.deletedAt !== null) {
      throw AppError.notFound('Category not found');
    }
    if (cat.userId !== userId) {
      throw AppError.forbidden('Category belongs to another user');
    }
    return cat;
  }

  async createCategory(userId: string, input: CategoryInput): Promise<CategoryEntity> {
    await this.ensureSeeded(userId);
    const now = new Date().toISOString();
    const id = input.id ?? randomUUID();
    const existing = this.categories.get(id);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Category identifier belongs to another user');
    }
    const entity: CategoryEntity = {
      id,
      userId,
      name: input.name,
      iconName: input.iconName ?? null,
      sortOrder: input.sortOrder,
      isSystem: false,
      version: existing ? existing.version + 1 : 1,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
    };
    this.categories.set(id, entity);
    return entity;
  }

  async updateCategory(userId: string, id: string, input: CategoryInput): Promise<CategoryEntity> {
    const existing = await this.getOwnedCategory(userId, id);
    const updated: CategoryEntity = {
      ...existing,
      name: input.name,
      iconName: input.iconName ?? null,
      sortOrder: input.sortOrder,
      version: existing.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.categories.set(id, updated);
    return updated;
  }

  async deleteCategory(userId: string, id: string): Promise<void> {
    const existing = await this.getOwnedCategory(userId, id);
    const now = new Date().toISOString();
    this.categories.set(id, { ...existing, deletedAt: now, updatedAt: now });
    for (const item of this.items.values()) {
      if (item.userId === userId && item.categoryId === id) {
        this.items.set(item.id, { ...item, categoryId: null, updatedAt: now });
      }
    }
  }

  async listColors(userId: string): Promise<ColorEntity[]> {
    await this.ensureSeeded(userId);
    return [...this.colors.values()]
      .filter((c) => c.userId === userId && c.deletedAt === null)
      .sort((a, b) => a.sortOrder - b.sortOrder || a.name.localeCompare(b.name));
  }

  async getOwnedColor(userId: string, id: string): Promise<ColorEntity> {
    await this.ensureSeeded(userId);
    const col = this.colors.get(id);
    if (!col || col.deletedAt !== null) {
      throw AppError.notFound('Color not found');
    }
    if (col.userId !== userId) {
      throw AppError.forbidden('Color belongs to another user');
    }
    return col;
  }

  async createColor(userId: string, input: ColorInput): Promise<ColorEntity> {
    await this.ensureSeeded(userId);
    const now = new Date().toISOString();
    const id = input.id ?? randomUUID();
    const existing = this.colors.get(id);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Color identifier belongs to another user');
    }
    const entity: ColorEntity = {
      id,
      userId,
      name: input.name,
      hexCode: input.hexCode.toUpperCase(),
      sortOrder: input.sortOrder,
      isSystem: false,
      version: existing ? existing.version + 1 : 1,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
    };
    this.colors.set(id, entity);
    return entity;
  }

  async deleteColor(userId: string, id: string): Promise<void> {
    const existing = await this.getOwnedColor(userId, id);
    const now = new Date().toISOString();
    this.colors.set(id, { ...existing, deletedAt: now, updatedAt: now });
    for (const item of this.items.values()) {
      if (item.userId === userId && item.primaryColorId === id) {
        this.items.set(item.id, { ...item, primaryColorId: null, updatedAt: now });
      }
    }
  }

  private async validateReferences(userId: string, input: ClothingItemInput): Promise<void> {
    if (input.categoryId) await this.getOwnedCategory(userId, input.categoryId);
    if (input.locationId) await this.getOwnedLocation(userId, input.locationId);
    if (input.primaryColorId) await this.getOwnedColor(userId, input.primaryColorId);
    if (input.primaryMediaId && this.mediaRepository) {
      const media = await this.mediaRepository.findById(input.primaryMediaId);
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
    let results = [...this.items.values()].filter(
      (i) => i.userId === userId && i.deletedAt === null,
    );

    if (query?.search) {
      const needle = query.search.toLowerCase();
      results = results.filter(
        (i) =>
          i.name.toLowerCase().includes(needle) ||
          (i.brand?.toLowerCase().includes(needle) ?? false) ||
          (i.notes?.toLowerCase().includes(needle) ?? false),
      );
    }
    if (query?.categoryId) {
      results = results.filter((i) => i.categoryId === query.categoryId);
    }
    if (query?.colorId) {
      results = results.filter((i) => i.primaryColorId === query.colorId);
    }
    if (query?.locationId) {
      results = results.filter((i) => i.locationId === query.locationId);
    }
    if (query?.status) {
      results = results.filter((i) => i.status === query.status);
    }

    const sort = query?.sort ?? 'newest';
    if (sort === 'alphabetical') {
      results.sort((a, b) => a.name.localeCompare(b.name));
    } else if (sort === 'oldest') {
      results.sort((a, b) => a.createdAt.localeCompare(b.createdAt));
    } else {
      results.sort((a, b) => b.createdAt.localeCompare(a.createdAt));
    }

    return results;
  }

  async getOwnedItem(userId: string, id: string): Promise<ClothingItemEntity> {
    await this.ensureSeeded(userId);
    const item = this.items.get(id);
    if (!item || item.deletedAt !== null) {
      throw AppError.notFound('Clothing item not found');
    }
    if (item.userId !== userId) {
      throw AppError.forbidden('Clothing item belongs to another user');
    }
    return item;
  }

  async createItem(userId: string, input: ClothingItemInput): Promise<ClothingItemEntity> {
    await this.ensureSeeded(userId);
    await this.validateReferences(userId, input);
    const now = new Date().toISOString();
    const id = input.id ?? randomUUID();
    const existing = this.items.get(id);
    if (existing && existing.userId !== userId) {
      throw AppError.forbidden('Clothing item identifier belongs to another user');
    }

    const entity: ClothingItemEntity = {
      id,
      userId,
      name: input.name,
      brand: input.brand ?? null,
      size: input.size ?? null,
      notes: input.notes ?? null,
      categoryId: input.categoryId ?? null,
      locationId: input.locationId ?? null,
      primaryColorId: input.primaryColorId ?? null,
      primaryMediaId: input.primaryMediaId ?? null,
      status: input.status,
      isFavorite: input.isFavorite,
      wearCount: input.wearCount,
      version: existing ? existing.version + 1 : 1,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      deletedAt: null,
    };
    this.items.set(id, entity);
    this.recordActivity(userId, 'clothing_add', `Ditambahkan: ${entity.name}`);
    return entity;
  }

  async updateItem(
    userId: string,
    id: string,
    input: ClothingItemInput,
  ): Promise<ClothingItemEntity> {
    const existing = await this.getOwnedItem(userId, id);
    await this.validateReferences(userId, input);
    const updated: ClothingItemEntity = {
      ...existing,
      name: input.name,
      brand: input.brand ?? null,
      size: input.size ?? null,
      notes: input.notes ?? null,
      categoryId: input.categoryId ?? null,
      locationId: input.locationId ?? null,
      primaryColorId: input.primaryColorId ?? null,
      primaryMediaId: input.primaryMediaId ?? null,
      status: input.status,
      isFavorite: input.isFavorite,
      wearCount: input.wearCount,
      version: existing.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.items.set(id, updated);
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
    const updated: ClothingItemEntity = {
      ...existing,
      locationId: patch.locationId !== undefined ? patch.locationId : existing.locationId,
      status: patch.status ?? existing.status,
      wearCount: patch.incrementWear ? existing.wearCount + 1 : existing.wearCount,
      version: existing.version + 1,
      updatedAt: new Date().toISOString(),
    };
    this.items.set(id, updated);
    return updated;
  }

  async deleteItem(userId: string, id: string): Promise<void> {
    const existing = await this.getOwnedItem(userId, id);
    const now = new Date().toISOString();
    this.items.set(id, { ...existing, deletedAt: now, updatedAt: now });
    this.recordActivity(userId, 'clothing_delete', `Dihapus: ${existing.name}`);
  }

  async getColorSummary(userId: string): Promise<ColorCatalogSummaryItem[]> {
    const colors = await this.listColors(userId);
    const items = await this.listItems(userId);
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
      recentActivities: (this.activities.get(userId) ?? []).slice(0, 10),
    };
  }

  async purgeUserData(userId: string): Promise<void> {
    this.seededUsers.delete(userId);
    this.activities.delete(userId);
    for (const [k, v] of this.items) if (v.userId === userId) this.items.delete(k);
    for (const [k, v] of this.locations) if (v.userId === userId) this.locations.delete(k);
    for (const [k, v] of this.categories) if (v.userId === userId) this.categories.delete(k);
    for (const [k, v] of this.colors) if (v.userId === userId) this.colors.delete(k);
  }
}
