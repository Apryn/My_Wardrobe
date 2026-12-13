import { z } from 'zod';

export const GoogleSignInRequestSchema = z.object({
  idToken: z.string().min(20, 'Google ID token is required'),
  deviceId: z.string().min(1).max(128).optional(),
  platform: z.enum(['android', 'ios', 'web']).optional(),
});

export type GoogleSignInRequest = z.infer<typeof GoogleSignInRequestSchema>;

export const AuthUserSchema = z.object({
  id: z.string().uuid(),
  googleSubject: z.string().min(1),
  email: z.string().email(),
  emailVerified: z.boolean(),
  displayName: z.string().nullable(),
  avatarUrl: z.string().url().nullable(),
  createdAt: z.string().datetime(),
  updatedAt: z.string().datetime(),
});

export type AuthUser = z.infer<typeof AuthUserSchema>;

export const SessionTokensSchema = z.object({
  tokenType: z.literal('Bearer'),
  accessToken: z.string().min(1),
  refreshToken: z.string().min(1),
  expiresInSeconds: z.number().int().positive(),
  expiresAt: z.string().datetime(),
});

export type SessionTokens = z.infer<typeof SessionTokensSchema>;

export const AuthSessionResponseSchema = z.object({
  user: AuthUserSchema,
  session: SessionTokensSchema,
});

export type AuthSessionResponse = z.infer<typeof AuthSessionResponseSchema>;

export const RefreshSessionRequestSchema = z.object({
  refreshToken: z.string().min(1),
});

export type RefreshSessionRequest = z.infer<typeof RefreshSessionRequestSchema>;

export const LogoutRequestSchema = z.object({
  refreshToken: z.string().min(1).optional(),
});

export type LogoutRequest = z.infer<typeof LogoutRequestSchema>;
