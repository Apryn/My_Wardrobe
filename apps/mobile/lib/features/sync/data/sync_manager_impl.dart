import 'dart:async';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/connectivity_service.dart';
import '../domain/sync_manager.dart';
import '../domain/sync_models.dart';
import '../domain/sync_transport.dart';
import 'drift_sync_outbox_store.dart';
import 'idempotency_key_generator.dart';

class SyncManagerImpl implements SyncManager {
  SyncManagerImpl({
    required DriftSyncOutboxStore store,
    required SyncTransport transport,
    required ConnectivityService connectivity,
    required String deviceId,
    IdempotencyKeyGenerator? keyGenerator,
    Future<void> Function(List<SyncPullChange> changes)? onPullChanges,
    Future<void> Function()? onAfterSync,
  })  : _store = store,
        _transport = transport,
        _connectivity = connectivity,
        _deviceId = deviceId,
        _keyGenerator = keyGenerator ?? IdempotencyKeyGenerator(),
        _onPullChanges = onPullChanges,
        _onAfterSync = onAfterSync;

  final DriftSyncOutboxStore _store;
  final SyncTransport _transport;
  final ConnectivityService _connectivity;
  final String _deviceId;
  final IdempotencyKeyGenerator _keyGenerator;
  final Future<void> Function(List<SyncPullChange> changes)? _onPullChanges;
  final Future<void> Function()? _onAfterSync;
  final _logger = AppLogger.scoped('SyncManager');
  final _controller = StreamController<SyncStatusSnapshot>.broadcast();

  bool _isSynchronizing = false;

  @override
  Future<void> enqueueMutation({
    required SyncEntityType entityType,
    required String entityId,
    required SyncOperation operation,
    required int baseVersion,
    required Map<String, dynamic> payload,
    String? idempotencyKey,
  }) async {
    final key = idempotencyKey ??
        _keyGenerator.generate(
          entityType: entityType,
          entityId: entityId,
          operation: operation,
        );

    await _store.enqueue(
      idempotencyKey: key,
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      baseVersion: baseVersion,
      payload: payload,
    );

    await _emitStatus(phase: SyncEnginePhase.idle);
  }

  @override
  Future<SyncStatusSnapshot> synchronize() async {
    if (_isSynchronizing) {
      return getStatus();
    }

    final online = await _connectivity.isOnline();
    if (!online) {
      return _emitStatus(phase: SyncEnginePhase.offline);
    }

    _isSynchronizing = true;
    try {
      await _emitStatus(phase: SyncEnginePhase.syncing);

      final pending = await _store.getPendingOrRetryable();
      String? latestCursor = (await _store.getMetadata())?.lastCursor;

      if (pending.isNotEmpty) {
        final keys = pending.map((m) => m.idempotencyKey).toList();
        await _store.markSyncing(keys);

        try {
          final pushRes = await _transport.push(
            deviceId: _deviceId,
            mutations: pending,
          );
          latestCursor = pushRes.cursor;

          for (final outcome in pushRes.results) {
            switch (outcome.status) {
              case SyncMutationOutcomeStatus.applied:
              case SyncMutationOutcomeStatus.duplicate:
                await _store.markSynced(outcome.idempotencyKey);
              case SyncMutationOutcomeStatus.conflict:
                if (outcome.conflict != null) {
                  await _store.markConflict(
                    outcome.idempotencyKey,
                    outcome.conflict!,
                  );
                } else {
                  await _store.markFailed(
                    outcome.idempotencyKey,
                    outcome.errorMessage ?? 'Conflict without server payload',
                  );
                }
              case SyncMutationOutcomeStatus.rejected:
                await _store.markFailed(
                  outcome.idempotencyKey,
                  outcome.errorMessage ?? 'Mutation rejected by server',
                );
            }
          }
        } catch (err, st) {
          _logger.warning(
              'Sync push failed; retaining outbox for retry', err, st);
          for (final m in pending) {
            await _store.markFailed(m.idempotencyKey, err.toString());
          }
          return await _emitStatus(
            phase: SyncEnginePhase.error,
            lastError: err.toString(),
          );
        }
      }

      // Pull incremental server changes across pages & apply to local Drift tables
      var pages = 0;
      var hasMore = true;
      while (hasMore && pages < 20) {
        final pullRes = await _transport.pull(cursor: latestCursor);
        if (pullRes.changes.isNotEmpty && _onPullChanges != null) {
          await _onPullChanges(pullRes.changes);
        }
        latestCursor = pullRes.cursor;
        hasMore = pullRes.hasMore;
        pages += 1;
      }

      if (_onAfterSync != null) {
        await _onAfterSync();
      }

      final remainingConflicts = await _store.getConflicts();
      final finalPhase = remainingConflicts.isNotEmpty
          ? SyncEnginePhase.conflict
          : SyncEnginePhase.synced;

      await _store.saveCursor(
        deviceId: _deviceId,
        cursor: latestCursor,
        status: finalPhase.name,
        syncedAt: DateTime.now().toUtc(),
      );

      return await _emitStatus(phase: finalPhase);
    } catch (err, st) {
      _logger.severe('Sync failed unexpectedly', err, st);
      return _emitStatus(
        phase: SyncEnginePhase.error,
        lastError: err.toString(),
      );
    } finally {
      _isSynchronizing = false;
    }
  }

  @override
  Future<SyncStatusSnapshot> getStatus() async {
    final pending = await _store.getPendingOrRetryable();
    final conflicts = await _store.getConflicts();
    final meta = await _store.getMetadata();

    final phase = conflicts.isNotEmpty
        ? SyncEnginePhase.conflict
        : (pending.isNotEmpty ? SyncEnginePhase.idle : SyncEnginePhase.synced);

    return SyncStatusSnapshot(
      phase: phase,
      pendingCount: pending.length,
      conflictCount: conflicts.length,
      lastCursor: meta?.lastCursor,
      lastSyncedAt: meta?.lastSyncedAt,
    );
  }

  @override
  Future<List<OutboxMutation>> getConflicts() => _store.getConflicts();

  @override
  Stream<SyncStatusSnapshot> watchStatus() => _controller.stream;

  Future<SyncStatusSnapshot> _emitStatus({
    required SyncEnginePhase phase,
    String? lastError,
  }) async {
    final pending = await _store.getPendingOrRetryable();
    final conflicts = await _store.getConflicts();
    final meta = await _store.getMetadata();

    final snapshot = SyncStatusSnapshot(
      phase: phase,
      pendingCount: pending.length,
      conflictCount: conflicts.length,
      lastCursor: meta?.lastCursor,
      lastSyncedAt: meta?.lastSyncedAt,
      lastError: lastError,
    );
    if (!_controller.isClosed) {
      _controller.add(snapshot);
    }
    return snapshot;
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}
