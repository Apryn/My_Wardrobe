import 'sync_models.dart';

abstract interface class SyncTransport {
  Future<SyncPushResponse> push({
    required String deviceId,
    required List<OutboxMutation> mutations,
  });

  Future<SyncPullResponse> pull({
    String? cursor,
    int limit = 100,
  });
}

class NoopSyncTransport implements SyncTransport {
  const NoopSyncTransport();

  @override
  Future<SyncPushResponse> push({
    required String deviceId,
    required List<OutboxMutation> mutations,
  }) async {
    return SyncPushResponse(
      cursor: '0',
      serverTimestamp: DateTime.now().toUtc(),
      results: [
        for (final m in mutations)
          SyncMutationOutcome(
            idempotencyKey: m.idempotencyKey,
            status: SyncMutationOutcomeStatus.applied,
            newVersion: m.baseVersion + 1,
          ),
      ],
    );
  }

  @override
  Future<SyncPullResponse> pull({String? cursor, int limit = 100}) async {
    return SyncPullResponse(
      cursor: cursor ?? '0',
      hasMore: false,
      serverTimestamp: DateTime.now().toUtc(),
      changes: const [],
    );
  }
}
