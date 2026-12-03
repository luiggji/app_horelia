import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_merge_requests.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_cliente/features/salon_merge/ui/views/merge_request_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Juntar histórico (CLI-47) by its address, `/merge-requests/<id>`: as a
/// link, a notification or an e-mail opens it, with nothing below.
void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      clock: FixedClock(DateTime.utc(2026, 12, 3, 13)),
    ),
  );
  tearDown(getIt.reset);

  DemoController demo() => getIt<DemoController>();

  const location = MergeRequestRoute(
    requestId: DemoMergeRequests.belaFlorId,
    from: 'push',
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  Future<GoRouter> openAt(
    WidgetTester tester,
    String location, {
    DemoSession session = DemoSession.signedIn,
  }) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = session;
    final router = createRouter(initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev, router: router),
      ),
    );
    await settle(tester);
    return router;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(HTextField, label),
    matching: find.byType(EditableText),
  );

  Future<void> signIn(WidgetTester tester) async {
    await tap(tester, find.text(l10n.signInEmail));
    await tester.enterText(field(l10n.emailLabel), DemoData.email);
    await tap(tester, find.text(l10n.signInSendCode));
    await tester.enterText(
      find.descendant(
        of: find.byType(HCodeField),
        matching: find.byType(EditableText),
      ),
      DemoData.signInCode,
    );
    await settle(tester);
    if (find.byType(SignUpView).evaluate().isNotEmpty) {
      await tester.enterText(field(l10n.nameLabel), DemoData.fullName);
      await tester.enterText(field(l10n.phoneLabel), DemoData.phone);
      await tester.pump();
      await tap(tester, find.text(l10n.signUpSubmit));
    }
  }

  testWidgets('opens the request as a screen, with the deadline', (
    tester,
  ) async {
    await openAt(tester, location.location);

    expect(find.byType(MergeRequestView), findsOneWidget);
    expect(find.text(l10n.mergeRequestAccept), findsOneWidget);
    expect(
      find.text(l10n.mergeRequestDeadline('9 de dezembro')),
      findsOneWidget,
    );
  });

  testWidgets('with nothing below, closing it goes to Início (rule 15)', (
    tester,
  ) async {
    await openAt(tester, location.location);

    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(MergeRequestView), findsNothing);
  });

  testWidgets('accepting shows it done and leads to Agendamentos', (
    tester,
  ) async {
    await openAt(tester, location.location);

    await tap(tester, find.text(l10n.mergeRequestAccept));
    expect(find.text(l10n.mergeRequestAcceptedTitle), findsOneWidget);
    await tap(tester, find.text(l10n.mergeRequestSeeAppointments));

    expect(find.byType(AppointmentsView), findsOneWidget);
  });

  testWidgets('"Agora não" with nothing below says so and goes to Início', (
    tester,
  ) async {
    await openAt(tester, location.location);

    await tester.tap(find.text(l10n.mergeRequestDecline));
    await tester.pump(demo().latency);
    await tester.pump();

    expect(find.text(l10n.mergeRequestDeclined), findsOneWidget);
    await settle(tester);
    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('a request that is not hers shows that it was not found', (
    tester,
  ) async {
    await openAt(
      tester,
      const MergeRequestRoute(requestId: 'someone-else').location,
    );

    expect(find.text(l10n.mergeRequestNotFoundTitle), findsOneWidget);
    await tap(tester, find.text(l10n.mergeRequestSeeNotifications));
    expect(find.byType(NotificationsView), findsOneWidget);
  });

  testWidgets('a guest signs in and comes back to it, with no sign-in '
      'screens left (rule 16)', (tester) async {
    await openAt(tester, location.location, session: DemoSession.guest);
    expect(find.text(l10n.mergeRequestGuestTitle), findsOneWidget);

    await tap(tester, find.text(l10n.signInOrCreate));
    await signIn(tester);

    expect(demo().session.value, DemoSession.signedIn);
    expect(find.byType(SignInView, skipOffstage: false), findsNothing);
    expect(find.byType(EmailSignInView, skipOffstage: false), findsNothing);
    expect(find.text(l10n.mergeRequestAccept), findsOneWidget);
  });

  testWidgets('from the notifications it is a sheet over the list', (
    tester,
  ) async {
    final router = await openAt(tester, const NotificationsRoute().location);
    // Push the request over the list, as a tap on its notice does.
    unawaited(
      router.push<void>(
        const MergeRequestRoute(
          requestId: DemoMergeRequests.belaFlorId,
          from: MergeRequestRoute.fromNotifications,
        ).location,
      ),
    );
    await settle(tester);

    expect(find.byType(HBottomSheet), findsOneWidget);
    expect(find.byType(NotificationsView, skipOffstage: false), findsOneWidget);

    await tap(tester, find.text(l10n.mergeRequestDecline));

    expect(find.byType(HBottomSheet), findsNothing);
    expect(find.byType(NotificationsView), findsOneWidget);
  });
}
