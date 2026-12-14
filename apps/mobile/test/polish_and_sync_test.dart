import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:my_wardrobe/core/design_system/theme/my_wardrobe_theme.dart';
import 'package:my_wardrobe/core/network/connectivity_service.dart';
import 'package:my_wardrobe/features/account/data/drift_account_repository.dart';
import 'package:my_wardrobe/features/auth/domain/auth_models.dart';
import 'package:my_wardrobe/features/auth/domain/secure_session_storage.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/media/data/cloud_media_upload_worker.dart';
import 'package:my_wardrobe/features/media/data/cloud_storage_client.dart';
import 'package:my_wardrobe/features/media/data/local_media_directory_service.dart';
import 'package:my_wardrobe/features/media/domain/image_picker_gateway.dart';
import 'package:my_wardrobe/features/media/domain/media_models.dart';
import 'package:my_wardrobe/features/sync/data/drift_sync_pull_applier.dart';
import 'package:my_wardrobe/features/sync/domain/sync_models.dart';
import 'package:my_wardrobe/features/wardrobe/data/drift_wardrobe_repository.dart';

class _AlwaysOnlineConnectivity implements ConnectivityService {
  @override
  Future<bool> isOnline() async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

class _FakePicker implements ImagePickerGateway {
  @override
  Future<PickedImageFile?> pickImage(MediaPickSource source) async => null;

  @override
  Future<List<PickedImageFile>> pickMultipleImages() async => const [];
}

class _MemorySessionStorage implements SecureSessionStorage {
  AuthSession? _session;

  @override
  Future<void> clearSession() async => _session = null;

  @override
  Future<AuthSession?> readSession() async => _session;

  @override
  Future<void> saveSession(AuthSession session) async => _session = session;
}

class _FakeCloudStorageClient implements CloudObjectStorageClient {
  int signedCalls = 0;
  int putCalls = 0;
  int completeCalls = 0;

  @override
  Future<SignedUploadContract> requestSignedUpload({
    required String accessToken,
    required String mediaId,
    required String contentType,
    required int byteSize,
    required String checksumSha256,
    String kind = 'original',
  }) async {
    signedCalls += 1;
    return SignedUploadContract(
      mediaId: mediaId,
      objectKey: 'users/u1/media/$mediaId.jpg',
      uploadUrl: Uri.parse('https://storage.example.test/upload/$mediaId'),
      method: 'PUT',
      headers: {'Content-Type': contentType},
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      maxBytes: 10 * 1024 * 1024,
    );
  }

  @override
  Future<void> uploadToSignedUrl({
    required SignedUploadContract contract,
    required Uint8List bytes,
  }) async {
    putCalls += 1;
  }

  @override
  Future<void> completeUpload({
    required String accessToken,
    required String mediaId,
    required String objectKey,
    required int width,
    required int height,
    required int byteSize,
    required String checksumSha256,
  }) async {
    completeCalls += 1;
  }
}

void main() {
  group('Final Polish — 2-Way Sync Pull, Cloud Media Worker, AMOLED & Profile',
      () {
    test('DriftSyncPullApplier applies remote multi-device items into SQLite',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final applier = DriftSyncPullApplier(db);
      final repo = DriftWardrobeRepository(db);

      final applied = await applier.applyChanges([
        SyncPullChange(
          sequence: 1,
          entityType: SyncEntityType.location,
          entityId: 'loc-remote-1',
          operation: SyncOperation.create,
          version: 1,
          updatedAt: DateTime.now().toUtc(),
          payload: const {'name': 'Apartemen'},
        ),
        SyncPullChange(
          sequence: 2,
          entityType: SyncEntityType.clothingItem,
          entityId: 'item-remote-1',
          operation: SyncOperation.create,
          version: 1,
          updatedAt: DateTime.now().toUtc(),
          payload: const {
            'name': 'Kemeja Linen Dari HP 2',
            'locationId': 'loc-remote-1',
            'status': 'available',
          },
        ),
      ]);

      expect(applied, 2);
      final item = await repo.getClothingItem('item-remote-1');
      expect(item, isNotNull);
      expect(item!.name, 'Kemeja Linen Dari HP 2');
      expect(item.locationId, 'loc-remote-1');
    });

    test('CloudMediaUploadWorker uploads pending local photos & marks uploaded',
        () async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final tempDir =
          await Directory.systemTemp.createTemp('wardrobe_cloud_upload_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final mediaService = LocalMediaDirectoryService(
        database: db,
        pickerGateway: _FakePicker(),
        baseDirectoryProvider: () async => tempDir,
      );

      final sample = img.Image(width: 80, height: 80);
      img.fill(sample, color: img.ColorRgb8(24, 24, 27));
      final jpgBytes = Uint8List.fromList(img.encodeJpg(sample, quality: 90));

      final stored = await mediaService.processAndStore(
        pickedFile: PickedImageFile(
          name: 'sample.jpg',
          bytes: jpgBytes,
          mimeType: 'image/jpeg',
        ),
      );
      expect(stored.uploadState, MediaUploadState.pending);

      final cloud = _FakeCloudStorageClient();
      final worker = CloudMediaUploadWorker(
        db: db,
        storageClient: cloud,
        connectivity: _AlwaysOnlineConnectivity(),
        accessTokenProvider: () async => 'valid-jwt-token',
      );

      final uploaded = await worker.uploadPendingMedia();
      expect(uploaded, 1);
      expect(cloud.signedCalls, 1);
      expect(cloud.putCalls, 1);
      expect(cloud.completeCalls, 1);

      final all = await mediaService.listStoredMedia();
      expect(all.single.uploadState, MediaUploadState.uploaded);
      expect(all.single.remoteObjectKey, contains(stored.id));
    });

    test('AMOLED theme uses true #000000 black & local profile persists edits',
        () async {
      expect(
        MyWardrobeTheme.amoled.scaffoldBackgroundColor.toARGB32(),
        0xFF000000,
      );

      final db = openInMemoryDatabase();
      addTearDown(db.close);
      final tempDir =
          await Directory.systemTemp.createTemp('wardrobe_profile_test_');
      addTearDown(() async {
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final repo = DriftAccountRepository(
        db: db,
        secureStorage: _MemorySessionStorage(),
        mediaManager: LocalMediaDirectoryService(
          database: db,
          pickerGateway: _FakePicker(),
          baseDirectoryProvider: () async => tempDir,
        ),
      );

      await repo.saveLocalProfile(
        displayName: 'Apryn Studio',
        avatarLocalPath: '/tmp/avatar.jpg',
      );
      final loaded = await repo.getLocalProfile();
      expect(loaded, isNotNull);
      expect(loaded!.displayName, 'Apryn Studio');
      expect(loaded.avatarLocalPath, '/tmp/avatar.jpg');
    });
  });
}
