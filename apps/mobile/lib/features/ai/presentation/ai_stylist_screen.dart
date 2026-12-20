import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_router.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/design_system/widgets/app_button.dart';
import '../../../core/design_system/widgets/app_card.dart';
import '../../../core/design_system/widgets/app_state_views.dart';
import '../../../core/design_system/widgets/app_text_field.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';
import '../../../core/di/providers.dart';
import '../data/mobile_ai_stylist_service.dart';

class AiStylistScreen extends ConsumerStatefulWidget {
  const AiStylistScreen({super.key});

  @override
  ConsumerState<AiStylistScreen> createState() => _AiStylistScreenState();
}

class _AiStylistScreenState extends ConsumerState<AiStylistScreen> {
  final _occasionCtrl = TextEditingController();
  final _weatherCtrl = TextEditingController();
  final _chatCtrl = TextEditingController();

  String? _locationId;
  bool _preferLeastWorn = false;
  bool _isLoading = false;
  AiStylistResult? _latestResult;

  @override
  void dispose() {
    _occasionCtrl.dispose();
    _weatherCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  Future<void> _recommend() async {
    setState(() => _isLoading = true);
    try {
      final res = await ref.read(aiStylistServiceProvider).recommend(
            occasion: _occasionCtrl.text.trim(),
            weather: _weatherCtrl.text.trim(),
            locationId: _locationId,
            preferLeastWorn: _preferLeastWorn,
          );
      if (mounted) setState(() => _latestResult = res);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendChat() async {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty) return;
    _chatCtrl.clear();
    setState(() => _isLoading = true);
    try {
      final res = await ref.read(aiStylistServiceProvider).sendChat(
            message: text,
            locationId: _locationId,
            weather: _weatherCtrl.text.trim(),
          );
      ref.read(wardrobeRefreshTickProvider.notifier).state += 1;
      if (mounted) setState(() => _latestResult = res);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locations =
        ref.watch(wardrobeLocationsProvider).valueOrNull ?? const [];
    final items = ref.watch(wardrobeItemsProvider).valueOrNull ?? const [];
    final itemsById = {for (final i in items) i.id: i};
    final chatAsync = ref.watch(aiChatMessagesProvider);

    return ResponsiveShell(
      title: 'AI Stylist (Gemini)',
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
                    'Rekomendasi Berbasis Koleksi Nyata',
                    style: AppTypography.title,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                const Text(
                  'Diproses melalui Backend AI Gateway (API key aman di server). Hanya menyarankan pakaian yang benar-benar Anda miliki.',
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.md),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stackFields =
                        MediaQuery.textScalerOf(context).scale(14) > 20 ||
                            constraints.maxWidth < 320;
                    final occasionField = AppTextField(
                      controller: _occasionCtrl,
                      label: 'Acara / Aktivitas',
                      hintText: 'Kantor, Hujan, Santai...',
                    );
                    final weatherField = AppTextField(
                      controller: _weatherCtrl,
                      label: 'Cuaca',
                      hintText: 'Cerah, Berangin...',
                    );
                    if (stackFields) {
                      return Column(
                        children: [
                          occasionField,
                          const SizedBox(height: AppSpacing.sm),
                          weatherField,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: occasionField),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: weatherField),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ChoiceChip(
                      label: const Text('Semua Lokasi'),
                      selected: _locationId == null,
                      onSelected: (_) => setState(() => _locationId = null),
                    ),
                    for (final loc in locations)
                      ChoiceChip(
                        label: Text(loc.name),
                        selected: _locationId == loc.id,
                        onSelected: (_) => setState(() => _locationId = loc.id),
                      ),
                    FilterChip(
                      label: const Text('Prioritas Jarang Dipakai'),
                      selected: _preferLeastWorn,
                      onSelected: (v) => setState(() => _preferLeastWorn = v),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: 'Dapatkan Rekomendasi',
                  icon: Icons.style_outlined,
                  expand: true,
                  isLoading: _isLoading,
                  onPressed: _recommend,
                ),
              ],
            ),
          ),
          if (_latestResult != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              elevated: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hasil (${_latestResult!.source.toUpperCase()})',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(_latestResult!.summary, style: AppTypography.body),
                  if (_latestResult!.limitations != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              _latestResult!.limitations!,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  for (final s in _latestResult!.suggestions) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(s.title, style: AppTypography.title),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(s.reasoning, style: AppTypography.bodySecondary),
                    Text(s.colorHarmonyNotes, style: AppTypography.caption),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final id in s.itemIds)
                          ActionChip(
                            label: Text(itemsById[id]?.name ?? 'Item'),
                            onPressed: () =>
                                context.push('${AppRoutes.itemDetail}/$id'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: const Text('Chat AI Stylist', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.xs),
          chatAsync.when(
            loading: () => const AppLoadingView(),
            error: (e, _) => Text('$e', style: AppTypography.bodySecondary),
            data: (messages) {
              if (messages.isEmpty) {
                return const AppCard(
                  child: Text(
                    'Tanyakan rekomendasi kombinasi warna, pakaian di Mess, atau ide untuk acara tertentu.',
                    style: AppTypography.bodySecondary,
                  ),
                );
              }
              return Column(
                children: [
                  for (final m in messages) ...[
                    AppCard(
                      elevated: m.role == 'assistant',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.role == 'user' ? 'Anda' : 'AI Stylist',
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(m.content, style: AppTypography.body),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Pesan untuk AI Stylist',
                  textField: true,
                  child: TextField(
                    controller: _chatCtrl,
                    style: AppTypography.body,
                    decoration: const InputDecoration(
                      hintText: 'Tanya AI Stylist...',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppButton(
                label: 'Kirim',
                onPressed: _isLoading ? null : _sendChat,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
