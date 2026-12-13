import 'sync_models.dart';

abstract interface class SyncManager {
  Future<void> enqueueMutation({
    required SyncEntityType entityType,
    required String entityId,
    required SyncOperation operation,
    required int baseVersion,
    required Map<String, dynamic> payload,
    String? idempotencyKey,
  });

  Future<SyncStatusSnapshot> synchronize();
  Future<SyncStatusSnapshot> getStatus();
  Future<List<OutboxMutation>> getConflicts();
  Stream<SyncStatusSnapshot> watchStatus();
}
