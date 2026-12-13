import { z } from 'zod';

export const ALLOWED_IMAGE_MIME_TYPES = [
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/heic',
] as const;

export const MAX_IMAGE_SIZE_BYTES = 10 * 1024 * 1024; // 10 MiB

export const AllowedImageMimeTypeSchema = z.enum(ALLOWED_IMAGE_MIME_TYPES);
export type AllowedImageMimeType = z.infer<typeof AllowedImageMimeTypeSchema>;

export const SignedUploadRequestSchema = z.object({
  mediaId: z.string().uuid(),
  itemId: z.string().uuid().optional(),
  contentType: AllowedImageMimeTypeSchema,
  byteSize: z.number().int().positive().max(MAX_IMAGE_SIZE_BYTES),
  checksumSha256: z
    .string()
    .regex(/^[a-f0-9]{64}$/i, 'checksumSha256 must be a 64-char hex SHA-256 digest'),
  kind: z.enum(['original', 'thumbnail']).default('original'),
});

export type SignedUploadRequest = z.infer<typeof SignedUploadRequestSchema>;

export const SignedUploadResponseSchema = z.object({
  mediaId: z.string().uuid(),
  objectKey: z.string().min(1),
  uploadUrl: z.string().url(),
  method: z.literal('PUT'),
  headers: z.record(z.string()),
  expiresAt: z.string().datetime(),
  maxBytes: z.number().int().positive(),
});

export type SignedUploadResponse = z.infer<typeof SignedUploadResponseSchema>;

export const CompleteUploadRequestSchema = z.object({
  mediaId: z.string().uuid(),
  objectKey: z.string().min(1),
  width: z.number().int().positive(),
  height: z.number().int().positive(),
  byteSize: z.number().int().positive().max(MAX_IMAGE_SIZE_BYTES),
  checksumSha256: z.string().regex(/^[a-f0-9]{64}$/i),
});

export type CompleteUploadRequest = z.infer<typeof CompleteUploadRequestSchema>;

export const SignedDownloadResponseSchema = z.object({
  mediaId: z.string().uuid(),
  objectKey: z.string().min(1),
  downloadUrl: z.string().url(),
  method: z.literal('GET'),
  expiresAt: z.string().datetime(),
});

export type SignedDownloadResponse = z.infer<typeof SignedDownloadResponseSchema>;
