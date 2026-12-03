import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/router/entry_flow.dart';
import 'package:horelia_cliente/app/shell/app_shell.dart';
import 'package:horelia_cliente/app/shell/not_found_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/cancel_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reminder_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reschedule_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_done_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/search_view.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/portfolio_photo_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notification_preferences_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/reminder_lead_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/delete_account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/privacy_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_view.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/salon_merge/ui/views/merge_request_view.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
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
  redirect: (_, state) => _hasUnknownChoice(state.uri) ? _nowhere : null,
  errorBuilder: (_, _) => const NotFoundView(),
);

/// An address no route answers to, on purpose: sending a link there shows
/// the page of an address that does not exist.
const String _nowhere = '/endereco-desconhecido';

/// Whether [uri] is of a route whose last part is one of a fixed list (the
/// kind of permission, the topic of the profile) with something else there.
/// The generated routes would break on it instead of showing a page.
bool _hasUnknownChoice(Uri uri) => switch (uri.pathSegments) {
  ['permissions', final kind] =>
    !_$PermissionKindEnumMap.containsValue(kind) ||
        switch (uri.queryParameters['moment']) {
          null => false,
          final moment => !_$OfferMomentEnumMap.containsValue(moment),
        },
  ['profile', 'topics', final topic] => !_$ProfileTopicEnumMap.containsValue(
    topic,
  ),
  _ => false,
};

@TypedGoRoute<SplashRoute>(path: SplashRoute.path)
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  static const String path = '/';

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashView();
}

/// A screen that fades in over the one before it. It is how the splash gives
/// way to the first screen (the entry screen or the tabs), instead of the
/// screen sliding in. Instant with reduced motion.
Page<void> fadePage(BuildContext context, GoRouterState state, Widget child) {
  final duration = HoreliaMotion.of(context, HoreliaMotion.screenFade);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    // Named by its path, as go_router names its own pages, so the entry
    // flow knows its steps (`entry_flow.dart`).
    name: state.path,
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

/// The entry screen (CLI-03). On a first opening, after the splash, or after
/// signing out it is the only screen and fades in; opened over another screen
/// (something asked a guest for an account), it comes in as any other screen.
@TypedGoRoute<SignInRoute>(
  path: '/sign-in',
  routes: [
    TypedGoRoute<EmailRoute>(path: 'email'),
    TypedGoRoute<CodeRoute>(path: 'code'),
  ],
)
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      entryHasCaller(context)
      ? MaterialPage<void>(
          key: state.pageKey,
          name: state.path,
          child: const SignInView(),
        )
      : fadePage(context, state, const SignInView());
}

/// The e-mail step of the entry (`/sign-in/email`): the field and "Receber
/// código".
class EmailRoute extends GoRouteData with $EmailRoute {
  const EmailRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const EmailSignInView();
}

/// The code sent to [email] (`/sign-in/code?email=`). A link with an invalid
/// e-mail opens the e-mail step instead.
class CodeRoute extends GoRouteData with $CodeRoute {
  const CodeRoute({required this.email});

  final String email;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      switch (EmailAddress.parse(email)) {
        Success(:final value) => CodeView(email: value),
        Failure() => const EmailSignInView(),
      };
}

@TypedGoRoute<SignUpRoute>(path: '/sign-up')
class SignUpRoute extends GoRouteData with $SignUpRoute {
  const SignUpRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SignUpView();
}

/// `/permissions/location` and `/permissions/notifications` (CLI-06).
/// [moment] says where the offer of notifications comes from: the sign-up
/// (`/permissions/notifications`) or right after signing in to an account
/// that already exists (`?moment=signIn`, spec 006, P1).
@TypedGoRoute<PermissionRoute>(path: '/permissions/:kind')
class PermissionRoute extends GoRouteData with $PermissionRoute {
  const PermissionRoute({required this.kind, this.moment = OfferMoment.signUp});

  final PermissionKind kind;
  final OfferMoment moment;

  /// Keyed by [kind], so going from location to notifications starts a new
  /// screen instead of reusing the answered one.
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PermissionView(key: ValueKey(kind), kind: kind, moment: moment);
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

/// The profile of a place (CLI-20 to CLI-25): `/places/<slug>?tab=team`.
@TypedGoRoute<PlaceRoute>(path: '/places/:slug')
class PlaceRoute extends GoRouteData with $PlaceRoute {
  const PlaceRoute({
    required this.slug,
    this.tab = PlaceTab.services,
    this.$extra,
  });

