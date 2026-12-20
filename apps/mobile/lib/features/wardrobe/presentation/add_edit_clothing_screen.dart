import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_radius.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_text_field.dart';
import '../../../core/di/providers.dart';
import '../../media/domain/media_models.dart';
import '../domain/entities/wardrobe_entities.dart';
import 'home_dashboard_screen.dart';

class AddEditClothingScreen extends ConsumerStatefulWidget {
  const AddEditClothingScreen({super.key, this.existingItemId});

  final String? existingItemId;

  @override
  ConsumerState<AddEditClothingScreen> createState() =>
      _AddEditClothingScreenState();
}

class _AddEditClothingScreenState extends ConsumerState<AddEditClothingScreen> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _categoryId;
  String? _locationId;
  String? _colorId;
  ClothingStatus _status = ClothingStatus.available;
  double? _cropRatio = 1.0;
  final List<StoredLocalMedia> _attachedMedia = [];
  bool _isSaving = false;
  String? _errorText;
  String? _itemId;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _itemId = widget.existingItemId ?? const Uuid().v4();
    if (widget.existingItemId != null) {
      _loadExisting(widget.existingItemId!);
    }
  }

  Future<void> _loadExisting(String id) async {
    final repo = ref.read(wardrobeRepositoryProvider);
    final media = ref.read(localMediaManagerProvider);
    final item = await repo.getClothingItem(id);
    final photos = await media.listMediaForItem(id);
    if (!mounted || item == null) return;
    setState(() {
      _nameCtrl.text = item.name;
      _brandCtrl.text = item.brand ?? '';
      _sizeCtrl.text = item.size ?? '';
      _notesCtrl.text = item.notes ?? '';
      _categoryId = item.categoryId;
      _locationId = item.locationId;
      _colorId = item.primaryColorId;
      _status = item.status;
      _attachedMedia
        ..clear()
        ..addAll(photos);
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _sizeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(MediaPickSource source) async {
    setState(() => _errorText = null);
    try {
      final stored = await ref.read(localMediaManagerProvider).pickAndStore(
            source: source,
            itemId: _itemId,
            cropAspectRatio: _cropRatio,
          );
      if (stored != null && mounted) {
        setState(() => _attachedMedia.add(stored));
      }
    } catch (err) {
      if (mounted) {
        setState(() => _errorText = 'Gagal memproses foto: $err');
      }
    }
  }

  Future<void> _pickMultiplePhotos() async {
    setState(() => _errorText = null);
    try {
      final stored =
          await ref.read(localMediaManagerProvider).pickMultipleAndStore(
                itemId: _itemId,
                cropAspectRatio: _cropRatio,
              );
      if (stored.isNotEmpty && mounted) {
        setState(() => _attachedMedia.addAll(stored));
      }
    } catch (err) {
      if (mounted) {
        setState(() => _errorText = 'Gagal memproses foto: $err');
      }
    }
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Nama pakaian wajib diisi');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      final repo = ref.read(wardrobeRepositoryProvider);
      await repo.saveClothingItem(
        ClothingItem(
          id: _itemId!,
          name: name,
          brand: _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim(),
          size: _sizeCtrl.text.trim().isEmpty ? null : _sizeCtrl.text.trim(),
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          categoryId: _categoryId,
          locationId: _locationId,
          primaryColorId: _colorId,
          primaryMediaId:
              _attachedMedia.isNotEmpty ? _attachedMedia.first.id : null,
          status: _status,
        ),
      );

      ref.read(wardrobeRefreshTickProvider.notifier).state += 1;

      if (!mounted) return;
      if (widget.existingItemId != null) {
        context.pop();
      } else {
        _nameCtrl.clear();
        _brandCtrl.clear();
        _sizeCtrl.clear();
        _notesCtrl.clear();
        setState(() {
          _itemId = const Uuid().v4();
          _attachedMedia.clear();
          _isSaving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pakaian tersimpan (offline-first)')),
        );
        context.go(AppRoutes.wardrobe);
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorText = 'Gagal menyimpan pakaian: $err';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locations =
        ref.watch(wardrobeLocationsProvider).valueOrNull ?? const [];
    final categories =
        ref.watch(wardrobeCategoriesProvider).valueOrNull ?? const [];
    final colors = ref.watch(wardrobeColorsProvider).valueOrNull ?? const [];

    if (!_loaded && widget.existingItemId == null) {
      _locationId ??= locations.isNotEmpty ? locations.first.id : null;
      _categoryId ??= categories.isNotEmpty ? categories.first.id : null;
      _colorId ??= colors.isNotEmpty ? colors.first.id : null;
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      children: [
        if (_errorText != null) ...[
          Semantics(
            liveRegion: true,
            child: AppCard(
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
                      _errorText!,
                      style: AppTypography.bodySecondary
                          .copyWith(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Photo Picker + Crop + Multi-Photo Preview
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: const Text('Foto Pakaian', style: AppTypography.title),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Validasi format, orientasi EXIF, crop, kompresi, & penyimpanan offline otomatis.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('Crop 1:1'),
                    selected: _cropRatio == 1.0,
                    onSelected: (_) => setState(() => _cropRatio = 1.0),
                  ),
                  ChoiceChip(
                    label: const Text('Crop 4:5'),
                    selected: _cropRatio == 0.8,
                    onSelected: (_) => setState(() => _cropRatio = 0.8),
                  ),
                  ChoiceChip(
                    label: const Text('Asli'),
                    selected: _cropRatio == null,
                    onSelected: (_) => setState(() => _cropRatio = null),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stackButtons =
                      MediaQuery.textScalerOf(context).scale(14) > 20 ||
                          constraints.maxWidth < 320;
                  final cameraBtn = AppButton(
                    label: 'Kamera',
                    icon: Icons.photo_camera_outlined,
                    variant: AppButtonVariant.secondary,
                    expand: stackButtons,
                    onPressed: () => _pickPhoto(MediaPickSource.camera),
                  );
                  final galleryBtn = AppButton(
                    label: 'Galeri (Multi)',
                    icon: Icons.photo_library_outlined,
                    variant: AppButtonVariant.secondary,
                    expand: stackButtons,
                    onPressed: _pickMultiplePhotos,
                  );
                  if (stackButtons) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        cameraBtn,
                        const SizedBox(height: AppSpacing.xs),
                        galleryBtn,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: cameraBtn),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(child: galleryBtn),
                    ],
                  );
                },
              ),
              if (_attachedMedia.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _attachedMedia.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (_, idx) {
                      final m = _attachedMedia[idx];
                      final file = File(m.thumbnailPath);
                      return ClipRRect(
                        borderRadius: AppRadius.mdAll,
                        child: file.existsSync()
                            ? Image.file(
                                file,
                                width: 84,
                                height: 84,
                                fit: BoxFit.cover,
                                semanticLabel: 'Foto pakaian ${idx + 1}',
                              )
                            : Semantics(
                                label: 'Foto pakaian ${idx + 1} tidak tersedia',
                                child: Container(
                                  width: 84,
                                  height: 84,
                                  color: AppColors.surfaceElevated,
                                  child: const Icon(Icons.image_outlined),
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        AppTextField(
          controller: _nameCtrl,
          label: 'Nama Pakaian *',
          hintText: 'Contoh: Kaos Heavyweight Hitam',
          errorText:
              _errorText == 'Nama pakaian wajib diisi' ? _errorText : null,
        ),
        const SizedBox(height: AppSpacing.md),

        // Location Picker
        const Text('Lokasi Penyimpanan', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final loc in locations)
              ChoiceChip(
                label: Text(loc.name),
                selected: _locationId == loc.id,
                onSelected: (_) => setState(() => _locationId = loc.id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Category Picker
        const Text('Kategori', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final cat in categories)
              ChoiceChip(
                label: Text(cat.name),
                selected: _categoryId == cat.id,
                onSelected: (_) => setState(() => _categoryId = cat.id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Color Picker
        const Text('Warna', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final col in colors)
              ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: parseHexColor(col.hexCode),
                  radius: 7,
                ),
                label: Text(col.name),
                selected: _colorId == col.id,
                onSelected: (_) => setState(() => _colorId = col.id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Status
        const Text('Status Pakaian', style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final st in ClothingStatus.values)
              ChoiceChip(
                label: Text(st.label),
                selected: _status == st,
                onSelected: (_) => setState(() => _status = st),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        LayoutBuilder(
          builder: (context, constraints) {
            final stackFields =
                MediaQuery.textScalerOf(context).scale(14) > 20 ||
                    constraints.maxWidth < 320;
            final brandField = AppTextField(
              controller: _brandCtrl,
              label: 'Brand (Opsional)',
              hintText: 'Uniqlo, COS...',
            );
            final sizeField = AppTextField(
              controller: _sizeCtrl,
              label: 'Ukuran (Opsional)',
              hintText: 'M, L, 42...',
            );
            if (stackFields) {
              return Column(
                children: [
                  brandField,
                  const SizedBox(height: AppSpacing.sm),
                  sizeField,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: brandField),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: sizeField),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),

        AppTextField(
          controller: _notesCtrl,
          label: 'Catatan',
          hintText: 'Bahan, perawatan, atau kombinasi favorit...',
        ),
        const SizedBox(height: AppSpacing.lg),

        AppButton(
          label: widget.existingItemId != null
              ? 'Simpan Perubahan'
              : 'Simpan Pakaian',
          icon: Icons.check_rounded,
          expand: true,
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
    );
  }
}
