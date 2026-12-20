import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;

  static const _slides = [
    (
      Icons.checkroom_rounded,
      'Arsip Lemari Offline-First',
      'Catat seluruh pakaian di Mess dan Rumah lengkap dengan foto, kategori, warna, dan status. Tetap cepat tanpa internet.',
    ),
    (
      Icons.swap_horiz_rounded,
      'Packing & Perpindahan Rapi',
      'Buat daftar packing perjalanan dan pindahkan pakaian antar Mess dan Rumah dengan riwayat lokasi yang selalu konsisten.',
    ),
    (
      Icons.style_outlined,
      'AI Stylist & Avatar 3D Privat',
      'Rekomendasi outfit Gemini selalu berdasar koleksi nyata Anda, dengan kontrol privasi penuh dan persetujuan eksplisit.',
    ),
  ];

  Future<void> _finish() async {
    final repo = ref.read(accountRepositoryProvider);
    final prefs = await repo.getPreferences();
    await repo.savePreferences(prefs.copyWith(onboardingCompleted: true));
    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final (icon, title, description) = _slides[_step];
    final isLast = _step == _slides.length - 1;

    return ResponsiveShell(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 52, color: AppColors.accent),
                const SizedBox(height: AppSpacing.lg),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.headline,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySecondary,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Langkah ${_step + 1} dari ${_slides.length}',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: isLast ? 'Mulai Gunakan My Wardrobe' : 'Lanjut',
                  expand: true,
                  onPressed: () {
                    if (isLast) {
                      _finish();
                    } else {
                      setState(() => _step += 1);
                    }
                  },
                ),
                if (!isLast) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: 'Lewati',
                    variant: AppButtonVariant.ghost,
                    expand: true,
                    onPressed: _finish,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
