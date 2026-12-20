import 'package:material_ui/material_ui.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

enum AppButtonVariant { primary, secondary, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground, BorderSide border) =
        switch (variant) {
      AppButtonVariant.primary => (
          AppColors.accent,
          AppColors.accentOn,
          BorderSide.none,
        ),
      AppButtonVariant.secondary => (
          AppColors.surfaceElevated,
          AppColors.textPrimary,
          const BorderSide(color: AppColors.border),
        ),
      AppButtonVariant.ghost => (
          Colors.transparent,
          AppColors.textPrimary,
          BorderSide.none,
        ),
      AppButtonVariant.danger => (
          AppColors.danger,
          AppColors.dangerOn,
          BorderSide.none,
        ),
    };

    final isDisabled = isLoading || onPressed == null;
    final effectiveForeground =
        isDisabled ? AppColors.textSecondary : foreground;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: 'Memuat',
              valueColor: AlwaysStoppedAnimation<Color>(effectiveForeground),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: 18, color: effectiveForeground),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            softWrap: true,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(color: effectiveForeground),
          ),
        ),
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: AppSizes.buttonHeight,
        minWidth: expand ? double.infinity : AppSizes.minTouchTarget,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: AppColors.accentMuted,
          disabledForegroundColor: AppColors.textSecondary,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          minimumSize:
              const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: border,
          ),
        ),
        child: child,
      ),
    );
  }
}
