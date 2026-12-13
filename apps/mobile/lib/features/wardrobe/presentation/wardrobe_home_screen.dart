import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/di/providers.dart';

class WardrobeHomeScreen extends ConsumerWidget {
  const WardrobeHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(wardrobeItemsProvider);

    return itemsAsync.when(
      loading: () => const AppLoadingView(message: 'Loading your archive...'),
      error: (err, _) => AppErrorStateView(
        title: 'Unable to load wardrobe',
        message: err.toString(),
        onRetry: () => ref.invalidate(wardrobeItemsProvider),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const AppEmptyStateView(
            icon: Icons.checkroom_outlined,
            title: 'Your wardrobe is ready',
            description:
                'Offline storage, media pipelines, and sync foundations are active. Garment capture arrives in Sprint 1.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final item = items[index];
            return AppCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.checkroom_rounded,
                    color: AppColors.accent,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: AppTypography.title),
                        if (item.brand != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(item.brand!, style: AppTypography.bodySecondary),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class SyncSettingsScreen extends ConsumerWidget {
  const SyncSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final syncStatusAsync = ref.watch(syncStatusProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Account', style: AppTypography.title),
              const SizedBox(height: AppSpacing.xs),
              Text(
                authState.session?.user.email ?? 'Offline local mode',
                style: AppTypography.bodySecondary,
              ),
              const SizedBox(height: AppSpacing.md),
              if (authState.isAuthenticated)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () {
                      ref.read(authControllerProvider.notifier).signOut();
                    },
                    child: const Text('Sign out'),
                  ),
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Sign in with Google'),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: syncStatusAsync.when(
            loading: () =>
                const AppLoadingView(message: 'Checking sync state...'),
            error: (err, _) => Text(
              'Sync status unavailable: $err',
              style: AppTypography.bodySecondary,
            ),
            data: (status) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Synchronization', style: AppTypography.title),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Phase: ${status.phase.name} • Pending: ${status.pendingCount} • Conflicts: ${status.conflictCount}',
                  style: AppTypography.bodySecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
