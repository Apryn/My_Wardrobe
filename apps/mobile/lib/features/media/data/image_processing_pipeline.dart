import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/media_models.dart';

class ImageCompressionConfig {
  const ImageCompressionConfig({
    this.maxInputBytes = 10 * 1024 * 1024,
    this.maxDimension = 1600,
    this.thumbnailMaxDimension = 320,
    this.jpegQuality = 85,
    this.thumbnailJpegQuality = 80,
  });

  final int maxInputBytes;
  final int maxDimension;
  final int thumbnailMaxDimension;
  final int jpegQuality;
  final int thumbnailJpegQuality;
}

class ImageProcessingPipeline {
  ImageProcessingPipeline({
    this.config = const ImageCompressionConfig(),
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final ImageCompressionConfig config;
  final Uuid _uuid;

  static bool hasSupportedImageHeader(Uint8List bytes) {
    if (bytes.length < 12) return false;
    // JPEG: FF D8 FF
    final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    final isPng = bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A;
    // WebP: RIFF....WEBP
    final isWebp = bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50;

    return isJpeg || isPng || isWebp;
  }

  ProcessedMediaAsset validateAndProcess(
    PickedImageFile picked, {
    String? mediaId,
    double? cropAspectRatio,
  }) {
    final bytes = picked.bytes;
    if (bytes.isEmpty) {
      throw const MediaValidationFailure(
        'Selected image file is empty',
        code: 'EMPTY_IMAGE',
      );
    }
    if (bytes.length > config.maxInputBytes) {
      throw MediaValidationFailure(
        'Image exceeds maximum allowed size (${config.maxInputBytes} bytes)',
        code: 'IMAGE_TOO_LARGE',
      );
    }
    if (!hasSupportedImageHeader(bytes)) {
      throw const MediaValidationFailure(
        'Unsupported or invalid image file format (only JPEG, PNG, and WebP are accepted)',
        code: 'INVALID_IMAGE_FORMAT',
      );
    }

    final decoded = img.decodeImage(bytes);
    if (decoded == null || decoded.width <= 0 || decoded.height <= 0) {
      throw const MediaValidationFailure(
        'Unable to decode image data',
        code: 'CORRUPT_IMAGE',
      );
    }

    // Apply EXIF orientation so portrait/landscape photos always render upright.
    var oriented = img.bakeOrientation(decoded);
    if (cropAspectRatio != null && cropAspectRatio > 0) {
      oriented = _centerCrop(oriented, cropAspectRatio);
    }

    final normalized = _resizeToFit(oriented, config.maxDimension);
    final thumbnail = _resizeToFit(oriented, config.thumbnailMaxDimension);

    final compressedBytes = Uint8List.fromList(
      img.encodeJpg(normalized, quality: config.jpegQuality),
    );
    final thumbnailBytes = Uint8List.fromList(
      img.encodeJpg(thumbnail, quality: config.thumbnailJpegQuality),
    );
    final digest = sha256.convert(compressedBytes).toString();

    return ProcessedMediaAsset(
      mediaId: mediaId ?? _uuid.v4(),
      mimeType: 'image/jpeg',
      compressedBytes: compressedBytes,
      thumbnailBytes: thumbnailBytes,
      width: normalized.width,
      height: normalized.height,
      thumbnailWidth: thumbnail.width,
      thumbnailHeight: thumbnail.height,
      checksumSha256: digest,
    );
  }

  img.Image _resizeToFit(img.Image source, int maxEdge) {
    if (source.width <= maxEdge && source.height <= maxEdge) {
      return source;
    }
    if (source.width >= source.height) {
      return img.copyResize(
        source,
        width: maxEdge,
        interpolation: img.Interpolation.linear,
      );
    }
    return img.copyResize(
      source,
      height: maxEdge,
      interpolation: img.Interpolation.linear,
    );
  }

  img.Image _centerCrop(img.Image source, double aspectRatio) {
    final currentRatio = source.width / source.height;
    int cropWidth = source.width;
    int cropHeight = source.height;
    if (currentRatio > aspectRatio) {
      cropWidth = (source.height * aspectRatio).round();
    } else if (currentRatio < aspectRatio) {
      cropHeight = (source.width / aspectRatio).round();
    }
    final x = ((source.width - cropWidth) / 2).round();
    final y = ((source.height - cropHeight) / 2).round();
    return img.copyCrop(
      source,
      x: x,
      y: y,
      width: cropWidth.clamp(1, source.width),
      height: cropHeight.clamp(1, source.height),
    );
  }
}