  final String slug;

  /// The tab it opens on.
  final PlaceTab tab;

  /// A service chosen on its own screen when that screen had nothing below
  /// it (a link opened it): it goes into the booking as the profile opens.
  final ServiceChoice? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) => PlaceView(
    key: ValueKey(slug),
    slug: slug,
    tab: tab,
    initialChoice: $extra,
  );
}

/// One service of a place (CLI-21):
/// `/places/<slug>/services/<serviceId>`. Push it from the profile with the
/// name of the place and how the service is in the booking in `$extra`; it
/// pops with the `ServiceChoice` the client added.
///
/// The screens of a place are top-level routes, not children of
/// [PlaceRoute]: pushed, each one is a single screen over the profile that
/// opened it, which keeps what was chosen there.
@TypedGoRoute<ServiceRoute>(path: '/places/:slug/services/:serviceId')
class ServiceRoute extends GoRouteData with $ServiceRoute {
  const ServiceRoute({
    required this.slug,
    required this.serviceId,
    this.$extra,
  });

  final String slug;
  final String serviceId;
  final ServiceDetailArgs? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) => ServiceDetailView(
    key: ValueKey(serviceId),
    serviceId: serviceId,
    slug: slug,
    args: $extra ?? const ServiceDetailArgs(),
  );
}

/// A professional of a place (CLI-23):
/// `/places/<slug>/team/<professionalId>`.
@TypedGoRoute<ProfessionalRoute>(path: '/places/:slug/team/:professionalId')
class ProfessionalRoute extends GoRouteData with $ProfessionalRoute {
  const ProfessionalRoute({required this.slug, required this.professionalId});

  final String slug;
  final String professionalId;

  @override
  Widget build(BuildContext context, GoRouterState state) => ProfessionalView(
    key: ValueKey(professionalId),
    slug: slug,
    professionalId: professionalId,
  );
}

/// One photo of a professional's work (CLI-23):
/// `/places/<slug>/team/<professionalId>/portfolio/<itemId>`.
@TypedGoRoute<PortfolioRoute>(
  path: '/places/:slug/team/:professionalId/portfolio/:itemId',
)
class PortfolioRoute extends GoRouteData with $PortfolioRoute {
  const PortfolioRoute({
    required this.slug,
    required this.professionalId,
    required this.itemId,
  });

  final String slug;
  final String professionalId;
  final String itemId;

  @override
  Widget build(BuildContext context, GoRouterState state) => PortfolioPhotoView(
    key: ValueKey('$professionalId/$itemId'),
    slug: slug,
    professionalId: professionalId,
    itemId: itemId,
  );
}

/// Booking at a place (CLI-30 to CLI-33 and CLI-37):
/// `/places/<slug>/book?services=<code>&professional=`. Each of [services]
/// is a `ServiceChoice.code` (the service with its option and extras);
/// [professional] is who the client chose, when she chose.
///
/// [day] opens the calendar already on that day (spec 005, "Quero a vaga"):
/// any instant of it in ISO 8601 in UTC (`Z`) or with its offset; a day
/// with no zone (it would be read in the zone of the phone), that does not
/// parse or that is not open opens the booking with no day (flow rule 15).
@TypedGoRoute<BookingRoute>(path: '/places/:slug/book')
class BookingRoute extends GoRouteData with $BookingRoute {
  const BookingRoute({
    required this.slug,
    this.services = const [],
    this.professional,
    this.day,
  });

  final String slug;
  final List<String> services;
  final String? professional;
  final String? day;

  @override
  Widget build(BuildContext context, GoRouterState state) => BookingView(
    slug: slug,
    services: services,
    professionalId: professional,
    dayUtc: switch (DateTime.tryParse(day ?? '')) {
      // Dart reads a time with `Z` or an offset as UTC.
      final parsed? when parsed.isUtc => parsed,
      _ => null,
    },
  );
}

/// Lista de espera (CLI-36):
/// `/places/<slug>/book/waitlist?services=&day=&professional=`. [day] is any
/// instant of the day she wanted, in ISO 8601 in UTC (`Z`) or with its
/// offset (`-03:00`); a link with no valid day, or with a time in no zone
/// (it would be read in the zone of the phone), opens the booking instead.
/// [professional] is who she chose, when she chose.
@TypedGoRoute<WaitlistRoute>(path: '/places/:slug/book/waitlist')
class WaitlistRoute extends GoRouteData with $WaitlistRoute {
  const WaitlistRoute({
    required this.slug,
    required this.day,
    this.services = const [],
    this.professional,
  });

