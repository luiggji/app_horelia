import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

void main() {
  late _MockAppointments appointments;

  setUp(() => appointments = _MockAppointments());

  ReminderViewModel build({Appointment? known}) =>
      ReminderViewModel(appointments, friday.id, appointment: known);

  final choosing = ReminderState.success(
    appointment: friday,
    lead: ReminderLead.hours24,
  );
  final twoHours = friday.copyWith(reminder: ReminderLead.hours2);

  test('starts before the appointment is known', () {
    final viewModel = build(known: friday);
    addTearDown(viewModel.close);

    expect(viewModel.state, const ReminderState.initial());
  });

  blocTest<ReminderViewModel, ReminderState>(
    'opens on the reminder the appointment has',
    build: () => build(known: twoHours),
    act: (viewModel) => viewModel.load(),
    expect: () => [
      ReminderState.success(appointment: twoHours, lead: ReminderLead.hours2),
    ],
  );

  blocTest<ReminderViewModel, ReminderState>(
    'loads the appointment when it opens by itself',
    setUp: () =>
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => Success(friday)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const ReminderState.loading(), choosing],
  );

  blocTest<ReminderViewModel, ReminderState>(
    'shows why the appointment could not load',
    setUp: () =>
        when(() => appointments.get(friday.id))
            .thenAnswer((_) async => const Failure(NotFoundFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      ReminderState.loading(),
      ReminderState.failure(NotFoundFailure()),
    ],
  );

  blocTest<ReminderViewModel, ReminderState>(
    'picks another time and saves it',
    setUp: () =>
        when(() => appointments.setReminder(friday.id, ReminderLead.hours2))
            .thenAnswer((_) async => Success(twoHours)),
    build: () => build(known: friday),
    act: (viewModel) async {
      viewModel.select(ReminderLead.hours2);
      await viewModel.load();
      viewModel.select(ReminderLead.hours2);
      await viewModel.save();
    },
    expect: () => [
      choosing,
      ReminderState.success(appointment: friday, lead: ReminderLead.hours2),
      ReminderState.success(
        appointment: friday,
        lead: ReminderLead.hours2,
        submitting: true,
      ),
      ReminderState.done(appointment: twoHours),
    ],
  );

  blocTest<ReminderViewModel, ReminderState>(
    'keeps the choice and says why saving failed',
    setUp: () =>
        when(() => appointments.setReminder(friday.id, ReminderLead.hours24))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: () => build(known: friday),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.save();
    },
    skip: 2,
    expect: () => [
      ReminderState.success(
        appointment: friday,
        lead: ReminderLead.hours24,
        failure: const NetworkFailure(),
      ),
    ],
  );

  blocTest<ReminderViewModel, ReminderState>(
    'does not save before the choices are there',
    build: () => build(known: friday),
    act: (viewModel) => viewModel.save(),
    expect: () => const <ReminderState>[],
  );

  blocTest<ReminderViewModel, ReminderState>(
    'one that is over or was cancelled has no reminder (rule 15)',
    build: () => build(known: cancelled),
    act: (viewModel) => viewModel.load(),
    verify: (viewModel) => expect(
      ((viewModel.state as ReminderFailure).failure as ConflictFailure).code,
      AppointmentConflicts.invalidStatus,
    ),
  );

  blocTest<ReminderViewModel, ReminderState>(
    'cancelled while she chose ends the sheet',
    setUp: () =>
        when(() => appointments.setReminder(friday.id, ReminderLead.hours24))
            .thenAnswer(
              (_) async => Failure(
                ConflictFailure(
                  code: AppointmentConflicts.invalidStatus,
                  cause: Exception('cancelled'),
                ),
              ),
            ),
    build: () => build(known: friday),
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.save();
    },
    verify: (viewModel) => expect(viewModel.state, isA<ReminderFailure>()),
  );
  test('saves once when Salvar is tapped twice (rule 13)', () async {
    final saving = Completer<Result<Appointment>>();
    when(() => appointments.setReminder(friday.id, ReminderLead.hours2))
        .thenAnswer((_) => saving.future);
    final viewModel = build(known: friday);
    addTearDown(viewModel.close);
    await viewModel.load();
    viewModel.select(ReminderLead.hours2);

    unawaited(viewModel.save());
    await viewModel.save();
    // The choices are held meanwhile.
    viewModel.select(ReminderLead.minutes30);
    expect(
      viewModel.state,
      ReminderState.success(
        appointment: friday,
        lead: ReminderLead.hours2,
        submitting: true,
      ),
    );
    saving.complete(Success(twoHours));
    await pumpEventQueue();

    verify(() => appointments.setReminder(friday.id, ReminderLead.hours2))
        .called(1);
    expect(viewModel.state, ReminderState.done(appointment: twoHours));
  });
}
