import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_app.dart';

void main() {
  group('sessionRedirect', () {
    late MockAuthRepository auth;
    late StreamController<AuthSession> sessions;
    late SessionListenable session;

    setUp(() async {
      auth = MockAuthRepository();
      sessions = StreamController<AuthSession>.broadcast();
      when(auth.watchSession).thenAnswer((_) => sessions.stream);
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.none));
      session = SessionListenable(auth);
      await session.start();
    });
    tearDown(() async {
      session.dispose();
      await sessions.close();
    });

    test('without a session every route goes to the sign-in and back', () {
      expect(session.ready, isTrue);
      expect(
        sessionRedirect(session, Uri.parse('/e/abc/agenda?date=2026-11-27')),
        '/sign-in?from=%2Fe%2Fabc%2Fagenda%3Fdate%3D2026-11-27',
      );
      expect(sessionRedirect(session, Uri.parse('/')), '/sign-in');
      expect(sessionRedirect(session, Uri.parse('/sign-in')), isNull);
      expect(sessionRedirect(session, Uri.parse('/sign-in/code')), isNull);
    });

    test('out on a step of the gate, she comes back to where it led', () {
      expect(
        sessionRedirect(
          session,
          Uri.parse('/second-step?from=%2Fe%2Fabc%2Fagenda'),
        ),
        '/sign-in?from=%2Fe%2Fabc%2Fagenda',
      );
      expect(
        sessionRedirect(session, Uri.parse('/second-step/enroll')),
        '/sign-in',
      );
      expect(
        sessionRedirect(
          session,
          Uri.parse('/second-step?from=https%3A%2F%2Fother.site'),
        ),
        '/sign-in',
      );
    });

    test('with a session the sign-in goes to where she was going', () async {
      sessions.add(AuthSession.signedIn);
      await Future<void>.delayed(Duration.zero);
      expect(session.signedIn, isTrue);
      expect(
        sessionRedirect(session, Uri.parse('/sign-in?from=/e/abc/agenda')),
        '/e/abc/agenda',
      );
      expect(
        sessionRedirect(session, Uri.parse('/sign-in')),
        '/establishments',
      );
      expect(sessionRedirect(session, Uri.parse('/')), '/establishments');
      expect(sessionRedirect(session, Uri.parse('/establishments')), isNull);
    });

    test('a salon account still without the client sign-up enters', () async {
      sessions.add(AuthSession.needsProfile);
      await Future<void>.delayed(Duration.zero);
      expect(session.signedIn, isTrue);
    });
  });

  test('only paths of the app are followed back', () {
    expect(safeReturn('/e/a/agenda'), '/e/a/agenda');
    expect(safeReturn('https://evil.example'), isNull);
    expect(safeReturn('//evil.example/x'), isNull);
    expect(safeReturn('/sign-in/code'), isNull);
    expect(safeReturn(null), isNull);
  });

  group('routes', () {
    testWidgets('without a session the agenda link opens the sign-in', (
      tester,
    ) async {
      final auth = MockAuthRepository();
      when(auth.watchSession).thenAnswer((_) => const Stream.empty());
      when(auth.sessionEnded).thenAnswer((_) => const Stream.empty());
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.none));
      await setUpApp(auth: auth);
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '/e/${DemoIds.belaFlor}/agenda',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.byType(SignInView), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['from'],
        '/e/${DemoIds.belaFlor}/agenda',
      );
    });

    testWidgets('the code without the e-mail goes back to the e-mail', (
      tester,
    ) async {
      final auth = MockAuthRepository();
      when(auth.watchSession).thenAnswer((_) => const Stream.empty());
      when(auth.sessionEnded).thenAnswer((_) => const Stream.empty());
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.none));
      await setUpApp(auth: auth);
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '/sign-in/code',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.byType(SignInView), findsOneWidget);
    });

    testWidgets('signed in, the salons; a bad date opens today', (
      tester,
    ) async {
      await setUpApp();
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(session: getIt<SessionListenable>());
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.byType(EstablishmentsView), findsOneWidget);

      router.go('/e/${DemoIds.belaFlor}/agenda?date=2026-13-45&view=week');
      await tester.settle();
      expect(find.byType(AgendaPage), findsOneWidget);
      expect(find.text('22 a 28 de novembro'), findsOneWidget);
    });

    testWidgets('a detail opened alone closes to the agenda of that day', (
      tester,
    ) async {
      await setUpApp(now: DateTime.utc(2026, 11, 27, 13, 20));
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation:
            '/e/${DemoIds.belaFlor}/appointments/a0000000-0000-4000-8000-000000000010',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text('Detalhe do horário'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Fechar o detalhe'));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        '/e/${DemoIds.belaFlor}/agenda?date=2026-11-27',
      );
      expect(find.text('Detalhe do horário'), findsNothing);
    });

    testWidgets('an address that does not exist shows "não encontrada"', (
      tester,
    ) async {
      await setUpApp();
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '/nowhere',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text(l10n.notFoundTitle), findsOneWidget);
      await tester.tap(find.text(l10n.notFoundAction));
      await tester.settle();
      expect(find.byType(EstablishmentsView), findsOneWidget);
    });
  });

  group('salon routes (spec 009)', () {
    Future<GoRouter> open(
      WidgetTester tester,
      String location, {
      bool salonSettings = true,
      Size size = wideScreen,
    }) async {
      await setUpApp(salonSettings: salonSettings);
      await getIt<SessionListenable>().start();
      useScreen(tester, size);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      return router;
    }

    const salon = '/e/${DemoIds.belaFlor}';

    testWidgets('with the switch off they do not exist', (tester) async {
      await open(tester, '$salon/services', salonSettings: false);
      expect(find.text(l10n.notFoundTitle), findsOneWidget);
      expect(find.byType(SalonShell), findsNothing);
    });

    for (final path in [
      'salon',
      'services',
      'services/new',
      'services/${DemoIds.anaPaula}',
      'team',
      'team/new',
      'team/${DemoIds.anaPaula}',
      'hours',
      'time-off',
      'time-off?staff=${DemoIds.anaPaula}',
      'rules',
      'identity',
      'photos',
      'photos?kind=gallery',
      'photos?kind=portfolio&staff=${DemoIds.anaPaula}',
      'photos?kind=service&service=${DemoIds.escova}',
      'to-decide',
    ]) {
      testWidgets('$path opens alone by its address', (tester) async {
        await open(tester, '$salon/$path');
        expect(find.byType(SalonShell), findsOneWidget);
        expect(find.text(l10n.notFoundTitle), findsNothing);
      });
    }

    for (final location in [
      '/e/not-an-id/services',
      '$salon/services/not-an-id',
      '$salon/team/not-an-id',
      '$salon/time-off?staff=x',
      '$salon/photos?kind=avatar',
      '$salon/photos?kind=gallery&staff=${DemoIds.anaPaula}',
      '$salon/photos?kind=gallery&service=${DemoIds.escova}',
      '$salon/photos?kind=service&service=not-an-id',
    ]) {
      testWidgets('$location shows "não encontrada" with a way out', (
        tester,
      ) async {
        await open(tester, location);
        expect(find.text(l10n.notFoundTitle), findsOneWidget);
        await tester.tap(find.text(l10n.notFoundAction));
        await tester.settle();
        expect(find.byType(EstablishmentsView), findsOneWidget);
      });
    }

    testWidgets('without a session it passes by the sign-in and back', (
      tester,
    ) async {
      final auth = MockAuthRepository();
      when(auth.watchSession).thenAnswer((_) => const Stream.empty());
      when(auth.sessionEnded).thenAnswer((_) => const Stream.empty());
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.none));
      await setUpApp(auth: auth, salonSettings: true);
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '$salon/services',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.byType(SignInView), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['from'],
        '$salon/services',
      );
    });

    testWidgets('switching salons builds the screen again', (tester) async {
      final router = await open(tester, '$salon/team');
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      router.go('/e/${DemoIds.dalia}/team');
      await tester.settle();
      expect(find.text('Espaço Dália'), findsOneWidget);
      expect(find.text('Studio Bela Flor'), findsNothing);
    });

    testWidgets('the agenda shows "Salão" and "Para decidir" to the owner', (
      tester,
    ) async {
      await open(tester, '$salon/agenda');
      expect(find.text(l10n.navSalon), findsOneWidget);
      expect(find.text(l10n.navToDecide), findsOneWidget);
    });

    testWidgets('with the switch off the agenda keeps its two sections', (
      tester,
    ) async {
      await open(tester, '$salon/agenda', salonSettings: false);
      expect(find.text(l10n.navSalon), findsNothing);
      expect(find.text(l10n.navToDecide), findsNothing);
    });
  });
}