  final String slug;
  final String day;
  final List<String> services;
  final String? professional;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      switch (DateTime.tryParse(day)) {
        // Dart reads a time with `Z` or an offset as UTC.
        final parsed? when parsed.isUtc => WaitlistView(
          slug: slug,
          services: services,
          dayUtc: parsed,
          professionalId: professional,
        ),
        _ => BookingView(
          slug: slug,
          services: services,
          professionalId: professional,
        ),
      };
}

/// Horário marcado (CLI-35): `/appointments/<id>/booked`, right after a
/// booking.
@TypedGoRoute<BookingDoneRoute>(path: '/appointments/:id/booked')
class BookingDoneRoute extends GoRouteData with $BookingDoneRoute {
  const BookingDoneRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      BookingDoneView(id: id);
}

/// Notificações (CLI-51), over the tabs. [offer] is the notice of a time
/// that opened, whose "Quero a vaga" runs as the list opens (a tap on its
/// notification, spec 006, FR-025): `/notifications?offer=<id>&from=push`.
@TypedGoRoute<NotificationsRoute>(path: '/notifications')
class NotificationsRoute extends GoRouteData with $NotificationsRoute {
  const NotificationsRoute({this.offer, this.from});

  final String? offer;

  /// Where it was opened from: `push` for a notification.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      NotificationsView(offerId: offer);
}

/// One appointment (CLI-41): `/appointments/<id>`, over the tabs; with
/// `?from=push` when a notification opened it (spec 006, FR-025).
@TypedGoRoute<AppointmentRoute>(path: '/appointments/:id')
class AppointmentRoute extends GoRouteData with $AppointmentRoute {
  const AppointmentRoute({required this.id, this.from});

  final String id;

  /// Where it was opened from: `push` for a notification.
  final String? from;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      AppointmentDetailView(id: id);
}

/// Remarcar (CLI-43): `/appointments/<id>/reschedule`.
@TypedGoRoute<RescheduleRoute>(path: '/appointments/:id/reschedule')
class RescheduleRoute extends GoRouteData with $RescheduleRoute {
  const RescheduleRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      RescheduleView(id: id);
}

/// Avaliar (CLI-44): `/appointments/<id>/review`. It opens by itself from a
/// link (spec 007, rule 15). `from` says where she came from, for the
/// measure (`past`, `notification`, `push`; a link when missing); `$extra`
/// is the appointment of the screen before, which means "Anteriores".
@TypedGoRoute<ReviewRoute>(path: '/appointments/:id/review')
class ReviewRoute extends GoRouteData with $ReviewRoute {
  const ReviewRoute({required this.id, this.from, this.$extra});

  final String id;
  final String? from;
  final Appointment? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) => ReviewView(
    id: id,
    origin: ReviewOrigin.parse(from ?? ($extra == null ? null : 'past')),
  );
}

/// Cancelar (CLI-42), a sheet over the appointment.
@TypedGoRoute<CancelRoute>(path: '/appointments/:id/cancel')
class CancelRoute extends GoRouteData with $CancelRoute {
  const CancelRoute({required this.id, this.$extra});

  final String id;
  final Appointment? $extra;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      SheetPage<void>(
        key: state.pageKey,
        builder: (_) => CancelView(id: id, appointment: $extra),
      );
}

/// Lembrete (CLI-46), a sheet over the appointment.
@TypedGoRoute<ReminderRoute>(path: '/appointments/:id/reminder')
class ReminderRoute extends GoRouteData with $ReminderRoute {
  const ReminderRoute({required this.id, this.$extra});

