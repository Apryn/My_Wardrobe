import { z } from 'zod';

export const ProfileUpdateInputSchema = z.object({
  displayName: z.string().trim().min(1).max(100).optional(),
  avatarUrl: z
    .string()
    .url()
    .refine((value) => {
      try {
        return new URL(value).protocol === 'https:';
      } catch {
        return false;
      }
    }, 'avatarUrl must use the https:// protocol')
    .nullable()
    .optional(),
});
export type ProfileUpdateInput = z.infer<typeof ProfileUpdateInputSchema>;

export const UserPreferencesInputSchema = z.object({
  themeMode: z.enum(['dark', 'amoled']).optional(),
  aiEnabled: z.boolean().optional(),
  aiSendPhotoConsent: z.boolean().optional(),
  aiWeatherEnabled: z.boolean().optional(),
  notificationsEnabled: z.boolean().optional(),
  onboardingCompleted: z.boolean().optional(),
  privacyPolicyVersion: z.string().trim().min(1).max(32).optional(),
  tosVersion: z.string().trim().min(1).max(32).optional(),
});
export type UserPreferencesInput = z.infer<typeof UserPreferencesInputSchema>;

export const AccountDeletionInputSchema = z.object({
  confirmPhrase: z.literal('DELETE MY ACCOUNT'),
  reason: z.string().trim().max(500).optional(),
  immediate: z.boolean().default(false),
});
export type AccountDeletionInput = z.infer<typeof AccountDeletionInputSchema>;
