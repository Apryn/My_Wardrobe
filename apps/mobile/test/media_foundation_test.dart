import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:my_wardrobe/core/errors/app_failure.dart';
import 'package:my_wardrobe/features/database/app_database.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/media/data/cloud_storage_client.dart';
import 'package:my_wardrobe/features/media/data/image_processing_pipeline.dart';
import 'package:my_wardrobe/features/media/data/local_media_directory_service.dart';
import 'package:my_wardrobe/features/media/domain/image_picker_gateway.dart';
import 'package:my_wardrobe/features/media/domain/media_models.dart';

class _FakeImagePickerGateway implements ImagePickerGateway {
  _FakeImagePickerGateway(this.file);
  final PickedImageFile? file;

  @override
  Future<PickedImageFile?> pickImage(MediaPickSource source) async => file;

  @override
  Future<List<PickedImageFile>> pickMultipleImages() async =>
      file != null ? [file!] : const [];
}

Uint8List _createSampleJpeg({
  int width = 800,
  int height = 600,
  int? exifOrientation,
}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(28, 28, 34));
  if (exifOrientation != null) {
    image.exif.imageIfd.orientation = exifOrientation;
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

void main() {
  group('Task 0.7 — Media Foundation', () {
    test('Rejects invalid, empty, or oversized image files', () {
      final pipeline = ImageProcessingPipeline(
        config: const ImageCompressionConfig(maxInputBytes: 1024),
      );

      expect(
        () => pipeline.validateAndProcess(
          PickedImageFile(name: 'empty.jpg', bytes: Uint8List(0)),
        ),
        throwsA(isA<MediaValidationFailure>()),
      );

      expect(
        () => pipeline.validateAndProcess(
          PickedImageFile(
            name: 'script.txt',
            bytes: Uint8List.fromList(utf8.encode('not an image payload!!')),
          ),
        ),
        throwsA(isA<MediaValidationFailure>()),
      );

      expect(
        () => pipeline.validateAndProcess(
          PickedImageFile(
            name: 'huge.jpg',
            bytes: Uint8List(2048),
          ),
        ),
        throwsA(isA<MediaValidationFailure>()),
      );
    });

    test('Handles EXIF orientation and generates compressed image + thumbnail',
        () {
      final pipeline = ImageProcessingPipeline();
      // 800x400 with EXIF orientation 6 (90 deg CW rotation) -> should bake to 400x800
      final rotatedBytes = _createSampleJpeg(
        width: 800,
        height: 400,
        exifOrientation: 6,
      );

      final processed = pipeline.validateAndProcess(
        PickedImageFile(name: 'coat.jpg', bytes: rotatedBytes),
      );

      expect(processed.width, 400);
      expect(processed.height, 800);
      expect(processed.thumbnailHeight, lessThanOrEqualTo(320));
      expect(processed.thumbnailWidth, lessThanOrEqualTo(320));
      expect(processed.checksumSha256.length, 64);
      expect(processed.compressedBytes, isNotEmpty);
      expect(processed.thumbnailBytes, isNotEmpty);
    });

    test('Local private media files and metadata survive application restart',
        () async {
      final tempDir = await Directory.systemTemp.createTemp('wardrobe_media_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = await resolveDatabaseFile(baseDirectory: tempDir);
      final sampleJpeg = _createSampleJpeg(width: 640, height: 480);

      // Session 1: pick & store into app-private directory
      final db1 = AppDatabase(NativeDatabase(dbFile));
      final manager1 = LocalMediaDirectoryService(
        database: db1,
        pickerGateway: _FakeImagePickerGateway(
          PickedImageFile(name: 'jacket.jpg', bytes: sampleJpeg),
        ),
        baseDirectoryProvider: () async => tempDir,
      );

      final stored =
          await manager1.pickAndStore(source: MediaPickSource.gallery);
      expect(stored, isNotNull);
      expect(await File(stored!.localPath).exists(), isTrue);
      expect(await File(stored.thumbnailPath).exists(), isTrue);
      await db1.close();

      // Session 2: reopen database and verify files + metadata remain intact
      final db2 = AppDatabase(NativeDatabase(dbFile));
      addTearDown(db2.close);
      final manager2 = LocalMediaDirectoryService(
        database: db2,
        pickerGateway: _FakeImagePickerGateway(null),
        baseDirectoryProvider: () async => tempDir,
      );

      final persisted = await manager2.listStoredMedia();
      expect(persisted.length, 1);
      expect(persisted.first.id, stored.id);
      expect(await File(persisted.first.localPath).exists(), isTrue);
      expect(await File(persisted.first.thumbnailPath).exists(), isTrue);
    });

    test(
        'Cloud storage client uploads via signed PUT URL without exposing secrets',
        () async {
      String? capturedPutUrl;
      String? capturedAuthHeader;

      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/v1/media/signed-upload')) {
          capturedAuthHeader = request.headers['Authorization'];
          return http.Response(
            jsonEncode({
              'mediaId': '550e8400-e29b-41d4-a716-446655440010',
              'objectKey': 'users/u1/media/m1/original.jpg',
              'uploadUrl':
                  'https://storage.example.test/users/u1/media/m1/original.jpg?sig=abc',
              'method': 'PUT',
              'headers': {'Content-Type': 'image/jpeg'},
              'expiresAt': DateTime.now()
                  .toUtc()
                  .add(const Duration(minutes: 5))
                  .toIso8601String(),
              'maxBytes': 10485760,
            }),
            200,
          );
        }
        if (request.method == 'PUT') {
          capturedPutUrl = request.url.toString();
          return http.Response('', 200);
        }
        return http.Response('Not Found', 404);
      });

      final client = HttpCloudObjectStorageClient(
        apiBaseUrl: 'https://api.example.test',
        httpClient: mockHttp,
      );

      final sampleBytes = _createSampleJpeg(width: 200, height: 200);
      final contract = await client.requestSignedUpload(
        accessToken: 'session-jwt',
        mediaId: '550e8400-e29b-41d4-a716-446655440010',
        contentType: 'image/jpeg',
        byteSize: sampleBytes.length,
        checksumSha256: 'a' * 64,
      );

      expect(capturedAuthHeader, 'Bearer session-jwt');
      expect(contract.method, 'PUT');

      await client.uploadToSignedUrl(contract: contract, bytes: sampleBytes);
      expect(
        capturedPutUrl,
        'https://storage.example.test/users/u1/media/m1/original.jpg?sig=abc',
      );
    });
  });
}
