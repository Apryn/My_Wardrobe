import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/widgets/responsive_shell.dart';
import '../../features/account/presentation/profile_screen.dart';
import '../../features/ai/presentation/ai_stylist_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/avatar/presentation/avatar_studio_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/outfits/presentation/outfits_screen.dart';
import '../../features/packing/presentation/packing_screen.dart';
import '../../features/shell/presentation/app_shell_screen.dart';
import '../../features/wardrobe/presentation/add_edit_clothing_screen.dart';
import '../../features/wardrobe/presentation/clothing_detail_screen.dart';
import '../../features/wardrobe/presentation/home_dashboard_screen.dart';
import '../../features/wardrobe/presentation/taxonomy_manager_screen.dart';
import '../../features/wardrobe/presentation/wardrobe_catalog_screen.dart';

abstract final class AppRoutes {
  static const String home = '/home';
  static const String wardrobe = '/wardrobe';
  static const String add = '/add';
  static const String outfits = '/outfits';
  static const String profile = '/profile';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String itemDetail = '/item';
  static const String editItem = '/edit-item';
  static const String taxonomy = '/taxonomy';
  static const String aiStylist = '/ai-stylist';
  static const String avatar = '/avatar';
  static const String packing = '/packing';
}

GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => LoginScreen(
          onContinueOffline: () => context.go(AppRoutes.home),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.itemDetail}/:id',
        name: 'item-detail',
        builder: (context, state) => ClothingDetailScreen(
          itemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '${AppRoutes.editItem}/:id',
        name: 'edit-item',
        builder: (context, state) => ResponsiveShell(
          title: 'Edit Pakaian',
          body: AddEditClothingScreen(
            existingItemId: state.pathParameters['id'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.taxonomy,
        name: 'taxonomy',
        builder: (context, state) => const TaxonomyManagerScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiStylist,
        name: 'ai-stylist',
        builder: (context, state) => const AiStylistScreen(),
      ),
      GoRoute(
        path: AppRoutes.avatar,
        name: 'avatar',
        builder: (context, state) => const AvatarStudioScreen(),
      ),
      GoRoute(
        path: AppRoutes.packing,
        name: 'packing',
        builder: (context, state) => const PackingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.wardrobe,
                name: 'wardrobe',
                builder: (context, state) => const WardrobeCatalogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.add,
                name: 'add',
                builder: (context, state) => const AddEditClothingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.outfits,
                name: 'outfits',
                builder: (context, state) => const OutfitsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

final initialRouteProvider = Provider<String>((ref) => AppRoutes.home);

final appRouterProvider = Provider<GoRouter>((ref) {
  final initialLocation = ref.watch(initialRouteProvider);
  final router = createAppRouter(initialLocation: initialLocation);
  ref.onDispose(router.dispose);
  return router;
});
