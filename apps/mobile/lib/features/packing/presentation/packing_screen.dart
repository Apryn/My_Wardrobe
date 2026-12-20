import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/design_system/widgets/app_text_field.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';
import '../../wardrobe/domain/entities/wardrobe_entities.dart';

class PackingScreen extends ConsumerStatefulWidget {
  const PackingScreen({super.key});

  @override
  ConsumerState<PackingScreen> createState() => _PackingScreenState();
}

class _PackingScreenState extends ConsumerState<PackingScreen> {
  void _refresh() {
    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
  }

  Future<void> _openCreatePackingDialog(
    BuildContext context,
    List<ClothingItem> items,
    List<WardrobeLocation> locations,
  ) async {
    final nameCtrl = TextEditingController();
    final destCtrl = TextEditingController();
    final selectedIds = <String>{};
    String? modalError;

    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) => AlertDialog(
            backgroundColor: AppColors.surfaceElevated,
            title: const Text('Buat Packing List'),
            content: SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (modalError != null) ...[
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
                                modalError!,
                                style: AppTypography.caption
                                    .copyWith(color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    AppTextField(
                      controller: nameCtrl,
                      label: 'Nama Perjalanan *',
                      hintText: 'Pulang ke Rumah / Dinas',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: destCtrl,
                      label: 'Tujuan',
                      hintText: 'Rumah / Bandung',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text('Pilih Pakaian:', style: AppTypography.label),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final item in items)
                          FilterChip(
                            label: Text(item.name),
                            selected: selectedIds.contains(item.id),
                            onSelected: (sel) {
                              setModalState(() {
                                if (sel) {
                                  selectedIds.add(item.id);
                                } else {
                                  selectedIds.remove(item.id);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) {
                    setModalState(
                      () => modalError = 'Nama perjalanan wajib diisi',
                    );
                    return;
                  }
                  if (selectedIds.isEmpty) {
                    setModalState(
                      () => modalError = 'Pilih minimal satu pakaian',
                    );
                    return;
                  }
                  await ref.read(packingRepositoryProvider).createPackingList(
                        name: nameCtrl.text.trim(),
                        destination: destCtrl.text.trim().isEmpty
                            ? null
                            : destCtrl.text.trim(),
                        originLocationId:
                            locations.isNotEmpty ? locations.first.id : null,
                        clothingItemIds: selectedIds.toList(),
                      );
                  _refresh();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Buat'),
              ),
            ],
          ),
        ),
      );
    } finally {
      nameCtrl.dispose();
      destCtrl.dispose();
    }
  }

