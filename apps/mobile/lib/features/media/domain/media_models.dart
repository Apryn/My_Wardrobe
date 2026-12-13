import 'dart:typed_data';

enum MediaPickSource { camera, gallery }

enum MediaUploadState { pending, uploading, uploaded, failed }

class PickedImageFile {
  const PickedImageFile({
    required this.name,
    required this.bytes,
    this.mimeType,
  });

  final String name;
  final Uint8List bytes;
  final String? mimeType;
}

class ProcessedMediaAsset {
  const ProcessedMediaAsset({
    required this.mediaId,
    required this.mimeType,
    required this.compressedBytes,
    required this.thumbnailBytes,
    required this.width,
    required this.height,
    required this.thumbnailWidth,
    required this.thumbnailHeight,
    required this.checksumSha256,
  });

  final String mediaId;
  final String mimeType;
  final Uint8List compressedBytes;
  final Uint8List thumbnailBytes;
  final int width;
  final int height;
  final int thumbnailWidth;
  final int thumbnailHeight;
  final String checksumSha256;
}

class StoredLocalMedia {
  const StoredLocalMedia({
    required this.id,
    required this.localPath,
    required this.thumbnailPath,
    required this.mimeType,
    required this.byteSize,
    required this.width,
    required this.height,
    required this.checksumSha256,
    required this.uploadState,
    this.itemId,
    this.remoteObjectKey,
  });

  final String id;
  final String? itemId;
  final String localPath;
  final String thumbnailPath;
  final String? remoteObjectKey;
  final String mimeType;
  final int byteSize;
  final int width;
  final int height;
  final String checksumSha256;
  final MediaUploadState uploadState;
}

class SignedUploadContract {
  const SignedUploadContract({
    required this.mediaId,
    required this.objectKey,
    required this.uploadUrl,
    required this.method,
    required this.headers,
    required this.expiresAt,
    required this.maxBytes,
  });

  final String mediaId;
  final String objectKey;
  final Uri uploadUrl;
  final String method;
  final Map<String, String> headers;
  final DateTime expiresAt;
  final int maxBytes;

  factory SignedUploadContract.fromJson(Map<String, dynamic> json) {
    return SignedUploadContract(
      mediaId: json['mediaId'] as String,
      objectKey: json['objectKey'] as String,
      uploadUrl: Uri.parse(json['uploadUrl'] as String),
      method: json['method'] as String,
      headers: Map<String, String>.from(json['headers'] as Map),
      expiresAt: DateTime.parse(json['expiresAt'] as String).toUtc(),
      maxBytes: (json['maxBytes'] as num).toInt(),
    );
  }
}
