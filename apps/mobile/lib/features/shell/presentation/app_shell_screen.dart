import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
      icon: Icons.add_box_outlined,
      activeIcon: Icons.add_box_rounded,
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
  ];

  static const _titles = <String>[
    'My Wardrobe',
    'Wardrobe',
    'Tambah Pakaian',
    'Outfits',
    'Profile & Pengaturan',
  ];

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
