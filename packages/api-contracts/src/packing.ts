import { z } from 'zod';

export const PackingListStatusSchema = z.enum(['draft', 'active', 'completed']);
export type PackingListStatus = z.infer<typeof PackingListStatusSchema>;

export const PackingListInputSchema = z.object({
  id: z.string().uuid().optional(),
  name: z.string().trim().min(1).max(120),
  destination: z.string().trim().max(120).nullable().optional(),
  originLocationId: z.string().uuid().nullable().optional(),
  destinationLocationId: z.string().uuid().nullable().optional(),
  startDate: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .nullable()
    .optional(),
  endDate: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .nullable()
    .optional(),
  notes: z.string().trim().max(1000).nullable().optional(),
  clothingItemIds: z.array(z.string().uuid()).max(100).default([]),
});
export type PackingListInput = z.infer<typeof PackingListInputSchema>;

export const TogglePackedItemInputSchema = z.object({
  isPacked: z.boolean(),
});

export const TransferClothingInputSchema = z.object({
  clothingItemIds: z.array(z.string().uuid()).min(1).max(100),
  toLocationId: z.string().uuid(),
  packingListId: z.string().uuid().nullable().optional(),
  reason: z.string().trim().max(240).optional(),
});
export type TransferClothingInput = z.infer<typeof TransferClothingInputSchema>;

export const ReturnPackedItemsInputSchema = z.object({
  clothingItemIds: z.array(z.string().uuid()).min(1).max(100),
  reason: z.string().trim().max(240).default('Returned to original location'),
});
export type ReturnPackedItemsInput = z.infer<typeof ReturnPackedItemsInputSchema>;
