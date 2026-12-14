import { z } from 'zod';

export const ClothingStatusSchema = z.enum(['available', 'worn', 'laundry', 'packed', 'archived']);
export type ClothingStatus = z.infer<typeof ClothingStatusSchema>;

export const LocationInputSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(80),
  description: z.string().trim().max(300).nullable().optional(),
  sortOrder: z.number().int().min(0).default(0),
});
export type LocationInput = z.infer<typeof LocationInputSchema>;

export const CategoryInputSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(80),
  iconName: z.string().trim().max(64).nullable().optional(),
  sortOrder: z.number().int().min(0).default(0),
});
export type CategoryInput = z.infer<typeof CategoryInputSchema>;

export const ColorInputSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(60),
  hexCode: z.string().regex(/^#[0-9A-Fa-f]{6}$/, 'hexCode must be #RRGGBB'),
  sortOrder: z.number().int().min(0).default(0),
});
export type ColorInput = z.infer<typeof ColorInputSchema>;

export const ClothingItemInputSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(120),
  brand: z.string().trim().max(80).nullable().optional(),
  size: z.string().trim().max(40).nullable().optional(),
  notes: z.string().trim().max(1000).nullable().optional(),
  categoryId: z.string().uuid().nullable().optional(),
  locationId: z.string().uuid().nullable().optional(),
  primaryColorId: z.string().uuid().nullable().optional(),
  primaryMediaId: z.string().uuid().nullable().optional(),
  status: ClothingStatusSchema.default('available'),
  isFavorite: z.boolean().default(false),
  wearCount: z.number().int().min(0).default(0),
});
export type ClothingItemInput = z.infer<typeof ClothingItemInputSchema>;

export const WardrobeFilterQuerySchema = z.object({
  search: z.string().trim().max(120).optional(),
  categoryId: z.string().uuid().optional(),
  colorId: z.string().uuid().optional(),
  locationId: z.string().uuid().optional(),
  status: ClothingStatusSchema.optional(),
  sort: z.enum(['newest', 'oldest', 'alphabetical']).default('newest'),
});
export type WardrobeFilterQuery = z.infer<typeof WardrobeFilterQuerySchema>;
