import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/theme/my_wardrobe_theme.dart';
import 'router/app_router.dart';

class MyWardrobeApp extends ConsumerWidget {
  const MyWardrobeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'My Wardrobe',
      debugShowCheckedModeBanner: false,
      theme: MyWardrobeTheme.dark,
      darkTheme: MyWardrobeTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
