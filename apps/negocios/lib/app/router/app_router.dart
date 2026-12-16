import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/not_found_view.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/app/widgets/update_view.dart';
import 'package:horelia_negocios/features/access/ui/views/code_view.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/access/ui/views/invitation_view.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_negocios/features/booking_rules/ui/views/booking_rules_page.dart';
import 'package:horelia_negocios/features/clients/ui/views/client_record_page.dart';
import 'package:horelia_negocios/features/clients/ui/views/clients_page.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_state.dart';
import 'package:horelia_negocios/features/identity/ui/views/identity_page.dart';
import 'package:horelia_negocios/features/identity/ui/views/photos_page.dart';
import 'package:horelia_negocios/features/onboarding/ui/views/start_page.dart';
import 'package:horelia_negocios/features/onboarding/ui/views/terms_page.dart';
import 'package:horelia_negocios/features/registration/ui/views/registration_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/views/salon_reviews_view.dart';
import 'package:horelia_negocios/features/salon_booking/ui/views/salon_booking_page.dart';
import 'package:horelia_negocios/features/salon_changes/ui/views/to_decide_page.dart';
import 'package:horelia_negocios/features/schedule/ui/views/business_hours_page.dart';
import 'package:horelia_negocios/features/schedule/ui/views/time_off_page.dart';
import 'package:horelia_negocios/features/security/ui/views/account_security_page.dart';
import 'package:horelia_negocios/features/security/ui/views/second_step_pages.dart';
import 'package:horelia_negocios/features/services/ui/views/service_form_page.dart';
import 'package:horelia_negocios/features/services/ui/views/services_page.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/ui/views/summary_page.dart';
import 'package:horelia_negocios/features/team/ui/views/staff_member_page.dart';
import 'package:horelia_negocios/features/team/ui/views/team_page.dart';
import 'package:horelia_negocios/features/team_access/ui/views/team_access_page.dart';
import 'package:horelia_negocios/features/web_notifications/ui/views/web_notifications_page.dart';
import 'package:horelia_negocios/features/web_notifications/web_notifications_di.dart';

part 'app_router.g.dart';

/// The routes of Horélia Negócios (`contracts/app.md`, "Rotas"). Screens move
/// only through the typed routes below (CLAUDE.md, section 6, rule 11).
///
/// Without a session every route goes to the sign-in and comes back to where
/// it was after it (rule 16); the sign-in leaves no screen behind.
///
/// With [gate] (spec 010), a signed-in route of a salon passes the gate of
/// `get_my_access` after the session: ended session, old build, second
/// step and terms, in this order (contracts/app.md).
GoRouter createRouter({
  required SessionListenable session,
  String initialLocation = EstablishmentsRoute.path,
  GlobalKey<NavigatorState>? navigatorKey,
  AccessGate? gate,
}) => GoRouter(
  initialLocation: initialLocation,
  navigatorKey: navigatorKey,
  refreshListenable: gate == null ? session : Listenable.merge([session, gate]),
  routes: $appRoutes,
  redirect: (_, state) {
    final signIn = sessionRedirect(session, state.uri);
    if (signIn != null || gate == null || !session.signedIn) return signIn;
    return gate.redirect(state.uri);
  },
  errorBuilder: (_, _) => const NotFoundView(),
);

