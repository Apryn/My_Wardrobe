import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_system/theme/my_wardrobe_theme.dart';
import '../core/di/providers.dart';
import 'router/app_router.dart';

class MyWardrobeApp extends ConsumerWidget {
  const MyWardrobeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeModeName =
        ref.watch(userPreferencesProvider).valueOrNull?.themeMode ?? 'dark';
    final activeTheme = themeModeName == 'amoled'
        ? MyWardrobeTheme.amoled
        : MyWardrobeTheme.dark;

    return MaterialApp.router(
      title: 'My Wardrobe',
      debugShowCheckedModeBanner: false,
      theme: activeTheme,
      darkTheme: activeTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
