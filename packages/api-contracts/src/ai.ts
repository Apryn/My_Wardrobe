import { z } from 'zod';

export const AiRecommendationRequestSchema = z.object({
  occasion: z.string().trim().max(120).optional(),
  activity: z.string().trim().max(120).optional(),
  weather: z.string().trim().max(120).optional(),
  locationId: z.string().uuid().optional(),
  preferLeastWorn: z.boolean().default(false),
  colorPreference: z.string().trim().max(60).optional(),
  includePhotos: z.boolean().default(false),
});
export type AiRecommendationRequest = z.infer<typeof AiRecommendationRequestSchema>;

export const AiChatRequestSchema = z.object({
  sessionId: z.string().trim().min(1).max(80).default('default'),
  message: z.string().trim().min(1).max(1000),
  locationId: z.string().uuid().optional(),
  weather: z.string().trim().max(120).optional(),
  includePhotos: z.boolean().default(false),
});
export type AiChatRequest = z.infer<typeof AiChatRequestSchema>;

export const AiOutfitSuggestionSchema = z.object({
  title: z.string(),
  itemIds: z.array(z.string().uuid()),
  reasoning: z.string(),
  colorHarmonyNotes: z.string(),
});
export type AiOutfitSuggestion = z.infer<typeof AiOutfitSuggestionSchema>;

export const AiStylistResponseSchema = z.object({
  source: z.enum(['gemini', 'fallback']),
  model: z.string(),
  summary: z.string(),
  limitations: z.string().nullable(),
  suggestions: z.array(AiOutfitSuggestionSchema),
  usage: z.object({
    dailyUsed: z.number().int().nonnegative(),
    dailyLimit: z.number().int().positive(),
    estimatedCostUsd: z.number().nonnegative(),
  }),
});
export type AiStylistResponse = z.infer<typeof AiStylistResponseSchema>;
