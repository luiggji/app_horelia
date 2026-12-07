import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/router/push_taps.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_notifications.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_account.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/recording_analytics.dart';

class _Notifications extends Mock implements NotificationsRepository;

class _Clock implements Clock {
  DateTime now = DateTime.utc(2026, 12, 4, 15);

  @override
  DateTime nowUtc() => now;
}

void main() {
  group('PushTapOpener', () {
    late _Notifications notifications;
    late RecordingAnalytics analytics;
    late _Clock clock;
    late PushTapOpener opener;

    setUp(() {
      notifications = _Notifications();
      analytics = RecordingAnalytics();
      clock = _Clock();
      when(() => notifications.markRead(any()))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      opener = PushTapOpener(
        notifications: notifications,
        analytics: analytics,
        clock: clock,
      );
    });

    test('a reminder or a cancellation opens the appointment', () {
      for (final kind in [
        PushKind.appointmentReminder,
        PushKind.appointmentCancelled,
      ]) {
        clock.now = clock.now.add(const Duration(minutes: 1));
        expect(
          opener.locationOf(
            PushTap(
              kind: kind,
              notificationId: 'n-${kind.name}',
              forThisAccount: true,
              appointmentId: 'a-1',
            ),
          ),
          '/appointments/a-1?from=push',
        );
      }
      expect(analytics.described, [
        'push_opened {kind: appointment_reminder}',
        'push_opened {kind: appointment_cancelled_by_establishment}',
      ]);
    });

    test('the invitation to review opens the review, from a push', () {
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.reviewInvitation,
            notificationId: 'n-3',
            forThisAccount: true,
            appointmentId: 'a-1',
          ),
        ),
        '/appointments/a-1/review?from=push',
      );
      clock.now = clock.now.add(const Duration(minutes: 1));
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.reviewInvitation,
            notificationId: 'n-4',
            forThisAccount: true,
          ),
        ),
        '/appointments?past=true',
      );
      expect(
        analytics.described.first,
        'push_opened {kind: review_invitation}',
      );
    });

    test('a time the salon booked or moved opens the appointment', () {
      for (final kind in [
        PushKind.appointmentBookedByEstablishment,
        PushKind.appointmentRescheduledByEstablishment,
      ]) {
        clock.now = clock.now.add(const Duration(minutes: 1));
        expect(
          opener.locationOf(
            PushTap(
              kind: kind,
              notificationId: 'n-${kind.name}',
              forThisAccount: true,
              appointmentId: 'a-1',
            ),
          ),
          '/appointments/a-1?from=push',
        );
      }
      expect(analytics.described, [
        'push_opened {kind: appointment_booked_by_establishment}',
        'push_opened {kind: appointment_rescheduled_by_establishment}',
      ]);
    });

    test('the request of a salon opens it; without its id, the list', () {
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.clientMergeRequest,
            notificationId: 'n-5',
            forThisAccount: true,
            mergeRequestId: 'm-1',
          ),
        ),
        '/merge-requests/m-1?from=push',
      );
      clock.now = clock.now.add(const Duration(minutes: 1));
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.clientMergeRequest,
            notificationId: 'n-6',
            forThisAccount: true,
          ),
        ),
        '/notifications?from=push',
      );
      expect(
        analytics.described.first,
        'push_opened {kind: client_merge_request}',
      );
    });

    test('an open time opens its "Quero a vaga"', () {
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.waitlistOpening,
            notificationId: 'n-2',
            forThisAccount: true,
          ),
        ),
        '/notifications?offer=n-2&from=push',
      );
    });

    test('marks it read without waiting; a failure holds nothing', () {
      opener.locationOf(
        const PushTap(
          kind: PushKind.waitlistOpening,
          notificationId: 'n-2',
          forThisAccount: true,
        ),
      );
      verify(() => notifications.markRead('n-2')).called(1);
    });

    test('of another account: Início, nothing of it (FR-026)', () {
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.appointmentReminder,
            notificationId: 'n-1',
            forThisAccount: false,
            appointmentId: 'a-1',
          ),
        ),
        '/home',
      );
      verifyNever(() => notifications.markRead(any()));
      expect(analytics.events, isEmpty);
    });

    test('a double tap opens one screen', () {
      const tap = PushTap(
        kind: PushKind.appointmentReminder,
        notificationId: 'n-1',
        forThisAccount: true,
        appointmentId: 'a-1',
      );
      expect(opener.locationOf(tap), isNotNull);
      expect(opener.locationOf(tap), isNull);
      clock.now = clock.now.add(const Duration(seconds: 3));
      expect(opener.locationOf(tap), isNotNull);
    });

    test('with no appointment id, Agendamentos', () {
      expect(
        opener.locationOf(
          const PushTap(
            kind: PushKind.appointmentCancelled,
            notificationId: 'n-1',
            forThisAccount: true,
          ),
        ),
        '/appointments',
      );
    });
  });

  group('the screens a tap opens, alone in the app (flow rule 15)', () {
    setUp(
      () => configureDependencies(
        registerAccount: registerFakeAccount,
        flavor: AppFlavor.dev,
        clock: FixedClock(DateTime.utc(2026, 11, 20, 13)),
      ),
    );
    tearDown(getIt.reset);

    DemoController demo() => getIt<DemoController>();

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

    testWidgets('the reminder opens the appointment; back, Agendamentos', (
      tester,
    ) async {
      await openAt(
        tester,
        '/appointments/${DemoAppointments.nextId}?from=push',
      );

      expect(find.byType(AppointmentDetailView), findsOneWidget);
      await tester.tap(find.byIcon(HoreliaIcons.back));
      await settle(tester);
      expect(find.byType(AppointmentsView), findsOneWidget);
    });

    testWidgets('a past appointment opens as it is now', (tester) async {
      await openAt(
        tester,
        '/appointments/${DemoAppointments.pastManicureId}?from=push',
      );
      expect(find.byType(AppointmentDetailView), findsOneWidget);
    });

    testWidgets('an appointment that does not exist says so', (tester) async {
      await openAt(tester, '/appointments/gone?from=push');
      expect(find.text(l10n.appointmentNotFoundTitle), findsOneWidget);
    });

    testWidgets('with the session over, she is invited to sign in', (
      tester,
    ) async {
      await openAt(
        tester,
        '/appointments/${DemoAppointments.nextId}?from=push',
        session: DemoSession.guest,
      );
      expect(find.text(l10n.signInOrCreate), findsOneWidget);
    });

    testWidgets('an open time no longer hers: "Horário indisponível"', (
      tester,
    ) async {
      await openAt(
        tester,
        '/notifications?offer=${DemoNotifications.waitlist}&from=push',
      );

      expect(find.byType(NotificationsView), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is HAlert &&
              widget.message == l10n.notificationOfferExpiredMessage,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a notice gone after 90 days says the same', (tester) async {
      await openAt(tester, '/notifications?offer=gone&from=push');
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is HAlert &&
              widget.message == l10n.notificationOfferExpiredMessage,
        ),
        findsOneWidget,
      );
    });

    testWidgets('Início, for a notification of another account', (
      tester,
    ) async {
      await openAt(tester, const HomeRoute().location);
      expect(find.byType(HomeView), findsOneWidget);
    });
  });
}
