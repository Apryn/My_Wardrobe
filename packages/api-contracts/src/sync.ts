import { z } from 'zod';

export const SyncEntityTypeSchema = z.enum([
  'profile',
  'location',
  'category',
  'color',
  'clothing_item',
  'media',
  'outfit',
  'outfit_item',
  'outfit_log',
  'avatar_profile',
  'packing_list',
  'packing_item',
  'clothing_movement',
  'user_preferences',
]);
export type SyncEntityType = z.infer<typeof SyncEntityTypeSchema>;

export const SyncOperationTypeSchema = z.enum(['create', 'update', 'delete']);
export type SyncOperationType = z.infer<typeof SyncOperationTypeSchema>;

export const SyncStateSchema = z.enum(['pending', 'syncing', 'synced', 'failed', 'conflict']);
export type SyncState = z.infer<typeof SyncStateSchema>;

export const SyncMutationSchema = z.object({
  idempotencyKey: z.string().min(8).max(128),
  entityType: SyncEntityTypeSchema,
  entityId: z.string().uuid(),
  operation: SyncOperationTypeSchema,
  baseVersion: z.number().int().nonnegative(),
  clientTimestamp: z.string().datetime(),
  payload: z.record(z.unknown()),
});
export type SyncMutation = z.infer<typeof SyncMutationSchema>;

export const SyncPushRequestSchema = z.object({
  deviceId: z.string().min(1).max(128),
  mutations: z.array(SyncMutationSchema).min(1).max(100),
});
export type SyncPushRequest = z.infer<typeof SyncPushRequestSchema>;

export const SyncConflictDetailSchema = z.object({
  idempotencyKey: z.string(),
  entityType: SyncEntityTypeSchema,
  entityId: z.string().uuid(),
  clientBaseVersion: z.number().int().nonnegative(),
  serverVersion: z.number().int().nonnegative(),
  serverPayload: z.record(z.unknown()),
  reason: z.enum(['VERSION_MISMATCH', 'DELETED_ON_SERVER']),
});
export type SyncConflictDetail = z.infer<typeof SyncConflictDetailSchema>;

export const SyncMutationResultSchema = z.object({
  idempotencyKey: z.string(),
  entityType: SyncEntityTypeSchema,
  entityId: z.string().uuid(),
  status: z.enum(['applied', 'duplicate', 'conflict', 'rejected']),
  newVersion: z.number().int().nonnegative().optional(),
  conflict: SyncConflictDetailSchema.optional(),
  errorMessage: z.string().optional(),
});
export type SyncMutationResult = z.infer<typeof SyncMutationResultSchema>;

export const SyncPushResponseSchema = z.object({
  serverTimestamp: z.string().datetime(),
  cursor: z.string().min(1),
  results: z.array(SyncMutationResultSchema),
});
export type SyncPushResponse = z.infer<typeof SyncPushResponseSchema>;

export const SyncPullRequestSchema = z.object({
  cursor: z
    .string()
    .regex(/^\d+$/, 'cursor must be a non-negative integer string')
    .nullable()
    .optional(),
  limit: z.number().int().min(1).max(500).default(100),
});
export type SyncPullRequest = z.infer<typeof SyncPullRequestSchema>;

export const SyncPullQuerySchema = z.object({
  cursor: z.string().regex(/^\d+$/, 'cursor must be a non-negative integer string').optional(),
  limit: z.coerce.number().int().min(1).max(500).default(100),
});
export type SyncPullQuery = z.infer<typeof SyncPullQuerySchema>;

export const SyncChangeRecordSchema = z.object({
  sequence: z.number().int().nonnegative(),
  entityType: SyncEntityTypeSchema,
  entityId: z.string().uuid(),
  operation: SyncOperationTypeSchema,
  version: z.number().int().nonnegative(),
  updatedAt: z.string().datetime(),
  payload: z.record(z.unknown()),
});
export type SyncChangeRecord = z.infer<typeof SyncChangeRecordSchema>;

export const SyncPullResponseSchema = z.object({
  cursor: z.string().min(1),
  hasMore: z.boolean(),
  serverTimestamp: z.string().datetime(),
  changes: z.array(SyncChangeRecordSchema),
});
export type SyncPullResponse = z.infer<typeof SyncPullResponseSchema>;
