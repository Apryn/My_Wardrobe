import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/design_system/widgets/app_text_field.dart';
import '../../../core/di/providers.dart';
import '../data/drift_account_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _refresh(WidgetRef ref) {
    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
  }

  Future<void> _showLegalDialog(
    BuildContext context,
    String title,
    String content,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content, style: AppTypography.bodySecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final phraseCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text('Hapus Akun & Seluruh Data?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tindakan ini menghapus seluruh pakaian, outfit, packing list, foto lokal privat, dan mencabut semua sesi aktif. Ketik DELETE MY ACCOUNT untuk konfirmasi.',
              style: AppTypography.bodySecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: phraseCtrl,
              label: 'Konfirmasi',
              hintText: 'DELETE MY ACCOUNT',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              if (phraseCtrl.text.trim() == 'DELETE MY ACCOUNT') {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(accountRepositoryProvider).deleteAllLocalUserData();
      await ref.read(authControllerProvider.notifier).signOut();
      _refresh(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Seluruh data lokal dan sesi akun telah dihapus.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final syncStatusAsync = ref.watch(syncStatusProvider);
    final prefsAsync = ref.watch(userPreferencesProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        // Account Identity Card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Akun & Autentikasi', style: AppTypography.title),
              const SizedBox(height: AppSpacing.xs),
              Text(
                authState.session?.user.displayName ??
                    authState.session?.user.email ??
                    'Mode Offline Lokal',
                style: AppTypography.body,
              ),
              if (authState.session?.user.email != null)
                Text(
                  authState.session!.user.email,
                  style: AppTypography.bodySecondary,
                ),
              const SizedBox(height: AppSpacing.md),
              if (authState.isAuthenticated)
                AppButton(
                  label: 'Keluar (Logout)',
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).signOut();
                  },
                )
              else
                AppButton(
                  label: 'Masuk dengan Google',
                  icon: Icons.login_rounded,
                  onPressed: () => context.push(AppRoutes.login),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Sync Card
        AppCard(
          child: syncStatusAsync.when(
            loading: () => const AppLoadingView(message: 'Memeriksa sync...'),
            error: (e, _) =>
                Text('Status sync: $e', style: AppTypography.bodySecondary),
            data: (status) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sinkronisasi Offline-First',
                    style: AppTypography.title),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Fase: ${status.phase.name} · Antrean Outbox: ${status.pendingCount} · Konflik: ${status.conflictCount}',
                  style: AppTypography.bodySecondary,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Sinkronkan Sekarang',
                  icon: Icons.sync_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    final result =
                        await ref.read(syncManagerProvider).synchronize();
                    _refresh(ref);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Sync selesai: ${result.phase.name}'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Preferences & Consent
        AppCard(
          child: prefsAsync.when(
            loading: () => const AppLoadingView(),
            error: (e, _) => Text('$e', style: AppTypography.bodySecondary),
            data: (prefs) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Preferensi, AI & Privasi',
                    style: AppTypography.title),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktifkan AI Stylist'),
                  value: prefs.aiEnabled,
                  onChanged: (v) async {
                    await ref
                        .read(accountRepositoryProvider)
                        .savePreferences(prefs.copyWith(aiEnabled: v));
                    _refresh(ref);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Izinkan Kirim Foto ke AI (Consent)'),
                  subtitle: const Text(
                    'Nonaktif secara default demi privasi.',
                    style: AppTypography.caption,
                  ),
                  value: prefs.aiSendPhotoConsent,
                  onChanged: (v) async {
                    await ref
                        .read(accountRepositoryProvider)
                        .savePreferences(prefs.copyWith(aiSendPhotoConsent: v));
                    _refresh(ref);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rekomendasi Berbasis Cuaca'),
                  value: prefs.aiWeatherEnabled,
                  onChanged: (v) async {
                    await ref
                        .read(accountRepositoryProvider)
                        .savePreferences(prefs.copyWith(aiWeatherEnabled: v));
                    _refresh(ref);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifikasi Pengingat'),
                  value: prefs.notificationsEnabled,
                  onChanged: (v) async {
                    await ref.read(accountRepositoryProvider).savePreferences(
                          prefs.copyWith(notificationsEnabled: v),
                        );
                    _refresh(ref);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Tools & Legal
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Manajemen Data & Legal', style: AppTypography.title),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Kelola Lokasi, Kategori & Warna',
                variant: AppButtonVariant.secondary,
                onPressed: () => context.push(AppRoutes.taxonomy),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: 'Ekspor Data (JSON)',
                variant: AppButtonVariant.secondary,
                onPressed: () async {
                  final json = await ref
                      .read(accountRepositoryProvider)
                      .exportLocalDataJson();
                  if (context.mounted) {
                    await _showLegalDialog(context, 'Ekspor Data JSON', json);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: 'Kebijakan Privasi',
                variant: AppButtonVariant.ghost,
                onPressed: () => _showLegalDialog(
                  context,
                  'Kebijakan Privasi',
                  DriftAccountRepository.privacyPolicyText,
                ),
              ),
              AppButton(
                label: 'Syarat & Ketentuan',
                variant: AppButtonVariant.ghost,
                onPressed: () => _showLegalDialog(
                  context,
                  'Syarat & Ketentuan',
                  DriftAccountRepository.termsOfServiceText,
                ),
              ),
              AppButton(
                label: 'Lihat Panduan Awal (Onboarding)',
                variant: AppButtonVariant.ghost,
                onPressed: () => context.push(AppRoutes.onboarding),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Hapus Akun & Seluruh Data',
                variant: AppButtonVariant.danger,
                onPressed: () => _confirmDeleteAccount(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
