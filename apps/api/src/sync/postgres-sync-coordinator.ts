import { z } from 'zod';
import {
  ClothingStatusSchema,
  type SyncChangeRecord,
  type SyncEntityType,
  type SyncMutation,
  type SyncMutationResult,
  type SyncPullRequest,
  type SyncPullResponse,
  type SyncPushRequest,
  type SyncPushResponse,
} from '@my-wardrobe/api-contracts';
import type { DatabaseClient, QueryExecutor } from '../db/types.js';
import type { SyncCoordinator } from './sync-service.js';

interface IdempotencyRow {
  response_json: SyncMutationResult | string;
}

interface ChangeLogRow {
  sequence: number | string;
  entity_type: SyncMutation['entityType'];
  entity_id: string;
  operation: SyncMutation['operation'];
  version: number | string;
  payload: Record<string, unknown> | string;
  created_at: Date | string;
}

interface DomainOwnershipRow {
  user_id: string;
  version?: number | string | null;
  deleted_at?: Date | string | null;
}

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const LocationSyncPayloadSchema = z.object({
  name: z.string().trim().min(1).max(80),
  description: z.string().trim().max(300).nullable().optional(),
  sortOrder: z.number().int().min(0).max(10_000).optional(),
});

const CategorySyncPayloadSchema = z.object({
  name: z.string().trim().min(1).max(80),
  iconName: z.string().trim().max(64).nullable().optional(),
  sortOrder: z.number().int().min(0).max(10_000).optional(),
  isSystem: z.boolean().optional(),
});

