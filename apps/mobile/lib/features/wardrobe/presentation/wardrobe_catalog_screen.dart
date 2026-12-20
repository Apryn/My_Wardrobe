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
import '../domain/entities/wardrobe_entities.dart';
import 'home_dashboard_screen.dart';

class WardrobeCatalogScreen extends ConsumerWidget {
  const WardrobeCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(wardrobeFilterProvider);
    final itemsAsync = ref.watch(wardrobeItemsProvider);
    final locationsAsync = ref.watch(wardrobeLocationsProvider);
    final categoriesAsync = ref.watch(wardrobeCategoriesProvider);
    final colorsAsync = ref.watch(wardrobeColorsProvider);

    final locations = locationsAsync.valueOrNull ?? const <WardrobeLocation>[];
    final categories =
        categoriesAsync.valueOrNull ?? const <WardrobeCategory>[];
    final colors = colorsAsync.valueOrNull ?? const <WardrobeColor>[];

    final locMap = {for (final l in locations) l.id: l.name};
    final catMap = {for (final c in categories) c.id: c.name};
    final colMap = {for (final c in colors) c.id: c};

    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        // Search + Sort row
        Row(
          children: [
            Expanded(
              child: Semantics(
                label: 'Cari pakaian',
                textField: true,
                child: TextField(
                  onChanged: (value) {
                    ref.read(wardrobeFilterProvider.notifier).state =
                        filter.copyWith(searchQuery: value);
                  },
                  style: AppTypography.body,
                  decoration: const InputDecoration(
                    hintText: 'Cari nama, brand, atau catatan...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            PopupMenuButton<WardrobeSortOrder>(
              tooltip: 'Urutkan',
              icon: const Icon(Icons.sort_rounded, color: AppColors.accent),
              onSelected: (sort) {
                ref.read(wardrobeFilterProvider.notifier).state =
                    filter.copyWith(sortOrder: sort);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: WardrobeSortOrder.newest,
                  child: Text('Terbaru'),
                ),
                PopupMenuItem(
                  value: WardrobeSortOrder.oldest,
                  child: Text('Terlama'),
                ),
                PopupMenuItem(
                  value: WardrobeSortOrder.alphabetical,
                  child: Text('Alfabetis (A–Z)'),
                ),
              ],
            ),
            IconButton(
              tooltip: 'Kelola Lokasi, Kategori & Warna',
              icon: const Icon(Icons.tune_rounded, color: AppColors.accent),
              onPressed: () => context.push(AppRoutes.taxonomy),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),

        // Location & Status filter strip
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('Semua Lokasi'),
                selected: filter.locationId == null,
                onSelected: (_) {
                  ref.read(wardrobeFilterProvider.notifier).state =
                      filter.copyWith(locationId: () => null);
                },
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final loc in locations) ...[
                FilterChip(
                  label: Text(loc.name),
                  selected: filter.locationId == loc.id,
                  onSelected: (_) {
                    ref.read(wardrobeFilterProvider.notifier).state =
                        filter.copyWith(
                      locationId: () =>
                          filter.locationId == loc.id ? null : loc.id,
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              for (final st in ClothingStatus.values) ...[
                FilterChip(
                  label: Text(st.label),
                  selected: filter.status == st,
                  onSelected: (_) {
                    ref.read(wardrobeFilterProvider.notifier).state =
                        filter.copyWith(
                      status: () => filter.status == st ? null : st,
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),

        // Category & Color filter strip
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (filter.categoryId != null ||
                  filter.colorId != null ||
                  filter.locationId != null ||
                  filter.status != null ||
                  filter.searchQuery.isNotEmpty) ...[
                ActionChip(
                  label: const Text('Reset Filter'),
                  onPressed: () {
                    ref.read(wardrobeFilterProvider.notifier).state =
                        const WardrobeFilter();
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              for (final cat in categories) ...[
                FilterChip(
                  label: Text(cat.name),
                  selected: filter.categoryId == cat.id,
                  onSelected: (_) {
                    ref.read(wardrobeFilterProvider.notifier).state =
                        filter.copyWith(
                      categoryId: () =>
                          filter.categoryId == cat.id ? null : cat.id,
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              for (final col in colors) ...[
                FilterChip(
                  avatar: CircleAvatar(
                    backgroundColor: parseHexColor(col.hexCode),
                    radius: 7,
                  ),
                  label: Text(col.name),
                  selected: filter.colorId == col.id,
                  onSelected: (_) {
                    ref.read(wardrobeFilterProvider.notifier).state =
                        filter.copyWith(
                      colorId: () => filter.colorId == col.id ? null : col.id,
                    );
                  },
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Item List
        Expanded(
          child: itemsAsync.when(
            loading: () => const AppLoadingView(message: 'Memuat pakaian...'),
            error: (err, _) => AppErrorStateView(
              title: 'Gagal memuat lemari',
              message: err.toString(),
              onRetry: () => ref.invalidate(wardrobeItemsProvider),
            ),
            data: (items) {
              if (items.isEmpty) {
                return AppEmptyStateView(
                  icon: Icons.checkroom_outlined,
                  title: 'Tidak ada pakaian ditemukan',
                  description:
                      'Tambahkan pakaian baru atau ubah filter pencarian Anda.',
                  actionLabel: 'Tambah Pakaian',
                  onAction: () => context.go(AppRoutes.add),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final col = item.primaryColorId != null
                      ? colMap[item.primaryColorId]
                      : null;
                  return AppCard(
                    onTap: () =>
                        context.push('${AppRoutes.itemDetail}/${item.id}'),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: col != null
                                ? parseHexColor(col.hexCode)
                                    .withValues(alpha: 0.25)
                                : AppColors.surfaceElevated,
                            borderRadius: AppRadius.mdAll,
                            border: Border.all(
                              color: col != null
                                  ? parseHexColor(col.hexCode)
                                  : AppColors.border,
                            ),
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
                                  if (item.categoryId != null &&
                                      catMap[item.categoryId] != null)
                                    catMap[item.categoryId]!,
                                  if (col != null) col.name,
                                  if (item.locationId != null &&
                                      locMap[item.locationId] != null)
                                    locMap[item.locationId]!,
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
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
