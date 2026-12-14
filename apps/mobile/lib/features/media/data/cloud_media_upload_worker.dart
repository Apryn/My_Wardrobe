import 'dart:io';

import 'package:drift/drift.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/network/connectivity_service.dart';
import '../../database/app_database.dart';
import '../domain/media_models.dart';
import 'cloud_storage_client.dart';

/// Uploads pending local private photos to private cloud object storage
/// via short-lived signed URLs whenever connectivity and auth session exist.
class CloudMediaUploadWorker {
  CloudMediaUploadWorker({
    required AppDatabase db,
    required CloudObjectStorageClient storageClient,
    required ConnectivityService connectivity,
    required Future<String?> Function() accessTokenProvider,
  })  : _db = db,
        _storageClient = storageClient,
        _connectivity = connectivity,
        _accessTokenProvider = accessTokenProvider;

  final AppDatabase _db;
  final CloudObjectStorageClient _storageClient;
  final ConnectivityService _connectivity;
  final Future<String?> Function() _accessTokenProvider;
  final _logger = AppLogger.scoped('CloudMediaUploadWorker');

  Future<int> uploadPendingMedia() async {
    if (!await _connectivity.isOnline()) return 0;
    final token = await _accessTokenProvider();
    if (token == null || token.isEmpty) return 0;

    final pendingRows = await (_db.select(_db.localMediaMetadata)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                (t.uploadState.equals(MediaUploadState.pending.name) |
                    t.uploadState.equals(MediaUploadState.failed.name)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();

    var uploadedCount = 0;

    for (final row in pendingRows) {
      final file = File(row.localPath);
      if (!await file.exists()) continue;

      try {
        await (_db.update(_db.localMediaMetadata)
              ..where((t) => t.id.equals(row.id)))
            .write(
          LocalMediaMetadataCompanion(
            uploadState: Value(MediaUploadState.uploading.name),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );

        final bytes = await file.readAsBytes();
        final contract = await _storageClient.requestSignedUpload(
          accessToken: token,
          mediaId: row.id,
          contentType: row.mimeType,
          byteSize: bytes.length,
          checksumSha256: row.checksumSha256,
        );

        await _storageClient.uploadToSignedUrl(
          contract: contract,
          bytes: bytes,
        );

        await _storageClient.completeUpload(
          accessToken: token,
          mediaId: row.id,
          objectKey: contract.objectKey,
          width: row.width ?? 1,
          height: row.height ?? 1,
          byteSize: bytes.length,
          checksumSha256: row.checksumSha256,
        );

        await (_db.update(_db.localMediaMetadata)
              ..where((t) => t.id.equals(row.id)))
            .write(
          LocalMediaMetadataCompanion(
            remoteObjectKey: Value(contract.objectKey),
            uploadState: Value(MediaUploadState.uploaded.name),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
        uploadedCount += 1;
      } catch (err, st) {
        _logger.warning(
          'Pending media upload deferred for retry (${row.id})',
          err,
          st,
        );
        await (_db.update(_db.localMediaMetadata)
              ..where((t) => t.id.equals(row.id)))
            .write(
          LocalMediaMetadataCompanion(
            uploadState: Value(MediaUploadState.failed.name),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }
    }

    return uploadedCount;
  }
}
