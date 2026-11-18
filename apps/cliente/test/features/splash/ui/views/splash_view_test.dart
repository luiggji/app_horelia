import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_state.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';

class _MockSplashViewModel extends MockCubit<SplashState>
    implements SplashViewModel;

Future<void> _ready(BuildContext context) async {}

void main() {
  late _MockSplashViewModel cubit;

  setUp(() {
    cubit = _MockSplashViewModel();
    when(() => cubit.start()).thenAnswer((_) async {});
    when(() => cubit.isClosed).thenReturn(false);
    getIt.registerFactory<SplashViewModel>(() => cubit);
  });

  tearDown(getIt.reset);

  testWidgets('shows the brand while loading and starts the cubit', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(const SplashState.loading());

    await tester.pumpApp(const SplashView(prepare: _ready));
    await tester.pump();

    expect(find.byType(HSplash), findsOneWidget);
    expect(find.text(l10n.brandTagline.toUpperCase()), findsOneWidget);
    verify(() => cubit.start()).called(1);
  });

  testWidgets('starts anyway when the images take too long', (tester) async {
    when(() => cubit.state).thenReturn(const SplashState.initial());

    await tester.pumpApp(SplashView(prepare: (_) => Completer<void>().future));
    verifyNever(() => cubit.start());

    await tester.pump(SplashContent.maxPreparation);
    verify(() => cubit.start()).called(1);
  });

  testWidgets('shows the brand before starting', (tester) async {
    when(() => cubit.state).thenReturn(const SplashState.initial());

    await tester.pumpApp(const SplashView(prepare: _ready));
    await tester.pump();

    expect(find.byType(HSplash), findsOneWidget);
  });

  testWidgets('offers a retry when there is no connection', (tester) async {
    when(() => cubit.state)
        .thenReturn(const SplashState.failure(NetworkFailure()));

    await tester.pumpApp(const SplashView(prepare: _ready));
    await tester.pump();

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => cubit.start()).called(2);
  });

  testWidgets('goes to the Início tab when ready', (tester) async {
    whenListen(
      cubit,
      Stream.value(const SplashState.success(StartDestination.home)),
      initialState: const SplashState.loading(),
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const SplashView(prepare: _ready),
        ),
        GoRoute(path: '/home', builder: (_, _) => const Text('Início')),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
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
    await tester.pumpAndSettle();

    expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
  });
}
