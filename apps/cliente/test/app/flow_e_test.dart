import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/cancel_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reminder_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reschedule_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Agendamentos of spec 002 (US-011), with the demonstration data
/// (quickstart, flow E). "Now" is 10:00 of Wednesday, 11/11/2026, the
/// "today" of the V2 screens.
void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      clock: FixedClock(DateTime.utc(2026, 11, 11, 13)),
    ),
  );
  tearDown(getIt.reset);

  DemoController demo() => getIt<DemoController>();

  /// Waits for the screen that follows a tap and for the demonstration
  /// answers it asks for (a screen change and its data are two waits).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  Future<void> openApp(WidgetTester tester, DemoSession session) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = session;
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev),
      ),
    );
    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openAppointments(WidgetTester tester) => tap(
    tester,
    find.descendant(
      of: find.byType(HBottomNavBar),
      matching: find.text(AppTab.appointments.label(l10n)),
    ),
  );

  const blowDry = 'Escova modelada · Manicure em gel';

  testWidgets('confirms her presence, changes the reminder and reschedules', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await openAppointments(tester);

    expect(find.byType(AppointmentsView), findsOneWidget);
    expect(find.byType(HAppointmentCard), findsNWidgets(3));
    expect(find.byType(HWaitlistCard), findsOneWidget);

    // The place asked whether she is coming: she answers on the card.
    await tap(tester, find.text(l10n.appointmentConfirmAttendance));
    expect(find.text(l10n.appointmentStatusAttendance), findsOneWidget);
    expect(find.text(l10n.appointmentAttendanceQuestion), findsNothing);

    await tap(tester, find.text(blowDry));
    expect(find.byType(AppointmentDetailView), findsOneWidget);
    expect(find.text('13 de novembro'), findsOneWidget);
    expect(
      find.textContaining(l10n.appointmentAttendanceDoneMessage),
      findsOneWidget,
    );

    // The reminder, in its sheet.
    await tap(tester, find.text(l10n.appointmentReminderChange));
    expect(find.byType(ReminderView), findsOneWidget);
    await tap(tester, find.text(l10n.reminderLead('hours2')));
    await tap(tester, find.text(l10n.save));
    expect(find.byType(ReminderView), findsNothing);
    expect(
      find.bySemanticsLabel(
        l10n.appointmentReminderLabel(l10n.reminderLeadShort('hours2')),
      ),
      findsOneWidget,
    );

    // Another day and time, with the same services.
    await tap(tester, find.text(l10n.appointmentReschedule));
    expect(find.byType(RescheduleView), findsOneWidget);
    expect(find.text('Novembro de 2026'), findsOneWidget);
    // Saturday is full: no time to pick.
    await tap(tester, find.text('14'));
    expect(find.text(l10n.dayFullTitle('Sábado', 14)), findsOneWidget);
    await tap(tester, find.text('16'));
    expect(find.text(l10n.slotsFree(6)), findsOneWidget);
    await tap(tester, find.text('10:30'));
    expect(find.text('Seg, 16 nov · 10:30'), findsOneWidget);
    await tap(tester, find.text(l10n.rescheduleConfirm));

    // Back on the appointment, at the new time; she will be asked again.
    expect(find.byType(RescheduleView), findsNothing);
    expect(find.byType(AppointmentDetailView), findsOneWidget);
    expect(find.text('16 de novembro'), findsOneWidget);
    expect(find.text('11:15'), findsOneWidget);
    expect(find.text(l10n.statusConfirmed), findsOneWidget);

    // And the list follows.
    await tap(
      tester,
      find.bySemanticsLabel(
        MaterialLocalizations.of(
          tester.element(find.byType(AppointmentDetailContent)),
        ).backButtonTooltip,
      ),
    );
    expect(find.byType(AppointmentDetailView), findsNothing);
    expect(find.text('SEG'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
  });

  testWidgets('cancels within the notice and after it, and rates a visit', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await openAppointments(tester);

    // Two days ahead: within the notice of the place.
    await tap(tester, find.text(blowDry));
    await tap(tester, find.text(l10n.appointmentCancel));
    expect(find.byType(CancelView), findsOneWidget);
    expect(find.text(l10n.cancelTitle), findsOneWidget);
    expect(find.textContaining(l10n.cancelWithinLead), findsOneWidget);
    await tap(tester, find.text(l10n.cancelReason('unforeseen')));
    await tap(tester, find.text(l10n.cancelConfirm));

    // It is now among the past ones.
    expect(find.byType(CancelView), findsNothing);
    expect(find.byType(AppointmentDetailView), findsNothing);
    expect(find.byType(HPastAppointmentCard), findsNWidgets(4));
    // It opens the list; the one she cancelled before is further down.
    expect(find.text(l10n.appointmentStatusCancelledByYou), findsOneWidget);

    // Today's appointment: less than 24 hours ahead.
    await tap(tester, find.text(l10n.appointmentsUpcoming));
    expect(find.byType(HAppointmentCard), findsNWidgets(2));
    await tap(tester, find.text('Manicure em gel'));
    expect(find.text(l10n.appointmentNoticePassed(24)), findsOneWidget);
    await tap(tester, find.text(l10n.appointmentCancel));
    expect(find.text(l10n.cancelLateTitle(24)), findsOneWidget);
    // She thinks again, and then cancels anyway.
    await tap(tester, find.text(l10n.cancelKeep));
    expect(find.byType(CancelView), findsNothing);
    expect(find.byType(AppointmentDetailView), findsOneWidget);
    await tap(tester, find.text(l10n.appointmentCancel));
    await tap(tester, find.text(l10n.cancelAnyway));
    // The two she cancelled now open the list of past ones.
    expect(find.byType(AppointmentDetailView), findsNothing);
    expect(
      find.text(l10n.appointmentStatusCancelledByYou),
      findsAtLeastNWidgets(2),
    );

    // A visit that happened, the blow-dry at Espaço Dália: five stars.
    await tap(tester, find.text(l10n.appointmentReview).first);
    expect(find.byType(ReviewView), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(l10n.reviewStarSemantics(5)));
    expect(find.text(l10n.reviewRatingWord5), findsOneWidget);
    await tap(tester, find.text(l10n.reviewPraise('result')));
    await tap(tester, find.text(l10n.reviewSend));

    expect(find.byType(ReviewView), findsNothing);
    // The manicure of last week still waits for her stars.
    expect(find.text(l10n.appointmentReview), findsOneWidget);
    // The blow-dry, the lashes, the straightening and the brows.
    expect(find.text(l10n.reviewYouRated), findsNWidgets(4));
  });

  testWidgets('prefers to reschedule from the cancel sheet, and loses the '
      'time to someone else', (tester) async {
    await openApp(tester, DemoSession.signedIn);
    await openAppointments(tester);

    await tap(tester, find.text(blowDry));
    await tap(tester, find.text(l10n.appointmentCancel));
    await tap(tester, find.text(l10n.cancelPreferReschedule));
    expect(find.byType(CancelView), findsNothing);
    expect(find.byType(RescheduleView), findsOneWidget);

    await tap(tester, find.text('17'));
    await tap(tester, find.text('09:00'));
    demo().scenario.value = DemoScenario.slotUnavailable;
    await tap(tester, find.text(l10n.rescheduleConfirm));

    expect(find.byType(RescheduleView), findsOneWidget);
    expect(find.textContaining(l10n.slotTakenLead), findsOneWidget);
    expect(find.text(l10n.reschedulePickSlot), findsOneWidget);
  });

  testWidgets('leaves the waitlist after confirming', (tester) async {
    await openApp(tester, DemoSession.signedIn);
    await openAppointments(tester);

    // The card is at the end of the list, where the button of the demo
    // panel floats over the right of "Sair da lista": tap its left side.
    final leave = find.bySemanticsLabel(
      l10n.waitlistLeaveLabel('Espaço Dália'),
    );
    await tester.ensureVisible(leave);
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getRect(leave).centerLeft + const Offset(12, 0));
    await settle(tester);
    expect(find.text(l10n.waitlistLeaveTitle), findsOneWidget);
    await tap(tester, find.text(l10n.waitlistLeaveConfirm));

    expect(find.byType(HWaitlistCard), findsNothing);
    expect(find.text(l10n.appointmentsWaitlistTitle), findsNothing);
  });

  testWidgets('with nothing booked, sends her to find a time', (tester) async {
    await openApp(tester, DemoSession.signedIn);
    demo().scenario.value = DemoScenario.empty;
    await openAppointments(tester);

    expect(find.text(l10n.appointmentsEmptyTitle), findsOneWidget);
    await tap(tester, find.text(l10n.appointmentsPast));
    expect(find.text(l10n.appointmentsPastEmptyTitle), findsOneWidget);
    await tap(tester, find.text(l10n.appointmentsEmptyAction));

    expect(find.byType(DiscoverView), findsOneWidget);
  });

  testWidgets('a guest is invited to sign in, and sees hers after it', (
    tester,
  ) async {
    await openApp(tester, DemoSession.guest);
    await openAppointments(tester);

    expect(find.text(l10n.appointmentsGuestTitle), findsOneWidget);
    expect(find.byType(HAppointmentCard), findsNothing);

    // Once she signs in, the list loads for her.
    demo().session.value = DemoSession.signedIn;
    await settle(tester);
    expect(find.byType(HAppointmentCard), findsNWidgets(3));
  });

  testWidgets('the invitation of a guest opens the sign-in', (tester) async {
    await openApp(tester, DemoSession.guest);
    await openAppointments(tester);

    await tap(tester, find.text(l10n.signInOrCreate));

    expect(find.byType(SignInView), findsOneWidget);
  });

  testWidgets('shows the error of each scenario and tries again', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    demo().scenario.value = DemoScenario.offline;
    await openAppointments(tester);

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    demo().scenario.value = DemoScenario.normal;
    await tap(tester, find.text(l10n.tryAgain));

    expect(find.byType(HAppointmentCard), findsNWidgets(3));
  });
}
