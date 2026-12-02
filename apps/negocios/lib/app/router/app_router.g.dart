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
