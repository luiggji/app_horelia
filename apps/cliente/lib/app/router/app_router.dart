import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/shell/app_shell.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/app/shell/coming_soon_page.dart';
import 'package:horelia_cliente/features/splash/presentation/pages/splash_page.dart';

part 'app_router.g.dart';

/// The app's routes. Screens move between them only through the typed routes
/// below (`const HomeRoute().go(context)`), never with a path written by hand
/// (CLAUDE.md, section 6, rule 11). Deep links are declared here too.
GoRouter createRouter({String initialLocation = SplashRoute.path}) =>
    GoRouter(initialLocation: initialLocation, routes: $appRoutes);

@TypedGoRoute<SplashRoute>(path: SplashRoute.path)
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  static const String path = '/';

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashPage();
}

@TypedStatefulShellRoute<AppShellRoute>(
  branches: [
    TypedStatefulShellBranch<HomeBranch>(
      routes: [TypedGoRoute<HomeRoute>(path: '/home')],
    ),
    TypedStatefulShellBranch<AppointmentsBranch>(
      routes: [TypedGoRoute<AppointmentsRoute>(path: '/appointments')],
    ),
    TypedStatefulShellBranch<DiscoverBranch>(
      routes: [TypedGoRoute<DiscoverRoute>(path: '/discover')],
    ),
    TypedStatefulShellBranch<FavoritesBranch>(
      routes: [TypedGoRoute<FavoritesRoute>(path: '/favorites')],
    ),
    TypedStatefulShellBranch<ProfileBranch>(
      routes: [TypedGoRoute<ProfileRoute>(path: '/profile')],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppShell(navigationShell: navigationShell);
}

class HomeBranch extends StatefulShellBranchData {
  const HomeBranch();
}

class AppointmentsBranch extends StatefulShellBranchData {
  const AppointmentsBranch();
}

class DiscoverBranch extends StatefulShellBranchData {
  const DiscoverBranch();
}

class FavoritesBranch extends StatefulShellBranchData {
  const FavoritesBranch();
}

class ProfileBranch extends StatefulShellBranchData {
  const ProfileBranch();
}

class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonPage(tab: AppTab.home);
}

class AppointmentsRoute extends GoRouteData with $AppointmentsRoute {
  const AppointmentsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonPage(tab: AppTab.appointments);
}

class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  const DiscoverRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonPage(tab: AppTab.discover);
}

class FavoritesRoute extends GoRouteData with $FavoritesRoute {
  const FavoritesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonPage(tab: AppTab.favorites);
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonPage(tab: AppTab.profile);
}
