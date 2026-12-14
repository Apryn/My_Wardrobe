import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/errors/app_failure.dart';
import '../domain/media_models.dart';

/// Cloud object storage contract using short-lived signed URLs.
/// Client code never handles cloud bucket credentials or secret keys.
abstract interface class CloudObjectStorageClient {
  Future<SignedUploadContract> requestSignedUpload({
    required String accessToken,
    required String mediaId,
    required String contentType,
    required int byteSize,
    required String checksumSha256,
    String kind = 'original',
  });

  Future<void> uploadToSignedUrl({
    required SignedUploadContract contract,
    required Uint8List bytes,
  });

  Future<void> completeUpload({
    required String accessToken,
    required String mediaId,
    required String objectKey,
    required int width,
    required int height,
    required int byteSize,
    required String checksumSha256,
  });
}

class HttpCloudObjectStorageClient implements CloudObjectStorageClient {
  HttpCloudObjectStorageClient({
    required this.apiBaseUrl,
    http.Client? httpClient,
  }) : _client = httpClient ?? http.Client();

  final String apiBaseUrl;
  final http.Client _client;

  @override
  Future<SignedUploadContract> requestSignedUpload({
    required String accessToken,
    required String mediaId,
    required String contentType,
    required int byteSize,
    required String checksumSha256,
    String kind = 'original',
  }) async {
    final res = await _client.post(
      Uri.parse('$apiBaseUrl/v1/media/signed-upload'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        'mediaId': mediaId,
        'contentType': contentType,
        'byteSize': byteSize,
        'checksumSha256': checksumSha256,
        'kind': kind,
      }),
    );

    if (res.statusCode != 200) {
      throw NetworkFailure(
        'Failed to obtain signed upload URL (${res.statusCode})',
        code: 'SIGNED_UPLOAD_FAILED',
      );
    }

    return SignedUploadContract.fromJson(
      Map<String, dynamic>.from(jsonDecode(res.body) as Map),
    );
  }

  @override
  Future<void> uploadToSignedUrl({
    required SignedUploadContract contract,
    required Uint8List bytes,
  }) async {
    if (bytes.length > contract.maxBytes) {
      throw MediaValidationFailure(
        'Payload exceeds signed upload maxBytes (${contract.maxBytes})',
        code: 'UPLOAD_TOO_LARGE',
      );
    }

    final res = await _client.put(
      contract.uploadUrl,
      headers: contract.headers,
      body: bytes,
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw NetworkFailure(
        'Signed object upload failed (${res.statusCode})',
        code: 'OBJECT_UPLOAD_FAILED',
      );
    }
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
    final res = await _client.post(
      Uri.parse('$apiBaseUrl/v1/media/complete'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        'mediaId': mediaId,
        'objectKey': objectKey,
        'width': width > 0 ? width : 1,
        'height': height > 0 ? height : 1,
        'byteSize': byteSize,
        'checksumSha256': checksumSha256,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw NetworkFailure(
        'Media upload completion failed (${res.statusCode})',
        code: 'MEDIA_COMPLETE_FAILED',
      );
    }
  }
}
