import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_reschedule_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';
import '../../../../helpers/rpc_fixture.dart';
import '../../booking_fixtures.dart';

class _Agenda extends Mock implements SalonAgendaRepository;

/// The detail of the sample answer: one "Manicure" with Carla on
/// 8 December 2026 at 10:00 in São Paulo.
SalonAppointment _detail({
  Map<String, Object?> actions = const {},
  String status = 'confirmed',
  String? serviceId,
}) {
  final json = Map<String, dynamic>.of(
    JsonReader.map(rpcFixture('get_salon_appointment.booked_by_establishment')),
  );
  json['actions'] = {...JsonReader.map(json['actions']), ...actions};
  json['appointment'] = {
    ...JsonReader.map(json['appointment']),
    'status': status,
  };
  if (serviceId != null) {
    json['items'] = [
      {
        ...JsonReader.map(JsonReader.list(json['items']).first),
        'service_id': serviceId,
      },
    ];
  }
  return SalonAppointmentMapper.fromJson(json)!;
}

const _item = 'a41c7e02-6d5b-4c8f-9b3a-2e1f0d9c8b01';
const _carla = '5eed0004-0000-4000-8000-00000000f102';

void main() {
  late FakeSalonBookingRepository repository;
  late _Agenda agenda;
  late RecordingAnalytics analytics;
  final now = DateTime.utc(2026, 12, 7, 18);

  setUp(() {
    repository = FakeSalonBookingRepository()
      ..catalogResult = Success(
        catalogOf(
          services: [
            const BookableService(
              id: 'svc-manicure',
              name: 'Manicure',
              category: 'Unhas',
              staff: [
                BookableStaff(id: _carla, name: 'Carla'),
                juliana,
              ],
            ),
          ],
        ),
      );
    agenda = _Agenda();
    analytics = RecordingAnalytics();
    when(() => agenda.appointment(any()))
        .thenAnswer((_) async => Success(_detail()));
  });

  SalonRescheduleViewModel build({DateTime? at}) => SalonRescheduleViewModel(
    repository,
    agenda,
    establishmentId: 'e1',
    appointmentId: 'a1',
    analytics: analytics,
    clock: FixedClock(at ?? now),
  );

  RescheduleFlow flowOf(SalonRescheduleViewModel viewModel) =>
      (viewModel.state as RescheduleReady).flow;

  group('open', () {
    blocTest<SalonRescheduleViewModel, SalonRescheduleState>(
      'loading, then the day of the appointment with its slots',
      build: build,
      act: (viewModel) async {
        await viewModel.open();
        await Future<void>.delayed(Duration.zero);
      },
      verify: (viewModel) {
        final flow = flowOf(viewModel);
        expect(flow.date, const SalonDate(2026, 12, 8));
        expect(flow.staffByItem, {_item: _carla});
        expect(flow.staffChanged, isFalse);
        expect(flow.duration, const Duration(hours: 1));
        expect(
          repository.calls,
          containsAll([
            'rescheduleMonth:2026-12',
            'rescheduleSlots:2026-12-08',
          ]),
        );
        expect(repository.movesAsked.first.single.staffMemberId, _carla);
      },
    );

    blocTest<SalonRescheduleViewModel, SalonRescheduleState>(
      'the detail fails: the failure',
      setUp: () =>
          when(() => agenda.appointment(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.open(),
      expect: () => [
        const SalonRescheduleState.loading(),
        const SalonRescheduleState.failure(NetworkFailure()),
      ],
    );

    blocTest<SalonRescheduleViewModel, SalonRescheduleState>(
      'the catalog fails: the failure',
      setUp: () => repository.catalogResult = const Failure(ServerFailure()),
      build: build,
      act: (viewModel) => viewModel.open(),
      skip: 1,
      expect: () => [isA<RescheduleFailureState>()],
    );

    for (final (name, detail, at, block) in [
      (
        'cancelled',
        _detail(
          actions: {'can_reschedule': false},
          status: 'cancelled_by_client',
        ),
        null,
        RescheduleBlock.cancelled,
      ),
      (
        'closed',
        _detail(actions: {'can_reschedule': false}, status: 'completed'),
        null,
        RescheduleBlock.closed,
      ),
      (
        'started',
        _detail(actions: {'can_reschedule': false}),
        DateTime.utc(2026, 12, 8, 13, 30),
        RescheduleBlock.started,
      ),
      (
        'not hers',
        _detail(actions: {'can_reschedule': false}),
        null,
        RescheduleBlock.notAllowed,
      ),
    ]) {
      blocTest<SalonRescheduleViewModel, SalonRescheduleState>(
        '$name: unavailable, with the way to the detail',
        setUp: () =>
            when(() => agenda.appointment(any()))
                .thenAnswer((_) async => Success(detail)),
        build: () => build(at: at),
        act: (viewModel) => viewModel.open(),
        skip: 1,
        expect: () => [SalonRescheduleState.unavailable(block)],
      );
    }
  });

  test('who can do the service: by its id, or by its name', () async {
    when(() => agenda.appointment(any()))
        .thenAnswer((_) async => Success(_detail(serviceId: 'svc-manicure')));
    final viewModel = build();
    await viewModel.open();
    final flow = flowOf(viewModel);
    final service = flow.appointment.services.single;
    expect(flow.staffFor(service).map((s) => s.name), ['Carla', 'Juliana']);
  });

  test('a professional only herself', () async {
    repository.catalogResult = Success(
      catalogOf(role: MembershipRole.professional, own: juliana.id),
    );
    final viewModel = build();
    await viewModel.open();
    final flow = flowOf(viewModel);
    expect(flow.staffFor(flow.appointment.services.single).map((s) => s.id), [
      juliana.id,
    ]);
  });

  test('changing the professional clears the time and reads again', () async {
    final viewModel = build();
    await viewModel.open();
    await Future<void>.delayed(Duration.zero);
    viewModel
      ..chooseSlot(DateTime.utc(2026, 12, 8, 13))
      ..chooseStaff(_item, juliana.id);
    final flow = flowOf(viewModel);
    expect(flow.slot, isNull);
    expect(flow.staffChanged, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(repository.movesAsked.last.single.staffMemberId, juliana.id);
    // The same one again changes nothing.
    final asked = repository.calls.length;
    viewModel.chooseStaff(_item, juliana.id);
    expect(repository.calls, hasLength(asked));
  });

  test('the day and the month, and their failures', () async {
    final viewModel = build();
    await viewModel.open();
    await Future<void>.delayed(Duration.zero);
    viewModel.chooseDate(const SalonDate(2026, 12, 1));
    expect(flowOf(viewModel).date, const SalonDate(2026, 12, 8));
    repository.slotsResult = const Failure(NetworkFailure());
    viewModel.chooseDate(const SalonDate(2027, 1, 5));
    await Future<void>.delayed(Duration.zero);
    expect(flowOf(viewModel).slotsFailure, const NetworkFailure());
    expect(repository.calls, contains('rescheduleMonth:2027-1'));
    repository.slotsResult = Success([DateTime.utc(2027, 1, 5, 13)]);
    viewModel.retryTime();
    await Future<void>.delayed(Duration.zero);
    expect(flowOf(viewModel).slots, hasLength(1));
    viewModel.showMonth(2026, 11);
    expect(flowOf(viewModel).month, 1);
    viewModel.showMonth(2027, 2);
    expect(flowOf(viewModel).month, 2);
  });

  group('submit', () {
    final moved = BookingDone(_detail());

    test('rescheduled to a free slot, with the event', () async {
      repository.rescheduleResults.add(Success(moved));
      final viewModel = build();
      await viewModel.open();
      viewModel
        ..chooseStaff(_item, juliana.id)
        ..chooseSlot(DateTime.utc(2026, 12, 8, 17));
      await viewModel.submit();
      expect(viewModel.state, SalonRescheduleState.done(moved.appointment));
      final sent = repository.reschedules.single;
      expect(sent.startsAt, DateTime.utc(2026, 12, 8, 17));
      expect(sent.moves.single.staffMemberId, juliana.id);
      expect(analytics.described, [
        'salon_reschedule_done {staff_changed: true}',
      ]);
    });

    test('a fit-in outside the hours asks, then confirms', () async {
      repository.rescheduleResults
        ..add(
          const Success(
            BookingNeedsConfirmation([
              OutsideHoursStaff(staffMemberId: _carla, name: 'Carla'),
            ]),
          ),
        )
        ..add(Success(moved));
      final viewModel = build();
      await viewModel.open();
      viewModel
        ..setMode(BookingTimeMode.fitIn)
        ..setFitInTime(const FitInTime(7, 30));
      await viewModel.submit();
      expect(flowOf(viewModel).confirmation, isNotNull);
      await viewModel.confirm();
      expect(viewModel.state, isA<RescheduleDone>());
      final [first, second] = repository.reschedules;
      expect(first.fitIn!.confirmOutsideHours, isFalse);
      expect(second.fitIn!.confirmOutsideHours, isTrue);
      expect(second.fitIn!.time, const FitInTime(7, 30));
    });

    test('what is in the way; "Escolher outro horário"', () async {
      repository.rescheduleResults
        ..add(
          Success(
            BookingConflict([
              AgendaConflictItem(
                startsAt: DateTime.utc(2026, 12, 8, 10),
                endsAt: DateTime.utc(2026, 12, 8, 11),
                kind: 'block',
              ),
            ]),
          ),
        )
        ..add(const Success(BookingNeedsConfirmation([])));
      final viewModel = build();
      await viewModel.open();
      viewModel
        ..setMode(BookingTimeMode.fitIn)
        ..setFitInTime(const FitInTime(7, 0));
      await viewModel.submit();
      expect(flowOf(viewModel).conflict, hasLength(1));
      await viewModel.submit();
      viewModel.dismissConfirmation();
      expect(flowOf(viewModel).confirmation, isNull);
      await viewModel.confirm();
      expect(repository.reschedules, hasLength(2));
    });

    test('it changed meanwhile: unavailable with the situation', () async {
      repository.rescheduleResults.add(
        const Failure(
          ConflictFailure(
            code: ConflictCodes.invalidAppointmentStatus,
            detail: 'cancelled_by_client',
          ),
        ),
      );
      final viewModel = build();
      await viewModel.open();
      viewModel.chooseSlot(DateTime.utc(2026, 12, 8, 17));
      await viewModel.submit();
      expect(
        viewModel.state,
        const SalonRescheduleState.unavailable(RescheduleBlock.cancelled),
      );
    });

    test('slot_unavailable: the refusal and the slots again', () async {
      repository.rescheduleResults.add(
        const Failure(ConflictFailure(code: ConflictCodes.slotUnavailable)),
      );
      final viewModel = build();
      await viewModel.open();
      viewModel.chooseSlot(DateTime.utc(2026, 12, 8, 17));
      repository.calls.clear();
      await viewModel.submit();
      await Future<void>.delayed(Duration.zero);
      final flow = flowOf(viewModel);
      expect(flow.refusal, const ConflictFailure(code: 'slot_unavailable'));
      expect(flow.slot, isNull);
      expect(repository.calls, contains('rescheduleSlots:2026-12-08'));
    });

    test('while it sends nothing changes and a second tap waits', () async {
      repository.rescheduleResults.add(const Failure(NetworkFailure()));
      final viewModel = build();
      await viewModel.open();
      viewModel.chooseSlot(DateTime.utc(2026, 12, 8, 17));
      final sending = viewModel.submit();
      viewModel
        ..chooseStaff(_item, juliana.id)
        ..setMode(BookingTimeMode.fitIn);
      await viewModel.submit();
      await sending;
      expect(repository.reschedules, hasLength(1));
      final flow = flowOf(viewModel);
      expect(flow.refusal, const NetworkFailure());
      expect(flow.mode, BookingTimeMode.free);
      expect(flow.staffByItem[_item], _carla);
    });
  });

  test('the situations the database names', () {
    expect(
      rescheduleBlockOf('cancelled_by_establishment'),
      RescheduleBlock.cancelled,
    );
    expect(rescheduleBlockOf('no_show'), RescheduleBlock.closed);
    expect(rescheduleBlockOf('attendance_confirmed'), RescheduleBlock.started);
    expect(rescheduleBlockOf(null), RescheduleBlock.notAllowed);
  });
}
