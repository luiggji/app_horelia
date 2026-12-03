import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reschedule_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<RescheduleState>
    implements RescheduleViewModel;

void main() {
  late _MockViewModel viewModel;

  final monday = november(16);
  final choosing = RescheduleSuccess(appointment: friday, month: novemberMonth);
  final onMonday = choosing.copyWith(day: monday, slots: mondaySlots);

  void show(RescheduleState state) =>
      when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(monday);
    viewModel = _MockViewModel();
    show(choosing);
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.selectDay(any())).thenAnswer((_) async {});
    when(() => viewModel.retrySlots()).thenAnswer((_) async {});
    when(() => viewModel.showNextMonth()).thenAnswer((_) async {});
    when(() => viewModel.showPreviousMonth()).thenAnswer((_) async {});
    when(() => viewModel.confirm()).thenAnswer((_) async {});
    when(() => viewModel.refresh()).thenAnswer((_) async {});
    getIt.registerFactoryParam<RescheduleViewModel, String, void>(
      (_, _) => viewModel,
    );
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester) =>
      tester.pumpRouted(RescheduleView(id: friday.id));

  /// The screen over another one, as the appointment opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  HButton confirmButton(WidgetTester tester) =>
      tester.widget<HButton>(find.byType(HButton));

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    show(const RescheduleState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HMonthCalendar), findsNothing);
    expect(find.byType(HActionBar), findsNothing);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    show(const RescheduleState.failure(NetworkFailure()));
    await open(tester);

    await tester.tap(find.text(l10n.tryAgain));

    verify(() => viewModel.load()).called(2);
  });

  testWidgets('an appointment that cannot move leads back to the list', (
    tester,
  ) async {
    show(const RescheduleState.failure(NotFoundFailure()));
    final router = await open(tester);

    expect(find.text(l10n.appointmentNotFoundTitle), findsOneWidget);
    await tester.tap(find.text(l10n.appointmentsSeeMine));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments');
  });

  group('after the notice', () {
    testWidgets('warns it is the one time and the place is told', (
      tester,
    ) async {
      show(choosing.copyWith(appointment: today, late: true));
      await open(tester);

      expect(find.textContaining(l10n.lateRescheduleLead(24)), findsOneWidget);
      expect(find.textContaining(l10n.lateRescheduleMessage), findsOneWidget);
    });

    testWidgets('within the notice, it does not warn', (tester) async {
      await open(tester);

      expect(find.textContaining(l10n.lateRescheduleMessage), findsNothing);
    });

    testWidgets('moved once already, it says so and goes back to the '
        'appointment', (tester) async {
      show(
        const RescheduleState.failure(
          ConflictFailure(code: AppointmentConflicts.lateRescheduleUsed),
        ),
      );
      final router = await open(tester);

      expect(find.text(l10n.rescheduleUsedTitle), findsOneWidget);
      expect(find.byType(HMonthCalendar), findsNothing);
      await tester.tap(find.text(l10n.rescheduleUsedAction));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments/friday');
    });
  });

  testWidgets('remembers the current time and waits for a day', (tester) async {
    await open(tester);

    expect(find.text(l10n.rescheduleHeading), findsOneWidget);
    expect(
      find.textContaining('sex, 13 nov, às 15:00', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Novembro de 2026'), findsOneWidget);
    expect(find.text(l10n.reschedulePickDay), findsOneWidget);
    expect(find.text(l10n.reschedulePick), findsOneWidget);
    expect(find.text(l10n.rescheduleSame), findsOneWidget);
    expect(confirmButton(tester).onPressed, isNull);
  });

  testWidgets('each day says what it holds to a screen reader', (tester) async {
    show(onMonday);
    await open(tester);

    expect(find.bySemanticsLabel('11, hoje, poucas vagas'), findsOneWidget);
    expect(
      find.bySemanticsLabel('13, ${l10n.calendarMarkedDay}, com vagas'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('14, lotado'), findsOneWidget);
    expect(find.bySemanticsLabel('15, fechado'), findsOneWidget);
    expect(
      find.bySemanticsLabel('16, com vagas, ${l10n.calendarSelectedDay}'),
      findsOneWidget,
    );
  });

  testWidgets('picks a day and changes month within the horizon', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('18'));
    verify(() => viewModel.selectDay(november(18))).called(1);

    await tester.tap(find.bySemanticsLabel(l10n.calendarNext));
    verify(() => viewModel.showNextMonth()).called(1);
    // November is the current month: the arrow back is off.
    await tester.tap(find.bySemanticsLabel(l10n.calendarPrevious));
    verifyNever(() => viewModel.showPreviousMonth());
  });

  testWidgets('goes back a month and stops the arrows while it loads', (
    tester,
  ) async {
    show(RescheduleState.success(appointment: friday, month: decemberMonth));
    await open(tester);

    expect(find.text('Dezembro de 2026'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.calendarPrevious));
    verify(() => viewModel.showPreviousMonth()).called(1);
    // December is the last month: nothing after it.
    await tester.tap(find.bySemanticsLabel(l10n.calendarNext));
    verifyNever(() => viewModel.showNextMonth());

    show(choosing.copyWith(monthLoading: true));
    await open(tester);
    await tester.tap(find.bySemanticsLabel(l10n.calendarNext));
    verifyNever(() => viewModel.showNextMonth());
  });

  testWidgets('shows the shape of the times while they load', (tester) async {
    show(choosing.copyWith(day: monday));
    await open(tester);

    expect(find.text('Segunda, 16 de novembro'), findsOneWidget);
    expect(find.byType(HSkeleton), findsNWidgets(4));
    expect(find.text('Seg, 16 nov'), findsOneWidget);
    expect(find.text(l10n.reschedulePickSlot), findsOneWidget);
  });

  testWidgets('groups the free times by part of the day and picks one', (
    tester,
  ) async {
    show(onMonday);
    await open(tester);

    expect(find.text(l10n.slotsFree(4)), findsOneWidget);
    expect(find.text(l10n.periodTitle('morning')), findsOneWidget);
    expect(find.text(l10n.periodTitle('afternoon')), findsOneWidget);
    expect(find.text(l10n.periodTitle('evening')), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.periodSlotsLabel('morning')),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('10:30'));
    await tester.tap(find.text('10:30'));
    verify(() => viewModel.selectSlot(november(16, 10, 30))).called(1);
  });

  testWidgets('with a time chosen, the footer says it and confirms', (
    tester,
  ) async {
    show(onMonday.copyWith(slot: november(16, 10, 30)));
    await open(tester);

    expect(find.text('Seg, 16 nov · 10:30'), findsOneWidget);
    expect(find.text(l10n.rescheduleSame), findsOneWidget);
    await tester.tap(find.text(l10n.rescheduleConfirm));

    verify(() => viewModel.confirm()).called(1);
  });

  testWidgets('a full day says so instead of showing times', (tester) async {
    show(choosing.copyWith(day: november(14), slots: const []));
    await open(tester);

    expect(find.text(l10n.dayFullTitle('Sábado', 14)), findsOneWidget);
    expect(find.text(l10n.dayFullMessage), findsOneWidget);
    expect(find.byType(HTimeSlotGroup<ZonedDateTime>), findsNothing);
  });

  testWidgets('says the times did not load and tries again', (tester) async {
    show(choosing.copyWith(day: monday, slotsFailure: const ServerFailure()));
    await open(tester);

    expect(find.textContaining(l10n.slotsFailedLead), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.tryAgain));
    await tester.tap(find.text(l10n.tryAgain));

    verify(() => viewModel.retrySlots()).called(1);
  });

  testWidgets('says when someone took the time first', (tester) async {
    show(
      onMonday.copyWith(
        failure: const ConflictFailure(code: ConflictCodes.slotUnavailable),
      ),
    );
    await open(tester);

    expect(find.textContaining(l10n.slotTakenLead), findsOneWidget);
  });

  testWidgets('shows the ring while it moves and why it failed', (
    tester,
  ) async {
    show(
      onMonday.copyWith(
        slot: november(16, 9),
        submitting: true,
        failure: const ServerFailure(),
      ),
    );
    await open(tester);

    expect(find.text(l10n.rescheduleConfirming), findsOneWidget);
    expect(find.textContaining(l10n.rescheduleFailedLead), findsOneWidget);
  });

  testWidgets('holds the screen while it moves', (tester) async {
    show(onMonday.copyWith(slot: november(16, 9), submitting: true));
    final router = await openOverHome(tester);

    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.rescheduleConfirming), findsOneWidget);
    expect(routeShown('home'), findsNothing);
    expect(router.canPop(), isTrue);
  });

  testWidgets('once moved, goes back to the appointment', (tester) async {
    whenListen(
      viewModel,
      Stream.value(
        RescheduleState.done(appointment: appointmentAt(november(16, 9))),
      ),
      initialState: choosing,
    );
    final router = await open(tester);
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments/friday');
  });

  testWidgets('back goes to the appointment when there is nothing behind', (
    tester,
  ) async {
    final router = await open(tester);

    await tester.tap(
      find.bySemanticsLabel(
        MaterialLocalizations.of(tester.element(find.byType(RescheduleContent)))
            .backButtonTooltip,
      ),
    );
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments/friday');
  });

  group('refusals of the agenda (spec 005)', () {
    testWidgets('a place that stopped taking bookings keeps her time', (
      tester,
    ) async {
      show(
        const RescheduleState.failure(
          ConflictFailure(code: ConflictCodes.establishmentUnavailable),
        ),
      );
      await open(tester);

      expect(find.text(l10n.reschedulePlaceUnavailableTitle), findsOneWidget);
      expect(find.text(l10n.rescheduleSeeAppointment), findsOneWidget);
      expect(find.byType(HMonthCalendar), findsNothing);
    });

    testWidgets('the notice that passed shows the late notice, no error', (
      tester,
    ) async {
      show(
        onMonday.copyWith(
          late: true,
          slot: november(16, 10, 30),
          failure: const ConflictFailure(
            code: AppointmentConflicts.rescheduleNoticePassed,
          ),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(
          l10n.lateRescheduleLead(friday.cancelNoticeHours),
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(l10n.rescheduleFailedLead, findRichText: true),
        findsNothing,
      );
    });

    testWidgets('a time of hers at the same hour says so', (tester) async {
      show(
        onMonday.copyWith(
          failure: const ConflictFailure(code: ConflictCodes.clientOverlap),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(l10n.bookingOverlapLead, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a second late move, as a new refusal, leaves only cancel', (
      tester,
    ) async {
      show(
        RescheduleState.failure(
          ConflictFailure(
            code: AppointmentConflicts.lateRescheduleUsed,
            cause: Exception('late'),
          ),
        ),
      );
      await open(tester);

      expect(find.text(l10n.rescheduleUsedTitle), findsOneWidget);
    });
  });

  testWidgets('moved, it reminds her of the calendar of the phone', (
    tester,
  ) async {
    whenListen(
      viewModel,
      Stream.value(RescheduleState.done(appointment: friday)),
      initialState: choosing,
    );
    await openOverHome(tester);
    await tester.pumpAndSettle();

    expect(find.text(l10n.calendarAdjustAfterReschedule), findsOneWidget);
  });

  for (final (code, title) in [
    (
      ConflictCodes.professionalUnavailable,
      l10n.rescheduleProfessionalGoneTitle,
    ),
    (ConflictCodes.serviceUnavailable, l10n.rescheduleServiceGoneTitle),
  ]) {
    testWidgets('$code keeps her time and says to cancel and book', (
      tester,
    ) async {
      show(RescheduleState.failure(ConflictFailure(code: code)));
      await open(tester);

      expect(find.text(title), findsOneWidget);
      expect(find.text(l10n.rescheduleChoiceGoneMessage), findsOneWidget);
      expect(find.byType(HMonthCalendar), findsNothing);
    });
  }

  testWidgets('a month the agenda does not know says so plainly', (
    tester,
  ) async {
    show(
      choosing.copyWith(
        failure: const ConflictFailure(code: ConflictCodes.invalidPeriod),
      ),
    );
    await open(tester);

    expect(
      find.textContaining(l10n.invalidPeriodMessage, findRichText: true),
      findsOneWidget,
    );
  });
  testWidgets('asks the month and the day again when the app comes back '
      '(FR-031)', (tester) async {
    show(onMonday);
    await open(tester);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    verify(() => viewModel.refresh()).called(1);
  });
}
