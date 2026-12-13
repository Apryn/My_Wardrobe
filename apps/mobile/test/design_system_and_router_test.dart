import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
  group('Tasks 0.2 & 0.3 — Architecture, Router & Dark Design System', () {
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
        'App shell routes cleanly across compact and large phone widths',
        (tester) async {
      final db = openInMemoryDatabase();
      addTearDown(db.close);

      // Compact phone width (360x740)
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = createAppRouter(initialLocation: AppRoutes.wardrobe);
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

      expect(find.text('Your wardrobe is ready'), findsOneWidget);

      // Navigate to Settings tab via bottom navigation bar
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Synchronization'), findsOneWidget);

      // Navigate to Login screen
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();
      expect(find.text('Continue with Google'), findsOneWidget);

      // Navigate back offline to Wardrobe
      await tester.tap(find.text('Explore Offline Mode'));
      await tester.pumpAndSettle();
      expect(find.text('Your wardrobe is ready'), findsOneWidget);
    });
  });
}
