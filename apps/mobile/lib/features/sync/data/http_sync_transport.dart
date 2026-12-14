import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/errors/app_failure.dart';
import '../domain/sync_models.dart';
import '../domain/sync_transport.dart';

class HttpSyncTransport implements SyncTransport {
  HttpSyncTransport({
    required this.apiBaseUrl,
    required this.accessTokenProvider,
    http.Client? httpClient,
  }) : _client = httpClient ?? http.Client();

  final String apiBaseUrl;
  final Future<String?> Function() accessTokenProvider;
  final http.Client _client;

  @override
  Future<SyncPushResponse> push({
    required String deviceId,
    required List<OutboxMutation> mutations,
  }) async {
    final token = await accessTokenProvider();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('Sign in required to synchronize with cloud');
    }

    final res = await _client.post(
      Uri.parse('$apiBaseUrl/v1/sync/push'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'deviceId': deviceId,
        'mutations': [
          for (final m in mutations)
            {
              'idempotencyKey': m.idempotencyKey,
              'entityType': m.entityType.wireName,
              'entityId': m.entityId,
              'operation': m.operation.name,
              'baseVersion': m.baseVersion,
              'clientTimestamp': m.createdAt.toUtc().toIso8601String(),
              'payload': m.payload,
            },
        ],
      }),
    );

    if (res.statusCode == 401) {
      throw const AuthFailure('Session expired; please sign in again');
    }
    if (res.statusCode != 200) {
      throw NetworkFailure('Sync push failed (${res.statusCode})');
    }

    final json = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
    final rawResults = (json['results'] as List).cast<Map<dynamic, dynamic>>();

    return SyncPushResponse(
      cursor: json['cursor'] as String,
      serverTimestamp:
          DateTime.parse(json['serverTimestamp'] as String).toUtc(),
      results: [
        for (final r in rawResults)
          SyncMutationOutcome(
            idempotencyKey: r['idempotencyKey'] as String,
            status: SyncMutationOutcomeStatus.values.firstWhere(
              (s) => s.name == r['status'],
              orElse: () => SyncMutationOutcomeStatus.rejected,
            ),
            newVersion: (r['newVersion'] as num?)?.toInt(),
            conflict: r['conflict'] != null
                ? SyncConflict.fromJson(
                    Map<String, dynamic>.from(r['conflict'] as Map),
                  )
                : null,
            errorMessage: r['errorMessage'] as String?,
          ),
      ],
    );
  }

  @override
  Future<SyncPullResponse> pull({String? cursor, int limit = 100}) async {
    final token = await accessTokenProvider();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('Sign in required to synchronize with cloud');
    }

    final query = <String, String>{
      'limit': '$limit',
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };
    final uri =
        Uri.parse('$apiBaseUrl/v1/sync/pull').replace(queryParameters: query);
    final res = await _client.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 401) {
      throw const AuthFailure('Session expired; please sign in again');
    }
    if (res.statusCode != 200) {
      throw NetworkFailure('Sync pull failed (${res.statusCode})');
    }

    final json = Map<String, dynamic>.from(jsonDecode(res.body) as Map);
    final rawChanges = (json['changes'] as List).cast<Map<dynamic, dynamic>>();

    return SyncPullResponse(
      cursor: json['cursor'] as String,
      hasMore: json['hasMore'] as bool? ?? false,
      serverTimestamp:
          DateTime.parse(json['serverTimestamp'] as String).toUtc(),
      changes: [
        for (final c in rawChanges)
          SyncPullChange(
            sequence: (c['sequence'] as num).toInt(),
            entityType: SyncEntityType.fromWireName(c['entityType'] as String),
            entityId: c['entityId'] as String,
            operation: SyncOperation.fromName(c['operation'] as String),
            version: (c['version'] as num).toInt(),
            updatedAt: DateTime.parse(c['updatedAt'] as String).toUtc(),
            payload: Map<String, dynamic>.from(c['payload'] as Map),
          ),
      ],
    );
  }
}
