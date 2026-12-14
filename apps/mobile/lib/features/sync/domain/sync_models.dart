enum LocalSyncState {
  pending,
  syncing,
  synced,
  failed,
  conflict;

  static LocalSyncState fromName(String value) {
    return LocalSyncState.values.firstWhere(
      (e) => e.name == value,
      orElse: () => LocalSyncState.pending,
    );
  }
}

enum SyncEntityType {
  profile,
  location,
  category,
  color,
  clothingItem,
  media,
  outfit,
  outfitItem,
  outfitLog,
  avatarProfile,
  packingList,
  packingItem,
  clothingMovement,
  userPreferences;

  String get wireName => switch (this) {
        SyncEntityType.profile => 'profile',
        SyncEntityType.location => 'location',
        SyncEntityType.category => 'category',
        SyncEntityType.color => 'color',
        SyncEntityType.clothingItem => 'clothing_item',
        SyncEntityType.media => 'media',
        SyncEntityType.outfit => 'outfit',
        SyncEntityType.outfitItem => 'outfit_item',
        SyncEntityType.outfitLog => 'outfit_log',
        SyncEntityType.avatarProfile => 'avatar_profile',
        SyncEntityType.packingList => 'packing_list',
        SyncEntityType.packingItem => 'packing_item',
        SyncEntityType.clothingMovement => 'clothing_movement',
        SyncEntityType.userPreferences => 'user_preferences',
      };

  static SyncEntityType fromWireName(String value) {
    return SyncEntityType.values.firstWhere(
      (e) => e.wireName == value,
      orElse: () => SyncEntityType.clothingItem,
    );
  }
}

enum SyncOperation {
  create,
  update,
  delete;

  static SyncOperation fromName(String value) {
    return SyncOperation.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SyncOperation.update,
    );
  }
}

class OutboxMutation {
  const OutboxMutation({
    required this.id,
    required this.idempotencyKey,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.baseVersion,
    required this.payload,
    required this.syncState,
    required this.retryCount,
    required this.createdAt,
    required this.updatedAt,
    this.lastError,
    this.conflict,
  });

  final int id;
  final String idempotencyKey;
  final SyncEntityType entityType;
  final String entityId;
  final SyncOperation operation;
  final int baseVersion;
  final Map<String, dynamic> payload;
  final LocalSyncState syncState;
  final int retryCount;
  final String? lastError;
  final SyncConflict? conflict;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class SyncConflict {
  const SyncConflict({
    required this.idempotencyKey,
    required this.entityType,
    required this.entityId,
    required this.clientBaseVersion,
    required this.serverVersion,
    required this.serverPayload,
    required this.reason,
  });

  final String idempotencyKey;
  final SyncEntityType entityType;
  final String entityId;
  final int clientBaseVersion;
  final int serverVersion;
  final Map<String, dynamic> serverPayload;
  final String reason;

  Map<String, dynamic> toJson() => {
        'idempotencyKey': idempotencyKey,
        'entityType': entityType.wireName,
        'entityId': entityId,
        'clientBaseVersion': clientBaseVersion,
        'serverVersion': serverVersion,
        'serverPayload': serverPayload,
        'reason': reason,
      };

  factory SyncConflict.fromJson(Map<String, dynamic> json) {
    return SyncConflict(
      idempotencyKey: json['idempotencyKey'] as String,
      entityType: SyncEntityType.fromWireName(json['entityType'] as String),
      entityId: json['entityId'] as String,
      clientBaseVersion: (json['clientBaseVersion'] as num).toInt(),
      serverVersion: (json['serverVersion'] as num).toInt(),
      serverPayload: Map<String, dynamic>.from(
        (json['serverPayload'] as Map?) ?? const <String, dynamic>{},
      ),
      reason: json['reason'] as String,
    );
  }
}

enum SyncMutationOutcomeStatus { applied, duplicate, conflict, rejected }

class SyncMutationOutcome {
  const SyncMutationOutcome({
    required this.idempotencyKey,
    required this.status,
    this.newVersion,
    this.conflict,
    this.errorMessage,
  });

  final String idempotencyKey;
  final SyncMutationOutcomeStatus status;
  final int? newVersion;
  final SyncConflict? conflict;
  final String? errorMessage;
}

class SyncPushResponse {
  const SyncPushResponse({
    required this.cursor,
    required this.serverTimestamp,
    required this.results,
  });

  final String cursor;
  final DateTime serverTimestamp;
  final List<SyncMutationOutcome> results;
}

class SyncPullChange {
  const SyncPullChange({
    required this.sequence,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.version,
    required this.updatedAt,
    required this.payload,
  });

  final int sequence;
  final SyncEntityType entityType;
  final String entityId;
  final SyncOperation operation;
  final int version;
  final DateTime updatedAt;
  final Map<String, dynamic> payload;
}

class SyncPullResponse {
  const SyncPullResponse({
    required this.cursor,
    required this.hasMore,
    required this.serverTimestamp,
    required this.changes,
  });

  final String cursor;
  final bool hasMore;
  final DateTime serverTimestamp;
  final List<SyncPullChange> changes;
}

enum SyncEnginePhase { idle, offline, syncing, synced, conflict, error }

class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.phase,
    required this.pendingCount,
    required this.conflictCount,
    this.lastCursor,
    this.lastSyncedAt,
    this.lastError,
  });

  final SyncEnginePhase phase;
  final int pendingCount;
  final int conflictCount;
  final String? lastCursor;
  final DateTime? lastSyncedAt;
  final String? lastError;
}
