import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../../core/network/connectivity_service.dart';
import '../../database/app_database.dart';
import '../../wardrobe/domain/entities/wardrobe_entities.dart';
import '../../wardrobe/domain/repositories/wardrobe_repository.dart';

class AiStylistSuggestion {
  const AiStylistSuggestion({
    required this.title,
    required this.itemIds,
    required this.reasoning,
    required this.colorHarmonyNotes,
  });

  final String title;
  final List<String> itemIds;
  final String reasoning;
  final String colorHarmonyNotes;
}

class AiStylistResult {
  const AiStylistResult({
    required this.source,
    required this.summary,
    required this.suggestions,
    this.limitations,
  });

  final String source;
  final String summary;
  final List<AiStylistSuggestion> suggestions;
  final String? limitations;
}

class AiChatEntry {
  const AiChatEntry({
    required this.id,
    required this.role,
    required this.content,
    required this.recommendedItemIds,
    required this.source,
    required this.createdAt,
  });

  final String id;
  final String role;
  final String content;
  final List<String> recommendedItemIds;
  final String source;
  final DateTime createdAt;
}

/// Mobile AI Stylist service.
/// Calls the Backend Gemini AI Gateway (NEVER holds a Gemini API key in Flutter)
/// and falls back deterministically to the user's real local Drift wardrobe when offline.
class MobileAiStylistService {
  MobileAiStylistService({
    required AppDatabase db,
    required WardrobeRepository wardrobeRepository,
    required ConnectivityService connectivity,
    required String apiBaseUrl,
    required Future<String?> Function() accessTokenProvider,
    http.Client? httpClient,
  })  : _db = db,
        _wardrobe = wardrobeRepository,
        _connectivity = connectivity,
        _apiBaseUrl = apiBaseUrl,
        _accessTokenProvider = accessTokenProvider,
        _http = httpClient ?? http.Client();

  final AppDatabase _db;
  final WardrobeRepository _wardrobe;
  final ConnectivityService _connectivity;
  final String _apiBaseUrl;
  final Future<String?> Function() _accessTokenProvider;
  final http.Client _http;
  static const _uuid = Uuid();

