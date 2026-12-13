import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/widgets/app_navigation_bar.dart';
import '../../../core/design_system/widgets/responsive_shell.dart';

class AppShellScreen extends StatelessWidget {
  const AppShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const _navItems = <AppNavItem>[
    AppNavItem(
      label: 'Wardrobe',
      icon: Icons.checkroom_outlined,
      activeIcon: Icons.checkroom_rounded,
    ),
    AppNavItem(
      label: 'Settings',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
    ),
  ];

  static const _titles = <String>['My Wardrobe', 'Settings'];

  @override
  Widget build(BuildContext context) {
    final index = navigationShell.currentIndex;

    return ResponsiveShell(
      title: _titles[index],
      body: navigationShell,
      bottomNavigationBar: AppNavigationBar(
        items: _navItems,
        currentIndex: index,
        onSelect: (nextIndex) {
          navigationShell.goBranch(
            nextIndex,
            initialLocation: nextIndex == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
