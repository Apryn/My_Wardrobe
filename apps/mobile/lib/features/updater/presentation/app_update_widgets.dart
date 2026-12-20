import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/di/providers.dart';
import '../domain/app_update_models.dart';

class AppUpdateBanner extends ConsumerWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvironmentProvider);
    if (!env.enableInAppUpdater) return const SizedBox.shrink();

    final updateState = ref.watch(appUpdateControllerProvider);
    final release = updateState.availableRelease;
    if (release == null ||
        updateState.bannerDismissed ||
        (updateState.phase != AppUpdatePhase.available &&
            updateState.phase != AppUpdatePhase.downloading &&
            updateState.phase != AppUpdatePhase.needsInstallPermission)) {
      return const SizedBox.shrink();
    }

    final controller = ref.read(appUpdateControllerProvider.notifier);
    final isDownloading = updateState.phase == AppUpdatePhase.downloading;
    final needsPermission =
        updateState.phase == AppUpdatePhase.needsInstallPermission;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        elevated: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.system_update_rounded,
                  size: 20,
                  color: AppColors.accent,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Pembaruan ${release.displayLabel} Tersedia',
                          style: AppTypography.label,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        needsPermission
                            ? 'Aktifkan izin install dari aplikasi ini, lalu lanjutkan pemasangan.'
                            : 'Unduh & pasang langsung menimpa APK tanpa menghapus data lemari.',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup pemberitahuan pembaruan',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: controller.dismissBanner,
                ),
              ],
            ),
            if (isDownloading) ...[
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(
                value: updateState.downloadProgress > 0
                    ? updateState.downloadProgress
                    : null,
                semanticsLabel: 'Progres unduhan pembaruan',
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Mengunduh ${(updateState.downloadProgress * 100).round()}%...',
                style: AppTypography.caption,
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (needsPermission) ...[
                    AppButton(
                      label: 'Buka Izin Install',
                      variant: AppButtonVariant.secondary,
                      onPressed: controller.openInstallPermissionSettings,
                    ),
                    AppButton(
                      label: 'Lanjutkan Pasang',
                      onPressed: controller.retryInstallDownloadedApk,
                    ),
                  ] else
                    AppButton(
                      label: 'Unduh & Pasang',
                      icon: Icons.download_rounded,
                      onPressed: controller.downloadAndInstall,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppUpdateSectionCard extends ConsumerWidget {
  const AppUpdateSectionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(appEnvironmentProvider);
    if (!env.enableInAppUpdater) return const SizedBox.shrink();

    final updateState = ref.watch(appUpdateControllerProvider);
    final controller = ref.read(appUpdateControllerProvider.notifier);
    final release = updateState.availableRelease;

    final isChecking = updateState.phase == AppUpdatePhase.checking;
    final isDownloading = updateState.phase == AppUpdatePhase.downloading ||
        updateState.phase == AppUpdatePhase.verifying;
    final needsPermission =
        updateState.phase == AppUpdatePhase.needsInstallPermission;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: const Text(
              'Pembaruan Aplikasi (APK)',
              style: AppTypography.title,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Versi terpasang: ${updateState.installedVersion.displayLabel}',
            style: AppTypography.bodySecondary,
          ),
          if (updateState.statusMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    updateState.phase == AppUpdatePhase.upToDate ||
                            updateState.phase == AppUpdatePhase.readyToInstall
                        ? Icons.check_circle_outline_rounded
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: updateState.phase == AppUpdatePhase.upToDate ||
                            updateState.phase == AppUpdatePhase.readyToInstall
                        ? AppColors.success
                        : AppColors.accent,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      updateState.statusMessage!,
                      style: AppTypography.caption,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (updateState.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      updateState.errorMessage!,
                      style: AppTypography.caption
                          .copyWith(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (release != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Rilis tersedia: ${release.displayLabel}',
              style: AppTypography.label,
            ),
            if (release.apkSizeBytes > 0)
              Text(
                'Ukuran: ${(release.apkSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB · ${release.expectedSha256 != null ? 'SHA-256 Terverifikasi' : 'HTTPS GitHub'}',
                style: AppTypography.caption,
              ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              release.releaseNotes,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySecondary,
            ),
          ],
          if (isDownloading) ...[
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: updateState.phase == AppUpdatePhase.verifying
                  ? null
                  : (updateState.downloadProgress > 0
                      ? updateState.downloadProgress
                      : null),
              semanticsLabel: 'Progres unduhan pembaruan APK',
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              updateState.phase == AppUpdatePhase.verifying
                  ? 'Memverifikasi SHA-256...'
                  : 'Mengunduh ${(updateState.downloadProgress * 100).round()}%...',
              style: AppTypography.caption,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (needsPermission) ...[
            AppButton(
              label: 'Buka Izin Install Android',
              icon: Icons.settings_outlined,
              variant: AppButtonVariant.secondary,
              onPressed: controller.openInstallPermissionSettings,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Lanjutkan Pasang Update',
              icon: Icons.install_mobile_rounded,
              onPressed: controller.retryInstallDownloadedApk,
            ),
          ] else if (release != null) ...[
            AppButton(
              label: 'Unduh & Pasang ${release.displayLabel}',
              icon: Icons.download_rounded,
              isLoading: isDownloading,
              onPressed: isDownloading ? null : controller.downloadAndInstall,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Periksa Ulang',
              variant: AppButtonVariant.ghost,
              onPressed:
                  isDownloading ? null : () => controller.checkForUpdate(),
            ),
          ] else
            AppButton(
              label: 'Cek Pembaruan Aplikasi',
              icon: Icons.system_update_rounded,
              variant: AppButtonVariant.secondary,
              isLoading: isChecking,
              onPressed: isChecking ? null : () => controller.checkForUpdate(),
            ),
        ],
      ),
    );
  }
}
