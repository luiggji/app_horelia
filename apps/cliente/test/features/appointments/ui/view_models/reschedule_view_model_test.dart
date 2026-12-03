import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

void main() {
  late _MockAppointments appointments;

  final monday = november(16);
  final tenThirty = november(16, 10, 30);
  const slotTaken = ConflictFailure(code: ConflictCodes.slotUnavailable);

  void answerMonth(int month, Result<MonthAvailability> result) => when(
    () => appointments.rescheduleDays(friday.id, year: 2026, month: month),
  ).thenAnswer((_) async => result);

  setUp(() {
    registerFallbackValue(monday);
    appointments = _MockAppointments();
    when(() => appointments.get(friday.id))
        .thenAnswer((_) async => Success(friday));
    answerMonth(11, Success(novemberMonth));
    answerMonth(12, Success(decemberMonth));
    when(() => appointments.rescheduleSlots(friday.id, monday))
        .thenAnswer((_) async => Success(mondaySlots));
  });

  RescheduleViewModel build() =>
      RescheduleViewModel(appointments, wednesday, friday.id);

  final choosing = RescheduleSuccess(appointment: friday, month: novemberMonth);
  final onMonday = RescheduleSuccess(
    appointment: friday,
    month: novemberMonth,
    day: monday,
    slots: mondaySlots,
  );

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);

    expect(viewModel.state, const RescheduleState.initial());
  });

  blocTest<RescheduleViewModel, RescheduleState>(
    'opens the calendar on the current month of the place',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const RescheduleState.loading(), choosing],
  );

  group('after the notice', () {
    const used = ConflictFailure(code: AppointmentConflicts.lateRescheduleUsed);
    final late = today.copyWith(id: friday.id);

    blocTest<RescheduleViewModel, RescheduleState>(
      'says it is the one time she can move it',
      setUp: () =>
          when(() => appointments.get(friday.id))
              .thenAnswer((_) async => Success(late)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const RescheduleState.loading(),
        RescheduleSuccess(appointment: late, month: novemberMonth, late: true),
      ],
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'moved once already, there is nothing left to move',
      setUp: () => when(() => appointments.get(friday.id)).thenAnswer(
        (_) async => Success(late.copyWith(lateRescheduleAvailable: false)),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => const [
        RescheduleState.loading(),
        RescheduleState.failure(used),
      ],
      verify: (_) => verifyNever(
        () => appointments.rescheduleDays(
          any(),
          year: any(named: 'year'),
          month: any(named: 'month'),
        ),
      ),
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'the back end saying it was used up leaves nothing to move',
      setUp: () =>
          when(() => appointments.reschedule(friday.id, tenThirty))
              .thenAnswer((_) async => const Failure(used)),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.selectDay(monday);
        viewModel.selectSlot(tenThirty);
        await viewModel.confirm();
      },
      skip: 5,
      expect: () => [
        onMonday.copyWith(slot: tenThirty, submitting: true),
        const RescheduleState.failure(used),
      ],
    );
  });

  blocTest<RescheduleViewModel, RescheduleState>(
    'shows why the appointment could not load',
    setUp: () =>
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => const Failure(NotFoundFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      RescheduleState.loading(),
      RescheduleState.failure(NotFoundFailure()),
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'shows why the calendar could not load',
    setUp: () => answerMonth(11, const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      RescheduleState.loading(),
      RescheduleState.failure(NetworkFailure()),
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'picks a day, loads its free times and picks one',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
    },
    skip: 2,
    expect: () => [
      RescheduleState.success(
        appointment: friday,
        month: novemberMonth,
        day: monday,
      ),
      onMonday,
      onMonday.copyWith(slot: tenThirty),
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'another day forgets the time of the first',
    setUp: () =>
        when(() => appointments.rescheduleSlots(friday.id, november(14)))
            .thenAnswer((_) async => const Success([])),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
      await viewModel.selectDay(november(14));
    },
    skip: 5,
    expect: () => [
      RescheduleState.success(
        appointment: friday,
        month: novemberMonth,
        day: november(14),
      ),
      // A full day: no free time.
      RescheduleState.success(
        appointment: friday,
        month: novemberMonth,
        day: november(14),
        slots: const [],
      ),
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'drops the times of a day she already left',
    setUp: () {
      final slow = Completer<Result<List<ZonedDateTime>>>();
      when(() => appointments.rescheduleSlots(friday.id, november(12)))
          .thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(const Success([])));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      unawaited(viewModel.selectDay(november(12)));
      await viewModel.selectDay(monday);
    },
    skip: 3,
    expect: () => [
      RescheduleState.success(
        appointment: friday,
        month: novemberMonth,
        day: monday,
      ),
      onMonday,
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'says the times did not load and tries again',
    setUp: () {
      var calls = 0;
      when(() => appointments.rescheduleSlots(friday.id, monday)).thenAnswer(
        (_) async => calls++ == 0
            ? const Failure(NetworkFailure())
            : Success(mondaySlots),
      );
    },
    build: build,
    act: (viewModel) async {
      await viewModel.retrySlots();
      await viewModel.load();
      await viewModel.retrySlots();
      await viewModel.selectDay(monday);
      await viewModel.retrySlots();
    },
    skip: 3,
    expect: () => [
      RescheduleState.success(
        appointment: friday,
        month: novemberMonth,
        day: monday,
        slotsFailure: const NetworkFailure(),
      ),
      RescheduleState.success(
        appointment: friday,
        month: novemberMonth,
        day: monday,
      ),
      onMonday,
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'goes to the next month and back, within the horizon',
    build: build,
    act: (viewModel) async {
      await viewModel.showNextMonth();
      await viewModel.load();
      // November is the current month: nothing before it.
      await viewModel.showPreviousMonth();
      await viewModel.showNextMonth();
      // December is the last month that can be booked.
      await viewModel.showNextMonth();
      await viewModel.showPreviousMonth();
    },
    skip: 2,
    expect: () => [
      choosing.copyWith(monthLoading: true),
      RescheduleState.success(appointment: friday, month: decemberMonth),
      RescheduleState.success(
        appointment: friday,
        month: decemberMonth,
        monthLoading: true,
      ),
      choosing,
    ],
    verify: (_) => verifyNever(
      () => appointments.rescheduleDays(any(), year: 2027, month: 1),
    ),
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'stays on the month when the next one does not load',
    setUp: () => answerMonth(12, const Failure(ServerFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.showNextMonth();
    },
    skip: 3,
    expect: () => [choosing.copyWith(failure: const ServerFailure())],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'moves the appointment to the chosen time',
    setUp: () =>
        when(() => appointments.reschedule(friday.id, tenThirty))
            .thenAnswer((_) async => Success(appointmentAt(tenThirty))),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      // Nothing chosen yet: nothing to confirm.
      await viewModel.confirm();
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
      await viewModel.confirm();
    },
    skip: 5,
    expect: () => [
      onMonday.copyWith(slot: tenThirty, submitting: true),
      RescheduleState.done(appointment: appointmentAt(tenThirty)),
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'shows what is still free when someone takes the time first',
    setUp: () {
      when(() => appointments.reschedule(friday.id, tenThirty))
          .thenAnswer((_) async => const Failure(slotTaken));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
      when(() => appointments.rescheduleSlots(friday.id, monday))
          .thenAnswer((_) async => Success([mondaySlots.first]));
      await viewModel.confirm();
    },
    skip: 6,
    expect: () => [
      onMonday.copyWith(failure: slotTaken),
      onMonday.copyWith(failure: slotTaken, slots: [mondaySlots.first]),
    ],
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'keeps the choices and says why it failed',
    setUp: () =>
        when(() => appointments.reschedule(friday.id, tenThirty))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
      await viewModel.confirm();
    },
    skip: 6,
    // The time she chose stays, to try again (CLAUDE.md, rule 13).
    expect: () => [
      onMonday.copyWith(slot: tenThirty, failure: const NetworkFailure()),
    ],
    verify: (_) =>
        verify(() => appointments.rescheduleSlots(friday.id, monday)).called(1),
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'has nothing to move for a visit that is done or cancelled',
    setUp: () => when(() => appointments.get(friday.id)).thenAnswer(
      (_) async =>
          Success(friday.copyWith(status: AppointmentStatus.completed)),
    ),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const RescheduleState.loading(),
      const RescheduleState.failure(
        ConflictFailure(code: AppointmentConflicts.invalidStatus),
      ),
    ],
    verify: (_) => verifyNever(
      () => appointments.rescheduleDays(
        any(),
        year: any(named: 'year'),
        month: any(named: 'month'),
      ),
    ),
  );

  blocTest<RescheduleViewModel, RescheduleState>(
    'ignores a day and a time before the calendar is there',
    build: build,
    act: (viewModel) async {
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
      await viewModel.confirm();
    },
    expect: () => const <RescheduleState>[],
  );
  group('while it moves (rule 13)', () {
    late Completer<Result<Appointment>> moving;

    setUp(() {
      moving = Completer<Result<Appointment>>();
      when(
        () => appointments.reschedule(
          friday.id,
          tenThirty,
          acceptLate: any(named: 'acceptLate'),
        ),
      ).thenAnswer((_) => moving.future);
    });

    Future<RescheduleViewModel> confirming() async {
      final viewModel = build();
      await viewModel.load();
      await viewModel.selectDay(monday);
      viewModel.selectSlot(tenThirty);
      unawaited(viewModel.confirm());
      return viewModel;
    }

    test('moves once when Confirmar is tapped twice', () async {
      final viewModel = await confirming();
      addTearDown(viewModel.close);

      await viewModel.confirm();
      moving.complete(Success(friday.copyWith(start: tenThirty)));
      await pumpEventQueue();

      verify(
        () => appointments.reschedule(
          friday.id,
          tenThirty,
          acceptLate: any(named: 'acceptLate'),
        ),
      ).called(1);
      expect(viewModel.state, isA<RescheduleDone>());
    });

    test('holds the day, the time and the month until it answers', () async {
      final viewModel = await confirming();
      addTearDown(viewModel.close);
      final held = viewModel.state;
      expect(held, onMonday.copyWith(slot: tenThirty, submitting: true));

      await viewModel.selectDay(november(19));
      viewModel.selectSlot(november(16, 14));
      await viewModel.showNextMonth();
      await viewModel.showPreviousMonth();

      expect(viewModel.state, held);
      verifyNever(() => appointments.rescheduleSlots(friday.id, november(19)));
      verifyNever(
        () => appointments.rescheduleDays(friday.id, year: 2026, month: 12),
      );
      moving.complete(const Failure(NetworkFailure()));
      await pumpEventQueue();
      expect(
        viewModel.state,
        onMonday.copyWith(slot: tenThirty, failure: const NetworkFailure()),
      );
    });
  });

  group('coming back to the app (FR-031)', () {
    final fewer = [november(16, 9), november(16, 14)];
    final fullMonday = novemberMonth.copyWith(
      days: [
        for (final day in novemberMonth.days)
          if (day.day == monday)
            day.copyWith(level: AvailabilityLevel.full)
          else
            day,
      ],
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'reloads the month and the day, and drops the time that is gone',
      setUp: () {
        answerMonth(11, Success(fullMonday));
        when(() => appointments.rescheduleSlots(friday.id, monday))
            .thenAnswer((_) async => Success(fewer));
      },
      build: build,
      seed: () => onMonday.copyWith(slot: tenThirty),
      act: (viewModel) => viewModel.refresh(),
      expect: () => [
        onMonday.copyWith(month: fullMonday, slot: tenThirty),
        onMonday.copyWith(month: fullMonday, slots: fewer, slot: tenThirty),
        onMonday.copyWith(month: fullMonday, slots: fewer),
      ],
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'keeps the time that is still free',
      build: build,
      seed: () => onMonday.copyWith(slot: tenThirty),
      act: (viewModel) => viewModel.refresh(),
      expect: () => <RescheduleState>[],
      verify: (_) {
        verify(
          () => appointments.rescheduleDays(friday.id, year: 2026, month: 11),
        ).called(1);
        verify(() => appointments.rescheduleSlots(friday.id, monday)).called(1);
      },
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'reloads the month on the calendar, not the current one',
      build: build,
      seed: () => choosing.copyWith(month: decemberMonth),
      act: (viewModel) => viewModel.refresh(),
      verify: (_) {
        verify(
          () => appointments.rescheduleDays(friday.id, year: 2026, month: 12),
        ).called(1);
        verifyNever(() => appointments.rescheduleSlots(any(), any()));
      },
    );

    for (final (name, busy) in [
      ('it confirms', onMonday.copyWith(slot: tenThirty, submitting: true)),
      ('a month loads', onMonday.copyWith(monthLoading: true)),
    ]) {
      blocTest<RescheduleViewModel, RescheduleState>(
        'never reloads while $name',
        build: build,
        seed: () => busy,
        act: (viewModel) => viewModel.refresh(),
        expect: () => <RescheduleState>[],
        verify: (_) {
          verifyNever(
            () => appointments.rescheduleDays(
              any(),
              year: any(named: 'year'),
              month: any(named: 'month'),
            ),
          );
          verifyNever(() => appointments.rescheduleSlots(any(), any()));
        },
      );
    }

    blocTest<RescheduleViewModel, RescheduleState>(
      'a confirmation that starts while it reloads keeps its time',
      setUp: () {
        final slots = Completer<Result<List<ZonedDateTime>>>();
        when(() => appointments.rescheduleSlots(friday.id, monday))
            .thenAnswer((_) => slots.future);
        when(() => appointments.reschedule(friday.id, tenThirty))
            .thenAnswer((_) async {
              slots.complete(Success(fewer));
              return Success(friday);
            });
      },
      build: build,
      seed: () => onMonday.copyWith(slot: tenThirty),
      act: (viewModel) async {
        final refreshing = viewModel.refresh();
        await Future<void>.delayed(Duration.zero);
        await viewModel.confirm();
        await refreshing;
      },
      expect: () => [
        onMonday.copyWith(slot: tenThirty, submitting: true),
        RescheduleState.done(appointment: friday),
      ],
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'a month that cannot be read keeps the one on screen',
      setUp: () => answerMonth(11, const Failure(NetworkFailure())),
      build: build,
      seed: () => onMonday.copyWith(slot: tenThirty),
      act: (viewModel) => viewModel.refresh(),
      expect: () => <RescheduleState>[],
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'does nothing before the calendar is on screen',
      build: build,
      act: (viewModel) => viewModel.refresh(),
      expect: () => <RescheduleState>[],
      verify: (_) => verifyNever(
        () => appointments.rescheduleDays(
          any(),
          year: any(named: 'year'),
          month: any(named: 'month'),
        ),
      ),
    );
  });
}
