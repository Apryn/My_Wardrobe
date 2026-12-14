import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../../core/logging/app_logger.dart';
import '../../auth/domain/secure_session_storage.dart';
import '../../database/app_database.dart';
import '../../media/data/local_media_directory_service.dart';

class LocalProfileEntity {
  const LocalProfileEntity({
    required this.displayName,
    this.avatarLocalPath,
  });

  final String displayName;
  final String? avatarLocalPath;
}

class UserPreferencesEntity {
  const UserPreferencesEntity({
    this.themeMode = 'dark',
    this.aiEnabled = true,
    this.aiSendPhotoConsent = false,
    this.aiWeatherEnabled = true,
    this.notificationsEnabled = true,
    this.onboardingCompleted = false,
    this.privacyPolicyVersion = '1.0.0',
    this.tosVersion = '1.0.0',
  });

  final String themeMode;
  final bool aiEnabled;
  final bool aiSendPhotoConsent;
  final bool aiWeatherEnabled;
  final bool notificationsEnabled;
  final bool onboardingCompleted;
  final String privacyPolicyVersion;
  final String tosVersion;

  UserPreferencesEntity copyWith({
    String? themeMode,
    bool? aiEnabled,
    bool? aiSendPhotoConsent,
    bool? aiWeatherEnabled,
    bool? notificationsEnabled,
    bool? onboardingCompleted,
  }) {
    return UserPreferencesEntity(
      themeMode: themeMode ?? this.themeMode,
      aiEnabled: aiEnabled ?? this.aiEnabled,
      aiSendPhotoConsent: aiSendPhotoConsent ?? this.aiSendPhotoConsent,
      aiWeatherEnabled: aiWeatherEnabled ?? this.aiWeatherEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      privacyPolicyVersion: privacyPolicyVersion,
      tosVersion: tosVersion,
    );
  }
}

class DriftAccountRepository {
  DriftAccountRepository({
    required AppDatabase db,
    required SecureSessionStorage secureStorage,
    required LocalMediaManager mediaManager,
    http.Client? httpClient,
  })  : _db = db,
        _secureStorage = secureStorage,
        _mediaManager = mediaManager,
        _http = httpClient ?? http.Client();

  final AppDatabase _db;
  final SecureSessionStorage _secureStorage;
  final LocalMediaManager _mediaManager;
  final http.Client _http;
  final _logger = AppLogger.scoped('AccountRepository');

  static const _prefsKey = 'default';
  static const _localProfileId = 'local-profile';

  static const String privacyPolicyText = '''
My Wardrobe — Kebijakan Privasi (v1.0.0)

1. Data yang Disimpan: Inventaris pakaian, lokasi penyimpanan (Mess/Rumah/kustom), kategori, warna, outfit, daftar packing, riwayat perpindahan, dan foto pakaian lokal.
2. Penyimpanan & Keamanan: Data disimpan offline di SQLite perangkat dan disinkronkan menggunakan HTTPS + JWT ke server privat saat Anda masuk dengan Google. Kredensial sesi disimpan di Android Keystore / iOS Keychain (tidak pernah di SharedPreferences).
3. AI Stylist & Foto: Foto tidak pernah dikirim ke layanan AI tanpa persetujuan eksplisit Anda. API key AI tidak pernah berada di perangkat.
4. Avatar 3D: Tinggi & berat hanya digunakan sebagai estimasi proporsi visual. Avatar berbasis foto memerlukan persetujuan eksplisit dan dapat dihapus kapan saja.
5. Penghapusan Akun: Anda dapat mengekspor data (JSON) atau menghapus akun beserta seluruh data lokal, media privat, dan sesi aktif kapan saja.
''';

  static const String termsOfServiceText = '''
My Wardrobe — Syarat & Ketentuan (v1.0.0)

1. Layanan: My Wardrobe adalah aplikasi manajemen lemari pribadi offline-first.
2. Rekomendasi AI: Saran AI Stylist bersifat informatif dan terbatas pada data lemari yang Anda catat.
3. Estimasi Visual 3D: Proporsi tinggi dan berat pada Avatar 3D hanya merupakan representasi visual perkiraan, bukan jaminan ukuran tubuh atau kecocokan pakaian.
4. Tanggung Jawab Data: Anda memegang kendali penuh atas data yang Anda masukkan, ekspor, atau hapus.
''';

