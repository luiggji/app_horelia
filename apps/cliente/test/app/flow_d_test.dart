import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_done_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Booking of spec 002 (US-010), with the demonstration data (quickstart,
/// flow D). "Now" is 10:00 of Wednesday, 11/11/2026, in the city of the
/// demo: Friday has free times and Saturday, three days ahead, is full.
void main() {
  final now = DateTime.utc(2026, 11, 11, 13);

  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      clock: FixedClock(now),
    ),
  );
  tearDown(getIt.reset);

  DemoController demo() => getIt<DemoController>();

  /// What the demonstration holds in memory, as Agendamentos reads it.
  DemoAppointments memory() => demo().memory(() => DemoAppointments(now));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  Future<GoRouter> openApp(
    WidgetTester tester,
    DemoSession session,
    String location,
  ) async {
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

  Finder codeField() => find.descendant(
    of: find.byType(HCodeField),
    matching: find.byType(EditableText),
  );

  Finder day(int number) => find.bySemanticsLabel(RegExp('^$number, '));

  /// From the profile of the Studio to the review of a blow-dry on Friday at
  /// 14:00, with no preference of professional.
  Future<void> reachReview(WidgetTester tester) async {
    await tap(
      tester,
      find.bySemanticsLabel(l10n.serviceAdd('Escova modelada')),
    );
    await tap(tester, find.text(l10n.placeContinue));
    expect(find.byType(BookingView), findsOneWidget);
    expect(find.text(l10n.bookingWhoTitle), findsOneWidget);

    await tap(tester, find.text(l10n.bookingContinue));
    expect(find.text(l10n.bookingWhenTitle), findsOneWidget);

    await tap(tester, day(13));
    await tap(tester, find.text('14:00'));
    await tap(tester, find.text(l10n.bookingContinue));
    expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
    expect(find.text('Sexta, 13 de novembro'), findsOneWidget);
  }

  /// Signs in with the code and fills the sign-up: a new account goes
  /// straight back, with no permission screens.
  Future<void> createAccount(WidgetTester tester) async {
    expect(find.byType(SignInView), findsOneWidget);
    await tap(tester, find.text(l10n.signInEmail));
    await tester.enterText(field(l10n.emailLabel), DemoData.email);
    await tap(tester, find.text(l10n.signInSendCode));
    await tester.enterText(codeField(), DemoData.signInCode);
    await settle(tester);
    expect(find.byType(SignUpView), findsOneWidget);
    await tester.enterText(field(l10n.nameLabel), DemoData.fullName);
    await tester.enterText(field(l10n.phoneLabel), DemoData.phone);
    await tester.pump();
    await tap(tester, find.text(l10n.signUpSubmit));
  }

  testWidgets('books a free time at once, and Agendamentos shows it', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn, '/places/studio-bela-flor');
    final before = memory().appointments.length;

    await reachReview(tester);
    await tap(tester, find.text(l10n.bookingConfirm));

    expect(find.byType(BookingDoneView), findsOneWidget);
    expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
    final booked = memory().appointments.last;
    expect(memory().appointments, hasLength(before + 1));
    expect(booked.status, AppointmentStatus.confirmed);
    expect(booked.serviceNames, ['Escova modelada']);
    expect(booked.start.hour, 14);

    await tap(tester, find.text(l10n.appointmentsSeeMine));
    expect(find.byType(AppointmentsView), findsOneWidget);
    expect(find.byType(BookingView), findsNothing);
  });

  testWidgets('a guest signs in at the review and comes back to it', (
    tester,
  ) async {
    await openApp(tester, DemoSession.guest, '/places/studio-bela-flor');

    await reachReview(tester);
    await tap(tester, find.text(l10n.bookingConfirm));
    await createAccount(tester);

    // Back on the review, as she left it, with nothing of the sign-in
    // under it, and now it books. Notifications are asked once, after.
    expect(find.byType(PermissionView, skipOffstage: false), findsNothing);
    expect(find.byType(SignInView, skipOffstage: false), findsNothing);
    expect(find.byType(SignUpView, skipOffstage: false), findsNothing);
    expect(find.byType(BookingView), findsOneWidget);
    expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
    expect(find.text('Sexta, 13 de novembro'), findsOneWidget);
    expect(demo().session.value, DemoSession.signedIn);

    await tap(tester, find.text(l10n.bookingConfirm));
    expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.notNow),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l10n.notificationsTitle), findsOneWidget);
    await tap(tester, find.text(l10n.notNow));
    expect(find.text(l10n.notificationsTitle), findsNothing);
  });

  testWidgets('shows the closest times when someone took the time first', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn, '/places/studio-bela-flor');
    final before = memory().appointments.length;

    await reachReview(tester);
    demo().scenario.value = DemoScenario.slotUnavailable;
    await tap(tester, find.text(l10n.bookingConfirm));

    expect(find.text(l10n.bookingTakenTitle), findsOneWidget);
    expect(
      find.text(l10n.bookingTakenMessage('14:00', 'sexta')),
      findsOneWidget,
    );
    expect(memory().appointments, hasLength(before));

    // One of the closest times, and this time nobody takes it.
    demo().scenario.value = DemoScenario.normal;
    await tap(tester, find.text(l10n.bookingChoose).first);
    expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
    await tap(tester, find.text(l10n.bookingConfirm));
    expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
    expect(memory().appointments, hasLength(before + 1));
  });

  testWidgets('joins the waitlist of a full day', (tester) async {
    await openApp(tester, DemoSession.signedIn, '/places/studio-bela-flor');
    final before = memory().waitlist.length;

    await tap(
      tester,
      find.bySemanticsLabel(l10n.serviceAdd('Escova modelada')),
    );
    await tap(tester, find.text(l10n.placeContinue));
    await tap(tester, find.text(l10n.bookingContinue));
    await tap(tester, day(14));
    expect(find.text(l10n.dayFullTitle('Sábado', 14)), findsOneWidget);

    await tap(tester, find.text(l10n.bookingJoinWaitlistOf('sábado')));
    expect(find.byType(WaitlistView), findsOneWidget);
    expect(find.text('Escova modelada'), findsOneWidget);

    await tap(tester, find.widgetWithText(HButton, l10n.waitlistJoin));
    expect(find.byType(AppointmentsView), findsOneWidget);
    expect(find.text('Você está na lista de espera.'), findsOneWidget);
    expect(memory().waitlist, hasLength(before + 1));
    expect(memory().waitlist.last.serviceName, 'Escova modelada');
    expect(memory().waitlist.last.day.day, 14);
  });

  testWidgets('a guest signs in at the waitlist and comes back to her '
      'choices', (tester) async {
    await openApp(tester, DemoSession.guest, '/places/studio-bela-flor');
    final before = memory().waitlist.length;

    await tap(
      tester,
      find.bySemanticsLabel(l10n.serviceAdd('Escova modelada')),
    );
    await tap(tester, find.text(l10n.placeContinue));
    await tap(tester, find.text(l10n.bookingContinue));
    await tap(tester, day(14));
    await tap(tester, find.text(l10n.bookingJoinWaitlistOf('sábado')));
    expect(find.byType(WaitlistView), findsOneWidget);
    // She also takes the evening, then joins as a guest.
    await tap(tester, find.text(l10n.periodTitle('evening')));
    await tap(tester, find.widgetWithText(HButton, l10n.waitlistJoin));
    await createAccount(tester);

    // Back on the same list, with nothing of the sign-in under it and the
    // choices as she left them; joining now works.
    expect(find.byType(SignInView, skipOffstage: false), findsNothing);
    expect(find.byType(SignUpView, skipOffstage: false), findsNothing);
    expect(find.byType(WaitlistView), findsOneWidget);
    expect(demo().session.value, DemoSession.signedIn);
    expect(memory().waitlist, hasLength(before));

    await tap(tester, find.widgetWithText(HButton, l10n.waitlistJoin));
    expect(find.byType(AppointmentsView), findsOneWidget);
    expect(memory().waitlist, hasLength(before + 1));
    expect(memory().waitlist.last.day.day, 14);
    expect(memory().waitlist.last.periods, [
      DayPart.morning,
      DayPart.afternoon,
      DayPart.evening,
    ]);
  });

  testWidgets('confirms at once at every place, with no approval', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn, '/places/espaco-dalia');

    await tap(
      tester,
      find.bySemanticsLabel(l10n.serviceAdd('Limpeza de pele')),
    );
    await tap(tester, find.text(l10n.placeContinue));
    await tap(tester, find.text(l10n.bookingContinue));
    await tap(tester, day(13));
    await tap(tester, find.text('14:00'));
    await tap(tester, find.text(l10n.bookingContinue));
    await tap(tester, find.text(l10n.bookingConfirm));

    expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
    expect(find.text(l10n.bookingDoneMessage('Espaço Dália')), findsOneWidget);
    expect(memory().appointments.last.status, AppointmentStatus.confirmed);
    expect(memory().appointments.last.serviceNames, ['Limpeza de pele']);
  });

  testWidgets('a booked time leaves the agenda of the professional, and '
      'cancelling gives it back', (tester) async {
    final router = await openApp(
      tester,
      DemoSession.signedIn,
      '/places/studio-bela-flor',
    );
    await reachReview(tester);
    await tap(tester, find.text(l10n.bookingConfirm));
    expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
    final booked = memory().appointments.last;
    // With no preference, Ana Paula, who does the blow-dry, attends.
    expect(booked.services.single.professionalId, 'pro-ana-paula');

    /// A new blow-dry with Ana Paula, on the calendar of Friday.
    Future<void> bookWithAnaOnFriday() async {
      router.go(const AppointmentsRoute().location);
      await settle(tester);
      router.go(
        const BookingRoute(
          slug: 'studio-bela-flor',
          services: ['bela-flor-escova-modelada'],
          professional: 'pro-ana-paula',
        ).location,
      );
      await settle(tester);
      expect(find.text(l10n.bookingWhenTitle), findsOneWidget);
      await tap(tester, day(13));
    }

    await bookWithAnaOnFriday();
    expect(find.text('14:00'), findsNothing);
    expect(find.text('16:30'), findsOneWidget);

    final cancelling = getIt<AppointmentsRepository>().cancel(booked.id);
    await settle(tester);
    expect(await cancelling, isA<Success<Object?>>());

    await bookWithAnaOnFriday();
    expect(find.text('14:00'), findsOneWidget);
  });

  testWidgets('books with the professional she opened, picking a service', (
    tester,
  ) async {
    await openApp(
      tester,
      DemoSession.signedIn,
      '/places/studio-bela-flor/team/pro-ana-paula',
    );

    await tap(tester, find.text(l10n.teamBookWith('Ana Paula')));
    expect(find.text(l10n.bookingPickServiceTitle), findsOneWidget);
    await tap(
      tester,
      find.bySemanticsLabel(l10n.serviceAdd('Escova modelada')),
    );

    // Straight to her calendar, with her chosen.
    expect(find.text(l10n.bookingWhenTitle), findsOneWidget);
    await tap(tester, day(13));
    await tap(tester, find.text('14:00'));
    await tap(tester, find.text(l10n.bookingContinue));
    expect(find.textContaining('Ana Paula ·'), findsOneWidget);
    await tap(tester, find.text(l10n.bookingConfirm));

    expect(find.text(l10n.bookingDoneTitle), findsOneWidget);
    final booked = memory().appointments.last;
    expect(booked.serviceNames, ['Escova modelada']);
    expect(booked.services.single.professionalName, 'Ana Paula');
  });
}
