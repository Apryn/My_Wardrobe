import 'package:drift/drift.dart';

import '../../../core/errors/app_failure.dart';
import '../../database/app_database.dart';
import '../../sync/data/drift_sync_outbox_store.dart';
import '../../sync/data/idempotency_key_generator.dart';
import '../../sync/domain/sync_models.dart';

class AvatarProfileEntity {
  const AvatarProfileEntity({
    required this.id,
    this.mode = 'preset',
    this.presetId = 'minimal_neutral_01',
    this.modelAssetPath = 'assets/models/avatar_minimal_v1.glb',
    this.skinToneHex = '#D8B49A',
    this.hairStyle = 'short_clean',
    this.hairColorHex = '#1E1D1B',
    this.heightCm = 170,
    this.weightKg = 65,
    this.photoMediaId,
    this.photoConsentGranted = false,
    this.photoConsentAt,
    this.retentionDays = 30,
    this.animationEnabled = true,
  });

  final String id;
  final String mode;
  final String presetId;
  final String modelAssetPath;
  final String skinToneHex;
  final String hairStyle;
  final String hairColorHex;
  final int heightCm;
  final int weightKg;
  final String? photoMediaId;
  final bool photoConsentGranted;
  final DateTime? photoConsentAt;
  final int retentionDays;
  final bool animationEnabled;

  static const String visualEstimateDisclaimer =
      'Tinggi dan berat badan hanya digunakan sebagai estimasi proporsi visual 3D — bukan pengukuran tubuh atau jaminan kecocokan ukuran pakaian.';
}

class DriftAvatarRepository {
  DriftAvatarRepository(
    this._db, {
    DriftSyncOutboxStore? outbox,
    IdempotencyKeyGenerator? keyGen,
  })  : _outbox = outbox ?? DriftSyncOutboxStore(_db),
        _keyGen = keyGen ?? IdempotencyKeyGenerator();

  final AppDatabase _db;
  final DriftSyncOutboxStore _outbox;
  final IdempotencyKeyGenerator _keyGen;

  static const defaultAvatarId = '00000000-0000-4000-8000-000000000901';

  Future<AvatarProfileEntity> getProfile() async {
    final row = await (_db.select(_db.avatarProfiles)
          ..where((t) => t.id.equals(defaultAvatarId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) {
      return const AvatarProfileEntity(id: defaultAvatarId);
    }
    return AvatarProfileEntity(
      id: row.id,
      mode: row.mode,
      presetId: row.presetId,
      modelAssetPath: row.modelAssetPath,
      skinToneHex: row.skinToneHex,
      hairStyle: row.hairStyle,
      hairColorHex: row.hairColorHex,
      heightCm: row.heightCm,
      weightKg: row.weightKg,
      photoMediaId: row.photoMediaId,
      photoConsentGranted: row.photoConsentGranted,
      photoConsentAt: row.photoConsentAt,
      retentionDays: row.retentionDays,
      animationEnabled: row.animationEnabled,
    );
  }

  Future<AvatarProfileEntity> saveProfile(AvatarProfileEntity profile) async {
    if (profile.mode == 'photo_derived' && !profile.photoConsentGranted) {
      throw const MediaValidationFailure(
        'Persetujuan eksplisit diperlukan sebelum menggunakan avatar berbasis foto.',
        code: 'CONSENT_REQUIRED',
      );
    }

    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      final existing = await (_db.select(_db.avatarProfiles)
            ..where((t) => t.id.equals(profile.id)))
          .getSingleOrNull();
      final nextVersion = existing != null ? existing.version + 1 : 1;

      await _db.into(_db.avatarProfiles).insertOnConflictUpdate(
            AvatarProfilesCompanion.insert(
              id: profile.id,
              mode: Value(profile.mode),
              presetId: Value(profile.presetId),
              modelAssetPath: Value(profile.modelAssetPath),
              skinToneHex: Value(profile.skinToneHex),
              hairStyle: Value(profile.hairStyle),
              hairColorHex: Value(profile.hairColorHex),
              heightCm: Value(profile.heightCm),
              weightKg: Value(profile.weightKg),
              photoMediaId: Value(
                profile.mode == 'photo_derived' ? profile.photoMediaId : null,
              ),
              photoConsentGranted: Value(
                profile.mode == 'photo_derived' && profile.photoConsentGranted,
              ),
              photoConsentAt: Value(
                profile.mode == 'photo_derived' && profile.photoConsentGranted
                    ? (profile.photoConsentAt ?? now)
                    : null,
              ),
              retentionDays: Value(profile.retentionDays),
              animationEnabled: Value(profile.animationEnabled),
              version: Value(nextVersion),
              updatedAt: Value(now),
            ),
          );

      await _outbox.enqueue(
        idempotencyKey: _keyGen.generate(
          entityType: SyncEntityType.avatarProfile,
          entityId: profile.id,
          operation:
              existing == null ? SyncOperation.create : SyncOperation.update,
        ),
        entityType: SyncEntityType.avatarProfile,
        entityId: profile.id,
        operation:
            existing == null ? SyncOperation.create : SyncOperation.update,
        baseVersion: existing?.version ?? 0,
        payload: {
          'mode': profile.mode,
          'presetId': profile.presetId,
          'skinToneHex': profile.skinToneHex,
          'heightCm': profile.heightCm,
          'weightKg': profile.weightKg,
          'photoConsentGranted': profile.photoConsentGranted,
        },
      );
    });

    return getProfile();
  }

  Future<AvatarProfileEntity> deletePhotoDerivedData() async {
    final current = await getProfile();
    return saveProfile(
      AvatarProfileEntity(
        id: current.id,
        mode: 'preset',
        presetId: current.presetId,
        modelAssetPath: current.modelAssetPath,
        skinToneHex: current.skinToneHex,
        hairStyle: current.hairStyle,
        hairColorHex: current.hairColorHex,
        heightCm: current.heightCm,
        weightKg: current.weightKg,
        photoMediaId: null,
        photoConsentGranted: false,
        photoConsentAt: null,
        retentionDays: current.retentionDays,
        animationEnabled: current.animationEnabled,
      ),
    );
  }
}