/// Where [uri] goes for the [session]: to the sign-in without one, out of
/// the sign-in with one, and from the root to the salons.
String? sessionRedirect(SessionListenable session, Uri uri) {
  final onSignIn = uri.path == SignInRoute.path || uri.path == CodeRoute.path;
  if (!session.signedIn) {
    if (onSignIn) return null;
    // A stop of the gate (the second step) is not a place to come back to:
    // once in again, the gate decides anew from where she was going (a
    // recovery code signs her out from there, spec 010).
    final stop =
        uri.path == GatePaths.secondStep ||
        uri.path == GatePaths.secondStepEnroll;
    final from = stop
        ? safeReturn(uri.queryParameters['from'])
        : uri.path == '/' || uri.path == EstablishmentsRoute.path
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

// Spec 009: the group "Salão" (contracts/app.md, "Rotas"). Every route
// opens alone by its address, checks its parameters and shows "não
// encontrada" with a way out when they do not fit; the salon's own read
// says whether it is hers (not_found) and what she may change (can_edit).
// Off with SALON_SETTINGS_ENABLED (T045): then they do not exist.

/// The page of a route of the group "Salão": "não encontrada" while the
/// switch is off or when [valid] is false; else [child]. The key holds the
/// salon, so switching salons reads everything again (rule 15).
Page<void> salonPage(
  GoRouterState state, {
  required String establishmentId,
  required String screen,
  required Widget child,
  bool valid = true,
}) => NoTransitionPage(
  key: ValueKey('$screen-$establishmentId'),
  child: salonSettingsEnabled() && isSalonId(establishmentId) && valid
      ? child
      : const NotFoundView(),
);

/// Whether [value] is absent or an id.
bool _optionalId(String? value) => value == null || isSalonId(value);

/// NGW-06 on a phone: the list of the six parts of the salon.
@TypedGoRoute<SalonRoute>(path: SalonRoute.path)
class SalonRoute extends GoRouteData with $SalonRoute {
  const SalonRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/salon';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'salon',
    child: SalonHubView(establishmentId: establishmentId),
  );
}

/// NGW-07, the services of the salon.
@TypedGoRoute<ServicesRoute>(path: ServicesRoute.path)
class ServicesRoute extends GoRouteData with $ServicesRoute {
  const ServicesRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/services';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'services',
    child: ServicesPage(establishmentId: establishmentId),
  );
}

/// NGW-08, a new service. Without `can_edit` it goes back to the list with
/// "Só a dona muda os serviços".
@TypedGoRoute<NewServiceRoute>(path: NewServiceRoute.path)
class NewServiceRoute extends GoRouteData with $NewServiceRoute {
  const NewServiceRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/services/new';

  final String establishmentId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'service-new',
    child: ServiceFormPage(establishmentId: establishmentId),
  );
}

/// NGW-08, a service of the salon (not deleted).
@TypedGoRoute<ServiceRoute>(path: ServiceRoute.path)
class ServiceRoute extends GoRouteData with $ServiceRoute {
  const ServiceRoute({required this.establishmentId, required this.serviceId});

  static const String path = '/e/:establishmentId/services/:serviceId';

  final String establishmentId;
  final String serviceId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'service-$serviceId',
    valid: isSalonId(serviceId),
    child: ServiceFormPage(
      establishmentId: establishmentId,
      serviceId: serviceId,
    ),
  );
}

/// NGW-09, the team.
@TypedGoRoute<TeamRoute>(path: TeamRoute.path)
class TeamRoute extends GoRouteData with $TeamRoute {
  const TeamRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/team';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'team',
    child: TeamPage(establishmentId: establishmentId),
  );
}

/// NGW-10, a new professional (`can_edit`).
@TypedGoRoute<NewStaffMemberRoute>(path: NewStaffMemberRoute.path)
class NewStaffMemberRoute extends GoRouteData with $NewStaffMemberRoute {
  const NewStaffMemberRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/team/new';

  final String establishmentId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'staff-new',
    child: StaffMemberPage(establishmentId: establishmentId),
  );
}

/// NGW-10, a professional of the salon.
@TypedGoRoute<StaffMemberRoute>(path: StaffMemberRoute.path)
class StaffMemberRoute extends GoRouteData with $StaffMemberRoute {
  const StaffMemberRoute({
    required this.establishmentId,
    required this.staffMemberId,
  });

  static const String path = '/e/:establishmentId/team/:staffMemberId';

  final String establishmentId;
  final String staffMemberId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'staff-$staffMemberId',
    valid: isSalonId(staffMemberId),
    child: StaffMemberPage(
      establishmentId: establishmentId,
      staffMemberId: staffMemberId,
    ),
  );
}

/// NGW-11, the hours of the salon.
@TypedGoRoute<HoursRoute>(path: HoursRoute.path)
class HoursRoute extends GoRouteData with $HoursRoute {
  const HoursRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/hours';

  final String establishmentId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'hours',
    child: BusinessHoursPage(establishmentId: establishmentId),
  );
}

/// NGW-12, time off; [staff] opens one professional.
@TypedGoRoute<TimeOffRoute>(path: TimeOffRoute.path)
class TimeOffRoute extends GoRouteData with $TimeOffRoute {
  const TimeOffRoute({required this.establishmentId, this.staff});

  static const String path = '/e/:establishmentId/time-off';

