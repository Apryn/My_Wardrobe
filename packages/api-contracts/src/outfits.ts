import { z } from 'zod';

export const OutfitInputSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(120),
  notes: z.string().trim().max(1000).nullable().optional(),
  occasion: z.string().trim().max(80).nullable().optional(),
  referenceMediaId: z.string().uuid().nullable().optional(),
  isFavorite: z.boolean().default(false),
  clothingItemIds: z.array(z.string().uuid()).min(1, 'Select at least one clothing item').max(20),
});
export type OutfitInput = z.infer<typeof OutfitInputSchema>;

export const OutfitWearLogInputSchema = z.object({
  id: z.string().uuid().optional(),
  wornDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'wornDate must be YYYY-MM-DD'),
  notes: z.string().trim().max(500).nullable().optional(),
  weatherSummary: z.string().trim().max(120).nullable().optional(),
});
export type OutfitWearLogInput = z.infer<typeof OutfitWearLogInputSchema>;
