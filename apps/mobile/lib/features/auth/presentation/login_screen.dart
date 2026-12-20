import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';
import '../domain/auth_models.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key, this.onContinueOffline});

  final VoidCallback? onContinueOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.status == AuthStatus.authenticating;

    return ResponsiveShell(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.checkroom_rounded,
                size: 44,
                color: AppColors.accent,
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: const Text(
                  'My Wardrobe',
                  textAlign: TextAlign.center,
                  style: AppTypography.display,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'A calm, offline-first archive for everything you wear.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySecondary,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (authState.errorMessage != null) ...[
                      Semantics(
                        liveRegion: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                authState.errorMessage!,
                                style: AppTypography.bodySecondary.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppButton(
                      label: 'Continue with Google',
                      icon: Icons.login_rounded,
                      expand: true,
                      isLoading: isLoading,
                      onPressed: () {
                        ref
                            .read(authControllerProvider.notifier)
                            .signInWithGoogle();
                      },
                    ),
                    if (onContinueOffline != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: 'Explore Offline Mode',
                        variant: AppButtonVariant.secondary,
                        expand: true,
                        onPressed: isLoading ? null : onContinueOffline,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
