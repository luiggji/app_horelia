import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/not_found_view.dart';
import 'package:horelia_negocios/features/access/ui/views/code_view.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_negocios/features/reviews/ui/views/salon_reviews_view.dart';

part 'app_router.g.dart';

/// The routes of Horélia Negócios (`contracts/app.md`, "Rotas"). Screens move
/// only through the typed routes below (CLAUDE.md, section 6, rule 11).
///
/// Without a session every route goes to the sign-in and comes back to where
/// it was after it (rule 16); the sign-in leaves no screen behind.
GoRouter createRouter({
  required SessionListenable session,
  String initialLocation = EstablishmentsRoute.path,
  GlobalKey<NavigatorState>? navigatorKey,
}) => GoRouter(
  initialLocation: initialLocation,
  navigatorKey: navigatorKey,
  refreshListenable: session,
  routes: $appRoutes,
  redirect: (_, state) => sessionRedirect(session, state.uri),
  errorBuilder: (_, _) => const NotFoundView(),
);

/// Where [uri] goes for the [session]: to the sign-in without one, out of
/// the sign-in with one, and from the root to the salons.
String? sessionRedirect(SessionListenable session, Uri uri) {
  final onSignIn = uri.path == SignInRoute.path || uri.path == CodeRoute.path;
  if (!session.signedIn) {
    if (onSignIn) return null;
    final from = uri.path == '/' || uri.path == EstablishmentsRoute.path
        ? null
        : uri.toString();
    return SignInRoute(from: from).location;
  }
  if (onSignIn) {
    return safeReturn(uri.queryParameters['from']) ?? EstablishmentsRoute.path;
  }
  if (uri.path == '/') return EstablishmentsRoute.path;
  return null;
}

/// [from] when it is a path of this app; null for anything that could leave
/// it (an address of another site, `//host`).
String? safeReturn(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  if (uri.path.startsWith(SignInRoute.path)) return null;
  return from;
}

/// NGW-01, the e-mail. [from] is where she was going.
@TypedGoRoute<SignInRoute>(path: SignInRoute.path)
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute({this.from});

  static const String path = '/sign-in';

  final String? from;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: SignInView(from: from),
      );
}

/// NGW-01, the code. The e-mail travels outside the address ([$extra]), so
/// it never stays in the browser's history; opened without it (a reload or
/// a link), it goes back to the e-mail (rule 15).
@TypedGoRoute<CodeRoute>(path: CodeRoute.path)
class CodeRoute extends GoRouteData with $CodeRoute {
  const CodeRoute({this.from, this.$extra});

  static const String path = '/sign-in/code';

  final String? from;
  final EmailAddress? $extra;

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      $extra == null ? SignInRoute(from: from).location : null;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: CodeView(email: $extra!, from: from),
      );
}

/// NGW-02. [list] shows the list even with a single salon (chosen in the
/// top bar of the agenda).
@TypedGoRoute<EstablishmentsRoute>(path: EstablishmentsRoute.path)
class EstablishmentsRoute extends GoRouteData with $EstablishmentsRoute {
  const EstablishmentsRoute({this.list});

  static const String path = '/establishments';

  final bool? list;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: EstablishmentsView(autoOpen: list != true),
      );
}

/// NGW-03. [date] is the day of the salon's calendar (`YYYY-MM-DD`; a bad
/// one opens today), [view] `day` or `week`, [staff] a professional.
@TypedGoRoute<AgendaRoute>(path: AgendaRoute.path)
class AgendaRoute extends GoRouteData with $AgendaRoute {
  const AgendaRoute({
    required this.establishmentId,
    this.date,
    this.view,
    this.staff,
  });

  static const String path = '/e/:establishmentId/agenda';

  final String establishmentId;
  final String? date;
  final String? view;
  final String? staff;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: ValueKey('agenda-$establishmentId'),
        child: AgendaPage(
          establishmentId: establishmentId,
          date: SalonDate.tryParse(date),
          view: view == 'week' ? AgendaView.week : AgendaView.day,
          staffMemberId: staff,
        ),
      );
}

/// NGW-04 opened by a link: the agenda with the detail open over it.
/// Closing goes to the agenda of that day (rule 15).
@TypedGoRoute<AppointmentRoute>(path: AppointmentRoute.path)
class AppointmentRoute extends GoRouteData with $AppointmentRoute {
  const AppointmentRoute({
    required this.establishmentId,
    required this.appointmentId,
  });

  static const String path = '/e/:establishmentId/appointments/:appointmentId';

  final String establishmentId;
  final String appointmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: ValueKey('agenda-$establishmentId'),
        child: AgendaPage(
          establishmentId: establishmentId,
          openAppointmentId: appointmentId,
        ),
      );
}

/// NGW-05, the reviews of the salon. Opened alone by a link it still has
/// its ways out: the salon switcher and "Agenda" (rule 15).
@TypedGoRoute<ReviewsRoute>(path: ReviewsRoute.path)
class ReviewsRoute extends GoRouteData with $ReviewsRoute {
  const ReviewsRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/reviews';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: ValueKey('reviews-$establishmentId'),
        child: SalonReviewsView(establishmentId: establishmentId),
      );
}
