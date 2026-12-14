import type {
  SyncChangeRecord,
  SyncMutation,
  SyncMutationResult,
  SyncPullRequest,
  SyncPullResponse,
  SyncPushRequest,
  SyncPushResponse,
} from '@my-wardrobe/api-contracts';

interface StoredEntityState {
  entityType: SyncMutation['entityType'];
  entityId: string;
  version: number;
  deleted: boolean;
  payload: Record<string, unknown>;
  updatedAt: string;
}

export interface SyncCoordinator {
  push(userId: string, request: SyncPushRequest): Promise<SyncPushResponse>;
  pull(userId: string, request: SyncPullRequest): Promise<SyncPullResponse>;
  purgeUserData?(userId: string): Promise<void>;
}

/**
 * Sprint 0 Sync Coordinator Scaffold.
 * Enforces idempotency keys, optimistic version conflict detection, and monotonic change cursors.
 * Production Sprint 1+ will persist mutations into the domain tables + sync_change_log.
 */
export class InMemorySyncCoordinator implements SyncCoordinator {
  private sequence = 0;
  private readonly entitiesByUser = new Map<string, Map<string, StoredEntityState>>();
  private readonly idempotencyByUser = new Map<string, Map<string, SyncMutationResult>>();
  private readonly changesByUser = new Map<string, SyncChangeRecord[]>();

  private getUserEntities(userId: string): Map<string, StoredEntityState> {
    let map = this.entitiesByUser.get(userId);
    if (!map) {
      map = new Map();
      this.entitiesByUser.set(userId, map);
    }
    return map;
  }

  private getUserIdempotency(userId: string): Map<string, SyncMutationResult> {
    let map = this.idempotencyByUser.get(userId);
    if (!map) {
      map = new Map();
      this.idempotencyByUser.set(userId, map);
    }
    return map;
  }

  private getUserChanges(userId: string): SyncChangeRecord[] {
    let list = this.changesByUser.get(userId);
    if (!list) {
      list = [];
      this.changesByUser.set(userId, list);
    }
    return list;
  }

  async push(userId: string, request: SyncPushRequest): Promise<SyncPushResponse> {
    const entities = this.getUserEntities(userId);
    const idempotency = this.getUserIdempotency(userId);
    const changes = this.getUserChanges(userId);
    const results: SyncMutationResult[] = [];
    const now = new Date().toISOString();

    for (const mutation of request.mutations) {
      const existingResult = idempotency.get(mutation.idempotencyKey);
      if (existingResult) {
        results.push({
          ...existingResult,
          status: 'duplicate',
        });
        continue;
      }

      const entityKey = `${mutation.entityType}:${mutation.entityId}`;
      const current = entities.get(entityKey);
      const currentVersion = current?.version ?? 0;

      if (current?.deleted && mutation.operation !== 'create') {
        const conflictResult: SyncMutationResult = {
          idempotencyKey: mutation.idempotencyKey,
          entityType: mutation.entityType,
          entityId: mutation.entityId,
          status: 'conflict',
          conflict: {
            idempotencyKey: mutation.idempotencyKey,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            clientBaseVersion: mutation.baseVersion,
            serverVersion: current.version,
            serverPayload: current.payload,
            reason: 'DELETED_ON_SERVER',
          },
        };
        results.push(conflictResult);
        continue;
      }

      if (mutation.baseVersion !== currentVersion) {
        const conflictResult: SyncMutationResult = {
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
            serverPayload: current?.payload ?? {},
            reason: 'VERSION_MISMATCH',
          },
        };
        results.push(conflictResult);
        continue;
      }

      const nextVersion = currentVersion + 1;
      const nextState: StoredEntityState = {
        entityType: mutation.entityType,
        entityId: mutation.entityId,
        version: nextVersion,
        deleted: mutation.operation === 'delete',
        payload: mutation.payload,
        updatedAt: now,
      };
      entities.set(entityKey, nextState);

      this.sequence += 1;
      changes.push({
        sequence: this.sequence,
        entityType: mutation.entityType,
        entityId: mutation.entityId,
        operation: mutation.operation,
        version: nextVersion,
        updatedAt: now,
        payload: mutation.payload,
      });

      const appliedResult: SyncMutationResult = {
        idempotencyKey: mutation.idempotencyKey,
        entityType: mutation.entityType,
        entityId: mutation.entityId,
        status: 'applied',
        newVersion: nextVersion,
      };
      idempotency.set(mutation.idempotencyKey, appliedResult);
      results.push(appliedResult);
    }

    return {
      serverTimestamp: now,
      cursor: String(this.sequence),
      results,
    };
  }

  async pull(userId: string, request: SyncPullRequest): Promise<SyncPullResponse> {
    const afterSequence = request.cursor ? Number.parseInt(request.cursor, 10) || 0 : 0;
    const allChanges = this.getUserChanges(userId).filter((c) => c.sequence > afterSequence);
    const slice = allChanges.slice(0, request.limit);
    const lastSequence = slice.length > 0 ? slice[slice.length - 1]!.sequence : afterSequence;

    return {
      cursor: String(lastSequence),
      hasMore: allChanges.length > slice.length,
      serverTimestamp: new Date().toISOString(),
      changes: slice,
    };
  }

  async purgeUserData(userId: string): Promise<void> {
    this.entitiesByUser.delete(userId);
    this.idempotencyByUser.delete(userId);
    this.changesByUser.delete(userId);
  }
}