const ColorSyncPayloadSchema = z.object({
  name: z.string().trim().min(1).max(60),
  hexCode: z.string().regex(/^#[0-9A-Fa-f]{6}$/),
  sortOrder: z.number().int().min(0).max(10_000).optional(),
  isSystem: z.boolean().optional(),
});

const ClothingItemSyncPayloadSchema = z.object({
  name: z.string().trim().min(1).max(120),
  brand: z.string().trim().max(80).nullable().optional(),
  size: z.string().trim().max(40).nullable().optional(),
  notes: z.string().trim().max(1000).nullable().optional(),
  categoryId: z.string().uuid().nullable().optional(),
  locationId: z.string().uuid().nullable().optional(),
  primaryColorId: z.string().uuid().nullable().optional(),
  primaryMediaId: z.string().uuid().nullable().optional(),
  status: ClothingStatusSchema.optional(),
  isFavorite: z.boolean().optional(),
  wearCount: z.number().int().min(0).max(1_000_000).optional(),
});

const OutfitSyncPayloadSchema = z.object({
  name: z.string().trim().min(1).max(120),
  notes: z.string().trim().max(1000).nullable().optional(),
  occasion: z.string().trim().max(120).nullable().optional(),
  referenceMediaId: z.string().uuid().nullable().optional(),
  isFavorite: z.boolean().optional(),
});

const DOMAIN_TABLE_BY_ENTITY: Partial<Record<SyncEntityType, string>> = {
  location: 'locations',
  category: 'categories',
  color: 'colors',
  clothing_item: 'clothing_items',
  outfit: 'outfits',
  media: 'media_assets',
  avatar_profile: 'avatar_profiles',
  packing_list: 'packing_lists',
};

function parseJsonObject<T>(value: T | string): T {
  return typeof value === 'string' ? (JSON.parse(value) as T) : value;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

function validateMutationPayload(mutation: SyncMutation): string | null {
  if (mutation.operation === 'delete') return null;

  switch (mutation.entityType) {
    case 'location': {
      const r = LocationSyncPayloadSchema.safeParse(mutation.payload);
      return r.success ? null : (r.error.issues[0]?.message ?? 'Invalid location payload');
    }
    case 'category': {
      const r = CategorySyncPayloadSchema.safeParse(mutation.payload);
      return r.success ? null : (r.error.issues[0]?.message ?? 'Invalid category payload');
    }
    case 'color': {
      const r = ColorSyncPayloadSchema.safeParse(mutation.payload);
      return r.success ? null : (r.error.issues[0]?.message ?? 'Invalid color payload');
    }
    case 'clothing_item': {
      const r = ClothingItemSyncPayloadSchema.safeParse(mutation.payload);
      return r.success ? null : (r.error.issues[0]?.message ?? 'Invalid clothing_item payload');
    }
    case 'outfit': {
      const r = OutfitSyncPayloadSchema.safeParse(mutation.payload);
      return r.success ? null : (r.error.issues[0]?.message ?? 'Invalid outfit payload');
    }
    default:
      return null;
  }
}

export class PostgresSyncCoordinator implements SyncCoordinator {
  constructor(private readonly db: DatabaseClient) {}

  async push(userId: string, request: SyncPushRequest): Promise<SyncPushResponse> {
    const now = new Date().toISOString();

    return this.db.withTransaction(async (tx) => {
      // Serialize concurrent sync pushes per tenant to prevent lost updates and race crashes
      await tx.query("SELECT pg_advisory_xact_lock(hashtext('sync:' || $1))", [userId]);

      const results: SyncMutationResult[] = [];

      for (const mutation of request.mutations) {
        const existingRes = await tx.query<IdempotencyRow>(
          `SELECT response_json
           FROM sync_idempotency_keys
           WHERE user_id = $1 AND idempotency_key = $2`,
          [userId, mutation.idempotencyKey],
        );

        const existingRow = existingRes.rows[0];
        if (existingRow) {
          const prev = parseJsonObject<SyncMutationResult>(existingRow.response_json);
          results.push({
            ...prev,
            status: 'duplicate',
          });
          continue;
        }

        const payloadError = validateMutationPayload(mutation);
        if (payloadError) {
          results.push({
            idempotencyKey: mutation.idempotencyKey,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            status: 'rejected',
            errorMessage: payloadError,
          });
          continue;
        }

        const domainState = await this.inspectDomainState(
          tx,
          mutation.entityType,
          mutation.entityId,
        );
        if (domainState && domainState.userId !== userId) {
          results.push({
            idempotencyKey: mutation.idempotencyKey,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            status: 'rejected',
            errorMessage: 'Entity identifier belongs to another user',
          });
          continue;
        }

        const latestRes = await tx.query<ChangeLogRow>(
          `SELECT sequence, entity_type, entity_id, operation, version, payload, created_at
           FROM sync_change_log
           WHERE user_id = $1 AND entity_type = $2 AND entity_id = $3
           ORDER BY sequence DESC
           LIMIT 1`,
          [userId, mutation.entityType, mutation.entityId],
        );

        const latest = latestRes.rows[0];
        const syncLogVersion = latest ? Number(latest.version) : 0;
        const domainVersion = domainState?.version ?? 0;
        const currentVersion = Math.max(syncLogVersion, domainVersion);
        const latestPayload = latest
          ? parseJsonObject<Record<string, unknown>>(latest.payload)
          : {};
        const deletedOnServer = latest?.operation === 'delete' || Boolean(domainState?.deletedAt);

        if (deletedOnServer && mutation.operation !== 'create') {
          results.push({
            idempotencyKey: mutation.idempotencyKey,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            status: 'conflict',
            conflict: {
              idempotencyKey: mutation.idempotencyKey,
              entityType: mutation.entityType,
              entityId: mutation.entityId,
              clientBaseVersion: mutation.baseVersion,
              serverVersion: currentVersion,
              serverPayload: latestPayload,
              reason: 'DELETED_ON_SERVER',
            },
          });
          continue;
        }

        if (mutation.baseVersion !== currentVersion) {
          results.push({
            idempotencyKey: mutation.idempotencyKey,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            status: 'conflict',
            conflict: {
              idempotencyKey: mutation.idempotencyKey,
              entityType: mutation.entityType,
              entityId: mutation.entityId,
              clientBaseVersion: mutation.baseVersion,
              serverVersion: currentVersion,
              serverPayload: latestPayload,
              reason: 'VERSION_MISMATCH',
            },
          });
          continue;
        }

        const nextVersion = currentVersion + 1;

        const applied = await this.materializeDomainEntity(tx, userId, mutation, nextVersion);
        if (!applied) {
          results.push({
            idempotencyKey: mutation.idempotencyKey,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            status: 'rejected',
            errorMessage: 'Failed to apply entity mutation due to ownership or state constraints',
          });
          continue;
        }

        await tx.query(
          `INSERT INTO sync_change_log (user_id, entity_type, entity_id, operation, version, payload)
           VALUES ($1, $2, $3, $4, $5, $6)`,
          [
            userId,
            mutation.entityType,
            mutation.entityId,
            mutation.operation,
            nextVersion,
            JSON.stringify(mutation.payload),
          ],
        );

        const appliedResult: SyncMutationResult = {
          idempotencyKey: mutation.idempotencyKey,
          entityType: mutation.entityType,
          entityId: mutation.entityId,
          status: 'applied',
          newVersion: nextVersion,
        };

        const idemInsert = await tx.query<IdempotencyRow>(
          `INSERT INTO sync_idempotency_keys (
             user_id, idempotency_key, entity_type, entity_id, operation, result_status, response_json
           )
           VALUES ($1, $2, $3, $4, $5, $6, $7)
           ON CONFLICT (user_id, idempotency_key) DO NOTHING
           RETURNING response_json`,
          [
            userId,
            mutation.idempotencyKey,
            mutation.entityType,
            mutation.entityId,
            mutation.operation,
            'applied',
            JSON.stringify(appliedResult),
          ],
        );

        if (idemInsert.rows.length === 0) {
          const fallbackRes = await tx.query<IdempotencyRow>(
            `SELECT response_json
             FROM sync_idempotency_keys
             WHERE user_id = $1 AND idempotency_key = $2`,
            [userId, mutation.idempotencyKey],
          );
          const prev = fallbackRes.rows[0]
            ? parseJsonObject<SyncMutationResult>(fallbackRes.rows[0].response_json)
            : appliedResult;
          results.push({ ...prev, status: 'duplicate' });
          continue;
        }

        results.push(appliedResult);
      }

      const maxRes = await tx.query<{ max_seq: string | number | null }>(
        'SELECT COALESCE(MAX(sequence), 0) AS max_seq FROM sync_change_log WHERE user_id = $1',
        [userId],
      );
      const cursor = String(Number(maxRes.rows[0]?.max_seq ?? 0));

      return {
        serverTimestamp: now,
        cursor,
        results,
      };
    });
  }

  async pull(userId: string, request: SyncPullRequest): Promise<SyncPullResponse> {
    const afterSequence = request.cursor ? Number.parseInt(request.cursor, 10) : 0;
    const fetchLimit = request.limit + 1;

    const res = await this.db.query<ChangeLogRow>(
      `SELECT sequence, entity_type, entity_id, operation, version, payload, created_at
       FROM sync_change_log
       WHERE user_id = $1 AND sequence > $2
       ORDER BY sequence ASC
       LIMIT $3`,
      [userId, afterSequence, fetchLimit],
    );

    const hasMore = res.rows.length > request.limit;
    const slice = res.rows.slice(0, request.limit);
    const changes: SyncChangeRecord[] = slice.map((row) => ({
      sequence: Number(row.sequence),
      entityType: row.entity_type,
      entityId: row.entity_id,
      operation: row.operation,
      version: Number(row.version),
      updatedAt: toIso(row.created_at),
      payload: parseJsonObject<Record<string, unknown>>(row.payload),
    }));

    const lastSequence = changes.length > 0 ? changes[changes.length - 1]!.sequence : afterSequence;

    return {
      cursor: String(lastSequence),
      hasMore,
      serverTimestamp: new Date().toISOString(),
      changes,
    };
  }

  async purgeUserData(userId: string): Promise<void> {
    await this.db.withTransaction(async (tx) => {
      await tx.query('DELETE FROM sync_idempotency_keys WHERE user_id = $1', [userId]);
      await tx.query('DELETE FROM sync_change_log WHERE user_id = $1', [userId]);
    });
  }

  private async inspectDomainState(
    tx: QueryExecutor,
    entityType: SyncEntityType,
    entityId: string,
  ): Promise<{ userId: string; version: number; deletedAt: string | null } | null> {
    const table = DOMAIN_TABLE_BY_ENTITY[entityType];
    if (!table) return null;

    const res = await tx.query<DomainOwnershipRow>(
      `SELECT user_id, version, deleted_at FROM ${table} WHERE id = $1`,
      [entityId],
    );
    const row = res.rows[0];
    if (!row) return null;
    return {
      userId: row.user_id,
      version: Number(row.version ?? 0),
      deletedAt: row.deleted_at ? toIso(row.deleted_at) : null,
    };
  }

  private async resolveOwnedId(
    tx: QueryExecutor,
    table: 'locations' | 'categories' | 'colors' | 'media_assets',
    userId: string,
    candidate: unknown,
  ): Promise<string | null> {
    if (typeof candidate !== 'string' || !UUID_REGEX.test(candidate)) return null;
    const res = await tx.query<{ id: string }>(
      `SELECT id FROM ${table} WHERE id = $1 AND user_id = $2 AND deleted_at IS NULL`,
      [candidate, userId],
    );
    return res.rows[0]?.id ?? null;
  }

  private async materializeDomainEntity(
    tx: QueryExecutor,
    userId: string,
    mutation: SyncMutation,
    version: number,
  ): Promise<boolean> {
    const p = mutation.payload;
    const isDelete = mutation.operation === 'delete';

    if (mutation.entityType === 'location') {
      if (isDelete) {
        await tx.query(
          'UPDATE locations SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return true;
      }
      const parsed = LocationSyncPayloadSchema.parse(p);
      const res = await tx.query<{ id: string }>(
        `INSERT INTO locations (id, user_id, name, description, sort_order, version)
         VALUES ($1, $2, $3, $4, $5, $6)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, description = EXCLUDED.description, sort_order = EXCLUDED.sort_order,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE locations.user_id = EXCLUDED.user_id
         RETURNING id`,
        [
          mutation.entityId,
          userId,
          parsed.name,
          parsed.description ?? null,
          parsed.sortOrder ?? 0,
          version,
        ],
      );
      return res.rows.length > 0;
    }

    if (mutation.entityType === 'category') {
      if (isDelete) {
        await tx.query(
          'UPDATE categories SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return true;
      }
      const parsed = CategorySyncPayloadSchema.parse(p);
      const res = await tx.query<{ id: string }>(
        `INSERT INTO categories (id, user_id, name, icon_name, sort_order, is_system, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, icon_name = EXCLUDED.icon_name, sort_order = EXCLUDED.sort_order,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE categories.user_id = EXCLUDED.user_id
         RETURNING id`,
        [
          mutation.entityId,
          userId,
          parsed.name,
          parsed.iconName ?? null,
          parsed.sortOrder ?? 0,
          Boolean(parsed.isSystem),
          version,
        ],
      );
      return res.rows.length > 0;
    }

    if (mutation.entityType === 'color') {
      if (isDelete) {
        await tx.query(
          'UPDATE colors SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return true;
      }
      const parsed = ColorSyncPayloadSchema.parse(p);
      const res = await tx.query<{ id: string }>(
        `INSERT INTO colors (id, user_id, name, hex_code, sort_order, is_system, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, hex_code = EXCLUDED.hex_code, sort_order = EXCLUDED.sort_order,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE colors.user_id = EXCLUDED.user_id
         RETURNING id`,
        [
          mutation.entityId,
          userId,
          parsed.name,
          parsed.hexCode.toUpperCase(),
          parsed.sortOrder ?? 0,
          Boolean(parsed.isSystem),
          version,
        ],
      );
      return res.rows.length > 0;
    }

    if (mutation.entityType === 'clothing_item') {
      if (isDelete) {
        await tx.query(
          'UPDATE clothing_items SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return true;
      }
      const parsed = ClothingItemSyncPayloadSchema.parse(p);
      const categoryId = await this.resolveOwnedId(tx, 'categories', userId, parsed.categoryId);
      const locationId = await this.resolveOwnedId(tx, 'locations', userId, parsed.locationId);
      const colorId = await this.resolveOwnedId(tx, 'colors', userId, parsed.primaryColorId);
      const primaryMediaId = await this.resolveOwnedId(
        tx,
        'media_assets',
        userId,
        parsed.primaryMediaId,
      );
      const status = parsed.status ?? 'available';

      const res = await tx.query<{ id: string }>(
        `INSERT INTO clothing_items (
           id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
           primary_media_id, status, is_favorite, wear_count, version
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, brand = EXCLUDED.brand, size = EXCLUDED.size, notes = EXCLUDED.notes,
           category_id = EXCLUDED.category_id, location_id = EXCLUDED.location_id,
           primary_color_id = EXCLUDED.primary_color_id, primary_media_id = EXCLUDED.primary_media_id,
           status = EXCLUDED.status, is_favorite = EXCLUDED.is_favorite,
           wear_count = EXCLUDED.wear_count, version = EXCLUDED.version,
           deleted_at = NULL, updated_at = NOW()
         WHERE clothing_items.user_id = EXCLUDED.user_id
         RETURNING id`,
        [
          mutation.entityId,
          userId,
          parsed.name,
          parsed.brand ?? null,
          parsed.size ?? null,
          parsed.notes ?? null,
          categoryId,
          locationId,
          colorId,
          primaryMediaId,
          status,
          Boolean(parsed.isFavorite),
          parsed.wearCount ?? 0,
          version,
        ],
      );
      return res.rows.length > 0;
    }

    if (mutation.entityType === 'outfit') {
      if (isDelete) {
        await tx.query(
          'UPDATE outfits SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return true;
      }
      const parsed = OutfitSyncPayloadSchema.parse(p);
      const referenceMediaId = await this.resolveOwnedId(
        tx,
        'media_assets',
        userId,
        parsed.referenceMediaId,
      );
      const res = await tx.query<{ id: string }>(
        `INSERT INTO outfits (id, user_id, name, notes, occasion, reference_media_id, is_favorite, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, notes = EXCLUDED.notes, occasion = EXCLUDED.occasion,
           reference_media_id = EXCLUDED.reference_media_id, is_favorite = EXCLUDED.is_favorite,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE outfits.user_id = EXCLUDED.user_id
         RETURNING id`,
        [
          mutation.entityId,
          userId,
          parsed.name,
          parsed.notes ?? null,
          parsed.occasion ?? null,
          referenceMediaId,
          Boolean(parsed.isFavorite),
          version,
        ],
      );
      return res.rows.length > 0;
    }

    return true;
  }
}
