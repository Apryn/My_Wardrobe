import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';
import '../../media/domain/media_models.dart';
import '../../wardrobe/presentation/home_dashboard_screen.dart';
import '../data/drift_avatar_repository.dart';

class AvatarStudioScreen extends ConsumerStatefulWidget {
  const AvatarStudioScreen({super.key});

  @override
  ConsumerState<AvatarStudioScreen> createState() => _AvatarStudioScreenState();
}

class _AvatarStudioScreenState extends ConsumerState<AvatarStudioScreen>
    with SingleTickerProviderStateMixin {
  double _rotationYaw = 0.4;
  late final AnimationController _idleCtrl;
  String _previewOutfitHex = '#2B2B35';

  static const _skinTones = [
    ('#F3D7C1', 'Cerah', false),
    ('#D8B49A', 'Kuning Langsat', false),
    ('#B58362', 'Sawo Matang', false),
    ('#8A5A3B', 'Gelap', true),
    ('#5C3A24', 'Sangat Gelap', true),
  ];

  static const _presets = [
    ('minimal_neutral_01', 'Studio Neutral'),
    ('minimal_athletic_02', 'Studio Tailored'),
    ('minimal_relaxed_03', 'Studio Relaxed'),
  ];

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _idleCtrl.stop();
    } else if (!_idleCtrl.isAnimating) {
      _idleCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
  }

  Future<void> _updateAvatar(AvatarProfileEntity next) async {
    await ref.read(avatarRepositoryProvider).saveProfile(next);
    _refresh();
  }

  Future<void> _startPhotoDerivedConsentFlow(
    BuildContext context,
    AvatarProfileEntity current,
  ) async {
    final consented = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        title: const Text('Persetujuan Eksplisit Avatar Foto'),
        content: const Text(
          'Foto Anda akan disimpan di direktori privat aplikasi dengan masa retensi 30 hari hanya untuk referensi tampilan avatar. Anda dapat menghapus foto dan data turunan kapan saja. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tolak'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Setuju & Pilih Foto'),
          ),
        ],
      ),
    );
    if (consented != true) return;

    final stored = await ref
        .read(localMediaManagerProvider)
        .pickAndStore(source: MediaPickSource.gallery);
    if (stored == null) return;

    await _updateAvatar(
      AvatarProfileEntity(
        id: current.id,
        mode: 'photo_derived',
        presetId: current.presetId,
        modelAssetPath: current.modelAssetPath,
        skinToneHex: current.skinToneHex,
        hairStyle: current.hairStyle,
        hairColorHex: current.hairColorHex,
        heightCm: current.heightCm,
        weightKg: current.weightKg,
        photoMediaId: stored.id,
        photoConsentGranted: true,
        photoConsentAt: DateTime.now().toUtc(),
        retentionDays: current.retentionDays,
        animationEnabled: current.animationEnabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avatarAsync = ref.watch(avatarProfileProvider);
    final colors = ref.watch(wardrobeColorsProvider).valueOrNull ?? const [];

    return ResponsiveShell(
      title: 'Avatar 3D Studio',
      body: avatarAsync.when(
        loading: () => const AppLoadingView(message: 'Memuat Avatar 3D...'),
        error: (e, _) =>
            AppErrorStateView(title: 'Gagal memuat avatar', message: '$e'),
        data: (avatar) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            children: [
              // Interactive 3D Viewport (drag horizontally to rotate 360 deg)
              AppCard(
                elevated: true,
                child: Column(
                  children: [
                    Semantics(
                      label: 'Pratinjau Avatar 3D',
                      hint:
                          'Geser horizontal atau gunakan tombol putar untuk memutar avatar 360 derajat',
                      child: GestureDetector(
                        onHorizontalDragUpdate: (details) {
                          setState(() {
                            _rotationYaw += details.delta.dx * 0.015;
                          });
                        },
                        child: SizedBox(
                          height: 240,
                          width: double.infinity,
                          child: AnimatedBuilder(
                            animation: _idleCtrl,
                            builder: (_, __) {
                              final reduceMotion =
                                  MediaQuery.disableAnimationsOf(context);
                              final bob = avatar.animationEnabled &&
                                      !reduceMotion
                                  ? math.sin(_idleCtrl.value * math.pi * 2) *
                                      3.0
                                  : 0.0;
                              return CustomPaint(
                                painter: _Minimal3DAvatarPainter(
                                  yaw: _rotationYaw,
                                  verticalOffset: bob,
                                  skinColor: parseHexColor(avatar.skinToneHex),
                                  outfitColor: parseHexColor(_previewOutfitHex),
                                  heightScale: avatar.heightCm / 170.0,
                                  widthScale: (avatar.weightKg / 65.0)
                                      .clamp(0.75, 1.35),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.xs,
                      children: [
                        IconButton(
                          tooltip: 'Putar avatar ke kiri',
                          icon: const Icon(Icons.rotate_left_rounded),
                          onPressed: () => setState(() => _rotationYaw -= 0.5),
                        ),
                        IconButton(
                          tooltip: 'Reset sudut avatar',
                          icon: const Icon(Icons.center_focus_strong_outlined),
                          onPressed: () => setState(() => _rotationYaw = 0.4),
                        ),
                        IconButton(
                          tooltip: 'Putar avatar ke kanan',
                          icon: const Icon(Icons.rotate_right_rounded),
                          onPressed: () => setState(() => _rotationYaw += 0.5),
                        ),
                      ],
                    ),
                    Text(
                      'Geser atau tekan tombol putar untuk 360° · Asset: ${avatar.modelAssetPath}',
                      style: AppTypography.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Prominent visual-estimate disclaimer
              const AppCard(
                child: Text(
                  AvatarProfileEntity.visualEstimateDisclaimer,
                  style: AppTypography.caption,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Preset selector + Outfit color preview
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Preset & Kustomisasi',
                        style: AppTypography.title,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final (id, label) in _presets)
                          ChoiceChip(
                            label: Text(label),
                            selected: avatar.presetId == id,
                            onSelected: (_) => _updateAvatar(
                              AvatarProfileEntity(
                                id: avatar.id,
                                mode: avatar.mode,
                                presetId: id,
                                skinToneHex: avatar.skinToneHex,
                                hairStyle: avatar.hairStyle,
                                hairColorHex: avatar.hairColorHex,
                                heightCm: avatar.heightCm,
                                weightKg: avatar.weightKg,
                                photoMediaId: avatar.photoMediaId,
                                photoConsentGranted: avatar.photoConsentGranted,
                                animationEnabled: avatar.animationEnabled,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text('Warna Kulit', style: AppTypography.label),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final (hex, label, isDark) in _skinTones)
                          Semantics(
                            button: true,
                            selected: avatar.skinToneHex == hex,
                            label: 'Warna kulit $label',
                            excludeSemantics: true,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => _updateAvatar(
                                AvatarProfileEntity(
                                  id: avatar.id,
                                  mode: avatar.mode,
                                  presetId: avatar.presetId,
                                  skinToneHex: hex,
                                  hairStyle: avatar.hairStyle,
                                  hairColorHex: avatar.hairColorHex,
                                  heightCm: avatar.heightCm,
                                  weightKg: avatar.weightKg,
                                  photoMediaId: avatar.photoMediaId,
                                  photoConsentGranted:
                                      avatar.photoConsentGranted,
                                  animationEnabled: avatar.animationEnabled,
                                ),
                              ),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: parseHexColor(hex),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: avatar.skinToneHex == hex
                                        ? AppColors.accent
                                        : AppColors.inputBorder,
                                    width: avatar.skinToneHex == hex ? 3 : 1,
                                  ),
                                ),
                                child: avatar.skinToneHex == hex
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 22,
                                        color: isDark
                                            ? AppColors.textPrimary
                                            : AppColors.accentOn,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Estimasi Tinggi: ${avatar.heightCm} cm',
                        style: AppTypography.label),
                    Semantics(
                      label: 'Estimasi Tinggi Badan',
                      child: Slider(
                        min: 140,
                        max: 210,
                        value: avatar.heightCm.toDouble().clamp(140, 210),
                        semanticFormatterCallback: (v) => '${v.round()} cm',
                        onChanged: (v) => _updateAvatar(
                          AvatarProfileEntity(
                            id: avatar.id,
                            mode: avatar.mode,
                            presetId: avatar.presetId,
                            skinToneHex: avatar.skinToneHex,
                            hairStyle: avatar.hairStyle,
                            hairColorHex: avatar.hairColorHex,
                            heightCm: v.round(),
                            weightKg: avatar.weightKg,
                            photoMediaId: avatar.photoMediaId,
                            photoConsentGranted: avatar.photoConsentGranted,
                            animationEnabled: avatar.animationEnabled,
                          ),
                        ),
                      ),
                    ),
                    Text('Estimasi Berat: ${avatar.weightKg} kg',
                        style: AppTypography.label),
                    Semantics(
                      label: 'Estimasi Berat Badan',
                      child: Slider(
                        min: 40,
                        max: 140,
                        value: avatar.weightKg.toDouble().clamp(40, 140),
                        semanticFormatterCallback: (v) => '${v.round()} kg',
                        onChanged: (v) => _updateAvatar(
                          AvatarProfileEntity(
                            id: avatar.id,
                            mode: avatar.mode,
                            presetId: avatar.presetId,
                            skinToneHex: avatar.skinToneHex,
                            hairStyle: avatar.hairStyle,
                            hairColorHex: avatar.hairColorHex,
                            heightCm: avatar.heightCm,
                            weightKg: v.round(),
                            photoMediaId: avatar.photoMediaId,
                            photoConsentGranted: avatar.photoConsentGranted,
                            animationEnabled: avatar.animationEnabled,
                          ),
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Animasi Ringan'),
                      value: avatar.animationEnabled,
                      onChanged: (v) => _updateAvatar(
                        AvatarProfileEntity(
                          id: avatar.id,
                          mode: avatar.mode,
                          presetId: avatar.presetId,
                          skinToneHex: avatar.skinToneHex,
                          hairStyle: avatar.hairStyle,
                          hairColorHex: avatar.hairColorHex,
                          heightCm: avatar.heightCm,
                          weightKg: avatar.weightKg,
                          photoMediaId: avatar.photoMediaId,
                          photoConsentGranted: avatar.photoConsentGranted,
                          animationEnabled: v,
                        ),
                      ),
                    ),
                    if (colors.isNotEmpty) ...[
                      const Text('Simulasi Warna Outfit',
                          style: AppTypography.label),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: [
                          for (final c in colors.take(8))
                            ChoiceChip(
                              avatar: CircleAvatar(
                                backgroundColor: parseHexColor(c.hexCode),
                                radius: 7,
                              ),
                              label: Text(c.name),
                              selected: _previewOutfitHex == c.hexCode,
                              onSelected: (_) =>
                                  setState(() => _previewOutfitHex = c.hexCode),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Photo-derived Avatar Consent & Delete Workflow
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Avatar Berbasis Foto (Opsional)',
                        style: AppTypography.title,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      avatar.mode == 'photo_derived'
                          ? 'Aktif (Persetujuan diberikan · Retensi ${avatar.retentionDays} hari)'
                          : 'Belum diaktifkan. Memerlukan persetujuan eksplisit.',
                      style: AppTypography.bodySecondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: 'Pilih Foto dengan Persetujuan',
                      variant: AppButtonVariant.secondary,
                      expand: true,
                      onPressed: () =>
                          _startPhotoDerivedConsentFlow(context, avatar),
                    ),
                    if (avatar.mode == 'photo_derived' ||
                        avatar.photoMediaId != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      AppButton(
                        label: 'Hapus Data Foto Avatar',
                        variant: AppButtonVariant.danger,
                        expand: true,
                        onPressed: () async {
                          final mediaId = avatar.photoMediaId;
                          await ref
                              .read(avatarRepositoryProvider)
                              .deletePhotoDerivedData();
                          if (mediaId != null) {
                            await ref
                                .read(localMediaManagerProvider)
                                .deleteLocalMedia(mediaId);
                          }
                          _refresh();
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Minimal3DAvatarPainter extends CustomPainter {
  _Minimal3DAvatarPainter({
    required this.yaw,
    required this.verticalOffset,
    required this.skinColor,
    required this.outfitColor,
    required this.heightScale,
    required this.widthScale,
  });

  final double yaw;
  final double verticalOffset;
  final Color skinColor;
  final Color outfitColor;
  final double heightScale;
  final double widthScale;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.88 + verticalOffset;
    final cosY = math.cos(yaw);
    final torsoWidth =
        (42 * widthScale * (0.65 + 0.35 * cosY.abs())).clamp(24.0, 68.0);
    final scaleH = heightScale.clamp(0.82, 1.18);

    // Subtle ground turntable ring
    final ringPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: 130, height: 24),
      ringPaint,
    );

    final legPaint = Paint()..color = AppColors.surfaceSubtle;
    final torsoPaint = Paint()..color = outfitColor;
    final skinPaint = Paint()..color = skinColor;
    final outlinePaint = Paint()
      ..color = AppColors.borderFocused.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Legs
    final legHeight = 76 * scaleH;
    final legSpread = 12 * (0.5 + 0.5 * cosY.abs());
    final leftLeg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - legSpread - 9, cy - legHeight, 16, legHeight),
      const Radius.circular(8),
    );
    final rightLeg = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx + legSpread - 7, cy - legHeight, 16, legHeight),
      const Radius.circular(8),
    );
    canvas.drawRRect(leftLeg, legPaint);
    canvas.drawRRect(rightLeg, legPaint);
    canvas.drawRRect(leftLeg, outlinePaint);
    canvas.drawRRect(rightLeg, outlinePaint);

    // Torso (tinted by selected outfit color)
    final torsoHeight = 64 * scaleH;
    final torsoTop = cy - legHeight - torsoHeight + 6;
    final torso = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, torsoTop + torsoHeight / 2),
        width: torsoWidth,
        height: torsoHeight,
      ),
      const Radius.circular(14),
    );
    canvas.drawRRect(torso, torsoPaint);
    canvas.drawRRect(torso, outlinePaint);

    // Head
    final headCenter = Offset(cx + math.sin(yaw) * 4, torsoTop - 22);
    canvas.drawCircle(headCenter, 17, skinPaint);
    canvas.drawCircle(headCenter, 17, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant _Minimal3DAvatarPainter old) {
    return old.yaw != yaw ||
        old.verticalOffset != verticalOffset ||
        old.skinColor != skinColor ||
        old.outfitColor != outfitColor ||
        old.heightScale != heightScale ||
        old.widthScale != widthScale;
  }
}
