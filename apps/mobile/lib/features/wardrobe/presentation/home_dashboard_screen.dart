import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/di/providers.dart';
import '../../updater/presentation/app_update_widgets.dart';
import '../domain/entities/wardrobe_entities.dart';

Color parseHexColor(String hex) {
  final cleaned = hex.replaceFirst('#', '');
  final parsed = int.tryParse(cleaned, radix: 16);
  if (parsed == null) return AppColors.surfaceElevated;
  return Color(0xFF000000 | parsed);
}

class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref
            .read(appUpdateControllerProvider.notifier)
            .checkForUpdateSilentlyOnce();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashAsync = ref.watch(wardrobeDashboardProvider);
    final movementsAsync = ref.watch(clothingMovementsProvider);

    return dashAsync.when(
      loading: () =>
          const AppLoadingView(message: 'Memuat ringkasan lemari...'),
      error: (err, _) => AppErrorStateView(
        title: 'Gagal memuat dashboard',
        message: err.toString(),
        onRetry: () => ref.invalidate(wardrobeDashboardProvider),
      ),
      data: (dash) {
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          children: [
            const AppUpdateBanner(),
            // Primary KPI Strip: Total, Mess, Rumah, Kategori
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Total Pakaian',
                    value: '${dash.totalItems}',
                    icon: Icons.checkroom_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Kategori',
                    value: '${dash.categoryCount}',
                    icon: Icons.category_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Di Mess',
                    value: '${dash.messCount}',
                    icon: Icons.apartment_rounded,
                    onTap: () {
                      final mess = dash.locations.where(
                        (l) => l.name.toLowerCase() == 'mess',
                      );
                      if (mess.isNotEmpty) {
                        ref.read(wardrobeFilterProvider.notifier).state =
                            WardrobeFilter(locationId: mess.first.id);
                        context.go(AppRoutes.wardrobe);
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Di Rumah',
                    value: '${dash.rumahCount}',
                    icon: Icons.home_outlined,
                    onTap: () {
                      final rumah = dash.locations.where(
                        (l) => l.name.toLowerCase() == 'rumah',
                      );
                      if (rumah.isNotEmpty) {
                        ref.read(wardrobeFilterProvider.notifier).state =
                            WardrobeFilter(locationId: rumah.first.id);
                        context.go(AppRoutes.wardrobe);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Quick Feature Access (AI Stylist, 3D Avatar, Packing & Movement)
            Semantics(
              header: true,
              child: const Text('Studio & Alat', style: AppTypography.title),
            ),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  _QuickFeatureCard(
                    title: 'AI Stylist',
                    subtitle: 'Rekomendasi Gemini',
                    icon: Icons.style_outlined,
                    onTap: () => context.push(AppRoutes.aiStylist),
                  ),
                  _QuickFeatureCard(
                    title: 'Avatar 3D',
                    subtitle: 'Preview & Kustom',
                    icon: Icons.view_in_ar_rounded,
                    onTap: () => context.push(AppRoutes.avatar),
                  ),
                  _QuickFeatureCard(
                    title: 'Packing',
                    subtitle: 'Mess ↔ Rumah',
                    icon: Icons.luggage_rounded,
                    onTap: () => context.push(AppRoutes.packing),
                  ),
                ];
                final compact =
                    MediaQuery.textScalerOf(context).scale(14) > 20 ||
                        constraints.maxWidth < 320;
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        cards[i],
                        if (i < cards.length - 1)
                          const SizedBox(height: AppSpacing.xs),
                      ],
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: cards[1]),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: cards[2]),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),

            // Color Summary (Owned vs Unowned Catalog)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Ringkasan Warna',
                    style: AppTypography.title,
                  ),
                ),
                Text(
                  '${dash.ownedColors.length} dimiliki · ${dash.unownedColors.length} belum',
                  style: AppTypography.caption,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (dash.ownedColors.isEmpty)
                    const Text(
                      'Belum ada warna pakaian tercatat. Tambahkan pakaian untuk melihat distribusi warna.',
                      style: AppTypography.bodySecondary,
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final c in dash.ownedColors)
                          ActionChip(
                            backgroundColor: AppColors.surfaceElevated,
                            side: const BorderSide(color: AppColors.border),
                            avatar: CircleAvatar(
                              backgroundColor: parseHexColor(c.color.hexCode),
                              radius: 8,
                            ),
                            label: Text(
                              '${c.color.name} (${c.itemCount})',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            onPressed: () {
                              ref.read(wardrobeFilterProvider.notifier).state =
                                  WardrobeFilter(colorId: c.color.id);
                              context.go(AppRoutes.wardrobe);
                            },
                          ),
                      ],
                    ),
                  if (dash.unownedColors.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Warna katalog belum dimiliki:',
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final c in dash.unownedColors.take(8))
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: AppRadius.pillAll,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: parseHexColor(c.color.hexCode),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Text(c.color.name,
                                    style: AppTypography.caption),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Recently Added Clothing
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Terakhir Ditambahkan',
                    style: AppTypography.title,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.wardrobe),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (dash.recentItems.isEmpty)
              AppEmptyStateView(
                icon: Icons.checkroom_outlined,
                title: 'Lemari masih kosong',
                description:
                    'Mulai catat pakaian di Mess atau Rumah agar mudah dicari dan dipadukan.',
                actionLabel: 'Tambah Pakaian',
                onAction: () => context.go(AppRoutes.add),
              )
            else
              for (final item in dash.recentItems) ...[
                AppCard(
                  onTap: () =>
                      context.push('${AppRoutes.itemDetail}/${item.id}'),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: const Icon(
                          Icons.checkroom_rounded,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: AppTypography.title),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              [
                                if (item.brand != null) item.brand!,
                                item.status.label,
                              ].join(' · '),
                              style: AppTypography.bodySecondary,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textTertiary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],

            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: const Text(
                'Aktivitas Perpindahan Terbaru',
                style: AppTypography.title,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            movementsAsync.when(
              loading: () => const AppLoadingView(),
              error: (e, _) => Text('$e', style: AppTypography.bodySecondary),
              data: (movements) {
                if (movements.isEmpty) {
                  return const AppCard(
                    child: Text(
                      'Belum ada riwayat perpindahan pakaian antar Mess & Rumah.',
                      style: AppTypography.bodySecondary,
                    ),
                  );
                }
                return AppCard(
                  child: Column(
                    children: [
                      for (final m in movements.take(4))
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxs,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.swap_horiz_rounded,
                                size: 18,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  '${m.clothingItemName}: ${m.fromLocationName ?? '-'} → ${m.toLocationName ?? '-'}',
                                  style: AppTypography.bodySecondary,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.display),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _QuickFeatureCard extends StatelessWidget {
  const _QuickFeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.accent),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: AppTypography.label,
            softWrap: true,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: AppTypography.caption,
            softWrap: true,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