  final String id;
  final Appointment? $extra;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      SheetPage<void>(
        key: state.pageKey,
        builder: (_) => ReminderView(id: id, appointment: $extra),
      );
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

/// Meus dados (CLI-61), over the tabs: `/profile/account`.
@TypedGoRoute<AccountRoute>(path: '/profile/account')
class AccountRoute extends GoRouteData with $AccountRoute {
  const AccountRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AccountView();
}

/// Preferências de notificação (CLI-62): `/profile/notifications`.
@TypedGoRoute<NotificationPreferencesRoute>(path: '/profile/notifications')
class NotificationPreferencesRoute extends GoRouteData
    with $NotificationPreferencesRoute {
  const NotificationPreferencesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const NotificationPreferencesView();
}

/// What the preferences hand to the sheet of the lead of the reminder: the
/// current choice and, with the real agenda, the channels that are on.
typedef ReminderLeadArgs = ({
  ReminderLead lead,
  NotificationChannels? channels,
});

/// "Antecedência do lembrete" (CLI-46 from CLI-62), a sheet over the
/// preferences. Push it with the current choice in `$extra`; it pops with
/// the new one.
@TypedGoRoute<ReminderLeadRoute>(path: '/profile/notifications/reminder')
class ReminderLeadRoute extends GoRouteData with $ReminderLeadRoute {
  const ReminderLeadRoute({this.$extra});

  final ReminderLeadArgs? $extra;

  @override
  Page<ReminderLead> buildPage(BuildContext context, GoRouterState state) =>
      SheetPage<ReminderLead>(
        key: state.pageKey,
        builder: (_) => ReminderLeadView(
          initial: $extra?.lead ?? ReminderLead.hours24,
          channels: $extra?.channels,
        ),
      );
}

/// Privacidade (CLI-63): `/profile/privacy`.
@TypedGoRoute<PrivacyRoute>(path: '/profile/privacy')
class PrivacyRoute extends GoRouteData with $PrivacyRoute {
  const PrivacyRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PrivacyView();
}

/// Excluir a sua conta (CLI-64): `/profile/delete-account`.
@TypedGoRoute<DeleteAccountRoute>(path: '/profile/delete-account')
class DeleteAccountRoute extends GoRouteData with $DeleteAccountRoute {
  const DeleteAccountRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DeleteAccountView();
}

/// What the profile links to and is not built yet (help, legal pages,
/// device permissions...): `/profile/topics/<topic>`. A placeholder each.
@TypedGoRoute<ProfileTopicRoute>(path: '/profile/topics/:topic')
class ProfileTopicRoute extends GoRouteData with $ProfileTopicRoute {
  const ProfileTopicRoute({required this.topic});

  final ProfileTopic topic;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProfileTopicView(topic: topic);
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

/// Agendamentos: `/appointments?past=true`.
class AppointmentsRoute extends GoRouteData with $AppointmentsRoute {
  const AppointmentsRoute({this.past = false});

  /// Opens on "Anteriores" instead of "Próximos".
  final bool past;

  @override
  Widget build(BuildContext context, GoRouterState state) => AppointmentsView(
    tab: past ? AppointmentsTab.past : AppointmentsTab.upcoming,
  );
}

/// Descobrir: `/discover?q=<search>&map=true`, with the filters chosen on
/// a sheet a link opened in `$extra`.
class DiscoverRoute extends GoRouteData with $DiscoverRoute {
  const DiscoverRoute({this.q, this.map = false, this.$extra});

  /// What to search for.
  final String? q;

  /// Opens on the map instead of the list.
  final bool map;

  /// The filters to search with; null keeps the ones on the screen.
  final SearchFilters? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      DiscoverView(query: q, map: map, filters: $extra);
}

class FavoritesRoute extends GoRouteData with $FavoritesRoute {
  const FavoritesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const FavoritesView();
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfileView();
}

/// Juntar histórico (CLI-47; spec 008): `/merge-requests/<requestId>`, by
/// a link, a notification (`?from=push`) or an e-mail. Opened from the list
/// of notifications (`?from=notifications`) it is a sheet over it; any
/// other way it is a screen of its own, whose way out is Início when there
/// is nothing below (rule 15). A guest is invited to sign in and comes back
/// to it (rule 16).
@TypedGoRoute<MergeRequestRoute>(path: '/merge-requests/:requestId')
class MergeRequestRoute extends GoRouteData with $MergeRequestRoute {
  const MergeRequestRoute({required this.requestId, this.from});

  final String requestId;

  /// Where it was opened from: `notifications` for the list, `push` for a
  /// notification of the phone.
  final String? from;

  /// The mark of the list of notifications.
  static const String fromNotifications = 'notifications';

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    final view = MergeRequestView(
      key: ValueKey(requestId),
      requestId: requestId,
      asSheet: from == fromNotifications,
    );
    return from == fromNotifications
        ? SheetPage<void>(key: state.pageKey, builder: (_) => view)
        : MaterialPage<void>(key: state.pageKey, child: view);
  }
}
