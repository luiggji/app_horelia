import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

void main() {
  late _MockAppointments appointments;

  setUp(() => appointments = _MockAppointments());

  CancelViewModel build(Appointment? known, {String? id}) => CancelViewModel(
    appointments,
    wednesday,
    id ?? known?.id ?? friday.id,
    appointment: known,
  );

  void answerCancel(
    Appointment appointment,
    Result<Appointment> result, {
    CancelReason? reason,
    bool acceptLate = false,
  }) => when(
    () => appointments.cancel(
      appointment.id,
      reason: reason,
      acceptLate: acceptLate,
    ),
  ).thenAnswer((_) async => result);

  final asking = CancelState.success(appointment: friday, late: false);
  final askingLate = CancelState.success(appointment: today, late: true);
  final gone = friday.copyWith(status: AppointmentStatus.cancelledByClient);

  test('starts before the appointment is known', () {
    final viewModel = build(friday);
    addTearDown(viewModel.close);

    expect(viewModel.state, const CancelState.initial());
  });

  blocTest<CancelViewModel, CancelState>(
    'asks at once with the appointment the screen before had',
    build: () => build(friday),
    act: (viewModel) => viewModel.load(),
    expect: () => [asking],
    verify: (_) => verifyNever(() => appointments.get(any())),
  );

  blocTest<CancelViewModel, CancelState>(
    'warns when the notice the place asks for is over',
    build: () => build(today),
    act: (viewModel) => viewModel.load(),
    expect: () => [askingLate],
  );

  blocTest<CancelViewModel, CancelState>(
    'offers no reschedule once she moved it after the notice already',
    build: () => build(today.copyWith(lateRescheduleAvailable: false)),
    act: (viewModel) => viewModel.load(),
    expect: () => [
      CancelState.success(
        appointment: today.copyWith(lateRescheduleAvailable: false),
        late: true,
        canReschedule: false,
      ),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'turning late on the way, it offers what is left of rescheduling',
    setUp: () => answerCancel(
      friday.copyWith(lateRescheduleAvailable: false),
      const Failure(
        ConflictFailure(code: AppointmentConflicts.cancelNoticePassed),
      ),
    ),
    build: () => build(friday.copyWith(lateRescheduleAvailable: false)),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.cancel();
    },
    skip: 2,
    expect: () => [
      CancelState.success(
        appointment: friday.copyWith(lateRescheduleAvailable: false),
        late: true,
        canReschedule: false,
      ),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'loads the appointment when it opens by itself',
    setUp: () =>
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => Success(friday)),
    build: () => build(null),
    act: (viewModel) => viewModel.load(),
    expect: () => [const CancelState.loading(), asking],
  );

  blocTest<CancelViewModel, CancelState>(
    'shows why the appointment could not load',
    setUp: () =>
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: () => build(null),
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      CancelState.loading(),
      CancelState.failure(NetworkFailure()),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'picks a reason, changes it and takes it back',
    build: () => build(friday),
    act: (viewModel) async {
      viewModel.selectReason(CancelReason.unforeseen);
      await viewModel.load();
      viewModel
        ..selectReason(CancelReason.unforeseen)
        ..selectReason(CancelReason.other)
        ..selectReason(CancelReason.other);
    },
    expect: () => [
      asking,
      CancelState.success(
        appointment: friday,
        late: false,
        reason: CancelReason.unforeseen,
      ),
      CancelState.success(
        appointment: friday,
        late: false,
        reason: CancelReason.other,
      ),
      asking,
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'cancels with the reason she gave',
    setUp: () =>
        answerCancel(friday, Success(gone), reason: CancelReason.changedMind),
    build: () => build(friday),
    act: (viewModel) async {
      await viewModel.load();
      viewModel.selectReason(CancelReason.changedMind);
      await viewModel.cancel();
    },
    skip: 2,
    expect: () => [
      CancelState.success(
        appointment: friday,
        late: false,
        reason: CancelReason.changedMind,
        submitting: true,
      ),
      CancelState.done(appointment: gone),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'cancels late only saying she accepts it',
    setUp: () => answerCancel(
      today,
      Success(today.copyWith(status: AppointmentStatus.cancelledByClient)),
      acceptLate: true,
    ),
    build: () => build(today),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.cancel();
    },
    skip: 1,
    expect: () => [
      CancelState.success(appointment: today, late: true, submitting: true),
      CancelState.done(
        appointment: today.copyWith(
          status: AppointmentStatus.cancelledByClient,
        ),
      ),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'turns into the late version when the notice ends with the sheet open',
    setUp: () => answerCancel(
      friday,
      const Failure(
        ConflictFailure(code: AppointmentConflicts.cancelNoticePassed),
      ),
    ),
    build: () => build(friday),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.cancel();
    },
    skip: 1,
    expect: () => [
      CancelState.success(appointment: friday, late: false, submitting: true),
      CancelState.success(appointment: friday, late: true),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'keeps the sheet and says why it failed',
    setUp: () => answerCancel(friday, const Failure(ServerFailure())),
    build: () => build(friday),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.cancel();
    },
    skip: 2,
    expect: () => [
      CancelState.success(
        appointment: friday,
        late: false,
        failure: const ServerFailure(),
      ),
    ],
  );

  blocTest<CancelViewModel, CancelState>(
    'does not cancel before asking',
    build: () => build(friday),
    act: (viewModel) => viewModel.cancel(),
    expect: () => const <CancelState>[],
  );
  group('while it cancels (rule 13)', () {
    late Completer<Result<Appointment>> cancelling;

    setUp(() {
      cancelling = Completer<Result<Appointment>>();
      when(
        () => appointments.cancel(friday.id, reason: CancelReason.changedMind),
      ).thenAnswer((_) => cancelling.future);
    });

    Future<CancelViewModel> cancellingWithReason() async {
      final viewModel = build(friday);
      await viewModel.load();
      viewModel.selectReason(CancelReason.changedMind);
      unawaited(viewModel.cancel());
      return viewModel;
    }

    test('cancels once when Cancelar is tapped twice', () async {
      final viewModel = await cancellingWithReason();
      addTearDown(viewModel.close);

      await viewModel.cancel();
      cancelling.complete(Success(gone));
      await pumpEventQueue();

      verify(
        () => appointments.cancel(friday.id, reason: CancelReason.changedMind),
      ).called(1);
      expect(viewModel.state, CancelState.done(appointment: gone));
    });

    test('holds the reason meanwhile and keeps it after a failure', () async {
      final viewModel = await cancellingWithReason();
      addTearDown(viewModel.close);
      final held = viewModel.state;

      viewModel
        ..selectReason(CancelReason.other)
        ..selectReason(CancelReason.changedMind);
      expect(viewModel.state, held);

      cancelling.complete(const Failure(NetworkFailure()));
      await pumpEventQueue();
      expect(
        viewModel.state,
        CancelState.success(
          appointment: friday,
          late: false,
          reason: CancelReason.changedMind,
          failure: const NetworkFailure(),
        ),
      );
    });
  });
}
