import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/connectivity_service.dart';
import '../data/android_apk_installer_channel.dart';
import '../data/app_update_service.dart';
import '../domain/app_update_models.dart';

class AppUpdateController extends StateNotifier<AppUpdateState> {
  AppUpdateController({
    required AppUpdateService service,
    required ConnectivityService connectivity,
    required bool enabled,
  })  : _service = service,
        _connectivity = connectivity,
        _enabled = enabled,
        super(const AppUpdateState()) {
    _initVersion();
  }

  final AppUpdateService _service;
  final ConnectivityService _connectivity;
  final bool _enabled;
  bool _autoChecked = false;

  Future<void> _initVersion() async {
    final installed = await _service.getInstalledVersion();
    if (mounted) {
      state = state.copyWith(installedVersion: installed);
    }
  }

  Future<void> checkForUpdateSilentlyOnce() async {
    if (!_enabled || _autoChecked) return;
    _autoChecked = true;
    await checkForUpdate(silent: true);
  }

  Future<void> checkForUpdate({bool silent = false}) async {
    if (!_enabled) return;
    final online = await _connectivity.isOnline();
    if (!online) {
      if (!silent && mounted) {
        state = state.copyWith(
          phase: AppUpdatePhase.error,
          errorMessage: () =>
              'Perlu koneksi internet untuk memeriksa pembaruan aplikasi.',
        );
      }
      return;
    }

    if (!silent && mounted) {
      state = state.copyWith(
        phase: AppUpdatePhase.checking,
        errorMessage: () => null,
        statusMessage: () => 'Memeriksa rilis terbaru...',
      );
    }

    try {
      final result = await _service.checkForUpdate();
      if (!mounted) return;
      if (result.hasUpdate && result.release != null) {
        state = state.copyWith(
          phase: AppUpdatePhase.available,
          installedVersion: result.installedVersion,
          availableRelease: () => result.release,
          statusMessage: () =>
              'Versi baru ${result.release!.displayLabel} tersedia.',
          errorMessage: () => null,
          bannerDismissed: false,
        );
      } else {
        state = state.copyWith(
          phase: AppUpdatePhase.upToDate,
          installedVersion: result.installedVersion,
          availableRelease: () => null,
          statusMessage: () =>
              result.infoMessage ?? 'Aplikasi sudah versi terbaru.',
          errorMessage: () => null,
        );
      }
    } catch (err) {
      if (!silent && mounted) {
        state = state.copyWith(
          phase: AppUpdatePhase.error,
          errorMessage: () => err.toString(),
        );
      }
    }
  }

  Future<void> downloadAndInstall() async {
    final release = state.availableRelease;
    if (!_enabled || release == null) return;

    state = state.copyWith(
      phase: AppUpdatePhase.downloading,
      downloadProgress: 0.0,
      statusMessage: () => 'Mengunduh ${release.displayLabel}...',
      errorMessage: () => null,
    );

    try {
      final apkPath = await _service.downloadAndVerifyApk(
        release,
        onProgress: (progress) {
          if (mounted) {
            state = state.copyWith(downloadProgress: progress);
          }
        },
      );
      if (!mounted) return;

      state = state.copyWith(
        phase: AppUpdatePhase.verifying,
        downloadProgress: 1.0,
        downloadedApkPath: () => apkPath,
        statusMessage: () =>
            'Integritas SHA-256 terverifikasi. Membuka installer...',
      );

      await _triggerInstall(apkPath);
    } catch (err) {
      if (mounted) {
        state = state.copyWith(
          phase: AppUpdatePhase.error,
          errorMessage: () => err.toString(),
        );
      }
    }
  }

  Future<void> retryInstallDownloadedApk() async {
    final apkPath = state.downloadedApkPath;
    if (apkPath == null) {
      await downloadAndInstall();
      return;
    }
    await _triggerInstall(apkPath);
  }

  Future<void> _triggerInstall(String apkPath) async {
    try {
      final res = await _service.installApk(apkPath);
      if (!mounted) return;
      switch (res) {
        case ApkInstallResult.started:
          state = state.copyWith(
            phase: AppUpdatePhase.readyToInstall,
            statusMessage: () =>
                'Installer Android dibuka. Konfirmasi pemasangan untuk memperbarui aplikasi tanpa menghapus data.',
            errorMessage: () => null,
          );
        case ApkInstallResult.needsPermission:
          state = state.copyWith(
            phase: AppUpdatePhase.needsInstallPermission,
            statusMessage: () =>
                'Aktifkan izin "Install aplikasi tidak dikenal" untuk My Wardrobe, lalu tekan Lanjutkan Pasang.',
            errorMessage: () => null,
          );
        case ApkInstallResult.unsupportedPlatform:
          state = state.copyWith(
            phase: AppUpdatePhase.error,
            errorMessage: () =>
                'Pemasangan APK langsung hanya didukung pada perangkat Android.',
          );
      }
    } catch (err) {
      if (mounted) {
        state = state.copyWith(
          phase: AppUpdatePhase.error,
          errorMessage: () => 'Gagal membuka installer: $err',
        );
      }
    }
  }

  Future<void> openInstallPermissionSettings() async {
    await _service.openInstallPermissionSettings();
  }

  void dismissBanner() {
    state = state.copyWith(bannerDismissed: true);
  }
}
