// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $splashRoute,
  $signInRoute,
  $signUpRoute,
  $permissionRoute,
  $searchRoute,
  $filtersRoute,
  $placeRoute,
  $serviceRoute,
  $professionalRoute,
  $portfolioRoute,
  $bookingRoute,
  $waitlistRoute,
  $bookingDoneRoute,
  $notificationsRoute,
  $appointmentRoute,
  $rescheduleRoute,
  $reviewRoute,
  $cancelRoute,
  $reminderRoute,
  $accountRoute,
  $notificationPreferencesRoute,
  $reminderLeadRoute,
  $privacyRoute,
  $deleteAccountRoute,
  $profileTopicRoute,
  $appShellRoute,
  $mergeRequestRoute,
];

RouteBase get $splashRoute => GoRouteData.$route(
  path: '/',
  hasOverriddenOnExit: false,
  factory: $SplashRoute._fromState,
);

mixin $SplashRoute on GoRouteData {
  static SplashRoute _fromState(GoRouterState state) => const SplashRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signInRoute => GoRouteData.$route(
  path: '/sign-in',
  hasOverriddenOnExit: false,
  factory: $SignInRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'email',
      hasOverriddenOnExit: false,
      factory: $EmailRoute._fromState,
    ),
    GoRouteData.$route(
      path: 'code',
      hasOverriddenOnExit: false,
      factory: $CodeRoute._fromState,
    ),
  ],
);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) => const SignInRoute();

  @override
  String get location => GoRouteData.$location('/sign-in');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $EmailRoute on GoRouteData {
  static EmailRoute _fromState(GoRouterState state) => const EmailRoute();

  @override
  String get location => GoRouteData.$location('/sign-in/email');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CodeRoute on GoRouteData {
  static CodeRoute _fromState(GoRouterState state) =>
      CodeRoute(email: state.uri.queryParameters['email']!);

  CodeRoute get _self => this as CodeRoute;

  @override
  String get location => GoRouteData.$location(
    '/sign-in/code',
    queryParams: {'email': _self.email},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $signUpRoute => GoRouteData.$route(
  path: '/sign-up',
  hasOverriddenOnExit: false,
  factory: $SignUpRoute._fromState,
);

mixin $SignUpRoute on GoRouteData {
  static SignUpRoute _fromState(GoRouterState state) => const SignUpRoute();

  @override
  String get location => GoRouteData.$location('/sign-up');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $permissionRoute => GoRouteData.$route(
  path: '/permissions/:kind',
  hasOverriddenOnExit: false,
  factory: $PermissionRoute._fromState,
);

mixin $PermissionRoute on GoRouteData {
  static PermissionRoute _fromState(GoRouterState state) => PermissionRoute(
    kind: _$PermissionKindEnumMap._$fromName(state.pathParameters['kind']!)!,
    moment:
        _$convertMapValue(
          'moment',
          state.uri.queryParameters,
          _$OfferMomentEnumMap._$fromName,
        ) ??
        OfferMoment.signUp,
  );

  PermissionRoute get _self => this as PermissionRoute;

  @override
  String get location => GoRouteData.$location(
    '/permissions/${Uri.encodeComponent(_$PermissionKindEnumMap[_self.kind]!)}',
    queryParams: {
      if (_self.moment != OfferMoment.signUp)
        'moment': _$OfferMomentEnumMap[_self.moment],
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

const _$PermissionKindEnumMap = {
  PermissionKind.location: 'location',
  PermissionKind.notifications: 'notifications',
};

const _$OfferMomentEnumMap = {
  OfferMoment.signUp: 'sign-up',
  OfferMoment.signIn: 'sign-in',
  OfferMoment.booked: 'booked',
};

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
}

extension<T extends Enum> on Map<T, String> {
  T? _$fromName(String? value) =>
      entries.where((element) => element.value == value).firstOrNull?.key;
}

RouteBase get $searchRoute => GoRouteData.$route(
  path: '/discover/search',
  hasOverriddenOnExit: false,
  factory: $SearchRoute._fromState,
);

mixin $SearchRoute on GoRouteData {
  static SearchRoute _fromState(GoRouterState state) =>
      SearchRoute(q: state.uri.queryParameters['q']);

  SearchRoute get _self => this as SearchRoute;

  @override
  String get location => GoRouteData.$location(
    '/discover/search',
    queryParams: {if (_self.q != null) 'q': _self.q},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $filtersRoute => GoRouteData.$route(
  path: '/discover/filters',
  hasOverriddenOnExit: false,
  factory: $FiltersRoute._fromState,
);

mixin $FiltersRoute on GoRouteData {
  static FiltersRoute _fromState(GoRouterState state) =>
      FiltersRoute($extra: state.extra as FiltersArgs?);

  FiltersRoute get _self => this as FiltersRoute;

  @override
  String get location => GoRouteData.$location('/discover/filters');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $placeRoute => GoRouteData.$route(
  path: '/places/:slug',
  hasOverriddenOnExit: false,
  factory: $PlaceRoute._fromState,
);

mixin $PlaceRoute on GoRouteData {
  static PlaceRoute _fromState(GoRouterState state) => PlaceRoute(
    slug: state.pathParameters['slug']!,
    tab:
        _$convertMapValue(
          'tab',
          state.uri.queryParameters,
          _$PlaceTabEnumMap._$fromName,
        ) ??
        PlaceTab.services,
    $extra: state.extra as ServiceChoice?,
  );

  PlaceRoute get _self => this as PlaceRoute;

  @override
  String get location => GoRouteData.$location(
    '/places/${Uri.encodeComponent(_self.slug)}',
    queryParams: {
      if (_self.tab != PlaceTab.services) 'tab': _$PlaceTabEnumMap[_self.tab],
    },
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

const _$PlaceTabEnumMap = {
  PlaceTab.services: 'services',
  PlaceTab.team: 'team',
  PlaceTab.reviews: 'reviews',
  PlaceTab.about: 'about',
};

RouteBase get $serviceRoute => GoRouteData.$route(
  path: '/places/:slug/services/:serviceId',
  hasOverriddenOnExit: false,
  factory: $ServiceRoute._fromState,
);

mixin $ServiceRoute on GoRouteData {
  static ServiceRoute _fromState(GoRouterState state) => ServiceRoute(
    slug: state.pathParameters['slug']!,
    serviceId: state.pathParameters['serviceId']!,
    $extra: state.extra as ServiceDetailArgs?,
  );

  ServiceRoute get _self => this as ServiceRoute;

  @override
  String get location => GoRouteData.$location(
    '/places/${Uri.encodeComponent(_self.slug)}/services/${Uri.encodeComponent(_self.serviceId)}',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $professionalRoute => GoRouteData.$route(
  path: '/places/:slug/team/:professionalId',
  hasOverriddenOnExit: false,
  factory: $ProfessionalRoute._fromState,
);

mixin $ProfessionalRoute on GoRouteData {
  static ProfessionalRoute _fromState(GoRouterState state) => ProfessionalRoute(
    slug: state.pathParameters['slug']!,
    professionalId: state.pathParameters['professionalId']!,
  );

  ProfessionalRoute get _self => this as ProfessionalRoute;

  @override
  String get location => GoRouteData.$location(
    '/places/${Uri.encodeComponent(_self.slug)}/team/${Uri.encodeComponent(_self.professionalId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $portfolioRoute => GoRouteData.$route(
  path: '/places/:slug/team/:professionalId/portfolio/:itemId',
  hasOverriddenOnExit: false,
  factory: $PortfolioRoute._fromState,
);

mixin $PortfolioRoute on GoRouteData {
  static PortfolioRoute _fromState(GoRouterState state) => PortfolioRoute(
    slug: state.pathParameters['slug']!,
    professionalId: state.pathParameters['professionalId']!,
    itemId: state.pathParameters['itemId']!,
  );

  PortfolioRoute get _self => this as PortfolioRoute;

  @override
  String get location => GoRouteData.$location(
    '/places/${Uri.encodeComponent(_self.slug)}/team/${Uri.encodeComponent(_self.professionalId)}/portfolio/${Uri.encodeComponent(_self.itemId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $bookingRoute => GoRouteData.$route(
  path: '/places/:slug/book',
  hasOverriddenOnExit: false,
  factory: $BookingRoute._fromState,
);

mixin $BookingRoute on GoRouteData {
  static BookingRoute _fromState(GoRouterState state) => BookingRoute(
    slug: state.pathParameters['slug']!,
    services:
        state.uri.queryParametersAll['services']?.map((e) => e).toList() ??
        const [],
    professional: state.uri.queryParameters['professional'],
    day: state.uri.queryParameters['day'],
  );

  BookingRoute get _self => this as BookingRoute;

  @override
  String get location => GoRouteData.$location(
    '/places/${Uri.encodeComponent(_self.slug)}/book',
    queryParams: {
      if (!_$iterablesEqual(_self.services, const []))
        'services': _self.services.map((e) => e).toList(),
      if (_self.professional != null) 'professional': _self.professional,
      if (_self.day != null) 'day': _self.day,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

bool _$iterablesEqual<T>(Iterable<T>? iterable1, Iterable<T>? iterable2) {
  if (identical(iterable1, iterable2)) return true;
  if (iterable1 == null || iterable2 == null) return false;
  final iterator1 = iterable1.iterator;
  final iterator2 = iterable2.iterator;
  while (true) {
    final hasNext1 = iterator1.moveNext();
    final hasNext2 = iterator2.moveNext();
    if (hasNext1 != hasNext2) return false;
    if (!hasNext1) return true;
    if (iterator1.current != iterator2.current) return false;
  }
}

RouteBase get $waitlistRoute => GoRouteData.$route(
  path: '/places/:slug/book/waitlist',
  hasOverriddenOnExit: false,
  factory: $WaitlistRoute._fromState,
);

mixin $WaitlistRoute on GoRouteData {
  static WaitlistRoute _fromState(GoRouterState state) => WaitlistRoute(
    slug: state.pathParameters['slug']!,
    day: state.uri.queryParameters['day']!,
    services:
        state.uri.queryParametersAll['services']?.map((e) => e).toList() ??
        const [],
    professional: state.uri.queryParameters['professional'],
  );

  WaitlistRoute get _self => this as WaitlistRoute;

  @override
  String get location => GoRouteData.$location(
    '/places/${Uri.encodeComponent(_self.slug)}/book/waitlist',
    queryParams: {
      'day': _self.day,
      if (!_$iterablesEqual(_self.services, const []))
        'services': _self.services.map((e) => e).toList(),
      if (_self.professional != null) 'professional': _self.professional,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $bookingDoneRoute => GoRouteData.$route(
  path: '/appointments/:id/booked',
  hasOverriddenOnExit: false,
  factory: $BookingDoneRoute._fromState,
);

mixin $BookingDoneRoute on GoRouteData {
  static BookingDoneRoute _fromState(GoRouterState state) =>
      BookingDoneRoute(id: state.pathParameters['id']!);

  BookingDoneRoute get _self => this as BookingDoneRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments/${Uri.encodeComponent(_self.id)}/booked',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $notificationsRoute => GoRouteData.$route(
  path: '/notifications',
  hasOverriddenOnExit: false,
  factory: $NotificationsRoute._fromState,
);

mixin $NotificationsRoute on GoRouteData {
  static NotificationsRoute _fromState(GoRouterState state) =>
      NotificationsRoute(
        offer: state.uri.queryParameters['offer'],
        from: state.uri.queryParameters['from'],
      );

  NotificationsRoute get _self => this as NotificationsRoute;

  @override
  String get location => GoRouteData.$location(
    '/notifications',
    queryParams: {
      if (_self.offer != null) 'offer': _self.offer,
      if (_self.from != null) 'from': _self.from,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $appointmentRoute => GoRouteData.$route(
  path: '/appointments/:id',
  hasOverriddenOnExit: false,
  factory: $AppointmentRoute._fromState,
);

mixin $AppointmentRoute on GoRouteData {
  static AppointmentRoute _fromState(GoRouterState state) => AppointmentRoute(
    id: state.pathParameters['id']!,
    from: state.uri.queryParameters['from'],
  );

  AppointmentRoute get _self => this as AppointmentRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments/${Uri.encodeComponent(_self.id)}',
    queryParams: {if (_self.from != null) 'from': _self.from},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $rescheduleRoute => GoRouteData.$route(
  path: '/appointments/:id/reschedule',
  hasOverriddenOnExit: false,
  factory: $RescheduleRoute._fromState,
);

mixin $RescheduleRoute on GoRouteData {
  static RescheduleRoute _fromState(GoRouterState state) =>
      RescheduleRoute(id: state.pathParameters['id']!);

  RescheduleRoute get _self => this as RescheduleRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments/${Uri.encodeComponent(_self.id)}/reschedule',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $reviewRoute => GoRouteData.$route(
  path: '/appointments/:id/review',
  hasOverriddenOnExit: false,
  factory: $ReviewRoute._fromState,
);

mixin $ReviewRoute on GoRouteData {
  static ReviewRoute _fromState(GoRouterState state) => ReviewRoute(
    id: state.pathParameters['id']!,
    from: state.uri.queryParameters['from'],
    $extra: state.extra as Appointment?,
  );

  ReviewRoute get _self => this as ReviewRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments/${Uri.encodeComponent(_self.id)}/review',
    queryParams: {if (_self.from != null) 'from': _self.from},
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $cancelRoute => GoRouteData.$route(
  path: '/appointments/:id/cancel',
  hasOverriddenOnExit: false,
  factory: $CancelRoute._fromState,
);

mixin $CancelRoute on GoRouteData {
  static CancelRoute _fromState(GoRouterState state) => CancelRoute(
    id: state.pathParameters['id']!,
    $extra: state.extra as Appointment?,
  );

  CancelRoute get _self => this as CancelRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments/${Uri.encodeComponent(_self.id)}/cancel',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $reminderRoute => GoRouteData.$route(
  path: '/appointments/:id/reminder',
  hasOverriddenOnExit: false,
  factory: $ReminderRoute._fromState,
);

mixin $ReminderRoute on GoRouteData {
  static ReminderRoute _fromState(GoRouterState state) => ReminderRoute(
    id: state.pathParameters['id']!,
    $extra: state.extra as Appointment?,
  );

  ReminderRoute get _self => this as ReminderRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments/${Uri.encodeComponent(_self.id)}/reminder',
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $accountRoute => GoRouteData.$route(
  path: '/profile/account',
  hasOverriddenOnExit: false,
  factory: $AccountRoute._fromState,
);

mixin $AccountRoute on GoRouteData {
  static AccountRoute _fromState(GoRouterState state) => const AccountRoute();

  @override
  String get location => GoRouteData.$location('/profile/account');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $notificationPreferencesRoute => GoRouteData.$route(
  path: '/profile/notifications',
  hasOverriddenOnExit: false,
  factory: $NotificationPreferencesRoute._fromState,
);

mixin $NotificationPreferencesRoute on GoRouteData {
  static NotificationPreferencesRoute _fromState(GoRouterState state) =>
      const NotificationPreferencesRoute();

  @override
  String get location => GoRouteData.$location('/profile/notifications');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $reminderLeadRoute => GoRouteData.$route(
  path: '/profile/notifications/reminder',
  hasOverriddenOnExit: false,
  factory: $ReminderLeadRoute._fromState,
);

mixin $ReminderLeadRoute on GoRouteData {
  static ReminderLeadRoute _fromState(GoRouterState state) => ReminderLeadRoute(
    $extra:
        state.extra as ({NotificationChannels? channels, ReminderLead lead})?,
  );

  ReminderLeadRoute get _self => this as ReminderLeadRoute;

  @override
  String get location =>
      GoRouteData.$location('/profile/notifications/reminder');

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

RouteBase get $privacyRoute => GoRouteData.$route(
  path: '/profile/privacy',
  hasOverriddenOnExit: false,
  factory: $PrivacyRoute._fromState,
);

mixin $PrivacyRoute on GoRouteData {
  static PrivacyRoute _fromState(GoRouterState state) => const PrivacyRoute();

  @override
  String get location => GoRouteData.$location('/profile/privacy');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $deleteAccountRoute => GoRouteData.$route(
  path: '/profile/delete-account',
  hasOverriddenOnExit: false,
  factory: $DeleteAccountRoute._fromState,
);

mixin $DeleteAccountRoute on GoRouteData {
  static DeleteAccountRoute _fromState(GoRouterState state) =>
      const DeleteAccountRoute();

  @override
  String get location => GoRouteData.$location('/profile/delete-account');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $profileTopicRoute => GoRouteData.$route(
  path: '/profile/topics/:topic',
  hasOverriddenOnExit: false,
  factory: $ProfileTopicRoute._fromState,
);

mixin $ProfileTopicRoute on GoRouteData {
  static ProfileTopicRoute _fromState(GoRouterState state) => ProfileTopicRoute(
    topic: _$ProfileTopicEnumMap._$fromName(state.pathParameters['topic']!)!,
  );

  ProfileTopicRoute get _self => this as ProfileTopicRoute;

  @override
  String get location => GoRouteData.$location(
    '/profile/topics/${Uri.encodeComponent(_$ProfileTopicEnumMap[_self.topic]!)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

const _$ProfileTopicEnumMap = {
  ProfileTopic.help: 'help',
  ProfileTopic.legal: 'legal',
  ProfileTopic.terms: 'terms',
  ProfileTopic.privacyPolicy: 'privacy-policy',
  ProfileTopic.business: 'business',
  ProfileTopic.dataExport: 'data-export',
  ProfileTopic.locationPermission: 'location-permission',
  ProfileTopic.photosPermission: 'photos-permission',
  ProfileTopic.changePhoto: 'change-photo',
};

RouteBase get $appShellRoute => StatefulShellRouteData.$route(
  factory: $AppShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/home',
          hasOverriddenOnExit: false,
          factory: $HomeRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/appointments',
          hasOverriddenOnExit: false,
          factory: $AppointmentsRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/discover',
          hasOverriddenOnExit: false,
          factory: $DiscoverRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/favorites',
          hasOverriddenOnExit: false,
          factory: $FavoritesRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/profile',
          hasOverriddenOnExit: false,
          factory: $ProfileRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteExtension on AppShellRoute {
  static AppShellRoute _fromState(GoRouterState state) => const AppShellRoute();
}

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/home');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $AppointmentsRoute on GoRouteData {
  static AppointmentsRoute _fromState(GoRouterState state) => AppointmentsRoute(
    past:
        _$convertMapValue('past', state.uri.queryParameters, _$boolConverter) ??
        false,
  );

  AppointmentsRoute get _self => this as AppointmentsRoute;

  @override
  String get location => GoRouteData.$location(
    '/appointments',
    queryParams: {if (_self.past != false) 'past': _self.past.toString()},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DiscoverRoute on GoRouteData {
  static DiscoverRoute _fromState(GoRouterState state) => DiscoverRoute(
    q: state.uri.queryParameters['q'],
    map:
        _$convertMapValue('map', state.uri.queryParameters, _$boolConverter) ??
        false,
    $extra: state.extra as SearchFilters?,
  );

  DiscoverRoute get _self => this as DiscoverRoute;

  @override
  String get location => GoRouteData.$location(
    '/discover',
    queryParams: {
      if (_self.q != null) 'q': _self.q,
      if (_self.map != false) 'map': _self.map.toString(),
    },
  );

  @override
  void go(BuildContext context) => context.go(location, extra: _self.$extra);

  @override
  Future<T?> push<T>(BuildContext context) =>
      context.push<T>(location, extra: _self.$extra);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location, extra: _self.$extra);

  @override
  void replace(BuildContext context) =>
      context.replace(location, extra: _self.$extra);
}

mixin $FavoritesRoute on GoRouteData {
  static FavoritesRoute _fromState(GoRouterState state) =>
      const FavoritesRoute();

  @override
  String get location => GoRouteData.$location('/favorites');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileRoute on GoRouteData {
  static ProfileRoute _fromState(GoRouterState state) => const ProfileRoute();

  @override
  String get location => GoRouteData.$location('/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

bool _$boolConverter(String value) {
  switch (value) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      throw UnsupportedError('Cannot convert "$value" into a bool.');
  }
}

RouteBase get $mergeRequestRoute => GoRouteData.$route(
  path: '/merge-requests/:requestId',
  hasOverriddenOnExit: false,
  factory: $MergeRequestRoute._fromState,
);

mixin $MergeRequestRoute on GoRouteData {
  static MergeRequestRoute _fromState(GoRouterState state) => MergeRequestRoute(
    requestId: state.pathParameters['requestId']!,
    from: state.uri.queryParameters['from'],
  );

  MergeRequestRoute get _self => this as MergeRequestRoute;

  @override
  String get location => GoRouteData.$location(
    '/merge-requests/${Uri.encodeComponent(_self.requestId)}',
    queryParams: {if (_self.from != null) 'from': _self.from},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
