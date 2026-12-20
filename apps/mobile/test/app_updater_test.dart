import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_wardrobe/core/config/app_environment.dart';
import 'package:my_wardrobe/core/design_system/theme/my_wardrobe_theme.dart';
import 'package:my_wardrobe/core/di/providers.dart';
import 'package:my_wardrobe/core/network/connectivity_service.dart';
import 'package:my_wardrobe/features/updater/data/android_apk_installer_channel.dart';
import 'package:my_wardrobe/features/updater/data/app_update_service.dart';
import 'package:my_wardrobe/features/updater/domain/app_update_models.dart';
import 'package:my_wardrobe/features/updater/presentation/app_update_controller.dart';
import 'package:my_wardrobe/features/updater/presentation/app_update_widgets.dart';

class _FakePlatformGateway implements AppUpdaterPlatformGateway {
  _FakePlatformGateway({
    required this.installed,
    required this.cacheDir,
    this.installResult = ApkInstallResult.started,
  });

  final InstalledAppVersion installed;
  final Directory cacheDir;
  ApkInstallResult installResult;
  final List<String> installedPaths = [];
  bool openedSettings = false;

  @override
  Future<InstalledAppVersion> getInstalledVersion() async => installed;

  @override
  Future<bool> canRequestPackageInstalls() async =>
      installResult != ApkInstallResult.needsPermission;

  @override
  Future<void> openUnknownAppSourcesSettings() async {
    openedSettings = true;
  }

  @override
  Future<ApkInstallResult> installApk(String filePath) async {
    installedPaths.add(filePath);
    return installResult;
  }

  @override
  Future<Directory> getUpdatesCacheDirectory() async => cacheDir;
}

class _FakeConnectivity implements ConnectivityService {
  _FakeConnectivity(this.online);
  final bool online;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChanged => Stream.value(online);
}

