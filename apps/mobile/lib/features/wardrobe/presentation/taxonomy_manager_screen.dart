import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_text_field.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';
import '../domain/entities/wardrobe_entities.dart';
import 'home_dashboard_screen.dart';

class TaxonomyManagerScreen extends ConsumerStatefulWidget {
  const TaxonomyManagerScreen({super.key});

  @override
  ConsumerState<TaxonomyManagerScreen> createState() =>
      _TaxonomyManagerScreenState();
}

class _TaxonomyManagerScreenState extends ConsumerState<TaxonomyManagerScreen> {
  final _locCtrl = TextEditingController();
  final _catCtrl = TextEditingController();
  final _colNameCtrl = TextEditingController();
  final _colHexCtrl = TextEditingController(text: '#475569');
  String? _locError;
  String? _catError;
  String? _colError;

  @override
  void dispose() {
    _locCtrl.dispose();
    _catCtrl.dispose();
    _colNameCtrl.dispose();
    _colHexCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
  }

  @override
  Widget build(BuildContext context) {
    final locations =
        ref.watch(wardrobeLocationsProvider).valueOrNull ?? const [];
    final categories =
        ref.watch(wardrobeCategoriesProvider).valueOrNull ?? const [];
    final colors = ref.watch(wardrobeColorsProvider).valueOrNull ?? const [];
    final repo = ref.read(wardrobeRepositoryProvider);

    return ResponsiveShell(
      title: 'Kelola Lokasi, Kategori & Warna',
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Lokasi Penyimpanan',
                    style: AppTypography.title,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final loc in locations)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(loc.name, style: AppTypography.body),
                    trailing: IconButton(
                      tooltip: 'Hapus lokasi ${loc.name}',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.textTertiary,
                      ),
                      onPressed: () async {
                        await repo.deleteLocation(loc.id);
                        _refresh();
                      },
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                AppTextField(
                  controller: _locCtrl,
                  label: 'Tambah Lokasi Baru',
                  hintText: 'Contoh: Kantor / Apartemen',
                  errorText: _locError,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: 'Tambah Lokasi',
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    if (_locCtrl.text.trim().isEmpty) {
                      setState(() => _locError = 'Nama lokasi wajib diisi');
                      return;
                    }
                    setState(() => _locError = null);
                    await repo.upsertLocation(
                      WardrobeLocation(
                        id: const Uuid().v4(),
                        name: _locCtrl.text.trim(),
                        sortOrder: locations.length,
                      ),
                    );
                    _locCtrl.clear();
                    _refresh();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Kategori Pakaian',
                    style: AppTypography.title,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final cat in categories)
                      InputChip(
                        label: Text(cat.name),
                        onDeleted: () async {
                          await repo.deleteCategory(cat.id);
                          _refresh();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _catCtrl,
                  label: 'Tambah Kategori Baru',
                  hintText: 'Contoh: Blazer / Batik',
                  errorText: _catError,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: 'Tambah Kategori',
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    if (_catCtrl.text.trim().isEmpty) {
                      setState(() => _catError = 'Nama kategori wajib diisi');
                      return;
                    }
                    setState(() => _catError = null);
                    await repo.upsertCategory(
                      WardrobeCategory(
                        id: const Uuid().v4(),
                        name: _catCtrl.text.trim(),
                        sortOrder: categories.length,
                      ),
                    );
                    _catCtrl.clear();
                    _refresh();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text(
                    'Katalog Warna',
                    style: AppTypography.title,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final col in colors)
                      InputChip(
                        avatar: CircleAvatar(
                          backgroundColor: parseHexColor(col.hexCode),
                          radius: 8,
                        ),
                        label: Text(col.name),
                        onDeleted: () async {
                          await repo.deleteColor(col.id);
                          _refresh();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stackFields =
                        MediaQuery.textScalerOf(context).scale(14) > 20 ||
                            constraints.maxWidth < 320;
                    final nameField = AppTextField(
                      controller: _colNameCtrl,
                      label: 'Nama Warna',
                      hintText: 'Sage / Slate',
                    );
                    final hexField = AppTextField(
                      controller: _colHexCtrl,
                      label: 'Hex (#RRGGBB)',
                      hintText: '#475569',
                      errorText: _colError,
                    );
                    if (stackFields) {
                      return Column(
                        children: [
                          nameField,
                          const SizedBox(height: AppSpacing.xs),
                          hexField,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: nameField),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: hexField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: 'Tambah Warna',
                  variant: AppButtonVariant.secondary,
                  onPressed: () async {
                    final name = _colNameCtrl.text.trim();
                    final hex = _colHexCtrl.text.trim();
                    if (name.isEmpty ||
                        !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) {
                      setState(
                        () => _colError =
                            'Isi nama warna dan kode hex #RRGGBB yang valid',
                      );
                      return;
                    }
                    setState(() => _colError = null);
                    await repo.upsertColor(
                      WardrobeColor(
                        id: const Uuid().v4(),
                        name: name,
                        hexCode: hex.toUpperCase(),
                        sortOrder: colors.length,
                      ),
                    );
                    _colNameCtrl.clear();
                    _refresh();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
