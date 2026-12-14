import type {
  SyncChangeRecord,
  SyncMutation,
  SyncMutationResult,
  SyncPullRequest,
  SyncPullResponse,
  SyncPushRequest,
  SyncPushResponse,
} from '@my-wardrobe/api-contracts';
import type { DatabaseClient } from '../db/types.js';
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

function parseJsonObject<T>(value: T | string): T {
  return typeof value === 'string' ? (JSON.parse(value) as T) : value;
}

function toIso(value: Date | string): string {
  return value instanceof Date ? value.toISOString() : new Date(value).toISOString();
}

export class PostgresSyncCoordinator implements SyncCoordinator {
  constructor(private readonly db: DatabaseClient) {}

  async push(userId: string, request: SyncPushRequest): Promise<SyncPushResponse> {
    const now = new Date().toISOString();

    return this.db.withTransaction(async (tx) => {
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

        const latestRes = await tx.query<ChangeLogRow>(
          `SELECT sequence, entity_type, entity_id, operation, version, payload, created_at
           FROM sync_change_log
           WHERE user_id = $1 AND entity_type = $2 AND entity_id = $3
           ORDER BY sequence DESC
           LIMIT 1`,
          [userId, mutation.entityType, mutation.entityId],
        );

        const latest = latestRes.rows[0];
        const currentVersion = latest ? Number(latest.version) : 0;
        const latestPayload = latest
          ? parseJsonObject<Record<string, unknown>>(latest.payload)
          : {};

        if (latest?.operation === 'delete' && mutation.operation !== 'create') {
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

        await tx.query(
          `INSERT INTO sync_idempotency_keys (
             user_id, idempotency_key, entity_type, entity_id, operation, result_status, response_json
           )
           VALUES ($1, $2, $3, $4, $5, $6, $7)`,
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

        await this.materializeDomainEntity(tx, userId, mutation, nextVersion);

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
    const afterSequence = request.cursor ? Number.parseInt(request.cursor, 10) || 0 : 0;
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

  private async resolveOwnedId(
    tx: Parameters<Parameters<DatabaseClient['withTransaction']>[0]>[0],
    table: 'locations' | 'categories' | 'colors',
    userId: string,
    candidate: unknown,
  ): Promise<string | null> {
    if (typeof candidate !== 'string' || candidate.length < 32) return null;
    const res = await tx.query<{ id: string }>(
      `SELECT id FROM ${table} WHERE id = $1 AND user_id = $2`,
      [candidate, userId],
    );
    return res.rows[0]?.id ?? null;
  }

  private async materializeDomainEntity(
    tx: Parameters<Parameters<DatabaseClient['withTransaction']>[0]>[0],
    userId: string,
    mutation: SyncMutation,
    version: number,
  ): Promise<void> {
    const p = mutation.payload;
    const isDelete = mutation.operation === 'delete';

    if (mutation.entityType === 'location') {
      if (isDelete) {
        await tx.query(
          'UPDATE locations SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return;
      }
      if (typeof p.name !== 'string' || !p.name) return;
      await tx.query(
        `INSERT INTO locations (id, user_id, name, description, sort_order, version)
         VALUES ($1, $2, $3, $4, $5, $6)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, description = EXCLUDED.description, sort_order = EXCLUDED.sort_order,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE locations.user_id = EXCLUDED.user_id`,
        [
          mutation.entityId,
          userId,
          p.name,
          typeof p.description === 'string' ? p.description : null,
          typeof p.sortOrder === 'number' ? p.sortOrder : 0,
          version,
        ],
      );
      return;
    }

    if (mutation.entityType === 'category') {
      if (isDelete) {
        await tx.query(
          'UPDATE categories SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return;
      }
      if (typeof p.name !== 'string' || !p.name) return;
      await tx.query(
        `INSERT INTO categories (id, user_id, name, icon_name, sort_order, is_system, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, icon_name = EXCLUDED.icon_name, sort_order = EXCLUDED.sort_order,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE categories.user_id = EXCLUDED.user_id`,
        [
          mutation.entityId,
          userId,
          p.name,
          typeof p.iconName === 'string' ? p.iconName : null,
          typeof p.sortOrder === 'number' ? p.sortOrder : 0,
          Boolean(p.isSystem),
          version,
        ],
      );
      return;
    }

    if (mutation.entityType === 'color') {
      if (isDelete) {
        await tx.query(
          'UPDATE colors SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return;
      }
      if (typeof p.name !== 'string' || typeof p.hexCode !== 'string') return;
      await tx.query(
        `INSERT INTO colors (id, user_id, name, hex_code, sort_order, is_system, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, hex_code = EXCLUDED.hex_code, sort_order = EXCLUDED.sort_order,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE colors.user_id = EXCLUDED.user_id`,
        [
          mutation.entityId,
          userId,
          p.name,
          p.hexCode.toUpperCase(),
          typeof p.sortOrder === 'number' ? p.sortOrder : 0,
          Boolean(p.isSystem),
          version,
        ],
      );
      return;
    }

    if (mutation.entityType === 'clothing_item') {
      if (isDelete) {
        await tx.query(
          'UPDATE clothing_items SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return;
      }
      if (typeof p.name !== 'string' || !p.name) return;
      const categoryId = await this.resolveOwnedId(tx, 'categories', userId, p.categoryId);
      const locationId = await this.resolveOwnedId(tx, 'locations', userId, p.locationId);
      const colorId = await this.resolveOwnedId(tx, 'colors', userId, p.primaryColorId);
      const status =
        p.status === 'packed' || p.status === 'laundry' || p.status === 'archived'
          ? p.status
          : 'available';

      await tx.query(
        `INSERT INTO clothing_items (
           id, user_id, name, brand, size, notes, category_id, location_id, primary_color_id,
           status, is_favorite, wear_count, version
         )
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, brand = EXCLUDED.brand, size = EXCLUDED.size, notes = EXCLUDED.notes,
           category_id = EXCLUDED.category_id, location_id = EXCLUDED.location_id,
           primary_color_id = EXCLUDED.primary_color_id, status = EXCLUDED.status,
           is_favorite = EXCLUDED.is_favorite, wear_count = EXCLUDED.wear_count,
           version = EXCLUDED.version, deleted_at = NULL, updated_at = NOW()
         WHERE clothing_items.user_id = EXCLUDED.user_id`,
        [
          mutation.entityId,
          userId,
          p.name,
          typeof p.brand === 'string' ? p.brand : null,
          typeof p.size === 'string' ? p.size : null,
          typeof p.notes === 'string' ? p.notes : null,
          categoryId,
          locationId,
          colorId,
          status,
          Boolean(p.isFavorite),
          typeof p.wearCount === 'number' ? p.wearCount : 0,
          version,
        ],
      );
      return;
    }

    if (mutation.entityType === 'outfit') {
      if (isDelete) {
        await tx.query(
          'UPDATE outfits SET deleted_at = NOW(), version = $3, updated_at = NOW() WHERE id = $1 AND user_id = $2',
          [mutation.entityId, userId, version],
        );
        return;
      }
      if (typeof p.name !== 'string' || !p.name) return;
      await tx.query(
        `INSERT INTO outfits (id, user_id, name, notes, occasion, is_favorite, version)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         ON CONFLICT (id) DO UPDATE SET
           name = EXCLUDED.name, notes = EXCLUDED.notes, occasion = EXCLUDED.occasion,
           is_favorite = EXCLUDED.is_favorite, version = EXCLUDED.version,
           deleted_at = NULL, updated_at = NOW()
         WHERE outfits.user_id = EXCLUDED.user_id`,
        [
          mutation.entityId,
          userId,
          p.name,
          typeof p.notes === 'string' ? p.notes : null,
          typeof p.occasion === 'string' ? p.occasion : null,
          Boolean(p.isFavorite),
          version,
        ],
      );
    }
  }
}