  final String establishmentId;
  final String? staff;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'time-off',
    valid: _optionalId(staff),
    child: TimeOffPage(establishmentId: establishmentId, staff: staff),
  );
}

/// NGW-13, the booking rules.
@TypedGoRoute<RulesRoute>(path: RulesRoute.path)
class RulesRoute extends GoRouteData with $RulesRoute {
  const RulesRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/rules';

  final String establishmentId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'rules',
    child: BookingRulesPage(establishmentId: establishmentId),
  );
}

/// NGW-14, the identity and public profile.
@TypedGoRoute<IdentityRoute>(path: IdentityRoute.path)
class IdentityRoute extends GoRouteData with $IdentityRoute {
  const IdentityRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/identity';

  final String establishmentId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'identity',
    child: IdentityPage(establishmentId: establishmentId),
  );
}

/// The kinds of photos NGW-15 opens by its address.
const Set<String> photoKinds = {'gallery', 'portfolio', 'service'};

/// NGW-15, the photos; [kind] `gallery`, `portfolio` (with [staff]) or
/// `service` (with [service], from NGW-08).
@TypedGoRoute<PhotosRoute>(path: PhotosRoute.path)
class PhotosRoute extends GoRouteData with $PhotosRoute {
  const PhotosRoute({
    required this.establishmentId,
    this.kind,
    this.staff,
    this.service,
  });

  static const String path = '/e/:establishmentId/photos';

  final String establishmentId;
  final String? kind;
  final String? staff;
  final String? service;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'photos',
    valid:
        (kind == null || photoKinds.contains(kind)) &&
        _optionalId(staff) &&
        (staff == null || kind == 'portfolio') &&
        _optionalId(service) &&
        (service == null || kind == 'service'),
    child: PhotosPage(
      establishmentId: establishmentId,
      section: switch (kind) {
        'portfolio' => PhotoSection.portfolio,
        'service' => PhotoSection.services,
        _ => PhotoSection.gallery,
      },
      staffMemberId: staff,
      serviceId: service,
    ),
  );
}

/// NGW-17, the appointments to decide (P1-B): owner and management.
@TypedGoRoute<ToDecideRoute>(path: ToDecideRoute.path)
class ToDecideRoute extends GoRouteData with $ToDecideRoute {
  const ToDecideRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/to-decide';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) => salonPage(
    state,
    establishmentId: establishmentId,
    screen: 'to-decide',
    child: ToDecidePage(establishmentId: establishmentId),
  );
}

// Spec 008: booking for the client and the client records
// (contracts/app.md, "Rotas novas"). Not behind SALON_SETTINGS_ENABLED:
// "Clientes" and "Marcar" are for the three roles. Every route opens alone
// by its address and checks its parameters (rule 15); an id that is not
// one shows "não encontrada", and the screen itself has its way out to the
// agenda or to the list of clients.

/// The page of a route of spec 008: "não encontrada" when [valid] is false;
/// else [child]. The key holds the salon, so switching salons reads
/// everything again.
Page<void> salonBookingPage({
  required String establishmentId,
  required String screen,
  required Widget child,
  bool valid = true,
}) => NoTransitionPage(
  key: ValueKey('$screen-$establishmentId'),
  child: isSalonId(establishmentId) && valid ? child : const NotFoundView(),
);

/// NGW-20 to NGW-23, "Marcar". [client] is a record of the salon, [date]
/// the day of the salon's calendar (`YYYY-MM-DD`; a bad one opens today)
/// and [staff] a professional; the screen checks them against the salon.
@TypedGoRoute<BookRoute>(path: BookRoute.path)
class BookRoute extends GoRouteData with $BookRoute {
  const BookRoute({
    required this.establishmentId,
    this.client,
    this.date,
    this.staff,
  });

  static const String path = '/e/:establishmentId/book';

  final String establishmentId;
  final String? client;
  final String? date;
  final String? staff;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'book',
        valid: _optionalId(client) && _optionalId(staff),
        child: SalonBookingPage(
          establishmentId: establishmentId,
          clientId: client,
          date: SalonDate.tryParse(date),
          staffMemberId: staff,
        ),
      );
}

/// NGW-24, the clients of the salon; [q] is the search.
@TypedGoRoute<ClientsRoute>(path: ClientsRoute.path)
class ClientsRoute extends GoRouteData with $ClientsRoute {
  const ClientsRoute({required this.establishmentId, this.q});