  Future<AiStylistResult> recommend({
    String? occasion,
    String? activity,
    String? weather,
    String? locationId,
    bool preferLeastWorn = false,
    String? colorPreference,
  }) async {
    final online = await _connectivity.isOnline();
    final token = await _accessTokenProvider();

    if (online && token != null && token.isNotEmpty) {
      try {
        final res = await _http
            .post(
              Uri.parse('$_apiBaseUrl/v1/ai/recommend'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode({
                if (occasion != null && occasion.isNotEmpty)
                  'occasion': occasion,
                if (activity != null && activity.isNotEmpty)
                  'activity': activity,
                if (weather != null && weather.isNotEmpty) 'weather': weather,
                if (locationId != null) 'locationId': locationId,
                'preferLeastWorn': preferLeastWorn,
                if (colorPreference != null && colorPreference.isNotEmpty)
                  'colorPreference': colorPreference,
                'includePhotos': false,
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (res.statusCode == 200) {
          return _parseRemoteResponse(res.body);
        }
      } catch (_) {
        // Fall through cleanly to local grounded fallback
      }
    }

    return _localGroundedFallback(
      occasion: occasion,
      activity: activity,
      weather: weather,
      locationId: locationId,
      preferLeastWorn: preferLeastWorn,
      colorPreference: colorPreference,
    );
  }

  Future<AiStylistResult> sendChat({
    required String message,
    String sessionId = 'default',
    String? locationId,
    String? weather,
  }) async {
    await _db.into(_db.aiChatMessages).insert(
          AiChatMessagesCompanion.insert(
            id: _uuid.v4(),
            sessionId: Value(sessionId),
            role: 'user',
            content: message,
            source: const Value('user'),
          ),
        );

    final result = await recommend(
      occasion: message,
      weather: weather,
      locationId: locationId,
      preferLeastWorn: message.toLowerCase().contains('jarang'),
    );

    final recIds = result.suggestions.expand((s) => s.itemIds).toList();
    await _db.into(_db.aiChatMessages).insert(
          AiChatMessagesCompanion.insert(
            id: _uuid.v4(),
            sessionId: Value(sessionId),
            role: 'assistant',
            content: result.limitations != null
                ? '${result.summary}\n\nCatatan: ${result.limitations}'
                : result.summary,
            recommendedItemIdsJson: Value(jsonEncode(recIds)),
            source: Value(result.source),
          ),
        );

    return result;
  }

  Future<List<AiChatEntry>> listChatMessages({
    String sessionId = 'default',
  }) async {
    final rows = await (_db.select(_db.aiChatMessages)
          ..where((t) => t.sessionId.equals(sessionId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return [
      for (final row in rows)
        AiChatEntry(
          id: row.id,
          role: row.role,
          content: row.content,
          recommendedItemIds: List<String>.from(
            jsonDecode(row.recommendedItemIdsJson) as List,
          ),
          source: row.source,
          createdAt: row.createdAt,
        ),
    ];
  }

  AiStylistResult _parseRemoteResponse(String body) {
    final json = Map<String, dynamic>.from(jsonDecode(body) as Map);
    final rawSuggestions =
        (json['suggestions'] as List?)?.cast<Map<dynamic, dynamic>>() ??
            const [];
    return AiStylistResult(
      source: json['source'] as String? ?? 'gemini',
      summary: json['summary'] as String? ?? '',
      limitations: json['limitations'] as String?,
      suggestions: [
        for (final s in rawSuggestions)
          AiStylistSuggestion(
            title: s['title'] as String? ?? 'Rekomendasi',
            itemIds: List<String>.from(s['itemIds'] as List? ?? const []),
            reasoning: s['reasoning'] as String? ?? '',
            colorHarmonyNotes: s['colorHarmonyNotes'] as String? ?? '',
          ),
      ],
    );
  }

  Future<AiStylistResult> _localGroundedFallback({
    String? occasion,
    String? activity,
    String? weather,
    String? locationId,
    bool preferLeastWorn = false,
    String? colorPreference,
  }) async {
    final items = await _wardrobe.listClothingItems(
      filter: WardrobeFilter(
        locationId: locationId,
        status: ClothingStatus.available,
      ),
    );
    final colors = {
      for (final c in await _wardrobe.listColors()) c.id: c.name,
    };

    if (items.isEmpty) {
      return const AiStylistResult(
        source: 'fallback',
        summary: 'Belum ada pakaian tersedia di lemari untuk filter ini.',
        limitations:
            'Tambahkan pakaian dengan status Tersedia agar AI Stylist dapat merekomendasikan dari koleksi nyata Anda.',
        suggestions: [],
      );
    }

    final sorted = [...items]..sort((a, b) {
        if (preferLeastWorn) {
          return a.wearCount.compareTo(b.wearCount);
        }
        if (colorPreference != null && colorPreference.isNotEmpty) {
          final pref = colorPreference.toLowerCase();
          final aMatch =
              (colors[a.primaryColorId] ?? '').toLowerCase().contains(pref)
                  ? 0
                  : 1;
          final bMatch =
              (colors[b.primaryColorId] ?? '').toLowerCase().contains(pref)
                  ? 0
                  : 1;
          if (aMatch != bMatch) return aMatch.compareTo(bMatch);
        }
        return a.wearCount.compareTo(b.wearCount);
      });

    final picked = sorted.take(3).toList();
    final palette = picked
        .map((i) => colors[i.primaryColorId] ?? 'Netral')
        .toSet()
        .join(' + ');

    return AiStylistResult(
      source: 'fallback',
      summary:
          'Rekomendasi dari ${items.length} koleksi nyata Anda: ${picked.map((i) => i.name).join(', ')}.',
      limitations:
          'Mode offline/fallback aktif. Sambungkan internet dan masuk dengan Google untuk analisis Gemini AI Gateway.',
      suggestions: [
        AiStylistSuggestion(
          title: preferLeastWorn
              ? 'Item Jarang Dipakai'
              : 'Kombinasi ${occasion?.isNotEmpty == true ? occasion : 'Minimalis'}',
          itemIds: picked.map((i) => i.id).toList(),
          reasoning: 'Seluruh item terverifikasi ada di database lokal Anda (${[
            if (activity != null && activity.isNotEmpty) activity,
            if (weather != null && weather.isNotEmpty) weather,
          ].join(', ').isEmpty ? 'siap dipakai' : [
              if (activity != null && activity.isNotEmpty) activity,
              if (weather != null && weather.isNotEmpty) weather,
            ].join(', ')}).',
          colorHarmonyNotes: 'Kombinasi warna: $palette',
        ),
      ],
    );
  }
}
