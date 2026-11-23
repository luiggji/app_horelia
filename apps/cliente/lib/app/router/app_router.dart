import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/shell/app_shell.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/app/shell/coming_soon_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/search_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/onboarding/ui/views/welcome_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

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
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      fadePage(context, state, const WelcomeView());
}

/// A screen that fades in over the one before it. It is how the splash gives
/// way to the first screen (boas-vindas or the tabs), instead of the screen
/// sliding in. Instant with reduced motion.
Page<void> fadePage(BuildContext context, GoRouterState state, Widget child) {
  final duration = HoreliaMotion.of(context, HoreliaMotion.screenFade);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: CurveTween(curve: Curves.easeOut).animate(animation),
          child: child,
        ),
    child: child,
  );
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

/// Buscar (CLI-14), over the tabs: `/discover/search?q=`.
@TypedGoRoute<SearchRoute>(path: '/discover/search')
class SearchRoute extends GoRouteData with $SearchRoute {
  const SearchRoute({this.q});

  final String? q;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      SearchView(query: q);
}

/// Filtros (CLI-13), a sheet over Descobrir. Push it with the search in
/// `$extra`; it pops with the chosen `SearchFilters`.
@TypedGoRoute<FiltersRoute>(path: '/discover/filters')
class FiltersRoute extends GoRouteData with $FiltersRoute {
  const FiltersRoute({this.$extra});

  final FiltersArgs? $extra;

  @override
  Page<SearchFilters> buildPage(BuildContext context, GoRouterState state) =>
      SheetPage<SearchFilters>(
        key: state.pageKey,
        builder: (_) => FiltersView(args: $extra ?? const FiltersArgs()),
      );
}

/// The profile of a place: `/places/<slug>`. A placeholder until flow C of
/// spec 002 brings the screens (CLI-20 to CLI-25).
@TypedGoRoute<PlaceRoute>(path: '/places/:slug')
class PlaceRoute extends GoRouteData with $PlaceRoute {
  const PlaceRoute({required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ComingSoonScreen(title: AppLocalizations.of(context).placeSoonTitle);
}

/// Notificações. A placeholder until flow F of spec 002 (CLI-51).
@TypedGoRoute<NotificationsRoute>(path: '/notifications')
class NotificationsRoute extends GoRouteData with $NotificationsRoute {
  const NotificationsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ComingSoonScreen(title: AppLocalizations.of(context).notificationsLabel);
}

/// A route shown as a bottom sheet over the screen below it, which pops
/// with a value.
class SheetPage<T> extends Page<T> {
  const SheetPage({required this.builder, super.key});

  final WidgetBuilder builder;

  @override
  Route<T> createRoute(BuildContext context) => ModalBottomSheetRoute<T>(
    settings: this,
    builder: builder,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    modalBarrierColor: HoreliaColors.of(context).scrim,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: HoreliaMotion.sheet,
            reverseDuration: HoreliaMotion.sheet,
          ),
  );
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
  Page<void> pageBuilder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => fadePage(context, state, AppShell(navigationShell: navigationShell));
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
  Widget build(BuildContext context, GoRouterState state) => const HomeView();
}

class AppointmentsRoute extends GoRouteData with $AppointmentsRoute {
  const AppointmentsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ComingSoonView(tab: AppTab.appointments);
}

/// Descobrir: `/discover?q=<search>&map=true`.
class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  const DiscoverRoute({this.q, this.map = false});

  /// What to search for.
  final String? q;

  /// Opens on the map instead of the list.
  final bool map;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      DiscoverView(query: q, map: map);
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
