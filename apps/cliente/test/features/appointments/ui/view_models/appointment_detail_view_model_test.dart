import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

void main() {
  late _MockAppointments appointments;
  late StreamController<void> changes;

  setUp(() {
    appointments = _MockAppointments();
    changes = StreamController<void>.broadcast();
    when(() => appointments.watchChanges()).thenAnswer((_) => changes.stream);
    when(() => appointments.get(friday.id))
        .thenAnswer((_) async => Success(friday));
  });

  tearDown(() => changes.close());

  AppointmentDetailViewModel build() =>
      AppointmentDetailViewModel(appointments, wednesday, friday.id);

  final confirmed = friday.copyWith(
    status: AppointmentStatus.attendanceConfirmed,
  );

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);

    expect(viewModel.state, const AppointmentDetailState.initial());
  });

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'loads the appointment',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const AppointmentDetailState.loading(),
      AppointmentDetailState.success(appointment: friday),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'says when the notice to cancel is over',
    setUp: () =>
        when(() => appointments.get(today.id))
            .thenAnswer((_) async => Success(today)),
    // Today at 16:00, seen at 10:00: less than the 24 hours the place asks.
    build: () => AppointmentDetailViewModel(appointments, wednesday, today.id),
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const AppointmentDetailState.loading(),
      AppointmentDetailState.success(appointment: today, withinNotice: false),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'offers only cancelling once moved after the notice already',
    setUp: () => when(() => appointments.get(today.id)).thenAnswer(
      (_) async => Success(today.copyWith(lateRescheduleAvailable: false)),
    ),
    build: () => AppointmentDetailViewModel(appointments, wednesday, today.id),
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const AppointmentDetailState.loading(),
      AppointmentDetailState.success(
        appointment: today.copyWith(lateRescheduleAvailable: false),
        withinNotice: false,
        canReschedule: false,
      ),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'sees the notice end when the appointment is moved closer',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      // Rescheduled on another screen to this afternoon.
      when(() => appointments.get(friday.id)).thenAnswer(
        (_) async =>
            Success(friday.copyWith(freeCancelUntil: today.freeCancelUntil)),
      );
      changes.add(null);
      await pumpEventQueue();
    },
    skip: 2,
    expect: () => [
      AppointmentDetailState.success(
        appointment: friday.copyWith(freeCancelUntil: today.freeCancelUntil),
        withinNotice: false,
      ),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'shows why it could not load',
    setUp: () =>
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => const Failure(NotFoundFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      AppointmentDetailState.loading(),
      AppointmentDetailState.failure(NotFoundFailure()),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'confirms her presence',
    setUp: () =>
        when(() => appointments.confirmAttendance(friday.id))
            .thenAnswer((_) async => Success(confirmed)),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.confirmAttendance();
    },
    skip: 2,
    expect: () => [
      AppointmentDetailState.success(appointment: friday, confirming: true),
      AppointmentDetailState.success(appointment: confirmed),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'says why confirming failed and lets her try again',
    setUp: () =>
        when(() => appointments.confirmAttendance(friday.id))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.confirmAttendance();
    },
    skip: 2,
    expect: () => [
      AppointmentDetailState.success(appointment: friday, confirming: true),
      AppointmentDetailState.success(
        appointment: friday,
        actionFailure: const NetworkFailure(),
      ),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'does not confirm before the appointment is there',
    build: build,
    act: (viewModel) => viewModel.confirmAttendance(),
    expect: () => const <AppointmentDetailState>[],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'shows the appointment as it is now when it changes somewhere else',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      final moved = friday.copyWith(reminder: ReminderLead.hours2);
      when(() => appointments.get(friday.id))
          .thenAnswer((_) async => Success(moved));
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
    },
    skip: 2,
    expect: () => [
      AppointmentDetailState.success(
        appointment: friday.copyWith(reminder: ReminderLead.hours2),
      ),
    ],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'keeps what is on the screen when loading again fails',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      when(() => appointments.get(friday.id))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
    },
    skip: 2,
    expect: () => const <AppointmentDetailState>[],
  );

  blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
    'a change before the appointment loaded asks for nothing',
    build: build,
    act: (viewModel) async {
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const <AppointmentDetailState>[],
    verify: (_) => verifyNever(() => appointments.get(any())),
  );
  test('confirms once when "Confirmar" is tapped twice (rule 13)', () async {
    final confirming = Completer<Result<Appointment>>();
    when(() => appointments.confirmAttendance(friday.id))
        .thenAnswer((_) => confirming.future);
    final viewModel = build();
    addTearDown(viewModel.close);
    await viewModel.load();

    unawaited(viewModel.confirmAttendance());
    await viewModel.confirmAttendance();
    expect((viewModel.state as AppointmentDetailSuccess).confirming, isTrue);
    confirming.complete(Success(confirmed));
    await pumpEventQueue();

    verify(() => appointments.confirmAttendance(friday.id)).called(1);
    expect(
      (viewModel.state as AppointmentDetailSuccess).appointment,
      confirmed,
    );
  });
}
