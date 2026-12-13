import 'dart:convert';

import 'package:drift/drift.dart';

import '../../database/app_database.dart';
import '../domain/sync_models.dart';

class DriftSyncOutboxStore {
  DriftSyncOutboxStore(this._db);

  final AppDatabase _db;

  static const String defaultScopeKey = 'default';

  Future<void> enqueue({
    required String idempotencyKey,
    required SyncEntityType entityType,
    required String entityId,
    required SyncOperation operation,
    required int baseVersion,
    required Map<String, dynamic> payload,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.syncOutbox).insert(
          SyncOutboxCompanion.insert(
            idempotencyKey: idempotencyKey,
            entityType: entityType.wireName,
            entityId: entityId,
            operation: operation.name,
            baseVersion: Value(baseVersion),
            payloadJson: jsonEncode(payload),
            syncState: Value(LocalSyncState.pending.name),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<List<OutboxMutation>> getPendingOrRetryable({int limit = 100}) async {
    final rows = await (_db.select(_db.syncOutbox)
          ..where(
            (t) =>
                t.syncState.equals(LocalSyncState.pending.name) |
                t.syncState.equals(LocalSyncState.failed.name) |
                t.syncState.equals(LocalSyncState.syncing.name),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(limit))
        .get();
    return rows.map(_mapRow).toList();
  }

  Future<List<OutboxMutation>> getConflicts() async {
    final rows = await (_db.select(_db.syncOutbox)
          ..where((t) => t.syncState.equals(LocalSyncState.conflict.name))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return rows.map(_mapRow).toList();
  }

  Future<void> markSyncing(List<String> idempotencyKeys) async {
    if (idempotencyKeys.isEmpty) return;
    await (_db.update(_db.syncOutbox)
          ..where((t) => t.idempotencyKey.isIn(idempotencyKeys)))
        .write(
      SyncOutboxCompanion(
        syncState: Value(LocalSyncState.syncing.name),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> markSynced(String idempotencyKey) async {
    await (_db.update(_db.syncOutbox)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .write(
      SyncOutboxCompanion(
        syncState: Value(LocalSyncState.synced.name),
        lastError: const Value(null),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> markConflict(
      String idempotencyKey, SyncConflict conflict) async {
    await (_db.update(_db.syncOutbox)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .write(
      SyncOutboxCompanion(
        syncState: Value(LocalSyncState.conflict.name),
        conflictJson: Value(jsonEncode(conflict.toJson())),
        lastError: Value(conflict.reason),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<void> markFailed(String idempotencyKey, String errorMessage) async {
    final existing = await (_db.select(_db.syncOutbox)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .getSingleOrNull();
    final nextRetries = (existing?.retryCount ?? 0) + 1;
    await (_db.update(_db.syncOutbox)
          ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
        .write(
      SyncOutboxCompanion(
        syncState: Value(LocalSyncState.failed.name),
        retryCount: Value(nextRetries),
        lastError: Value(errorMessage),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<SyncMetadataRecord?> getMetadata({
    String scopeKey = defaultScopeKey,
  }) {
    return (_db.select(_db.syncMetadata)
          ..where((t) => t.scopeKey.equals(scopeKey)))
        .getSingleOrNull();
  }

  Future<void> saveCursor({
    required String deviceId,
    required String? cursor,
    required String status,
    DateTime? syncedAt,
    String scopeKey = defaultScopeKey,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion.insert(
            scopeKey: scopeKey,
            lastCursor: Value(cursor),
            deviceId: deviceId,
            status: Value(status),
            lastSyncedAt: Value(syncedAt),
            updatedAt: Value(now),
          ),
        );
  }

  OutboxMutation _mapRow(SyncOutboxRecord row) {
    SyncConflict? conflict;
    if (row.conflictJson != null) {
      conflict = SyncConflict.fromJson(
        Map<String, dynamic>.from(jsonDecode(row.conflictJson!) as Map),
      );
    }

    return OutboxMutation(
      id: row.id,
      idempotencyKey: row.idempotencyKey,
      entityType: SyncEntityType.fromWireName(row.entityType),
      entityId: row.entityId,
      operation: SyncOperation.fromName(row.operation),
      baseVersion: row.baseVersion,
      payload: Map<String, dynamic>.from(jsonDecode(row.payloadJson) as Map),
      syncState: LocalSyncState.fromName(row.syncState),
      retryCount: row.retryCount,
      lastError: row.lastError,
      conflict: conflict,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
