import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

/// What the real agenda answers that the demonstration never did (spec 005,
/// T105 to T107): refusals as new instances (never the same constant), the
/// notice that passed while she chose, the place that stopped taking
/// bookings, and the place that cancelled first.
void main() {
  late _MockAppointments appointments;

  final monday = november(16);
  final tenThirty = november(16, 10, 30);

  // A new instance each time, as the real repository makes them.
  Failure<T> refusal<T>(String code) =>
      Failure(ConflictFailure(code: code, cause: Exception(code)));

  setUp(() {
    registerFallbackValue(monday);
    appointments = _MockAppointments();
    when(() => appointments.watchChanges())
        .thenAnswer((_) => const Stream.empty());
    when(() => appointments.get(friday.id))
        .thenAnswer((_) async => Success(friday));
    when(() => appointments.rescheduleDays(friday.id, year: 2026, month: 11))
        .thenAnswer((_) async => Success(novemberMonth));
    when(() => appointments.rescheduleSlots(friday.id, monday))
        .thenAnswer((_) async => Success(mondaySlots));
  });

  group('reschedule (CLI-43)', () {
    RescheduleViewModel build() =>
        RescheduleViewModel(appointments, wednesday, friday.id);

    final picked = RescheduleSuccess(
      appointment: friday,
      month: novemberMonth,
      day: monday,
      slots: mondaySlots,
      slot: tenThirty,
    );

    void answer(Result<Appointment> Function() result, {bool late = false}) =>
        when(
          () => appointments.reschedule(friday.id, tenThirty, acceptLate: late),
        ).thenAnswer((_) async => result());

    blocTest<RescheduleViewModel, RescheduleState>(
      'a place that stopped taking bookings has nothing to move',
      setUp: () => when(() => appointments.get(friday.id)).thenAnswer(
        (_) async => Success(friday.copyWith(placeAcceptsBookings: false)),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const RescheduleState.loading(),
        isA<RescheduleFailure>().having(
          (s) => (s.failure as ConflictFailure).code,
          'code',
          ConflictCodes.establishmentUnavailable,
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
      'with the notice over on screen, the move goes with acceptLate',
      setUp: () => answer(() => Success(friday), late: true),
      build: build,
      seed: () => picked.copyWith(late: true),
      act: (viewModel) => viewModel.confirm(),
      verify: (viewModel) {
        expect(viewModel.state, isA<RescheduleDone>());
        verify(
          () => appointments.reschedule(friday.id, tenThirty, acceptLate: true),
        ).called(1);
      },
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'the notice that passed while she chose tells her, time kept',
      setUp: () =>
          answer(() => refusal(AppointmentConflicts.rescheduleNoticePassed)),
      build: build,
      seed: () => picked,
      act: (viewModel) => viewModel.confirm(),
      verify: (viewModel) {
        final state = viewModel.state as RescheduleSuccess;
        expect(state.late, isTrue);
        expect(state.slot, tenThirty);
        expect(state.submitting, isFalse);
        expect(
          (state.failure! as ConflictFailure).code,
          AppointmentConflicts.rescheduleNoticePassed,
        );
      },
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'and the same time goes again knowing it',
      setUp: () {
        answer(() => refusal(AppointmentConflicts.rescheduleNoticePassed));
        answer(() => Success(friday), late: true);
      },
      build: build,
      seed: () => picked,
      act: (viewModel) async {
        await viewModel.confirm();
        await viewModel.confirm();
      },
      verify: (viewModel) => expect(viewModel.state, isA<RescheduleDone>()),
    );

    for (final code in [
      AppointmentConflicts.lateRescheduleUsed,
      AppointmentConflicts.invalidStatus,
      ConflictCodes.establishmentUnavailable,
      ConflictCodes.professionalUnavailable,
      ConflictCodes.serviceUnavailable,
    ]) {
      blocTest<RescheduleViewModel, RescheduleState>(
        '$code leaves nothing to move',
        setUp: () => answer(() => refusal(code)),
        build: build,
        seed: () => picked,
        act: (viewModel) => viewModel.confirm(),
        verify: (viewModel) => expect(
          ((viewModel.state as RescheduleFailure).failure as ConflictFailure)
              .code,
          code,
        ),
      );
    }

    blocTest<RescheduleViewModel, RescheduleState>(
      'a time of hers at the same hour drops the time, the day stays',
      setUp: () => answer(() => refusal(ConflictCodes.clientOverlap)),
      build: build,
      seed: () => picked,
      act: (viewModel) => viewModel.confirm(),
      verify: (viewModel) {
        final state = viewModel.state as RescheduleSuccess;
        expect(state.slot, isNull);
        expect(state.day, monday);
        expect(
          (state.failure! as ConflictFailure).code,
          ConflictCodes.clientOverlap,
        );
        // Not a time taken: nothing to load again.
        verifyNever(() => appointments.rescheduleSlots(friday.id, monday));
      },
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'a time taken stays on the old one and loads what is free',
      setUp: () => answer(() => refusal(ConflictCodes.slotUnavailable)),
      build: build,
      seed: () => picked,
      act: (viewModel) => viewModel.confirm(),
      verify: (viewModel) {
        final state = viewModel.state as RescheduleSuccess;
        expect(state.slot, isNull);
        expect(state.appointment.start, friday.start);
        verify(() => appointments.rescheduleSlots(friday.id, monday)).called(1);
      },
    );

    blocTest<RescheduleViewModel, RescheduleState>(
      'without connection the same time can go again',
      setUp: () => answer(() => const Failure(NetworkFailure())),
      build: build,
      seed: () => picked,
      act: (viewModel) => viewModel.confirm(),
      verify: (viewModel) {
        final state = viewModel.state as RescheduleSuccess;
        expect(state.slot, tenThirty);
        expect(state.failure, isA<NetworkFailure>());
      },
    );
  });

  group('cancel (CLI-42)', () {
    CancelViewModel build() => CancelViewModel(
      appointments,
      wednesday,
      friday.id,
      appointment: friday,
    );

    void answer(Result<Appointment> Function() result) => when(
      () => appointments.cancel(
        friday.id,
        reason: any(named: 'reason'),
        acceptLate: any(named: 'acceptLate'),
      ),
    ).thenAnswer((_) async => result());

    blocTest<CancelViewModel, CancelState>(
      'the place cancelled first: the sheet shows what became of it',
      setUp: () {
        answer(() => refusal(AppointmentConflicts.invalidStatus));
        when(() => appointments.get(friday.id)).thenAnswer(
          (_) async => Success(
            friday.copyWith(status: AppointmentStatus.cancelledByEstablishment),
          ),
        );
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.cancel();
      },
      verify: (viewModel) => expect(
        (viewModel.state as CancelSuccess).appointment.status,
        AppointmentStatus.cancelledByEstablishment,
      ),
    );

    blocTest<CancelViewModel, CancelState>(
      'one that started cannot be cancelled anymore',
      setUp: () => answer(() => refusal(AppointmentConflicts.invalidStatus)),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.cancel();
      },
      verify: (viewModel) => expect(
        ((viewModel.state as CancelFailure).failure as ConflictFailure).code,
        AppointmentConflicts.invalidStatus,
      ),
    );

    blocTest<CancelViewModel, CancelState>(
      'reading it again without connection says so',
      setUp: () {
        answer(() => refusal(AppointmentConflicts.invalidStatus));
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.cancel();
      },
      verify: (viewModel) => expect(
        (viewModel.state as CancelFailure).failure,
        isA<NetworkFailure>(),
      ),
    );

    blocTest<CancelViewModel, CancelState>(
      'late at a place that stopped taking bookings offers no move',
      setUp: () =>
          answer(() => refusal(AppointmentConflicts.cancelNoticePassed)),
      build: () => CancelViewModel(
        appointments,
        wednesday,
        friday.id,
        appointment: friday.copyWith(placeAcceptsBookings: false),
      ),
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.cancel();
      },
      verify: (viewModel) {
        final state = viewModel.state as CancelSuccess;
        expect(state.late, isTrue);
        expect(state.canReschedule, isFalse);
      },
    );
  });

  group('the appointment (CLI-41)', () {
    AppointmentDetailViewModel build() =>
        AppointmentDetailViewModel(appointments, wednesday, friday.id);

    blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
      'a place that stopped taking bookings has no "Remarcar"',
      setUp: () => when(() => appointments.get(friday.id)).thenAnswer(
        (_) async => Success(friday.copyWith(placeAcceptsBookings: false)),
      ),
      build: build,
      act: (viewModel) => viewModel.load(),
      verify: (viewModel) => expect(
        (viewModel.state as AppointmentDetailSuccess).canReschedule,
        isFalse,
      ),
    );

    blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
      '"Você vem?" before the request opens keeps the screen with why',
      setUp: () => when(() => appointments.confirmAttendance(friday.id))
          .thenAnswer(
            (_) async => refusal(AppointmentConflicts.attendanceNotOpen),
          ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.confirmAttendance();
      },
      verify: (viewModel) {
        final state = viewModel.state as AppointmentDetailSuccess;
        expect(state.confirming, isFalse);
        expect(
          (state.actionFailure! as ConflictFailure).code,
          AppointmentConflicts.attendanceNotOpen,
        );
        expect(state.appointment, friday);
      },
    );

    blocTest<AppointmentDetailViewModel, AppointmentDetailState>(
      'presence already confirmed is not an error',
      setUp: () => when(() => appointments.confirmAttendance(friday.id))
          .thenAnswer(
            (_) async => Success(
              friday.copyWith(status: AppointmentStatus.attendanceConfirmed),
            ),
          ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.confirmAttendance();
        await viewModel.confirmAttendance();
      },
      verify: (viewModel) {
        final state = viewModel.state as AppointmentDetailSuccess;
        expect(state.actionFailure, isNull);
        expect(state.appointment.status, AppointmentStatus.attendanceConfirmed);
      },
    );
  });

  test('the month mock is the one of the fixtures', () {
    expect(novemberMonth.levelOf(monday), isNot(AvailabilityLevel.closed));
  });
}
