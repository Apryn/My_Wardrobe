import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_wardrobe/core/network/connectivity_service.dart';
import 'package:my_wardrobe/features/database/app_database.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/sync/data/drift_sync_outbox_store.dart';
import 'package:my_wardrobe/features/sync/data/sync_manager_impl.dart';
import 'package:my_wardrobe/features/sync/domain/sync_models.dart';
import 'package:my_wardrobe/features/sync/domain/sync_transport.dart';

class _FakeConnectivity implements ConnectivityService {
  _FakeConnectivity({this.online = true});
  bool online;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _FakeSyncTransport implements SyncTransport {
  final Set<String> seenKeys = <String>{};
  int appliedCount = 0;
  bool failNextPush = false;
  bool triggerConflict = false;
  int sequence = 0;

  @override
  Future<SyncPushResponse> push({
    required String deviceId,
    required List<OutboxMutation> mutations,
  }) async {
    if (failNextPush) {
      failNextPush = false;
      throw Exception('Temporary network outage');
    }

    final results = <SyncMutationOutcome>[];
    for (final m in mutations) {
      if (seenKeys.contains(m.idempotencyKey)) {
        results.add(
          SyncMutationOutcome(
            idempotencyKey: m.idempotencyKey,
            status: SyncMutationOutcomeStatus.duplicate,
            newVersion: m.baseVersion + 1,
          ),
        );
        continue;
      }

      if (triggerConflict) {
        results.add(
          SyncMutationOutcome(
            idempotencyKey: m.idempotencyKey,
            status: SyncMutationOutcomeStatus.conflict,
            conflict: SyncConflict(
              idempotencyKey: m.idempotencyKey,
              entityType: m.entityType,
              entityId: m.entityId,
              clientBaseVersion: m.baseVersion,
              serverVersion: m.baseVersion + 2,
              serverPayload: const {'name': 'Server Edited Coat'},
              reason: 'VERSION_MISMATCH',
            ),
          ),
        );
        continue;
      }

      seenKeys.add(m.idempotencyKey);
      appliedCount += 1;
      sequence += 1;
      results.add(
        SyncMutationOutcome(
          idempotencyKey: m.idempotencyKey,
          status: SyncMutationOutcomeStatus.applied,
          newVersion: m.baseVersion + 1,
        ),
      );
    }

    return SyncPushResponse(
      cursor: '$sequence',
      serverTimestamp: DateTime.now().toUtc(),
      results: results,
    );
  }

  @override
  Future<SyncPullResponse> pull({String? cursor, int limit = 100}) async {
    return SyncPullResponse(
      cursor: cursor ?? '$sequence',
      hasMore: false,
      serverTimestamp: DateTime.now().toUtc(),
      changes: const [],
    );
  }
}

void main() {
  group('Task 0.8 — Sync Foundation', () {
    test(
        'Offline operations are retained and resumed after restart without duplicates',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('wardrobe_sync_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = await resolveDatabaseFile(baseDirectory: tempDir);
      final connectivity = _FakeConnectivity(online: false);
      final transport = _FakeSyncTransport();

      // Session 1: offline mutation enqueued and retained
      final db1 = AppDatabase(NativeDatabase(dbFile));
      final manager1 = SyncManagerImpl(
        store: DriftSyncOutboxStore(db1),
        transport: transport,
        connectivity: connectivity,
        deviceId: 'test-device',
      );

      await manager1.enqueueMutation(
        entityType: SyncEntityType.clothingItem,
        entityId: '550e8400-e29b-41d4-a716-446655440100',
        operation: SyncOperation.create,
        baseVersion: 0,
        payload: const {'name': 'Cashmere Sweater'},
        idempotencyKey: 'idem-sweater-001',
      );

      final offlineStatus = await manager1.synchronize();
      expect(offlineStatus.phase, SyncEnginePhase.offline);
      expect(offlineStatus.pendingCount, 1);
      expect(transport.appliedCount, 0);

      await manager1.dispose();
      await db1.close();

      // Session 2 (restart): come online, fail first push, then retry cleanly
      connectivity.online = true;
      transport.failNextPush = true;

      final db2 = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db2.close);
      final manager2 = SyncManagerImpl(
        store: DriftSyncOutboxStore(db2),
        transport: transport,
        connectivity: connectivity,
        deviceId: 'test-device',
      );
      addTearDown(manager2.dispose);

      final failedStatus = await manager2.synchronize();
      expect(failedStatus.phase, SyncEnginePhase.error);
      expect(failedStatus.pendingCount, 1);

      final syncedStatus = await manager2.synchronize();
      expect(syncedStatus.phase, SyncEnginePhase.synced);
      expect(syncedStatus.pendingCount, 0);
      expect(syncedStatus.lastCursor, '1');
      expect(transport.appliedCount, 1);

      // Re-enqueuing the exact same idempotencyKey is deduplicated
      await manager2.enqueueMutation(
        entityType: SyncEntityType.clothingItem,
        entityId: '550e8400-e29b-41d4-a716-446655440100',
        operation: SyncOperation.create,
        baseVersion: 0,
        payload: const {'name': 'Cashmere Sweater'},
        idempotencyKey: 'idem-sweater-001',
      );
      await manager2.synchronize();
      expect(transport.appliedCount, 1);
    });

    test(
        'Version conflict is persisted explicitly and never silently discarded',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final transport = _FakeSyncTransport()..triggerConflict = true;
      final manager = SyncManagerImpl(
        store: DriftSyncOutboxStore(db),
        transport: transport,
        connectivity: _FakeConnectivity(online: true),
        deviceId: 'test-device',
      );
      addTearDown(manager.dispose);

      await manager.enqueueMutation(
        entityType: SyncEntityType.clothingItem,
        entityId: '550e8400-e29b-41d4-a716-446655440200',
        operation: SyncOperation.update,
        baseVersion: 1,
        payload: const {'name': 'Client Edited Coat'},
        idempotencyKey: 'idem-conflict-001',
      );

      final status = await manager.synchronize();
      expect(status.phase, SyncEnginePhase.conflict);
      expect(status.conflictCount, 1);

      final conflicts = await manager.getConflicts();
      expect(conflicts.length, 1);
      expect(conflicts.first.syncState, LocalSyncState.conflict);
      expect(conflicts.first.conflict?.reason, 'VERSION_MISMATCH');
      expect(conflicts.first.conflict?.serverVersion, 3);
      expect(
        conflicts.first.conflict?.serverPayload['name'],
        'Server Edited Coat',
      );
    });

    test(
        'Two simulated clients editing concurrently preserve conflict without silent data loss',
        () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final dbA = openInMemoryDatabase();
      final dbB = openInMemoryDatabase();
      addTearDown(dbA.close);
      addTearDown(dbB.close);

      final sharedServer = _ConcurrentSharedServerTransport();
      final clientA = SyncManagerImpl(
        store: DriftSyncOutboxStore(dbA),
        transport: sharedServer,
        connectivity: _FakeConnectivity(online: true),
        deviceId: 'mobile-client-A',
      );
      final clientB = SyncManagerImpl(
        store: DriftSyncOutboxStore(dbB),
        transport: sharedServer,
        connectivity: _FakeConnectivity(online: true),
        deviceId: 'mobile-client-B',
      );
      addTearDown(clientA.dispose);
      addTearDown(clientB.dispose);

      const itemId = '550e8400-e29b-41d4-a716-446655440300';

      // Client A creates v1
      await clientA.enqueueMutation(
        entityType: SyncEntityType.clothingItem,
        entityId: itemId,
        operation: SyncOperation.create,
        baseVersion: 0,
        payload: const {'name': 'Black Trench'},
        idempotencyKey: 'idem-dual-create',
      );
      expect((await clientA.synchronize()).phase, SyncEnginePhase.synced);

      // Both Client A and Client B edit v1 concurrently
      await clientA.enqueueMutation(
        entityType: SyncEntityType.clothingItem,
        entityId: itemId,
        operation: SyncOperation.update,
        baseVersion: 1,
        payload: const {'name': 'Black Trench (Client A)'},
        idempotencyKey: 'idem-dual-edit-a',
      );
      await clientB.enqueueMutation(
        entityType: SyncEntityType.clothingItem,
        entityId: itemId,
        operation: SyncOperation.update,
        baseVersion: 1,
        payload: const {'name': 'Black Trench (Client B)'},
        idempotencyKey: 'idem-dual-edit-b',
      );

      final statusA = await clientA.synchronize();
      final statusB = await clientB.synchronize();

      expect(statusA.phase, SyncEnginePhase.synced);
      expect(statusB.phase, SyncEnginePhase.conflict);
      expect(statusB.conflictCount, 1);

      final conflictsB = await clientB.getConflicts();
      expect(conflictsB.length, 1);
      expect(conflictsB.first.conflict?.serverVersion, 2);
      expect(
        conflictsB.first.conflict?.serverPayload['name'],
        'Black Trench (Client A)',
      );
    });
  });
}

