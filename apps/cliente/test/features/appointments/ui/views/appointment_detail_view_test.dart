import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/external_links.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<AppointmentDetailState>
    implements AppointmentDetailViewModel;

void main() {
  late _MockViewModel viewModel;

  void show(AppointmentDetailState state) =>
      when(() => viewModel.state).thenReturn(state);

  void showAppointment(Appointment appointment) =>
      show(AppointmentDetailState.success(appointment: appointment));

  setUp(() {
    viewModel = _MockViewModel();
    showAppointment(friday);
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.confirmAttendance()).thenAnswer((_) async {});
    when(() => viewModel.addToCalendar(any()))
        .thenAnswer((_) async => CalendarAdd.opened);
    getIt
      ..registerFactoryParam<AppointmentDetailViewModel, String, void>(
        (_, _) => viewModel,
      )
      ..registerSingleton<Clock>(wednesday);
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester) =>
      tester.pumpRouted(AppointmentDetailView(id: friday.id));

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    show(const AppointmentDetailState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    expect(find.byType(HSkeleton), findsNWidgets(2));
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HActionBar), findsNothing);
  });

  group('when it does not load', () {
    testWidgets('an appointment that is gone leads back to the list', (
      tester,
    ) async {
      show(const AppointmentDetailState.failure(NotFoundFailure()));
      final router = await open(tester);

      expect(find.text(l10n.appointmentNotFoundTitle), findsOneWidget);
      await tester.tap(find.text(l10n.appointmentsSeeMine));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
    });

    testWidgets('a guest is invited to sign in', (tester) async {
      show(const AppointmentDetailState.failure(UnauthenticatedFailure()));
      await open(tester);

      await tester.tap(find.text(l10n.signInOrCreate));
      await tester.pumpAndSettle();

      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('anything else offers a retry', (tester) async {
      show(const AppointmentDetailState.failure(ServerFailure()));
      await open(tester);

      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
      await tester.tap(find.text(l10n.tryAgain));

      verify(() => viewModel.load()).called(2);
    });
  });

  testWidgets('a past visit shows her review (spec 007)', (tester) async {
    showAppointment(
      rated.copyWith(
        review: rated.review!.copyWith(
          status: MyReviewStatus.takenDown,
          takenDownReason: 'Tinha o telefone de outra pessoa.',
        ),
        rating: null,
      ),
    );
    await open(tester);

    expect(
      find.text(l10n.reviewTakenDown('Tinha o telefone de outra pessoa.')),
      findsOneWidget,
    );
    expect(find.text(l10n.appointmentReview), findsNothing);

    showAppointment(rated);
    await open(tester);
    expect(find.bySemanticsLabel(l10n.appointmentReviewedLabel(5)), findsOne);
  });

  testWidgets('shows the ticket: place, day, time, route and total', (
    tester,
  ) async {
    await open(tester);

    expect(find.text(l10n.appointmentDetailTitle), findsOneWidget);
    expect(find.text(l10n.statusConfirmed), findsOneWidget);
    expect(find.byType(HAppointmentTicket), findsOneWidget);
    expect(find.text('Studio Bela Flor'), findsOneWidget);
    expect(find.text('Rua das Flores, 120 · Centro'), findsOneWidget);
    expect(find.text('SEXTA'), findsOneWidget);
    expect(find.text('13 de novembro'), findsOneWidget);
    expect(find.text('HORÁRIO'), findsOneWidget);
    expect(find.text('15:45'), findsOneWidget);
    expect(find.text(l10n.appointmentTotalLabel), findsOneWidget);
    expect(find.text(const Money.fromReais(145).format()), findsOneWidget);
    expect(
      find.text(l10n.appointmentChangeUntil('quinta, 12 nov', '15:00')),
      findsOneWidget,
    );
  });

  group('her presence', () {
    testWidgets('is asked when the place wants to know', (tester) async {
      await open(tester);

      expect(find.text(l10n.appointmentAttendanceQuestion), findsOneWidget);
      await tester.tap(find.text(l10n.appointmentConfirmAttendance));

      verify(() => viewModel.confirmAttendance()).called(1);
    });

    testWidgets('shows the ring while it confirms and why it failed', (
      tester,
    ) async {
      show(
        AppointmentDetailState.success(
          appointment: friday,
          confirming: true,
          actionFailure: const NetworkFailure(),
        ),
      );
      await open(tester);

      expect(find.text(l10n.appointmentConfirmingAttendance), findsOneWidget);
      // Without a connection the notice says so.
      expect(find.textContaining(l10n.errorOfflineMessage), findsOneWidget);
    });

    group('while it confirms (rule 13)', () {
      setUp(
        () => show(
          AppointmentDetailState.success(appointment: friday, confirming: true),
        ),
      );

      testWidgets('back, the gesture and the top arrow stay', (tester) async {
        final router = await open(tester);
        router.go('/home');
        await tester.pumpAndSettle();
        unawaited(router.push<void>('/start'));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(
          find.bySemanticsLabel(
            MaterialLocalizations.of(
              tester.element(find.byType(AppointmentDetailContent)),
            ).backButtonTooltip,
          ),
        );
        await tester.pumpAndSettle();

        expect(routeShown('home'), findsNothing);
        expect(find.text(l10n.appointmentConfirmingAttendance), findsOneWidget);
        expect(router.canPop(), isTrue);
      });

      testWidgets('cancel, reschedule and the reminder are off', (
        tester,
      ) async {
        final router = await open(tester);

        await tapText(tester, l10n.appointmentCancel);
        await tapText(tester, l10n.appointmentReschedule);
        await tapText(tester, l10n.appointmentReminderChange);

        expect(router.uri.path, '/start');
        expect(find.text(l10n.appointmentConfirmingAttendance), findsOneWidget);
      });
    });

    testWidgets('once confirmed, the notice takes the place of the question', (
      tester,
    ) async {
      showAppointment(
        friday.copyWith(status: AppointmentStatus.attendanceConfirmed),
      );
      await open(tester);

      expect(find.text(l10n.appointmentAttendanceQuestion), findsNothing);
      expect(find.text(l10n.appointmentStatusAttendance), findsOneWidget);
      expect(
        find.textContaining(l10n.appointmentAttendanceDoneMessage),
        findsOneWidget,
      );
    });

    testWidgets('is not asked until the place asks', (tester) async {
      showAppointment(tuesday);
      await open(tester);

      expect(find.text(l10n.appointmentAttendanceQuestion), findsNothing);
      expect(find.text(l10n.statusConfirmed), findsOneWidget);
    });
  });

  group('the rows', () {
    testWidgets('how to get there and the ticket open the place', (
      tester,
    ) async {
      final router = await open(tester);

      // It stays inside the app: no mark of a link that leaves it.
      expect(
        find.bySemanticsLabel(
          l10n.appointmentDirectionsLabel('Studio Bela Flor'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(l10n.opensOutside(l10n.appointmentDirections)),
        findsNothing,
      );
      final directionsRow = find.ancestor(
        of: find.text(l10n.appointmentDirections),
        matching: find.byType(HSettingsRow),
      );
      expect(
        find.descendant(
          of: directionsRow,
          matching: find.byIcon(HoreliaIcons.external),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: directionsRow,
          matching: find.byIcon(HoreliaIcons.open),
        ),
        findsOneWidget,
      );

      await tapText(tester, l10n.appointmentDirections);
      expect(routeShown('place studio-bela-flor'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(
        find.bySemanticsLabel(l10n.appointmentOpenPlace('Studio Bela Flor')),
      );
      await tester.pumpAndSettle();
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('the reminder opens its sheet', (tester) async {
      await open(tester);

      expect(
        find.bySemanticsLabel(l10n.appointmentReminderLabel('24 h antes')),
        findsOneWidget,
      );
      await tapText(tester, l10n.appointmentReminderChange);

      expect(routeShown('reminder friday'), findsOneWidget);
    });

    testWidgets('what leaves the app only says so in the demonstration', (
      tester,
    ) async {
      await open(tester);

      await tapText(tester, l10n.appointmentWhatsapp);
      expect(find.text(l10n.demoOutsideApp), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.opensOutside(l10n.appointmentWhatsapp)),
        findsOneWidget,
      );
    });

    testWidgets('with the real data, WhatsApp opens outside the app', (
      tester,
    ) async {
      final opened = <Uri>[];
      getIt.registerSingleton<ExternalLinks>(
        ExternalLinks(
          realData: true,
          open: (url) async {
            opened.add(url);
            return true;
          },
        ),
      );
      await open(tester);

      await tapText(tester, l10n.appointmentWhatsapp);

      expect(opened, [Uri.parse('https://wa.me/5543999990101')]);
      expect(find.text(l10n.demoOutsideApp), findsNothing);
    });

    testWidgets('the WhatsApp link only shows when the place has one', (
      tester,
    ) async {
      showAppointment(tuesday);
      await open(tester);

      expect(find.text(l10n.appointmentWhatsapp), findsNothing);
      expect(find.text(l10n.appointmentAddToCalendar), findsOneWidget);
    });
  });

  testWidgets('after the notice, it says so and suggests rescheduling', (
    tester,
  ) async {
    show(
      AppointmentDetailState.success(appointment: today, withinNotice: false),
    );
    await open(tester);

    expect(find.text(l10n.appointmentNoticePassed(24)), findsOneWidget);
    expect(find.text(l10n.appointmentReschedule), findsOneWidget);
  });

  testWidgets('moved once after the notice already, only cancelling is '
      'left', (tester) async {
    show(
      AppointmentDetailState.success(
        appointment: today.copyWith(lateRescheduleAvailable: false),
        withinNotice: false,
        canReschedule: false,
      ),
    );
    await open(tester);

    expect(find.text(l10n.appointmentReschedule), findsNothing);
    expect(
      find.text(l10n.appointmentNoticePassedRescheduled(24)),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.appointmentCancel));
    await tester.pumpAndSettle();
    expect(routeShown('cancel today'), findsOneWidget);
  });

  group('the actions', () {
    testWidgets('cancel opens the sheet and reschedule the calendar', (
      tester,
    ) async {
      final router = await open(tester);

      await tester.tap(find.text(l10n.appointmentCancel));
      await tester.pumpAndSettle();
      expect(routeShown('cancel friday'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.appointmentReschedule));
      await tester.pumpAndSettle();
      expect(routeShown('reschedule friday'), findsOneWidget);
    });

    testWidgets('a visit that is over offers to rate it and to book again', (
      tester,
    ) async {
      showAppointment(done);
      final router = await open(tester);

      expect(find.text(l10n.appointmentCancel), findsNothing);
      expect(find.text(l10n.appointmentReschedule), findsNothing);
      expect(find.text(l10n.appointmentReminder), findsNothing);
      await tester.tap(find.text(l10n.appointmentReview));
      await tester.pumpAndSettle();
      expect(routeShown('review done'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.appointmentBookAgain));
      await tester.pumpAndSettle();
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('a visit already rated only offers to book again', (
      tester,
    ) async {
      showAppointment(rated);
      await open(tester);

      expect(find.text(l10n.appointmentReview), findsNothing);
      expect(find.text(l10n.appointmentBookAgain), findsOneWidget);
    });

    testWidgets('a cancelled one says so on top', (tester) async {
      showAppointment(cancelled);
      await open(tester);

      expect(find.text(l10n.appointmentStatusCancelledByYou), findsOneWidget);
    });
  });

  testWidgets('back goes to the list when there is nothing behind', (
    tester,
  ) async {
    final router = await open(tester);

    await tester.tap(
      find.bySemanticsLabel(
        MaterialLocalizations.of(
          tester.element(find.byType(AppointmentDetailContent)),
        ).backButtonTooltip,
      ),
    );
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments');
  });

  group('situations of the real agenda (spec 005)', () {
    for (final (status, label) in [
      (
        AppointmentStatus.cancelledByEstablishment,
        l10n.appointmentStatusCancelledByPlace,
      ),
      (AppointmentStatus.noShow, l10n.appointmentStatusNoShow),
      (AppointmentStatus.awaitingClose, l10n.appointmentStatusAwaitingClose),
    ]) {
      testWidgets('${status.name} shows its tag and no change to it', (
        tester,
      ) async {
        showAppointment(friday.copyWith(status: status));
        await open(tester);

        expect(find.text(label), findsOneWidget);
        expect(find.text(l10n.appointmentCancel), findsNothing);
        expect(find.text(l10n.appointmentReschedule), findsNothing);
        expect(find.text(l10n.appointmentBookAgain), findsOneWidget);
      });
    }

    testWidgets('a place that stopped taking bookings has no "Remarcar"', (
      tester,
    ) async {
      show(
        AppointmentDetailState.success(
          appointment: friday.copyWith(placeAcceptsBookings: false),
          canReschedule: false,
        ),
      );
      await open(tester);

      expect(find.text(l10n.appointmentCancel), findsOneWidget);
      expect(find.text(l10n.appointmentReschedule), findsNothing);
    });

    testWidgets('"Você vem?" comes from the request of the place', (
      tester,
    ) async {
      showAppointment(friday.copyWith(attendanceRequested: false));
      await open(tester);

      expect(find.text(l10n.appointmentAttendanceQuestion), findsNothing);
    });
  });

  group('"Pôr no calendário do celular" (FR-071)', () {
    testWidgets('opens the new-event screen with the services and the place', (
      tester,
    ) async {
      await open(tester);

      await tapText(tester, l10n.appointmentAddToCalendar);

      verify(
        () => viewModel.addToCalendar(
          l10n.calendarEventTitle(
            formatList(friday.serviceNames, l10n.listAnd),
            friday.place.name,
          ),
        ),
      ).called(1);
      expect(find.text(l10n.calendarUnavailable), findsNothing);
    });

    testWidgets('a phone that cannot open it says so', (tester) async {
      when(() => viewModel.addToCalendar(any()))
          .thenAnswer((_) async => CalendarAdd.unavailable);
      await open(tester);

      await tapText(tester, l10n.appointmentAddToCalendar);

      expect(find.text(l10n.calendarUnavailable), findsOneWidget);
    });

    testWidgets('a cancelled or past appointment has no button', (
      tester,
    ) async {
      show(
        AppointmentDetailState.success(
          appointment: friday,
          canAddToCalendar: false,
        ),
      );
      await open(tester);

      expect(find.text(l10n.appointmentAddToCalendar), findsNothing);
    });
  });

  group('booked by the salon (spec 008)', () {
    testWidgets('shows the tag, with the rest of the detail the same', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      showAppointment(friday.copyWith(bookedByEstablishment: true));
      await open(tester);

      expect(find.bySemanticsLabel(l10n.appointmentBySalon), findsOneWidget);
      expect(find.text(l10n.statusConfirmed), findsOneWidget);
      expect(find.text(l10n.appointmentCancel), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('fits with the text at 200%', (tester) async {
      showAppointment(friday.copyWith(bookedByEstablishment: true));
      await tester.pumpRouted(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: AppointmentDetailView(id: friday.id),
          ),
        ),
      );

      await tester.scrollUntilVisible(find.text(l10n.appointmentBySalon), 200);
      expect(find.text(l10n.appointmentBySalon), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('one she booked has no tag', (tester) async {
      await open(tester);

      expect(find.text(l10n.appointmentBySalon), findsNothing);
    });
  });
}
