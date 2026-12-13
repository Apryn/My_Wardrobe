import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../database/app_database.dart';
import '../domain/image_picker_gateway.dart';
import '../domain/media_models.dart';
import 'image_processing_pipeline.dart';

abstract interface class LocalMediaManager {
  Future<StoredLocalMedia?> pickAndStore({
    required MediaPickSource source,
    String? itemId,
  });

  Future<StoredLocalMedia> processAndStore({
    required PickedImageFile pickedFile,
    String? itemId,
  });

  Future<List<StoredLocalMedia>> listStoredMedia();
  Future<void> deleteLocalMedia(String mediaId);
}

class LocalMediaDirectoryService implements LocalMediaManager {
  LocalMediaDirectoryService({
    required AppDatabase database,
    required ImagePickerGateway pickerGateway,
    ImageProcessingPipeline? pipeline,
    Future<Directory> Function()? baseDirectoryProvider,
  })  : _db = database,
        _picker = pickerGateway,
        _pipeline = pipeline ?? ImageProcessingPipeline(),
        _baseDirectoryProvider =
            baseDirectoryProvider ?? getApplicationSupportDirectory;

  final AppDatabase _db;
  final ImagePickerGateway _picker;
  final ImageProcessingPipeline _pipeline;
  final Future<Directory> Function() _baseDirectoryProvider;

  Future<(Directory originals, Directory thumbnails)>
      _ensureDirectories() async {
    final base = await _baseDirectoryProvider();
    final originals =
        Directory(p.join(base.path, 'private_media', 'originals'));
    final thumbnails =
        Directory(p.join(base.path, 'private_media', 'thumbnails'));
    if (!await originals.exists()) {
      await originals.create(recursive: true);
    }
    if (!await thumbnails.exists()) {
      await thumbnails.create(recursive: true);
    }
    return (originals, thumbnails);
  }

  @override
  Future<StoredLocalMedia?> pickAndStore({
    required MediaPickSource source,
    String? itemId,
  }) async {
    final picked = await _picker.pickImage(source);
    if (picked == null) return null;
    return processAndStore(pickedFile: picked, itemId: itemId);
  }

  @override
  Future<StoredLocalMedia> processAndStore({
    required PickedImageFile pickedFile,
    String? itemId,
  }) async {
    final processed = _pipeline.validateAndProcess(pickedFile);
    final (originalsDir, thumbnailsDir) = await _ensureDirectories();

    final originalFile =
        File(p.join(originalsDir.path, '${processed.mediaId}.jpg'));
    final thumbFile =
        File(p.join(thumbnailsDir.path, '${processed.mediaId}_thumb.jpg'));

    await originalFile.writeAsBytes(processed.compressedBytes, flush: true);
    await thumbFile.writeAsBytes(processed.thumbnailBytes, flush: true);

    final now = DateTime.now().toUtc();
    await _db.into(_db.localMediaMetadata).insertOnConflictUpdate(
          LocalMediaMetadataCompanion.insert(
            id: processed.mediaId,
            itemId: Value(itemId),
            localPath: originalFile.path,
            thumbnailPath: Value(thumbFile.path),
            mimeType: processed.mimeType,
            byteSize: processed.compressedBytes.length,
            width: Value(processed.width),
            height: Value(processed.height),
            checksumSha256: processed.checksumSha256,
            uploadState: Value(MediaUploadState.pending.name),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    return StoredLocalMedia(
      id: processed.mediaId,
      itemId: itemId,
      localPath: originalFile.path,
      thumbnailPath: thumbFile.path,
      mimeType: processed.mimeType,
      byteSize: processed.compressedBytes.length,
      width: processed.width,
      height: processed.height,
      checksumSha256: processed.checksumSha256,
      uploadState: MediaUploadState.pending,
    );
  }

  @override
  Future<List<StoredLocalMedia>> listStoredMedia() async {
    final rows = await (_db.select(_db.localMediaMetadata)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return [
      for (final row in rows)
        StoredLocalMedia(
          id: row.id,
          itemId: row.itemId,
          localPath: row.localPath,
          thumbnailPath: row.thumbnailPath ?? '',
          remoteObjectKey: row.remoteObjectKey,
          mimeType: row.mimeType,
          byteSize: row.byteSize,
          width: row.width ?? 0,
          height: row.height ?? 0,
          checksumSha256: row.checksumSha256,
          uploadState: MediaUploadState.values.firstWhere(
            (s) => s.name == row.uploadState,
            orElse: () => MediaUploadState.pending,
          ),
        ),
    ];
  }

  @override
  Future<void> deleteLocalMedia(String mediaId) async {
    final row = await (_db.select(_db.localMediaMetadata)
          ..where((t) => t.id.equals(mediaId)))
        .getSingleOrNull();
    if (row == null) return;

    final original = File(row.localPath);
    if (await original.exists()) {
      await original.delete();
    }
    if (row.thumbnailPath != null) {
      final thumb = File(row.thumbnailPath!);
      if (await thumb.exists()) {
        await thumb.delete();
      }
    }

    await (_db.update(_db.localMediaMetadata)
          ..where((t) => t.id.equals(mediaId)))
        .write(
      LocalMediaMetadataCompanion(
        deletedAt: Value(DateTime.now().toUtc()),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }
}
