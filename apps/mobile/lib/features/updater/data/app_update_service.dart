import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../domain/app_update_models.dart';
import 'android_apk_installer_channel.dart';

class AppUpdateException implements Exception {
  AppUpdateException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.installedVersion,
    required this.hasUpdate,
    this.release,
    this.infoMessage,
  });

  final InstalledAppVersion installedVersion;
  final bool hasUpdate;
  final AppReleaseInfo? release;
  final String? infoMessage;
}

class _DigestCaptureSink implements Sink<Digest> {
  Digest? digest;

  @override
  void add(Digest data) {
    digest = data;
  }

  @override
  void close() {}
}

class AppUpdateService {
  AppUpdateService({
    required this.platformGateway,
    required this.githubReleasesRepo,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final AppUpdaterPlatformGateway platformGateway;
  final String githubReleasesRepo;
  final http.Client _http;

  static const _trustedDownloadHosts = {
    'github.com',
    'api.github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
  };

  static bool isTrustedReleaseUrl(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    if (_trustedDownloadHosts.contains(host)) return true;
    return host.endsWith('.githubusercontent.com');
  }

  static String? extractSha256FromText(String? text) {
    if (text == null || text.isEmpty) return null;
    final match = RegExp(
      r'(?:sha-?256\s*[:=]\s*|\b)([a-fA-F0-9]{64})\b',
    ).firstMatch(text);
    return match?.group(1)?.toLowerCase();
  }

  Future<InstalledAppVersion> getInstalledVersion() {
    return platformGateway.getInstalledVersion();
  }

  Future<UpdateCheckResult> checkForUpdate() async {
    final installed = await platformGateway.getInstalledVersion();
    final endpoint = Uri.https(
      'api.github.com',
      '/repos/$githubReleasesRepo/releases/latest',
    );

    final response = await _http.get(
      endpoint,
      headers: const {
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'MyWardrobe-Android-Updater',
      },
    ).timeout(const Duration(seconds: 12));

    if (response.statusCode == 404) {
      return UpdateCheckResult(
        installedVersion: installed,
        hasUpdate: false,
        infoMessage: 'Belum ada rilis APK baru yang dipublikasikan.',
      );
    }

    if (response.statusCode != 200) {
      throw AppUpdateException(
        'Gagal memeriksa pembaruan (HTTP ${response.statusCode}).',
      );
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final tagName = (payload['tag_name'] as String?)?.trim() ?? '';
    final body = (payload['body'] as String?)?.trim() ?? '';
    final assetsRaw = payload['assets'];
    final assets = assetsRaw is List
        ? assetsRaw.whereType<Map<String, dynamic>>().toList()
        : const <Map<String, dynamic>>[];

    Map<String, dynamic>? apkAsset;
    for (final a in assets) {
      final name = (a['name'] as String?)?.toLowerCase() ?? '';
      if (name == 'app-prod-release.apk') {
        apkAsset = a;
        break;
      }
      if (apkAsset == null && name.endsWith('.apk')) {
        apkAsset = a;
      }
    }

    if (apkAsset == null) {
      return UpdateCheckResult(
        installedVersion: installed,
        hasUpdate: false,
        infoMessage: 'Rilis terbaru belum menyertakan berkas APK Android.',
      );
    }

    final downloadUrl = (apkAsset['browser_download_url'] as String?) ?? '';
    if (!isTrustedReleaseUrl(downloadUrl)) {
      throw AppUpdateException(
        'URL unduhan APK tidak berasal dari host HTTPS GitHub yang tepercaya.',
      );
    }

    String? expectedSha256 = extractSha256FromText(body);
    if (expectedSha256 == null) {
      for (final a in assets) {
        final name = (a['name'] as String?)?.toLowerCase() ?? '';
        if (name.endsWith('.sha256') || name.contains('sha256')) {
          final shaUrl = (a['browser_download_url'] as String?) ?? '';
          if (isTrustedReleaseUrl(shaUrl)) {
            try {
              final shaResp = await _http
                  .get(Uri.parse(shaUrl))
                  .timeout(const Duration(seconds: 8));
              if (shaResp.statusCode == 200) {
                expectedSha256 = extractSha256FromText(shaResp.body);
              }
            } catch (_) {
              // Fall back to release notes checksum if asset fetch fails
            }
          }
          break;
        }
      }
    }

    final parsedTag = parseAppVersionString(tagName);
    final buildMatch = RegExp(r'build\s*[:=#]?\s*(\d+)', caseSensitive: false)
        .firstMatch(body);
    final releaseBuildCode = parsedTag?.buildNumber ??
        (buildMatch != null ? int.tryParse(buildMatch.group(1)!) : null);

    final release = AppReleaseInfo(
      tagName: tagName,
      versionName: parsedTag?.normalizedName ??
          tagName.replaceFirst(RegExp(r'^[vV]'), ''),
      versionCode: releaseBuildCode,
      releaseNotes:
          body.isEmpty ? 'Pembaruan kualitas dan perbaikan bug.' : body,
      apkDownloadUrl: downloadUrl,
      apkFileName: (apkAsset['name'] as String?) ?? 'app-prod-release.apk',
      apkSizeBytes: (apkAsset['size'] as num?)?.toInt() ?? 0,
      expectedSha256: expectedSha256,
      publishedAt: payload['published_at'] is String
          ? DateTime.tryParse(payload['published_at'] as String)
          : null,
    );

    final newer = isReleaseNewerThanInstalled(installed, release);
    return UpdateCheckResult(
      installedVersion: installed,
      hasUpdate: newer,
      release: newer ? release : null,
      infoMessage: newer
          ? null
          : 'Aplikasi sudah menggunakan versi terbaru (${installed.displayLabel}).',
    );
  }

  Future<String> downloadAndVerifyApk(
    AppReleaseInfo release, {
    void Function(double progress)? onProgress,
  }) async {
    if (!isTrustedReleaseUrl(release.apkDownloadUrl)) {
      throw AppUpdateException(
        'URL unduhan APK ditolak karena tidak menggunakan HTTPS GitHub resmi.',
      );
    }

    final updatesDir = await platformGateway.getUpdatesCacheDirectory();
    final safeVersion =
        release.versionName.replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
    final targetPath = p.join(updatesDir.path, 'my-wardrobe-$safeVersion.apk');
    final targetFile = File(targetPath);

    // Clean stale APKs from previous update attempts
    if (updatesDir.existsSync()) {
      for (final entity in updatesDir.listSync()) {
        if (entity is File && entity.path.endsWith('.apk')) {
          try {
            entity.deleteSync();
          } catch (_) {}
        }
      }
    }

    final req = http.Request('GET', Uri.parse(release.apkDownloadUrl));
    req.headers['User-Agent'] = 'MyWardrobe-Android-Updater';

    final streamed = await _http.send(req).timeout(const Duration(seconds: 60));
    if (streamed.statusCode != 200) {
      throw AppUpdateException(
        'Gagal mengunduh APK pembaruan (HTTP ${streamed.statusCode}).',
      );
    }

    final totalBytes = streamed.contentLength ?? release.apkSizeBytes;
    var downloadedBytes = 0;

    final digestCapture = _DigestCaptureSink();
    final hashInput = sha256.startChunkedConversion(digestCapture);
    final fileSink = targetFile.openWrite();

    try {
      await for (final chunk in streamed.stream) {
        fileSink.add(chunk);
        hashInput.add(chunk);
        downloadedBytes += chunk.length;
        if (totalBytes > 0 && onProgress != null) {
          onProgress((downloadedBytes / totalBytes).clamp(0.0, 1.0));
        }
      }
      await fileSink.flush();
      await fileSink.close();
      hashInput.close();
    } catch (e) {
      await fileSink.close();
      if (targetFile.existsSync()) {
        try {
          targetFile.deleteSync();
        } catch (_) {}
      }
      rethrow;
    }

    final actualSha256 = digestCapture.digest?.toString().toLowerCase() ?? '';
    final expectedSha256 = release.expectedSha256?.toLowerCase();
    if (expectedSha256 != null && actualSha256 != expectedSha256) {
      if (targetFile.existsSync()) {
        targetFile.deleteSync();
      }
      throw AppUpdateException(
        'Verifikasi integritas SHA-256 gagal. Berkas unduhan dihapus demi keamanan.',
      );
    }

    return targetPath;
  }

  Future<ApkInstallResult> installApk(String filePath) {
    return platformGateway.installApk(filePath);
  }

  Future<void> openInstallPermissionSettings() {
    return platformGateway.openUnknownAppSourcesSettings();
  }
}
