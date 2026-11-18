import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Where a test screen went with `go`: the path of the open route.
extension RouterLocation on GoRouter {
  Uri get uri => routerDelegate.currentConfiguration.uri;
}

/// The stand-in screen of the route [name], shown after `go` or `push`.
Finder routeShown(String name) => find.text('route:$name');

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
        GoRoute(path: '/welcome', builder: (_, _) => stand('welcome')),
        GoRoute(
          path: '/sign-in',
          builder: (_, _) => stand('sign-in'),
          routes: [GoRoute(path: 'code', builder: (_, _) => stand('code'))],
        ),
        GoRoute(path: '/sign-up', builder: (_, _) => stand('sign-up')),
        GoRoute(
          path: '/permissions/:kind',
          builder: (_, state) => stand(state.pathParameters['kind']!),
        ),
        GoRoute(path: '/home', builder: (_, _) => stand('home')),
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