  static const String path = '/e/:establishmentId/clients';

  final String establishmentId;
  final String? q;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'clients',
        child: ClientsPage(establishmentId: establishmentId, query: q),
      );
}

/// NGW-25, the record of a client. A merged record opens the new one; an
/// erased one, of another salon or unknown, shows "Não encontramos esta
/// cliente" with the way back to the list.
@TypedGoRoute<ClientRoute>(path: ClientRoute.path)
class ClientRoute extends GoRouteData with $ClientRoute {
  const ClientRoute({required this.establishmentId, required this.clientId});

  static const String path = '/e/:establishmentId/clients/:clientId';

  final String establishmentId;
  final String clientId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'client-$clientId',
        valid: isSalonId(clientId),
        child: ClientRecordPage(
          establishmentId: establishmentId,
          clientId: clientId,
        ),
      );
}

/// NGW-26, reschedule by the salon, over the agenda. Already started,
/// closed or cancelled: the state with the situation and the way back to
/// the detail.
@TypedGoRoute<RescheduleRoute>(path: RescheduleRoute.path)
class RescheduleRoute extends GoRouteData with $RescheduleRoute {
  const RescheduleRoute({
    required this.establishmentId,
    required this.appointmentId,
  });

  static const String path =
      '/e/:establishmentId/appointments/:appointmentId/reschedule';

  final String establishmentId;
  final String appointmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        // The same page as the agenda, so the panel opens over it.
        screen: 'agenda',
        valid: isSalonId(appointmentId),
        child: AgendaPage(
          establishmentId: establishmentId,
          openRescheduleId: appointmentId,
        ),
      );
}

// Spec 010: the stops of the gate and the screens of access and
// publishing (contracts/app.md, "Rotas"). Every route opens alone by its
// address; `from` is where she was going and only takes a path of this
// app (rule 15 and 16).

/// NGW-38, "Atualizando antes de continuar": the build is older than the
/// minimum. Reloads on [from].
@TypedGoRoute<UpdateRoute>(path: UpdateRoute.path)
class UpdateRoute extends GoRouteData with $UpdateRoute {
  const UpdateRoute({this.from});

  static const String path = GatePaths.update;

  final String? from;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: UpdateView(from: safeReturn(from) ?? EstablishmentsRoute.path),
      );
}

/// The address of a salon alone: the gate opens her first screen (the
/// first steps for an owner of a salon in draft, the agenda otherwise);
/// without the gate's answer, the agenda.
@TypedGoRoute<SalonHomeRoute>(path: SalonHomeRoute.path)
class SalonHomeRoute extends GoRouteData with $SalonHomeRoute {
  const SalonHomeRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId';

  final String establishmentId;

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      AgendaRoute(establishmentId: establishmentId).location;
}

/// NGW-30, the invitation sent by e-mail.
@TypedGoRoute<InviteRoute>(path: InviteRoute.path)
class InviteRoute extends GoRouteData with $InviteRoute {
  const InviteRoute({required this.invitationId});

  static const String path = '/invite/:invitationId';

  final String invitationId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: isSalonId(invitationId)
            ? InvitationPage(invitationId: invitationId)
            : const NotFoundView(),
      );
}

/// NGW-30 opened by its link. The token never goes to a log.
@TypedGoRoute<JoinRoute>(path: JoinRoute.path)
class JoinRoute extends GoRouteData with $JoinRoute {
  const JoinRoute({this.token});

  static const String path = '/join';

  final String? token;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final token = this.token?.trim();
    return NoTransitionPage(
      key: state.pageKey,
      child: token == null || token.isEmpty
          ? const NotFoundView()
          : InvitationPage(token: token),
    );
  }
}

/// NGW-32, the terms of the version in force; the gate opens it when
/// `get_my_access` says `terms = accept`. [from] is where she was going.
@TypedGoRoute<TermsRoute>(path: TermsRoute.path)
class TermsRoute extends GoRouteData with $TermsRoute {
  const TermsRoute({required this.establishmentId, this.from});

  static const String path = '/e/:establishmentId/terms';

  final String establishmentId;
  final String? from;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: ValueKey('terms-$establishmentId'),
        child: isSalonId(establishmentId)
            ? TermsPage(establishmentId: establishmentId, from: from)
            : const NotFoundView(),
      );
}

