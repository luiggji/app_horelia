import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

import 'flow_c_fixtures.dart';

/// Where a test screen went with `go`: the path of the open route.
extension RouterLocation on GoRouter {
  Uri get uri => routerDelegate.currentConfiguration.uri;
}

/// The stand-in screen of the route [name], shown after `go` or `push`.
Finder routeShown(String name) => find.text('route:$name');

/// What the stand-in of the reminder sheet answers when tapped.
const ReminderLead leadFromSheet = ReminderLead.hours2;

/// What the stand-in of the filters sheet answers when tapped.
const SearchFilters filtersFromSheet = SearchFilters(maxDistanceKm: 3);

/// What the stand-in of the screen of a service answers when tapped.
const ServiceChoice serviceFromScreen = ServiceChoice(
  service: progressiva,
  optionId: 'medio',
);

extension PumpRouted on WidgetTester {
  /// Pumps [page] at `/start` among stand-ins for the app's routes, so a test
  /// can check where each button leads. The phone size of the V2 screens.
  Future<GoRouter> pumpRouted(Widget page) async {
    await binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => binding.setSurfaceSize(null));
    Widget stand(String name) => Scaffold(body: Text('route:$name'));
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(path: '/start', builder: (_, _) => page),
        GoRoute(
          path: '/sign-in',
          builder: (_, _) => stand('sign-in'),
          routes: [
            GoRoute(path: 'email', builder: (_, _) => stand('email')),
            GoRoute(path: 'code', builder: (_, _) => stand('code')),
          ],
        ),
        GoRoute(path: '/sign-up', builder: (_, _) => stand('sign-up')),
        GoRoute(
          path: '/permissions/:kind',
          builder: (_, state) => stand(state.pathParameters['kind']!),
        ),
        GoRoute(path: '/home', builder: (_, _) => stand('home')),
        GoRoute(
          path: '/appointments',
          builder: (_, _) => stand('appointments'),
        ),
        // One appointment and the screens that open from it (flow E).
        GoRoute(
          path: '/appointments/:id',
          builder: (_, state) =>
              stand('appointment ${state.pathParameters['id']}'),
        ),
        for (final step in const [
          'reschedule',
          'review',
          'cancel',
          'reminder',
          // Right after a booking (flow D).
          'booked',
        ])
          GoRoute(
            path: '/appointments/:id/$step',
            builder: (_, state) => stand('$step ${state.pathParameters['id']}'),
          ),
        GoRoute(path: '/profile', builder: (_, _) => stand('profile')),
        GoRoute(
          path: '/notifications',
          builder: (_, _) => stand('notifications'),
        ),
        GoRoute(path: '/favorites', builder: (_, _) => stand('favorites')),
        // Spec 008: the request of a salon (CLI-47), with where it came from.
        GoRoute(
          path: '/merge-requests/:requestId',
          builder: (_, state) => stand(
            'merge-request ${state.pathParameters['requestId']} '
            '${state.uri.queryParameters['from']}',
          ),
        ),
        GoRoute(path: '/profile/account', builder: (_, _) => stand('account')),
        GoRoute(
          path: '/profile/notifications',
          builder: (_, _) => stand('notification-preferences'),
        ),
        GoRoute(
          path: '/profile/notifications/reminder',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.pop(leadFromSheet),
              child: const Text('route:reminder-lead'),
            ),
          ),
        ),
        GoRoute(path: '/profile/privacy', builder: (_, _) => stand('privacy')),
        GoRoute(
          path: '/profile/delete-account',
          builder: (_, _) => stand('delete-account'),
        ),
        GoRoute(
          path: '/profile/topics/:topic',
          builder: (_, state) =>
              stand('topic ${state.pathParameters['topic']}'),
        ),
        GoRoute(path: '/discover', builder: (_, _) => stand('discover')),
        GoRoute(path: '/discover/search', builder: (_, _) => stand('search')),
        GoRoute(
          path: '/discover/filters',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.pop(filtersFromSheet),
              child: const Text('route:filters'),
            ),
          ),
        ),
        GoRoute(
          path: '/places/:slug',
          builder: (_, state) => stand('place ${state.pathParameters['slug']}'),
        ),
        // The screens of a place (flow C). The service answers with
        // [serviceFromScreen] when tapped, as its real screen does with what
        // the client chose.
        GoRoute(
          path: '/places/:slug/services/:serviceId',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.pop(serviceFromScreen),
              child: Text('route:service ${state.pathParameters['serviceId']}'),
            ),
          ),
        ),
        GoRoute(
          path: '/places/:slug/team/:professionalId',
          builder: (_, state) =>
              stand('professional ${state.pathParameters['professionalId']}'),
        ),
        GoRoute(
          path: '/places/:slug/team/:professionalId/portfolio/:itemId',
          builder: (_, state) =>
              stand('photo ${state.pathParameters['itemId']}'),
        ),
        GoRoute(
          path: '/places/:slug/book',
          builder: (_, state) => stand('book ${state.uri.query}'),
        ),
        GoRoute(
          path: '/places/:slug/book/waitlist',
          builder: (_, state) => stand('waitlist ${state.uri.query}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(
          theme: HoreliaTheme.light(),
          routerConfig: router,
          locale: const Locale('pt', 'BR'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await pump();
    return router;
  }
}