  Future<LocalProfileEntity?> getLocalProfile() async {
    final row = await (_db.select(_db.profiles)
          ..where((t) => t.id.equals(_localProfileId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;
    return LocalProfileEntity(
      displayName: row.displayName ?? 'Pengguna My Wardrobe',
      avatarLocalPath: row.avatarUrl,
    );
  }

  Future<LocalProfileEntity> saveLocalProfile({
    required String displayName,
    String? avatarLocalPath,
    String? apiBaseUrl,
    bool isOnline = false,
  }) async {
    final now = DateTime.now().toUtc();
    final session = await _secureStorage.readSession();
    final email = session?.user.email ?? 'offline@mywardrobe.local';

    await _db.into(_db.profiles).insertOnConflictUpdate(
          ProfilesCompanion.insert(
            id: _localProfileId,
            email: email,
            displayName: Value(displayName.trim()),
            avatarUrl: Value(avatarLocalPath),
            updatedAt: Value(now),
            deletedAt: const Value(null),
          ),
        );

    if (isOnline &&
        apiBaseUrl != null &&
        session != null &&
        session.accessToken.isNotEmpty) {
      try {
        await _http
            .patch(
              Uri.parse('$apiBaseUrl/v1/account/profile'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer ${session.accessToken}',
              },
              body: jsonEncode({'displayName': displayName.trim()}),
            )
            .timeout(const Duration(seconds: 10));
      } catch (err, st) {
        _logger.warning('Remote profile update deferred', err, st);
      }
    }

    return LocalProfileEntity(
      displayName: displayName.trim(),
      avatarLocalPath: avatarLocalPath,
    );
  }

  Future<UserPreferencesEntity> getPreferences() async {
    final row = await (_db.select(_db.userPreferences)
          ..where((t) => t.key.equals(_prefsKey)))
        .getSingleOrNull();
    if (row == null) return const UserPreferencesEntity();
    return UserPreferencesEntity(
      themeMode: row.themeMode,
      aiEnabled: row.aiEnabled,
      aiSendPhotoConsent: row.aiSendPhotoConsent,
      aiWeatherEnabled: row.aiWeatherEnabled,
      notificationsEnabled: row.notificationsEnabled,
      onboardingCompleted: row.onboardingCompleted,
      privacyPolicyVersion: row.privacyPolicyVersion,
      tosVersion: row.tosVersion,
    );
  }

  Future<UserPreferencesEntity> savePreferences(
    UserPreferencesEntity prefs,
  ) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.userPreferences).insertOnConflictUpdate(
          UserPreferencesCompanion.insert(
            key: _prefsKey,
            themeMode: Value(prefs.themeMode),
            aiEnabled: Value(prefs.aiEnabled),
            aiSendPhotoConsent: Value(prefs.aiSendPhotoConsent),
            aiWeatherEnabled: Value(prefs.aiWeatherEnabled),
            notificationsEnabled: Value(prefs.notificationsEnabled),
            onboardingCompleted: Value(prefs.onboardingCompleted),
            privacyPolicyVersion: Value(prefs.privacyPolicyVersion),
            tosVersion: Value(prefs.tosVersion),
            consentUpdatedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return getPreferences();
  }

  Future<String> exportLocalDataJson() async {
    final items = await _db.select(_db.clothingItems).get();
    final locations = await _db.select(_db.locations).get();
    final categories = await _db.select(_db.categories).get();
    final colors = await _db.select(_db.colorsTable).get();
    final outfits = await _db.select(_db.outfits).get();
    final packingLists = await _db.select(_db.packingLists).get();
    final movements = await _db.select(_db.clothingMovements).get();
    final prefs = await getPreferences();

    final payload = {
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': {
        'themeMode': prefs.themeMode,
        'aiEnabled': prefs.aiEnabled,
        'aiSendPhotoConsent': prefs.aiSendPhotoConsent,
        'notificationsEnabled': prefs.notificationsEnabled,
      },
      'counts': {
        'items': items.where((i) => i.deletedAt == null).length,
        'locations': locations.where((l) => l.deletedAt == null).length,
        'categories': categories.where((c) => c.deletedAt == null).length,
        'colors': colors.where((c) => c.deletedAt == null).length,
        'outfits': outfits.where((o) => o.deletedAt == null).length,
        'packingLists': packingLists.where((p) => p.deletedAt == null).length,
        'movements': movements.length,
      },
      'items': [
        for (final i in items.where((i) => i.deletedAt == null))
          {
            'id': i.id,
            'name': i.name,
            'brand': i.brand,
            'size': i.size,
            'status': i.status,
            'locationId': i.locationId,
            'categoryId': i.categoryId,
            'primaryColorId': i.primaryColorId,
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Calls backend `POST /v1/account/delete` when online & authenticated,
  /// then wipes all local SQLite data, private media files, and secure tokens.
  Future<bool> deleteAccountWithBackendSync({
    required String apiBaseUrl,
    required bool isOnline,
  }) async {
    var remoteDeleted = false;
    final session = await _secureStorage.readSession();
    if (isOnline && session != null && session.accessToken.isNotEmpty) {
      try {
        final res = await _http
            .post(
              Uri.parse('$apiBaseUrl/v1/account/delete'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer ${session.accessToken}',
              },
              body: jsonEncode({
                'confirmPhrase': 'DELETE MY ACCOUNT',
                'immediate': true,
                'reason': 'User requested deletion from mobile app',
              }),
            )
            .timeout(const Duration(seconds: 15));
        remoteDeleted = res.statusCode >= 200 && res.statusCode < 300;
      } catch (err, st) {
        _logger.warning(
          'Backend account deletion call failed; proceeding with local wipe',
          err,
          st,
        );
      }
    }

    await deleteAllLocalUserData();
    return remoteDeleted;
  }

  Future<void> deleteAllLocalUserData() async {
    final allMedia = await _mediaManager.listStoredMedia();
    for (final m in allMedia) {
      await _mediaManager.deleteLocalMedia(m.id);
    }

    await _db.transaction(() async {
      await _db.delete(_db.clothingMovements).go();
      await _db.delete(_db.packingItems).go();
      await _db.delete(_db.packingLists).go();
      await _db.delete(_db.outfitLogs).go();
      await _db.delete(_db.outfitItems).go();
      await _db.delete(_db.outfits).go();
      await _db.delete(_db.aiChatMessages).go();
      await _db.delete(_db.avatarProfiles).go();
      await _db.delete(_db.localMediaMetadata).go();
      await _db.delete(_db.clothingItems).go();
      await _db.delete(_db.syncOutbox).go();
      await _db.delete(_db.syncMetadata).go();
      await _db.delete(_db.profiles).go();
      await _db.delete(_db.userPreferences).go();
    });

    await _secureStorage.clearSession();
  }
}
