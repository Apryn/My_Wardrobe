import { z } from 'zod';

export const AvatarModeSchema = z.enum(['preset', 'photo_derived']);
export type AvatarMode = z.infer<typeof AvatarModeSchema>;

export const AvatarProfileInputSchema = z.object({
  mode: AvatarModeSchema.default('preset'),
  presetId: z.string().trim().min(1).max(80).default('minimal_neutral_01'),
  modelAssetPath: z.string().trim().min(1).max(200).default('assets/models/avatar_minimal_v1.glb'),
  skinToneHex: z
    .string()
    .regex(/^#[0-9A-Fa-f]{6}$/)
    .default('#D8B49A'),
  hairStyle: z.string().trim().min(1).max(60).default('short_clean'),
  hairColorHex: z
    .string()
    .regex(/^#[0-9A-Fa-f]{6}$/)
    .default('#1E1D1B'),
  heightCm: z.number().int().min(120).max(230).default(170),
  weightKg: z.number().int().min(35).max(200).default(65),
  photoMediaId: z.string().uuid().nullable().optional(),
  photoConsentGranted: z.boolean().default(false),
  retentionDays: z.number().int().min(1).max(365).default(30),
  animationEnabled: z.boolean().default(true),
});
export type AvatarProfileInput = z.infer<typeof AvatarProfileInputSchema>;