  Future<void> _openQuickTransferDialog(
    BuildContext context,
    List<ClothingItem> items,
    List<WardrobeLocation> locations,
  ) async {
    if (locations.length < 2 || items.isEmpty) return;
    final selectedIds = <String>{};
    String targetLocationId = locations.last.id;
    String? modalError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          title: const Text('Pindahkan Pakaian (Mess ↔ Rumah)'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (modalError != null) ...[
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
                              modalError!,
                              style: AppTypography.caption
                                  .copyWith(color: AppColors.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const Text('Tujuan:', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final loc in locations)
                        ChoiceChip(
                          label: Text(loc.name),
                          selected: targetLocationId == loc.id,
                          onSelected: (_) =>
                              setModalState(() => targetLocationId = loc.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Pilih Pakaian:', style: AppTypography.label),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final item in items)
                        FilterChip(
                          label: Text(item.name),
                          selected: selectedIds.contains(item.id),
                          onSelected: (sel) {
                            setModalState(() {
                              if (sel) {
                                selectedIds.add(item.id);
                              } else {
                                selectedIds.remove(item.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                if (selectedIds.isEmpty) {
                  setModalState(
                    () => modalError =
                        'Pilih minimal satu pakaian untuk dipindahkan',
                  );
                  return;
                }
                await ref.read(packingRepositoryProvider).transferClothing(
                      clothingItemIds: selectedIds.toList(),
                      toLocationId: targetLocationId,
                      reason: 'Pemindahan lokasi Mess ↔ Rumah',
                    );
                _refresh();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Pindahkan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listsAsync = ref.watch(packingListsProvider);
    final movementsAsync = ref.watch(clothingMovementsProvider);
    final items = ref.watch(wardrobeItemsProvider).valueOrNull ?? const [];
    final locations =
        ref.watch(wardrobeLocationsProvider).valueOrNull ?? const [];

    return ResponsiveShell(
      title: 'Packing & Perpindahan',
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final stackButtons =
                  MediaQuery.textScalerOf(context).scale(14) > 20 ||
                      constraints.maxWidth < 320;
              final newBtn = AppButton(
                label: 'Packing Baru',
                icon: Icons.luggage_rounded,
                expand: stackButtons,
                onPressed: () =>
                    _openCreatePackingDialog(context, items, locations),
              );
              final transferBtn = AppButton(
                label: 'Mess ↔ Rumah',
                icon: Icons.swap_horiz_rounded,
                variant: AppButtonVariant.secondary,
                expand: stackButtons,
                onPressed: () =>
                    _openQuickTransferDialog(context, items, locations),
              );
              if (stackButtons) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    newBtn,
                    const SizedBox(height: AppSpacing.xs),
                    transferBtn,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: newBtn),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: transferBtn),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: const Text('Daftar Packing', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.xs),
          listsAsync.when(
            loading: () => const AppLoadingView(),
            error: (e, _) =>
                AppErrorStateView(title: 'Gagal memuat packing', message: '$e'),
            data: (lists) {
              if (lists.isEmpty) {
                return const AppEmptyStateView(
                  icon: Icons.luggage_outlined,
                  title: 'Belum ada packing list',
                  description:
                      'Buat daftar barang perjalanan atau pindahkan pakaian antara Mess dan Rumah.',
                );
              }
              return Column(
                children: [
                  for (final list in lists) ...[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child:
                                    Text(list.name, style: AppTypography.title),
                              ),
                              Text(
                                '${list.packedCount}/${list.items.length} packed',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                          if (list.destination != null)
                            Text('Tujuan: ${list.destination}',
                                style: AppTypography.bodySecondary),
                          const SizedBox(height: AppSpacing.xs),
                          for (final entry in list.items)
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(entry.clothingItemName,
                                  style: AppTypography.body),
                              value: entry.isPacked,
                              onChanged: (v) async {
                                await ref
                                    .read(packingRepositoryProvider)
                                    .toggleItemPacked(
                                      packingListId: list.id,
                                      clothingItemId: entry.clothingItemId,
                                      isPacked: v ?? false,
                                    );
                                _refresh();
                              },
                            ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Kembalikan ke Asal',
                                  variant: AppButtonVariant.secondary,
                                  onPressed: () async {
                                    await ref
                                        .read(packingRepositoryProvider)
                                        .returnListItemsToOrigin(list.id);
                                    _refresh();
                                  },
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              IconButton(
                                tooltip: 'Hapus Packing List',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.textTertiary,
                                ),
                                onPressed: () async {
                                  await ref
                                      .read(packingRepositoryProvider)
                                      .deletePackingList(list.id);
                                  _refresh();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child:
                const Text('Riwayat Perpindahan', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.xs),
          movementsAsync.when(
            loading: () => const AppLoadingView(),
            error: (e, _) => Text('$e', style: AppTypography.bodySecondary),
            data: (movements) {
              if (movements.isEmpty) {
                return const AppCard(
                  child: Text(
                    'Belum ada riwayat perpindahan lokasi.',
                    style: AppTypography.bodySecondary,
                  ),
                );
              }
              return AppCard(
                child: Column(
                  children: [
                    for (final m in movements)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.accent,
                        ),
                        title:
                            Text(m.clothingItemName, style: AppTypography.body),
                        subtitle: Text(
                          '${m.fromLocationName ?? '-'} → ${m.toLocationName ?? '-'} · ${m.reason ?? ''}',
                          style: AppTypography.caption,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