void main() {
  group('In-App APK Direct Updater', () {
    test('compares semantic versions and build numbers accurately', () {
      const installed =
          InstalledAppVersion(versionName: '0.1.0', versionCode: 1);

      expect(
        isReleaseNewerThanInstalled(
          installed,
          const AppReleaseInfo(
            tagName: 'v0.2.0',
            versionName: '0.2.0',
            versionCode: 2,
            releaseNotes: 'Update',
            apkDownloadUrl: 'https://github.com/Apryn/My_Wardrobe/app.apk',
            apkFileName: 'app-prod-release.apk',
            apkSizeBytes: 1024,
          ),
        ),
        isTrue,
      );

      expect(
        isReleaseNewerThanInstalled(
          installed,
          const AppReleaseInfo(
            tagName: 'v0.1.0+2',
            versionName: '0.1.0',
            versionCode: 2,
            releaseNotes: 'Hotfix build',
            apkDownloadUrl: 'https://github.com/Apryn/My_Wardrobe/app.apk',
            apkFileName: 'app-prod-release.apk',
            apkSizeBytes: 1024,
          ),
        ),
        isTrue,
      );

      expect(
        isReleaseNewerThanInstalled(
          installed,
          const AppReleaseInfo(
            tagName: 'v0.1.0',
            versionName: '0.1.0',
            versionCode: 1,
            releaseNotes: 'Same',
            apkDownloadUrl: 'https://github.com/Apryn/My_Wardrobe/app.apk',
            apkFileName: 'app-prod-release.apk',
            apkSizeBytes: 1024,
          ),
        ),
        isFalse,
      );
    });

    test('enforces strict HTTPS GitHub allowlist on download URLs', () {
      expect(
        AppUpdateService.isTrustedReleaseUrl(
          'https://github.com/Apryn/My_Wardrobe/releases/download/v0.2.0/app-prod-release.apk',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isTrustedReleaseUrl(
          'https://objects.githubusercontent.com/github-production-release-asset/app.apk',
        ),
        isTrue,
      );
      expect(
        AppUpdateService.isTrustedReleaseUrl(
          'http://github.com/Apryn/My_Wardrobe/releases/download/v0.2.0/app.apk',
        ),
        isFalse,
      );
      expect(
        AppUpdateService.isTrustedReleaseUrl(
          'https://evil.example.com/malicious.apk',
        ),
        isFalse,
      );
    });

    test(
        'downloads APK, verifies SHA-256, and deletes tampered file on checksum mismatch',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('mw_updater_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final fakeApkBytes = utf8.encode('PK-fake-signed-apk-payload-v0.2.0');
      final validSha = sha256.convert(fakeApkBytes).toString();
      final badSha = 'f' * 64;

      final client = MockClient.streaming((request, _) async {
        if (request.url.host == 'api.github.com') {
          final body = jsonEncode({
            'tag_name': 'v0.2.0',
            'body': 'Perbaikan keamanan\nBuild: 2\nSHA256: $validSha',
            'assets': [
              {
                'name': 'app-prod-release.apk',
                'size': fakeApkBytes.length,
                'browser_download_url':
                    'https://github.com/Apryn/My_Wardrobe/releases/download/v0.2.0/app-prod-release.apk',
              },
            ],
          });
          return http.StreamedResponse(
            Stream.value(utf8.encode(body)),
            200,
          );
        }
        return http.StreamedResponse(
          Stream.value(fakeApkBytes),
          200,
          contentLength: fakeApkBytes.length,
        );
      });

      final gateway = _FakePlatformGateway(
        installed:
            const InstalledAppVersion(versionName: '0.1.0', versionCode: 1),
        cacheDir: tempDir,
      );
      final service = AppUpdateService(
        platformGateway: gateway,
        githubReleasesRepo: 'Apryn/My_Wardrobe',
        httpClient: client,
      );

      final check = await service.checkForUpdate();
      expect(check.hasUpdate, isTrue);
      expect(check.release?.versionName, '0.2.0');
      expect(check.release?.versionCode, 2);
      expect(check.release?.expectedSha256, validSha);

      // Valid SHA-256 succeeds and persists APK in updates cache dir
      final apkPath = await service.downloadAndVerifyApk(check.release!);
      expect(File(apkPath).existsSync(), isTrue);
      final installRes = await service.installApk(apkPath);
      expect(installRes, ApkInstallResult.started);
      expect(gateway.installedPaths, [apkPath]);

      // Tampered SHA-256 fails closed and deletes the downloaded file
      final tamperedRelease = AppReleaseInfo(
        tagName: 'v0.2.0',
        versionName: '0.2.0',
        versionCode: 2,
        releaseNotes: 'Tampered',
        apkDownloadUrl: check.release!.apkDownloadUrl,
        apkFileName: 'app-prod-release.apk',
        apkSizeBytes: fakeApkBytes.length,
        expectedSha256: badSha,
      );
      await expectLater(
        () => service.downloadAndVerifyApk(tamperedRelease),
        throwsA(isA<AppUpdateException>()),
      );
      expect(File(apkPath).existsSync(), isFalse);
    });

    testWidgets(
        'AppUpdateSectionCard and AppUpdateBanner render states cleanly and respect Play Store kill-switch',
        (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('mw_updater_ui_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final fakeApkBytes = utf8.encode('PK-fake-apk-ui-test');
      final validSha = sha256.convert(fakeApkBytes).toString();
      final client = MockClient.streaming((request, _) async {
        if (request.url.host == 'api.github.com') {
          return http.StreamedResponse(
            Stream.value(
              utf8.encode(
                jsonEncode({
                  'tag_name': 'v0.2.0',
                  'body': 'Performa lebih cepat\nBuild: 2\nSHA256: $validSha',
                  'assets': [
                    {
                      'name': 'app-prod-release.apk',
                      'size': fakeApkBytes.length,
                      'browser_download_url':
                          'https://github.com/Apryn/My_Wardrobe/releases/download/v0.2.0/app-prod-release.apk',
                    },
                  ],
                }),
              ),
            ),
            200,
          );
        }
        return http.StreamedResponse(
          Stream.value(fakeApkBytes),
          200,
          contentLength: fakeApkBytes.length,
        );
      });

      final gateway = _FakePlatformGateway(
        installed:
            const InstalledAppVersion(versionName: '0.1.0', versionCode: 1),
        cacheDir: tempDir,
        installResult: ApkInstallResult.needsPermission,
      );
      final service = AppUpdateService(
        platformGateway: gateway,
        githubReleasesRepo: 'Apryn/My_Wardrobe',
        httpClient: client,
      );

      final controller = AppUpdateController(
        service: service,
        connectivity: _FakeConnectivity(true),
        enabled: true,
      );

      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appEnvironmentProvider.overrideWithValue(
                const AppEnvironmentConfig(
                  environment: AppEnvironment.production,
                  apiBaseUrl: 'https://api.example.com',
                  googleServerClientId: '',
                  googleIosClientId: '',
                  enableInAppUpdater: true,
                ),
              ),
              appUpdateControllerProvider.overrideWith((ref) => controller),
            ],
            child: MaterialApp(
              theme: MyWardrobeTheme.dark,
              home: Scaffold(
                body: ListView(
                  children: const [
                    AppUpdateBanner(),
                    AppUpdateSectionCard(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cek Pembaruan Aplikasi'), findsOneWidget);
        await tester.tap(find.text('Cek Pembaruan Aplikasi'));
        await tester.pumpAndSettle();

        expect(find.textContaining('v0.2.0 (build 2)'), findsWidgets);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Download triggers permission prompt state when Android install permission is not granted yet
        expect(find.text('Unduh & Pasang v0.2.0 (build 2)'), findsOneWidget);
        await tester.runAsync(() => controller.downloadAndInstall());
        await tester.pumpAndSettle();
        expect(find.text('Buka Izin Install Android'), findsOneWidget);
        expect(find.text('Lanjutkan Pasang Update'), findsOneWidget);

        // Play Store build (enableInAppUpdater: false) hides updater UI completely
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              appEnvironmentProvider.overrideWithValue(
                const AppEnvironmentConfig(
                  environment: AppEnvironment.production,
                  apiBaseUrl: 'https://api.example.com',
                  googleServerClientId: '',
                  googleIosClientId: '',
                  enableInAppUpdater: false,
                ),
              ),
            ],
            child: MaterialApp(
              theme: MyWardrobeTheme.dark,
              home: const Scaffold(
                body: Column(
                  children: [
                    AppUpdateBanner(),
                    AppUpdateSectionCard(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pembaruan Aplikasi (APK)'), findsNothing);
      } finally {
        handle.dispose();
      }
    });
  });
}