class _ConcurrentSharedServerTransport implements SyncTransport {
  final Map<String, ({int version, Map<String, dynamic> payload})> _entities =
      {};
  final Set<String> _seen = {};
  int _seq = 0;

  @override
  Future<SyncPushResponse> push({
    required String deviceId,
    required List<OutboxMutation> mutations,
  }) async {
    final outcomes = <SyncMutationOutcome>[];
    for (final m in mutations) {
      if (_seen.contains(m.idempotencyKey)) {
        outcomes.add(
          SyncMutationOutcome(
            idempotencyKey: m.idempotencyKey,
            status: SyncMutationOutcomeStatus.duplicate,
          ),
        );
        continue;
      }

      final key = '${m.entityType.wireName}:${m.entityId}';
      final current = _entities[key];
      final currentVersion = current?.version ?? 0;

      if (m.baseVersion != currentVersion) {
        outcomes.add(
          SyncMutationOutcome(
            idempotencyKey: m.idempotencyKey,
            status: SyncMutationOutcomeStatus.conflict,
            conflict: SyncConflict(
              idempotencyKey: m.idempotencyKey,
              entityType: m.entityType,
              entityId: m.entityId,
              clientBaseVersion: m.baseVersion,
              serverVersion: currentVersion,
              serverPayload: current?.payload ?? const {},
              reason: 'VERSION_MISMATCH',
            ),
          ),
        );
        continue;
      }

      final nextVersion = currentVersion + 1;
      _entities[key] = (version: nextVersion, payload: m.payload);
      _seen.add(m.idempotencyKey);
      _seq += 1;
      outcomes.add(
        SyncMutationOutcome(
          idempotencyKey: m.idempotencyKey,
          status: SyncMutationOutcomeStatus.applied,
          newVersion: nextVersion,
        ),
      );
    }

    return SyncPushResponse(
      cursor: '$_seq',
      serverTimestamp: DateTime.now().toUtc(),
      results: outcomes,
    );
  }

  @override
  Future<SyncPullResponse> pull({String? cursor, int limit = 100}) async {
    return SyncPullResponse(
      cursor: cursor ?? '$_seq',
      hasMore: false,
      serverTimestamp: DateTime.now().toUtc(),
      changes: const [],
    );
  }
}
