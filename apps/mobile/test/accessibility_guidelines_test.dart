import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_wardrobe/app/app.dart';
import 'package:my_wardrobe/app/router/app_router.dart';
import 'package:my_wardrobe/core/design_system/theme/my_wardrobe_theme.dart';
import 'package:my_wardrobe/core/design_system/tokens/app_spacing.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_button.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_card.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_navigation_bar.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_state_views.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_text_field.dart';
import 'package:my_wardrobe/core/di/providers.dart';
import 'package:my_wardrobe/features/avatar/presentation/avatar_studio_screen.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';
import 'package:my_wardrobe/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  group('Flutter Accessibility Guidelines (WCAG 2.2 AA & 200% Text Scaling)',
      () {
    testWidgets(
        'Core design system components pass Android/iOS tap targets, labels, and contrast guidelines',
        (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            theme: MyWardrobeTheme.dark,
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  AppButton(label: 'Simpan Pakaian', onPressed: () {}),
                  const SizedBox(height: AppSpacing.xs),
                  const AppButton(
                    label: 'Tombol Nonaktif',
                    onPressed: null,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const AppButton(
                    label: 'Menyimpan',
                    isLoading: true,
                    onPressed: null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const AppTextField(
                    label: 'Nama Pakaian',
                    hintText: 'Kaos Heavyweight',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    onTap: () {},
                    child: const Text('Kartu Interaktif'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppErrorStateView(
                    title: 'Terjadi kesalahan',
                    message: 'Koneksi sedang tidak tersedia.',
                    onRetry: () {},
                  ),
                ],
              ),
              bottomNavigationBar: AppNavigationBar(
                currentIndex: 0,
                onSelect: (_) {},
                items: const [
                  AppNavItem(
                    label: 'Home',
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                  ),
                  AppNavItem(
                    label: 'Wardrobe',
                    icon: Icons.checkroom_outlined,
                    activeIcon: Icons.checkroom_rounded,
                  ),
                  AppNavItem(
                    label: 'Add',
                    icon: Icons.add_circle_outline_rounded,
                    activeIcon: Icons.add_circle_rounded,
                  ),
                  AppNavItem(
                    label: 'Outfits',
                    icon: Icons.style_outlined,
                    activeIcon: Icons.style_rounded,
                  ),
                  AppNavItem(
                    label: 'Profile',
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
        'Main 5-tab shell renders with zero overflow and valid semantics at 200% text scaling on 360dp width',
        (tester) async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = createAppRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);

      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: ProviderScope(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                appRouterProvider.overrideWithValue(router),
              ],
              child: const MyWardrobeApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Navigate across tabs under 200% text scaling
        await tester.tap(find.bySemanticsLabel('Wardrobe'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Add'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Outfits'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Profile'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      } finally {
        handle.dispose();
      }
    });

    testWidgets(
        'Onboarding and Avatar Studio pass 200% text scaling and reduced-motion accessibility checks',
        (tester) async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);

      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: MyWardrobeTheme.dark,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(2.0),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: const OnboardingScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: MyWardrobeTheme.dark,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(2.0),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: const AvatarStudioScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Verify accessible rotation buttons & skin tone labels exist
        expect(find.byTooltip('Putar avatar ke kiri'), findsOneWidget);
        expect(find.byTooltip('Putar avatar ke kanan'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.bySemanticsLabel('Warna kulit Cerah'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.bySemanticsLabel('Warna kulit Cerah'), findsOneWidget);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        handle.dispose();
      }
    });
  });
}
