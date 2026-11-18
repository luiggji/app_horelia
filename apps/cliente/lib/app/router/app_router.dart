import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/shell/app_shell.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/app/shell/coming_soon_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/onboarding/ui/views/welcome_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_core/horelia_core.dart';

part 'app_router.g.dart';

/// The app's routes. Screens move between them only through the typed routes
/// below (`const HomeRoute().go(context)`), never with a path written by hand
/// (CLAUDE.md, section 6, rule 11). Deep links are declared here too.
GoRouter createRouter({
  String initialLocation = SplashRoute.path,
  GlobalKey<NavigatorState>? navigatorKey,
}) => GoRouter(
  initialLocation: initialLocation,
  navigatorKey: navigatorKey,
  routes: $appRoutes,
);

@TypedGoRoute<SplashRoute>(path: SplashRoute.path)
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  static const String path = '/';

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashView();
}

@TypedGoRoute<WelcomeRoute>(path: '/welcome')
class WelcomeRoute extends GoRouteData with $WelcomeRoute {
  const WelcomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const WelcomeView();
}

@TypedGoRoute<SignInRoute>(
  path: '/sign-in',
  routes: [TypedGoRoute<CodeRoute>(path: 'code')],
)
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SignInView();
}

/// The code sent to [email] (`/sign-in/code?email=`). A link with an invalid
/// e-mail opens the sign-in instead.
class CodeRoute extends GoRouteData with $CodeRoute {
  const CodeRoute({required this.email});

  final String email;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      switch (EmailAddress.parse(email)) {
        Success(:final value) => CodeView(email: value),
        Failure() => const SignInView(),
      };
}

@TypedGoRoute<SignUpRoute>(path: '/sign-up')
class SignUpRoute extends GoRouteData with $SignUpRoute {
  const SignUpRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SignUpView();
}

/// `/permissions/location` and `/permissions/notifications` (CLI-06).
@TypedGoRoute<PermissionRoute>(path: '/permissions/:kind')
class PermissionRoute extends GoRouteData with $PermissionRoute {
  const PermissionRoute({required this.kind});

  final PermissionKind kind;

  /// Keyed by [kind], so going from location to notifications starts a new
  /// screen instead of reusing the answered one.
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PermissionView(key: ValueKey(kind), kind: kind);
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
      const ComingSoonView(tab: AppTab.home);
}

class AppointmentsRoute extends GoRouteData with $AppointmentsRoute {
  const AppointmentsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonView(tab: AppTab.appointments);
}

class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  const DiscoverRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonView(tab: AppTab.discover);
}

class FavoritesRoute extends GoRouteData with $FavoritesRoute {
  const FavoritesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonView(tab: AppTab.favorites);
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonView(tab: AppTab.profile);
}
