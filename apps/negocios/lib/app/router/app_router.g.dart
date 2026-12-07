// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $signInRoute,
  $codeRoute,
  $establishmentsRoute,
  $agendaRoute,
  $appointmentRoute,
  $reviewsRoute,
  $salonRoute,
  $servicesRoute,
  $newServiceRoute,
  $serviceRoute,
  $teamRoute,
  $newStaffMemberRoute,
  $staffMemberRoute,
  $hoursRoute,
  $timeOffRoute,
  $rulesRoute,
  $identityRoute,
  $photosRoute,
  $toDecideRoute,
  $bookRoute,
  $clientsRoute,
  $clientRoute,
  $rescheduleRoute,
  $updateRoute,
  $salonHomeRoute,
  $inviteRoute,
  $joinRoute,
  $termsRoute,
  $secondStepRoute,
  $secondStepEnrollRoute,
  $accountSecurityRoute,
  $registrationRoute,
  $startRoute,
  $teamAccessRoute,
  $summaryRoute,
  $webNotificationsRoute,
];

RouteBase get $signInRoute => GoRouteData.$route(
  path: '/sign-in',
  hasOverriddenOnExit: false,
  factory: $SignInRoute._fromState,
);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) =>
      SignInRoute(from: state.uri.queryParameters['from']);

  SignInRoute get _self => this as SignInRoute;

  @override
  String get location => GoRouteData.$location(
    '/sign-in',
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

RouteBase get $codeRoute => GoRouteData.$route(
  path: '/sign-in/code',
  hasOverriddenOnExit: false,
  factory: $CodeRoute._fromState,
);

mixin $CodeRoute on GoRouteData {
  static CodeRoute _fromState(GoRouterState state) => CodeRoute(
    from: state.uri.queryParameters['from'],
    $extra: state.extra as EmailAddress?,
  );

  CodeRoute get _self => this as CodeRoute;

  @override
  String get location => GoRouteData.$location(
    '/sign-in/code',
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

RouteBase get $establishmentsRoute => GoRouteData.$route(
  path: '/establishments',
  hasOverriddenOnExit: false,
  factory: $EstablishmentsRoute._fromState,
);

mixin $EstablishmentsRoute on GoRouteData {
  static EstablishmentsRoute _fromState(GoRouterState state) =>
      EstablishmentsRoute(
        list: _$convertMapValue(
          'list',
          state.uri.queryParameters,
          _$boolConverter,
        ),
      );

  EstablishmentsRoute get _self => this as EstablishmentsRoute;

  @override
  String get location => GoRouteData.$location(
    '/establishments',
    queryParams: {if (_self.list != null) 'list': _self.list!.toString()},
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

T? _$convertMapValue<T>(
  String key,
  Map<String, String> map,
  T? Function(String) converter,
) {
  final value = map[key];
  return value == null ? null : converter(value);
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

RouteBase get $agendaRoute => GoRouteData.$route(
  path: '/e/:establishmentId/agenda',
  hasOverriddenOnExit: false,
  factory: $AgendaRoute._fromState,
);

mixin $AgendaRoute on GoRouteData {
  static AgendaRoute _fromState(GoRouterState state) => AgendaRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    date: state.uri.queryParameters['date'],
    view: state.uri.queryParameters['view'],
    staff: state.uri.queryParameters['staff'],
  );

  AgendaRoute get _self => this as AgendaRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/agenda',
    queryParams: {
      if (_self.date != null) 'date': _self.date,
      if (_self.view != null) 'view': _self.view,
      if (_self.staff != null) 'staff': _self.staff,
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
  path: '/e/:establishmentId/appointments/:appointmentId',
  hasOverriddenOnExit: false,
  factory: $AppointmentRoute._fromState,
);

mixin $AppointmentRoute on GoRouteData {
  static AppointmentRoute _fromState(GoRouterState state) => AppointmentRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    appointmentId: state.pathParameters['appointmentId']!,
  );

  AppointmentRoute get _self => this as AppointmentRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/appointments/${Uri.encodeComponent(_self.appointmentId)}',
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

RouteBase get $reviewsRoute => GoRouteData.$route(
  path: '/e/:establishmentId/reviews',
  hasOverriddenOnExit: false,
  factory: $ReviewsRoute._fromState,
);

mixin $ReviewsRoute on GoRouteData {
  static ReviewsRoute _fromState(GoRouterState state) =>
      ReviewsRoute(establishmentId: state.pathParameters['establishmentId']!);

  ReviewsRoute get _self => this as ReviewsRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/reviews',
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

RouteBase get $salonRoute => GoRouteData.$route(
  path: '/e/:establishmentId/salon',
  hasOverriddenOnExit: false,
  factory: $SalonRoute._fromState,
);

mixin $SalonRoute on GoRouteData {
  static SalonRoute _fromState(GoRouterState state) =>
      SalonRoute(establishmentId: state.pathParameters['establishmentId']!);

  SalonRoute get _self => this as SalonRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/salon',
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

RouteBase get $servicesRoute => GoRouteData.$route(
  path: '/e/:establishmentId/services',
  hasOverriddenOnExit: false,
  factory: $ServicesRoute._fromState,
);

mixin $ServicesRoute on GoRouteData {
  static ServicesRoute _fromState(GoRouterState state) =>
      ServicesRoute(establishmentId: state.pathParameters['establishmentId']!);

  ServicesRoute get _self => this as ServicesRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/services',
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

RouteBase get $newServiceRoute => GoRouteData.$route(
  path: '/e/:establishmentId/services/new',
  hasOverriddenOnExit: true,
  factory: $NewServiceRoute._fromState,
);

mixin $NewServiceRoute on GoRouteData {
  static NewServiceRoute _fromState(GoRouterState state) => NewServiceRoute(
    establishmentId: state.pathParameters['establishmentId']!,
  );

  NewServiceRoute get _self => this as NewServiceRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/services/new',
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

RouteBase get $serviceRoute => GoRouteData.$route(
  path: '/e/:establishmentId/services/:serviceId',
  hasOverriddenOnExit: true,
  factory: $ServiceRoute._fromState,
);

mixin $ServiceRoute on GoRouteData {
  static ServiceRoute _fromState(GoRouterState state) => ServiceRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    serviceId: state.pathParameters['serviceId']!,
  );

  ServiceRoute get _self => this as ServiceRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/services/${Uri.encodeComponent(_self.serviceId)}',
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

RouteBase get $teamRoute => GoRouteData.$route(
  path: '/e/:establishmentId/team',
  hasOverriddenOnExit: false,
  factory: $TeamRoute._fromState,
);

mixin $TeamRoute on GoRouteData {
  static TeamRoute _fromState(GoRouterState state) =>
      TeamRoute(establishmentId: state.pathParameters['establishmentId']!);

  TeamRoute get _self => this as TeamRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/team',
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

RouteBase get $newStaffMemberRoute => GoRouteData.$route(
  path: '/e/:establishmentId/team/new',
  hasOverriddenOnExit: true,
  factory: $NewStaffMemberRoute._fromState,
);

mixin $NewStaffMemberRoute on GoRouteData {
  static NewStaffMemberRoute _fromState(GoRouterState state) =>
      NewStaffMemberRoute(
        establishmentId: state.pathParameters['establishmentId']!,
      );

  NewStaffMemberRoute get _self => this as NewStaffMemberRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/team/new',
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

RouteBase get $staffMemberRoute => GoRouteData.$route(
  path: '/e/:establishmentId/team/:staffMemberId',
  hasOverriddenOnExit: true,
  factory: $StaffMemberRoute._fromState,
);

mixin $StaffMemberRoute on GoRouteData {
  static StaffMemberRoute _fromState(GoRouterState state) => StaffMemberRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    staffMemberId: state.pathParameters['staffMemberId']!,
  );

  StaffMemberRoute get _self => this as StaffMemberRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/team/${Uri.encodeComponent(_self.staffMemberId)}',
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

RouteBase get $hoursRoute => GoRouteData.$route(
  path: '/e/:establishmentId/hours',
  hasOverriddenOnExit: true,
  factory: $HoursRoute._fromState,
);

mixin $HoursRoute on GoRouteData {
  static HoursRoute _fromState(GoRouterState state) =>
      HoursRoute(establishmentId: state.pathParameters['establishmentId']!);

  HoursRoute get _self => this as HoursRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/hours',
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

RouteBase get $timeOffRoute => GoRouteData.$route(
  path: '/e/:establishmentId/time-off',
  hasOverriddenOnExit: true,
  factory: $TimeOffRoute._fromState,
);

mixin $TimeOffRoute on GoRouteData {
  static TimeOffRoute _fromState(GoRouterState state) => TimeOffRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    staff: state.uri.queryParameters['staff'],
  );

  TimeOffRoute get _self => this as TimeOffRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/time-off',
    queryParams: {if (_self.staff != null) 'staff': _self.staff},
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

RouteBase get $rulesRoute => GoRouteData.$route(
  path: '/e/:establishmentId/rules',
  hasOverriddenOnExit: true,
  factory: $RulesRoute._fromState,
);

mixin $RulesRoute on GoRouteData {
  static RulesRoute _fromState(GoRouterState state) =>
      RulesRoute(establishmentId: state.pathParameters['establishmentId']!);

  RulesRoute get _self => this as RulesRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/rules',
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

RouteBase get $identityRoute => GoRouteData.$route(
  path: '/e/:establishmentId/identity',
  hasOverriddenOnExit: true,
  factory: $IdentityRoute._fromState,
);

mixin $IdentityRoute on GoRouteData {
  static IdentityRoute _fromState(GoRouterState state) =>
      IdentityRoute(establishmentId: state.pathParameters['establishmentId']!);

  IdentityRoute get _self => this as IdentityRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/identity',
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

RouteBase get $photosRoute => GoRouteData.$route(
  path: '/e/:establishmentId/photos',
  hasOverriddenOnExit: false,
  factory: $PhotosRoute._fromState,
);

mixin $PhotosRoute on GoRouteData {
  static PhotosRoute _fromState(GoRouterState state) => PhotosRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    kind: state.uri.queryParameters['kind'],
    staff: state.uri.queryParameters['staff'],
    service: state.uri.queryParameters['service'],
  );

  PhotosRoute get _self => this as PhotosRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/photos',
    queryParams: {
      if (_self.kind != null) 'kind': _self.kind,
      if (_self.staff != null) 'staff': _self.staff,
      if (_self.service != null) 'service': _self.service,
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

RouteBase get $toDecideRoute => GoRouteData.$route(
  path: '/e/:establishmentId/to-decide',
  hasOverriddenOnExit: false,
  factory: $ToDecideRoute._fromState,
);

mixin $ToDecideRoute on GoRouteData {
  static ToDecideRoute _fromState(GoRouterState state) =>
      ToDecideRoute(establishmentId: state.pathParameters['establishmentId']!);

  ToDecideRoute get _self => this as ToDecideRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/to-decide',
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

RouteBase get $bookRoute => GoRouteData.$route(
  path: '/e/:establishmentId/book',
  hasOverriddenOnExit: false,
  factory: $BookRoute._fromState,
);

mixin $BookRoute on GoRouteData {
  static BookRoute _fromState(GoRouterState state) => BookRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    client: state.uri.queryParameters['client'],
    date: state.uri.queryParameters['date'],
    staff: state.uri.queryParameters['staff'],
  );

  BookRoute get _self => this as BookRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/book',
    queryParams: {
      if (_self.client != null) 'client': _self.client,
      if (_self.date != null) 'date': _self.date,
      if (_self.staff != null) 'staff': _self.staff,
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

RouteBase get $clientsRoute => GoRouteData.$route(
  path: '/e/:establishmentId/clients',
  hasOverriddenOnExit: false,
  factory: $ClientsRoute._fromState,
);

mixin $ClientsRoute on GoRouteData {
  static ClientsRoute _fromState(GoRouterState state) => ClientsRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    q: state.uri.queryParameters['q'],
  );

  ClientsRoute get _self => this as ClientsRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/clients',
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

RouteBase get $clientRoute => GoRouteData.$route(
  path: '/e/:establishmentId/clients/:clientId',
  hasOverriddenOnExit: false,
  factory: $ClientRoute._fromState,
);

mixin $ClientRoute on GoRouteData {
  static ClientRoute _fromState(GoRouterState state) => ClientRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    clientId: state.pathParameters['clientId']!,
  );

  ClientRoute get _self => this as ClientRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/clients/${Uri.encodeComponent(_self.clientId)}',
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
  path: '/e/:establishmentId/appointments/:appointmentId/reschedule',
  hasOverriddenOnExit: false,
  factory: $RescheduleRoute._fromState,
);

mixin $RescheduleRoute on GoRouteData {
  static RescheduleRoute _fromState(GoRouterState state) => RescheduleRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    appointmentId: state.pathParameters['appointmentId']!,
  );

  RescheduleRoute get _self => this as RescheduleRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/appointments/${Uri.encodeComponent(_self.appointmentId)}/reschedule',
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

RouteBase get $updateRoute => GoRouteData.$route(
  path: '/update',
  hasOverriddenOnExit: false,
  factory: $UpdateRoute._fromState,
);

mixin $UpdateRoute on GoRouteData {
  static UpdateRoute _fromState(GoRouterState state) =>
      UpdateRoute(from: state.uri.queryParameters['from']);

  UpdateRoute get _self => this as UpdateRoute;

  @override
  String get location => GoRouteData.$location(
    '/update',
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

RouteBase get $salonHomeRoute => GoRouteData.$route(
  path: '/e/:establishmentId',
  hasOverriddenOnExit: false,
  factory: $SalonHomeRoute._fromState,
);

mixin $SalonHomeRoute on GoRouteData {
  static SalonHomeRoute _fromState(GoRouterState state) =>
      SalonHomeRoute(establishmentId: state.pathParameters['establishmentId']!);

  SalonHomeRoute get _self => this as SalonHomeRoute;

  @override
  String get location =>
      GoRouteData.$location('/e/${Uri.encodeComponent(_self.establishmentId)}');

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

RouteBase get $inviteRoute => GoRouteData.$route(
  path: '/invite/:invitationId',
  hasOverriddenOnExit: false,
  factory: $InviteRoute._fromState,
);

mixin $InviteRoute on GoRouteData {
  static InviteRoute _fromState(GoRouterState state) =>
      InviteRoute(invitationId: state.pathParameters['invitationId']!);

  InviteRoute get _self => this as InviteRoute;

  @override
  String get location => GoRouteData.$location(
    '/invite/${Uri.encodeComponent(_self.invitationId)}',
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

RouteBase get $joinRoute => GoRouteData.$route(
  path: '/join',
  hasOverriddenOnExit: false,
  factory: $JoinRoute._fromState,
);

mixin $JoinRoute on GoRouteData {
  static JoinRoute _fromState(GoRouterState state) =>
      JoinRoute(token: state.uri.queryParameters['token']);

  JoinRoute get _self => this as JoinRoute;

  @override
  String get location => GoRouteData.$location(
    '/join',
    queryParams: {if (_self.token != null) 'token': _self.token},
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

RouteBase get $termsRoute => GoRouteData.$route(
  path: '/e/:establishmentId/terms',
  hasOverriddenOnExit: false,
  factory: $TermsRoute._fromState,
);

mixin $TermsRoute on GoRouteData {
  static TermsRoute _fromState(GoRouterState state) => TermsRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    from: state.uri.queryParameters['from'],
  );

  TermsRoute get _self => this as TermsRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/terms',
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

RouteBase get $secondStepRoute => GoRouteData.$route(
  path: '/second-step',
  hasOverriddenOnExit: false,
  factory: $SecondStepRoute._fromState,
);

mixin $SecondStepRoute on GoRouteData {
  static SecondStepRoute _fromState(GoRouterState state) =>
      SecondStepRoute(from: state.uri.queryParameters['from']);

  SecondStepRoute get _self => this as SecondStepRoute;

  @override
  String get location => GoRouteData.$location(
    '/second-step',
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

RouteBase get $secondStepEnrollRoute => GoRouteData.$route(
  path: '/second-step/enroll',
  hasOverriddenOnExit: false,
  factory: $SecondStepEnrollRoute._fromState,
);

mixin $SecondStepEnrollRoute on GoRouteData {
  static SecondStepEnrollRoute _fromState(GoRouterState state) =>
      SecondStepEnrollRoute(
        from: state.uri.queryParameters['from'],
        optional: _$convertMapValue(
          'optional',
          state.uri.queryParameters,
          _$boolConverter,
        ),
      );

  SecondStepEnrollRoute get _self => this as SecondStepEnrollRoute;

  @override
  String get location => GoRouteData.$location(
    '/second-step/enroll',
    queryParams: {
      if (_self.from != null) 'from': _self.from,
      if (_self.optional != null) 'optional': _self.optional!.toString(),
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

RouteBase get $accountSecurityRoute => GoRouteData.$route(
  path: '/account/security',
  hasOverriddenOnExit: false,
  factory: $AccountSecurityRoute._fromState,
);

mixin $AccountSecurityRoute on GoRouteData {
  static AccountSecurityRoute _fromState(GoRouterState state) =>
      AccountSecurityRoute(salon: state.uri.queryParameters['salon']);

  AccountSecurityRoute get _self => this as AccountSecurityRoute;

  @override
  String get location => GoRouteData.$location(
    '/account/security',
    queryParams: {if (_self.salon != null) 'salon': _self.salon},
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

RouteBase get $registrationRoute => GoRouteData.$route(
  path: '/e/:establishmentId/registration',
  hasOverriddenOnExit: true,
  factory: $RegistrationRoute._fromState,
);

mixin $RegistrationRoute on GoRouteData {
  static RegistrationRoute _fromState(GoRouterState state) => RegistrationRoute(
    establishmentId: state.pathParameters['establishmentId']!,
  );

  RegistrationRoute get _self => this as RegistrationRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/registration',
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

RouteBase get $startRoute => GoRouteData.$route(
  path: '/e/:establishmentId/start',
  hasOverriddenOnExit: false,
  factory: $StartRoute._fromState,
);

mixin $StartRoute on GoRouteData {
  static StartRoute _fromState(GoRouterState state) =>
      StartRoute(establishmentId: state.pathParameters['establishmentId']!);

  StartRoute get _self => this as StartRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/start',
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

RouteBase get $teamAccessRoute => GoRouteData.$route(
  path: '/e/:establishmentId/access',
  hasOverriddenOnExit: false,
  factory: $TeamAccessRoute._fromState,
);

mixin $TeamAccessRoute on GoRouteData {
  static TeamAccessRoute _fromState(GoRouterState state) => TeamAccessRoute(
    establishmentId: state.pathParameters['establishmentId']!,
  );

  TeamAccessRoute get _self => this as TeamAccessRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/access',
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

RouteBase get $summaryRoute => GoRouteData.$route(
  path: '/e/:establishmentId/summary',
  hasOverriddenOnExit: false,
  factory: $SummaryRoute._fromState,
);

mixin $SummaryRoute on GoRouteData {
  static SummaryRoute _fromState(GoRouterState state) => SummaryRoute(
    establishmentId: state.pathParameters['establishmentId']!,
    month: state.uri.queryParameters['month'],
  );

  SummaryRoute get _self => this as SummaryRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/summary',
    queryParams: {if (_self.month != null) 'month': _self.month},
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

RouteBase get $webNotificationsRoute => GoRouteData.$route(
  path: '/e/:establishmentId/notifications',
  hasOverriddenOnExit: false,
  factory: $WebNotificationsRoute._fromState,
);

mixin $WebNotificationsRoute on GoRouteData {
  static WebNotificationsRoute _fromState(GoRouterState state) =>
      WebNotificationsRoute(
        establishmentId: state.pathParameters['establishmentId']!,
      );

  WebNotificationsRoute get _self => this as WebNotificationsRoute;

  @override
  String get location => GoRouteData.$location(
    '/e/${Uri.encodeComponent(_self.establishmentId)}/notifications',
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