/// NGW-31, the code of the second step on the entry; [from] is where she
/// was going.
@TypedGoRoute<SecondStepRoute>(path: SecondStepRoute.path)
class SecondStepRoute extends GoRouteData with $SecondStepRoute {
  const SecondStepRoute({this.from});

  static const String path = GatePaths.secondStep;

  final String? from;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: SecondStepVerifyPage(from: from),
      );
}

/// NGW-31, creating the second step. [optional]: the professional turning
/// it on by choice, from "Conta e segurança".
@TypedGoRoute<SecondStepEnrollRoute>(path: SecondStepEnrollRoute.path)
class SecondStepEnrollRoute extends GoRouteData with $SecondStepEnrollRoute {
  const SecondStepEnrollRoute({this.from, this.optional});

  static const String path = GatePaths.secondStepEnroll;

  final String? from;
  final bool? optional;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: SecondStepEnrollPage(from: from, optional: optional ?? false),
      );
}

/// NGW-39, "Conta e segurança": the second step, new codes, "Sair de
/// todos os lugares" and the salon computer.
@TypedGoRoute<AccountSecurityRoute>(path: AccountSecurityRoute.path)
class AccountSecurityRoute extends GoRouteData with $AccountSecurityRoute {
  const AccountSecurityRoute({this.salon});

  static const String path = '/account/security';

  /// The salon she came from: "Sair deste salão" (FR-020).
  final String? salon;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      NoTransitionPage(
        key: state.pageKey,
        child: AccountSecurityPage(
          salon: salon != null && isSalonId(salon!) ? salon : null,
        ),
      );
}

/// NGW-34, the registration data of the salon; the owner edits, the
/// management reads, the professional sees that it is the owner's.
@TypedGoRoute<RegistrationRoute>(path: RegistrationRoute.path)
class RegistrationRoute extends GoRouteData with $RegistrationRoute {
  const RegistrationRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/registration';

  final String establishmentId;

  @override
  FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      UnsavedChangesGuard.confirmExit(context);

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'registration',
        child: RegistrationPage(establishmentId: establishmentId),
      );
}

/// NGW-33, the first steps; the gate opens it as the first screen of the
/// owner while the salon is not on the air.
@TypedGoRoute<StartRoute>(path: StartRoute.path)
class StartRoute extends GoRouteData with $StartRoute {
  const StartRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/start';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'start',
        child: StartPage(establishmentId: establishmentId),
      );
}

/// NGW-35, the team access (only the owner); `/e/:id/team` is the team
/// of spec 009.
@TypedGoRoute<TeamAccessRoute>(path: TeamAccessRoute.path)
class TeamAccessRoute extends GoRouteData with $TeamAccessRoute {
  const TeamAccessRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/access';

  final String establishmentId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'team-access',
        child: TeamAccessPage(establishmentId: establishmentId),
      );
}

/// NGW-36, the summary of the owner; [month] is `YYYY-MM` (a bad one opens
/// the current month in the salon's zone).
@TypedGoRoute<SummaryRoute>(path: SummaryRoute.path)
class SummaryRoute extends GoRouteData with $SummaryRoute {
  const SummaryRoute({required this.establishmentId, this.month});

  static const String path = '/e/:establishmentId/summary';

  final String establishmentId;
  final String? month;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'summary',
        child: SummaryPage(
          establishmentId: establishmentId,
          month: SummaryMonth.tryParse(month),
        ),
      );
}

/// NGW-37, the notices of this browser; only with the public VAPID key
/// (without it the address opens the agenda).
@TypedGoRoute<WebNotificationsRoute>(path: WebNotificationsRoute.path)
class WebNotificationsRoute extends GoRouteData with $WebNotificationsRoute {
  const WebNotificationsRoute({required this.establishmentId});

  static const String path = '/e/:establishmentId/notifications';

  final String establishmentId;

  @override
  String? redirect(BuildContext context, GoRouterState state) =>
      webNoticesEnabled()
      ? null
      : AgendaRoute(establishmentId: establishmentId).location;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      salonBookingPage(
        establishmentId: establishmentId,
        screen: 'notifications',
        child: WebNotificationsPage(establishmentId: establishmentId),
      );
}
