import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/design_system/widgets/app_text_field.dart';
import '../../../core/di/providers.dart';
import '../../wardrobe/domain/entities/wardrobe_entities.dart';
import '../data/drift_outfit_repository.dart';

class OutfitsScreen extends ConsumerStatefulWidget {
  const OutfitsScreen({super.key});

  @override
  ConsumerState<OutfitsScreen> createState() => _OutfitsScreenState();
}

class _OutfitsScreenState extends ConsumerState<OutfitsScreen> {
  bool _favoritesOnly = false;
  bool _showCalendar = false;

  void _refresh() {
    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
  }

  Future<void> _openCreateOutfitDialog(
    BuildContext context,
    List<ClothingItem> availableItems, {
    OutfitEntity? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final occasionCtrl = TextEditingController(text: existing?.occasion ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final selectedIds = <String>{...?existing?.clothingItemIds};
    String? modalError;

    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) => AlertDialog(
            backgroundColor: AppColors.surfaceElevated,
            title: Text(existing == null ? 'Buat Outfit Baru' : 'Edit Outfit'),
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
                      label: 'Nama Outfit *',
                      hintText: 'Contoh: Smart Casual Kantor',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: occasionCtrl,
                      label: 'Acara (Opsional)',
                      hintText: 'Kerja, Nongkrong, Meeting...',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      controller: notesCtrl,
                      label: 'Catatan',
                      hintText: 'Catatan kombinasi...',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text('Pilih Pakaian:', style: AppTypography.label),
                    const SizedBox(height: AppSpacing.xs),
                    if (availableItems.isEmpty)
                      const Text(
                        'Tambahkan pakaian terlebih dahulu di tab Tambah.',
                        style: AppTypography.bodySecondary,
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final item in availableItems)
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
                      () => modalError = 'Nama outfit wajib diisi',
                    );
                    return;
                  }
                  if (selectedIds.isEmpty) {
                    setModalState(
                      () => modalError = 'Pilih minimal satu pakaian',
                    );
                    return;
                  }
                  await ref.read(outfitRepositoryProvider).saveOutfit(
                        id: existing?.id,
                        name: nameCtrl.text.trim(),
                        occasion: occasionCtrl.text.trim().isEmpty
                            ? null
                            : occasionCtrl.text.trim(),
                        notes: notesCtrl.text.trim().isEmpty
                            ? null
                            : notesCtrl.text.trim(),
                        isFavorite: existing?.isFavorite ?? false,
                        clothingItemIds: selectedIds.toList(),
                      );
                  _refresh();
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      );
    } finally {
      nameCtrl.dispose();
      occasionCtrl.dispose();
      notesCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final outfitsAsync = ref.watch(outfitsProvider);
    final calendarAsync = ref.watch(outfitCalendarProvider);
    final items = ref.watch(wardrobeItemsProvider).valueOrNull ?? const [];

    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Koleksi'),
                      selected: !_showCalendar,
                      onSelected: (_) => setState(() => _showCalendar = false),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    ChoiceChip(
                      label: const Text('Kalender'),
                      selected: _showCalendar,
                      onSelected: (_) => setState(() => _showCalendar = true),
                    ),
                    if (!_showCalendar) ...[
                      const SizedBox(width: AppSpacing.xs),
                      FilterChip(
                        label: const Text('Favorit'),
                        selected: _favoritesOnly,
                        onSelected: (v) => setState(() => _favoritesOnly = v),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Buat Outfit',
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.accent,
              ),
              onPressed: () => _openCreateOutfitDialog(context, items),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: _showCalendar
              ? calendarAsync.when(
                  loading: () => const AppLoadingView(),
                  error: (e, _) => AppErrorStateView(
                    title: 'Gagal memuat kalender',
                    message: '$e',
                  ),
                  data: (logs) {
                    if (logs.isEmpty) {
                      return const AppEmptyStateView(
                        icon: Icons.calendar_month_outlined,
                        title: 'Belum ada riwayat pemakaian',
                        description:
                            'Tekan "Pakai Hari Ini" pada salah satu outfit untuk mencatat ke kalender.',
                      );
                    }
                    return ListView.separated(
                      itemCount: logs.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (_, idx) {
                        final log = logs[idx];
                        return AppCard(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.event_available_rounded,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(log.outfitName,
                                        style: AppTypography.title),
                                    Text(
                                      log.wornDate,
                                      style: AppTypography.bodySecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                )
              : outfitsAsync.when(
                  loading: () =>
                      const AppLoadingView(message: 'Memuat outfit...'),
                  error: (e, _) => AppErrorStateView(
                    title: 'Gagal memuat outfit',
                    message: '$e',
                  ),
                  data: (rawOutfits) {
                    final outfits = _favoritesOnly
                        ? rawOutfits.where((o) => o.isFavorite).toList()
                        : rawOutfits;
                    if (outfits.isEmpty) {
                      return AppEmptyStateView(
                        icon: Icons.style_outlined,
                        title: 'Belum ada outfit tersimpan',
                        description:
                            'Padukan beberapa pakaian menjadi kombinasi outfit favorit Anda.',
                        actionLabel: 'Buat Outfit',
                        onAction: () => _openCreateOutfitDialog(context, items),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      itemCount: outfits.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, idx) {
                        final outfit = outfits[idx];
                        return AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(outfit.name,
                                        style: AppTypography.title),
                                  ),
                                  Semantics(
                                    toggled: outfit.isFavorite,
                                    child: IconButton(
                                      tooltip: outfit.isFavorite
                                          ? 'Hapus dari favorit'
                                          : 'Tandai favorit',
                                      icon: Icon(
                                        outfit.isFavorite
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_border_rounded,
                                        color: outfit.isFavorite
                                            ? AppColors.danger
                                            : AppColors.textSecondary,
                                      ),
                                      onPressed: () async {
                                        await ref
                                            .read(outfitRepositoryProvider)
                                            .toggleFavorite(outfit.id);
                                        _refresh();
                                      },
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit Outfit',
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      color: AppColors.textSecondary,
                                    ),
                                    onPressed: () => _openCreateOutfitDialog(
                                      context,
                                      items,
                                      existing: outfit,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus Outfit',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.textTertiary,
                                    ),
                                    onPressed: () async {
                                      await ref
                                          .read(outfitRepositoryProvider)
                                          .deleteOutfit(outfit.id);
                                      _refresh();
                                    },
                                  ),
                                ],
                              ),
                              Text(
                                [
                                  if (outfit.occasion != null) outfit.occasion!,
                                  '${outfit.items.length} item',
                                  'Dipakai ${outfit.wearCount}x',
                                ].join(' · '),
                                style: AppTypography.bodySecondary,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: AppSpacing.xs,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  for (final item in outfit.items)
                                    Chip(label: Text(item.name)),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              AppButton(
                                label: 'Pakai Hari Ini',
                                icon: Icons.calendar_today_rounded,
                                variant: AppButtonVariant.secondary,
                                onPressed: () async {
                                  final today = DateTime.now()
                                      .toIso8601String()
                                      .substring(0, 10);
                                  await ref
                                      .read(outfitRepositoryProvider)
                                      .logWorn(
                                        outfitId: outfit.id,
                                        wornDate: today,
                                      );
                                  _refresh();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Tercatat di kalender ($today)',
                                        ),
                                      ),
                                    );
                                  }
                                },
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
