import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_wardrobe/app/app.dart';
import 'package:my_wardrobe/app/router/app_router.dart';
import 'package:my_wardrobe/core/design_system/theme/my_wardrobe_theme.dart';
import 'package:my_wardrobe/core/design_system/tokens/app_colors.dart';
import 'package:my_wardrobe/core/design_system/tokens/app_spacing.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_button.dart';
import 'package:my_wardrobe/core/design_system/widgets/app_text_field.dart';
import 'package:my_wardrobe/core/di/providers.dart';
import 'package:my_wardrobe/features/database/database_connection.dart';

void main() {
  group('Tasks 0.2, 0.3 & Sprint 7 — 5-Tab Shell, Router & Dark Design System',
      () {
    testWidgets(
        'Dark minimalist theme and >=48dp touch targets apply consistently',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MyWardrobeTheme.dark,
          home: Scaffold(
            body: Column(
              children: [
                AppButton(label: 'Primary Action', onPressed: () {}),
                const AppTextField(label: 'Garment Name', hintText: 'Coat'),
              ],
            ),
          ),
        ),
      );

      final theme = Theme.of(tester.element(find.byType(Scaffold)));
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.background);

      final buttonSize = tester.getSize(find.byType(ElevatedButton));
      expect(buttonSize.height, greaterThanOrEqualTo(AppSizes.minTouchTarget));
      expect(buttonSize.width, greaterThanOrEqualTo(AppSizes.minTouchTarget));
    });

    testWidgets(
        '5-tab App shell routes cleanly across compact 360dp phone width',
        (tester) async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = createAppRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appRouterProvider.overrideWithValue(router),
          ],
          child: const MyWardrobeApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Tab 1: Home Dashboard
      expect(find.text('Total Pakaian'), findsOneWidget);
      expect(find.text('Di Mess'), findsOneWidget);
      expect(find.text('Di Rumah'), findsOneWidget);

      // Tab 2: Wardrobe
      await tester.tap(find.text('Wardrobe'));
      await tester.pumpAndSettle();
      expect(find.text('Semua Lokasi'), findsOneWidget);

      // Tab 3: Add
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Foto Pakaian'), findsOneWidget);

      // Tab 4: Outfits
      await tester.tap(find.text('Outfits'));
      await tester.pumpAndSettle();
      expect(find.text('Koleksi'), findsOneWidget);

      // Tab 5: Profile
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Akun & Autentikasi'), findsOneWidget);
    });
  });
}
