import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/design_system/widgets/photo_lightbox_viewer.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';
import '../../media/domain/media_models.dart';
import '../domain/entities/wardrobe_entities.dart';

class ClothingDetailScreen extends ConsumerWidget {
  const ClothingDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(wardrobeRefreshTickProvider);
    final locations =
        ref.watch(wardrobeLocationsProvider).valueOrNull ?? const [];
    final categories =
        ref.watch(wardrobeCategoriesProvider).valueOrNull ?? const [];
    final colors = ref.watch(wardrobeColorsProvider).valueOrNull ?? const [];

    return ResponsiveShell(
      title: 'Detail Pakaian',
      body: FutureBuilder<(ClothingItem?, List<StoredLocalMedia>)>(
        future: Future.wait([
          ref.read(wardrobeRepositoryProvider).getClothingItem(itemId),
          ref.read(localMediaManagerProvider).listMediaForItem(itemId),
        ]).then(
          (res) => (res[0] as ClothingItem?, res[1] as List<StoredLocalMedia>),
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingView(message: 'Memuat detail...');
          }
          final data = snapshot.data;
          final item = data?.$1;
          final photos = data?.$2 ?? const <StoredLocalMedia>[];

          if (item == null) {
            return AppErrorStateView(
              title: 'Pakaian tidak ditemukan',
              message: 'Data mungkin sudah dihapus.',
              retryLabel: 'Kembali',
              onRetry: () => context.pop(),
            );
          }

          final locName = locations
                  .where((l) => l.id == item.locationId)
                  .map((l) => l.name)
                  .firstOrNull ??
              'Tanpa lokasi';
          final catName = categories
                  .where((c) => c.id == item.categoryId)
                  .map((c) => c.name)
                  .firstOrNull ??
              'Lainnya';
          final colName = colors
                  .where((c) => c.id == item.primaryColorId)
                  .map((c) => c.name)
                  .firstOrNull ??
              'Belum dipilih';

          final photoPaths = photos.map((p) => p.localPath).toList();

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              if (photos.isNotEmpty) ...[
                SizedBox(
                  height: 240,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final media = photos[index];
                      final file = File(media.localPath);
                      return Semantics(
                        button: true,
                        excludeSemantics: true,
                        label:
                            'Buka foto ${index + 1} dari ${photos.length} untuk ${item.name}',
                        child: Material(
                          color: AppColors.surfaceElevated,
                          borderRadius: AppRadius.lgAll,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => PhotoLightboxViewer.open(
                              context,
                              imagePaths: photoPaths,
                              initialIndex: index,
                              title: item.name,
                            ),
                            child: Stack(
                              children: [
                                SizedBox(
                                  width: photos.length == 1 ? 320 : 220,
                                  height: 240,
                                  child: file.existsSync()
                                      ? Image.file(file, fit: BoxFit.cover)
                                      : const Center(
                                          child: Icon(
                                            Icons.checkroom_rounded,
                                            size: 48,
                                            color: AppColors.textTertiary,
                                          ),
                                        ),
                                ),
                                Positioned(
                                  right: AppSpacing.xs,
                                  bottom: AppSpacing.xs,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.scrim,
                                      borderRadius: AppRadius.smAll,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.zoom_in_rounded,
                                          size: 14,
                                          color: AppColors.textPrimary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Zoom',
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(item.name, style: AppTypography.headline),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$catName · $colName · $locName',
                      style: AppTypography.bodySecondary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Chip(label: Text('Status: ${item.status.label}')),
                        if (item.brand != null)
                          Chip(label: Text('Brand: ${item.brand}')),
                        if (item.size != null)
                          Chip(label: Text('Ukuran: ${item.size}')),
                        Chip(label: Text('Dipakai: ${item.wearCount}x')),
                      ],
                    ),
                    if (item.notes != null && item.notes!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(item.notes!, style: AppTypography.body),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Quick Location Transfer (Mess <-> Rumah or any location)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Pindahkan Lokasi',
                        style: AppTypography.title,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final loc in locations)
                          if (loc.id != item.locationId)
                            AppButton(
                              label: 'Pindah ke ${loc.name}',
                              icon: Icons.swap_horiz_rounded,
                              variant: AppButtonVariant.secondary,
                              onPressed: () async {
                                await ref
                                    .read(packingRepositoryProvider)
                                    .transferClothing(
                                  clothingItemIds: [item.id],
                                  toLocationId: loc.id,
                                  reason: 'Dipindahkan ke ${loc.name}',
                                );
                                ref
                                    .read(wardrobeRefreshTickProvider.notifier)
                                    .state += 1;
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Dipindahkan ke ${loc.name}',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              AppButton(
                label: 'Edit Pakaian',
                icon: Icons.edit_outlined,
                expand: true,
                onPressed: () =>
                    context.push('${AppRoutes.editItem}/${item.id}'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Hapus Pakaian',
                icon: Icons.delete_outline_rounded,
                variant: AppButtonVariant.danger,
                expand: true,
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.surfaceElevated,
                      title: const Text('Hapus Pakaian?'),
                      content: Text(
                        'Pakaian "${item.name}" akan dihapus dari lemari aktif.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Hapus'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await ref
                        .read(wardrobeRepositoryProvider)
                        .softDeleteClothingItem(item.id);
                    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
                    if (context.mounted) context.pop();
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
