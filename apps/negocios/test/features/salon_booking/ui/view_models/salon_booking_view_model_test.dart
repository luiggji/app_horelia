import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/use_cases/submit_salon_booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';

import '../../../../helpers/recording_analytics.dart';
import '../../../../helpers/rpc_fixture.dart';
import '../../../clients/fake_clients_repository.dart';
import '../../booking_fixtures.dart';

const _cida = ClientContact(
  id: 'c1',
  name: 'Dona Cida',
  whatsappE164: '+5543988887777',
  hasApp: false,
);

SalonClientRecord _record({bool canBook = true, bool deleted = false}) =>
    SalonClientRecord(
      id: 'c1',
      establishmentId: 'e1',
      zone: EstablishmentTimeZone.saoPaulo,
      name: 'Dona Cida',
      whatsappE164: '+5543988887777',
      hasApp: false,
      accountDeleted: deleted,
      since: DateTime.utc(2026),
      actions: ClientRecordActions(canBook: canBook),
    );

final _done = BookingDone(
  SalonAppointmentMapper.fromJson(
    rpcFixture('book_appointment_by_establishment'),
  )!,
);

/// 7 December 2026, 15:00 in São Paulo (a Monday).
final _now = DateTime.utc(2026, 12, 7, 18);

void main() {
  late FakeSalonBookingRepository repository;
  late FakeClientsRepository clients;
  late RecordingAnalytics analytics;
  var ids = 0;

  setUp(() {
    repository = FakeSalonBookingRepository();
    clients = FakeClientsRepository();
    analytics = RecordingAnalytics();
    ids = 0;
  });

  SalonBookingViewModel build() => SalonBookingViewModel(
    repository,
    clients,
    SubmitSalonBooking(repository),
    establishmentId: 'e1',
    analytics: analytics,
    clock: FixedClock(_now),
    requestIds: () => 'request-${++ids}',
  );

  BookingFlow flowOf(SalonBookingViewModel viewModel) =>
      (viewModel.state as SalonBookingReady).flow;

  /// Opens with Dona Cida and manicure with Carla, on the step of the time.
  Future<SalonBookingViewModel> ready({String? staff}) async {
    clients.recordResult = Success(ClientRecordFound(_record()));
    final viewModel = build();
    await viewModel.open(clientId: 'c1', staffMemberId: staff);
    viewModel
      ..toggleService(manicure)
      ..chooseStaff(0, carla.id)
      ..goTo(BookingStep.time);
    await Future<void>.delayed(Duration.zero);
    return viewModel;
  }

  group('open', () {
    blocTest<SalonBookingViewModel, SalonBookingState>(
      'loading, then the step of the client on today',
      build: build,
      act: (viewModel) => viewModel.open(),
      expect: () => [
        const SalonBookingState.loading(),
        isA<SalonBookingReady>()
            .having((s) => s.flow.step, 'step', BookingStep.client)
            .having((s) => s.flow.date, 'date', const SalonDate(2026, 12, 7))
            .having((s) => s.flow.client, 'client', isNull),
      ],
      verify: (_) => expect(analytics.described, [
        'salon_booking_started {entry: agenda}',
      ]),
    );

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'the catalog fails: the failure, to try again',
      setUp: () => repository.catalogResult = const Failure(NetworkFailure()),
      build: build,
      act: (viewModel) => viewModel.open(),
      expect: () => [
        const SalonBookingState.loading(),
        const SalonBookingState.failure(NetworkFailure()),
      ],
    );

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'no service on the air: empty',
      setUp: () => repository.catalogResult = Success(catalogOf(services: [])),
      build: build,
      act: (viewModel) => viewModel.open(),
      expect: () => [
        const SalonBookingState.loading(),
        const SalonBookingState.empty(),
      ],
    );

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'a client of the link opens on the services, from the record',
      setUp: () => clients.recordResult = Success(ClientRecordFound(_record())),
      build: build,
      act: (viewModel) => viewModel.open(clientId: 'c1'),
      skip: 1,
      expect: () => [
        isA<SalonBookingReady>()
            .having((s) => s.flow.step, 'step', BookingStep.services)
            .having((s) => s.flow.client?.name, 'client', 'Dona Cida'),
      ],
      verify: (_) => expect(analytics.described, [
        'salon_booking_started {entry: record}',
      ]),
    );

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'a merged record of the link opens the new one',
      setUp: () {
        clients.recordById['c0'] = const Success(ClientRecordMerged('c1'));
        clients.recordById['c1'] = Success(ClientRecordFound(_record()));
      },
      build: build,
      act: (viewModel) => viewModel.open(clientId: 'c0'),
      skip: 1,
      expect: () => [
        isA<SalonBookingReady>().having(
          (s) => s.flow.client?.id,
          'client',
          'c1',
        ),
      ],
    );

    for (final (name, result) in [
      ('unknown', const Failure<ClientRecordRead>(NotFoundFailure())),
      (
        'cannot book',
        Success<ClientRecordRead>(ClientRecordFound(_record(canBook: false))),
      ),
      (
        'deleted account',
        Success<ClientRecordRead>(ClientRecordFound(_record(deleted: true))),
      ),
    ]) {
      blocTest<SalonBookingViewModel, SalonBookingState>(
        'a client of the link $name: invalid, with the way out',
        setUp: () => clients.recordResult = result,
        build: build,
        act: (viewModel) => viewModel.open(clientId: 'c1'),
        skip: 1,
        expect: () => [
          const SalonBookingState.invalid(BookingInvalidReason.client),
        ],
      );
    }

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'a professional of the link who is not of the salon: invalid',
      build: build,
      act: (viewModel) => viewModel.open(staffMemberId: 'someone'),
      skip: 1,
      expect: () => [
        const SalonBookingState.invalid(BookingInvalidReason.staff),
      ],
    );

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'a professional who is not of the salon anymore: invalid',
      build: build,
      act: (viewModel) => viewModel.open(staffMemberId: bianca.id),
      skip: 1,
      expect: () => [
        const SalonBookingState.invalid(BookingInvalidReason.staff),
      ],
    );

    blocTest<SalonBookingViewModel, SalonBookingState>(
      'a professional only with herself',
      setUp: () => repository.catalogResult = Success(
        catalogOf(role: MembershipRole.professional, own: juliana.id),
      ),
      build: build,
      act: (viewModel) => viewModel.open(staffMemberId: carla.id),
      skip: 1,
      expect: () => [
        const SalonBookingState.invalid(BookingInvalidReason.staff),
      ],
    );

    test('a professional books with herself, never without one', () async {
      repository.catalogResult = Success(
        catalogOf(role: MembershipRole.professional, own: juliana.id),
      );
      final viewModel = build();
      await viewModel.open();
      viewModel
        ..toggleService(manicure)
        ..chooseStaff(0, null);
      final flow = flowOf(viewModel);
      expect(flow.presetStaffMemberId, juliana.id);
      expect(flow.lines.single.staffMemberId, juliana.id);
    });

    test('a day gone opens today; a day ahead stays', () async {
      final viewModel = build();
      await viewModel.open(date: const SalonDate(2026, 12, 1));
      expect(flowOf(viewModel).date, const SalonDate(2026, 12, 7));
      await viewModel.open(date: const SalonDate(2027, 1, 4));
      expect(flowOf(viewModel).date, const SalonDate(2027, 1, 4));
      expect(flowOf(viewModel).month, 1);
    });
  });

  group('steps and choices', () {
    test('each step needs the ones before', () async {
      final viewModel = build();
      await viewModel.open();
      viewModel.goTo(BookingStep.services);
      expect(flowOf(viewModel).step, BookingStep.client);
      viewModel
        ..chooseClient(_cida)
        ..next();
      expect(flowOf(viewModel).step, BookingStep.services);
      viewModel.next();
      expect(flowOf(viewModel).step, BookingStep.services);
      expect(viewModel.back(), isTrue);
      expect(flowOf(viewModel).step, BookingStep.client);
      expect(viewModel.back(), isFalse);
    });

    test('services: up to five, the option and the add-ons', () async {
      final viewModel = build();
      await viewModel.open();
      viewModel
        ..chooseClient(_cida)
        ..toggleService(coloracao);
      expect(flowOf(viewModel).servicesReady, isFalse);
      viewModel
        ..chooseVariant(0, 'var-medio')
        ..toggleAddon(0, 'add-hidratacao');
      var flow = flowOf(viewModel);
      expect(flow.servicesReady, isTrue);
      expect(flow.duration, const Duration(minutes: 170));
      expect(flow.price, const Money.fromCents(26000));
      // Carla is the only one who does it.
      expect(flow.lines.single.staffMemberId, carla.id);
      viewModel.toggleAddon(0, 'add-hidratacao');
      expect(flowOf(viewModel).lines.single.addonIds, isEmpty);
      viewModel.toggleService(manicure);
      flow = flowOf(viewModel);
      expect(flow.lines, hasLength(2));
      // "Sem preferência" for the owner when more than one does it.
      expect(flow.lines.last.staffMemberId, isNull);
      viewModel.toggleService(coloracao);
      expect(flowOf(viewModel).lines.single.service, manicure);
    });

    test('a sixth service is not added', () async {
      final many = [
        for (var i = 0; i < 6; i++)
          BookableService(
            id: 's$i',
            name: 'S$i',
            category: 'X',
            staff: const [carla],
          ),
      ];
      repository.catalogResult = Success(catalogOf(services: many));
      final viewModel = build();
      await viewModel.open();
      many.forEach(viewModel.toggleService);
      expect(flowOf(viewModel).lines, hasLength(BookingLine.maxLines));
    });

    test('the professional of the link starts each service she does', () async {
      final viewModel = build();
      await viewModel.open(staffMemberId: juliana.id);
      viewModel
        ..toggleService(manicure)
        ..toggleService(coloracao);
      final lines = flowOf(viewModel).lines;
      expect(lines.first.staffMemberId, juliana.id);
      expect(lines.last.staffMemberId, carla.id);
    });

    test('changing the client keeps the rest (rule 14)', () async {
      final viewModel = await ready();
      viewModel
        ..chooseSlot(DateTime.utc(2026, 12, 8, 13))
        ..chooseClient(
          const ClientContact(id: 'c2', name: 'Lívia', hasApp: true),
          isNew: true,
        );
      final flow = flowOf(viewModel);
      expect(flow.client?.id, 'c2');
      expect(flow.newClient, isTrue);
      expect(flow.slot, DateTime.utc(2026, 12, 8, 13));
      expect(flow.lines.single.service, manicure);
    });

    test(
      'changing a service or a professional clears the time (rule 14)',
      () async {
        final viewModel = await ready();
        viewModel
          ..chooseSlot(DateTime.utc(2026, 12, 8, 13))
          ..chooseStaff(0, juliana.id);
        var flow = flowOf(viewModel);
        expect(flow.slot, isNull);
        expect(flow.slots, isNull);
        expect(flow.monthDays, isNull);
        viewModel
          ..goTo(BookingStep.time)
          ..chooseSlot(DateTime.utc(2026, 12, 8, 13))
          ..toggleService(coloracao);
        flow = flowOf(viewModel);
        expect(flow.slot, isNull);
        expect(flow.canOpen(BookingStep.time), isFalse);
      },
    );
  });

  group('the day and the time', () {
    test('opening the step reads the month and the slots of the day', () async {
      final viewModel = await ready();
      final flow = flowOf(viewModel);
      expect(
        repository.calls,
        containsAll(['month:2026-12', 'slots:2026-12-07']),
      );
      expect(flow.monthDays?.levelOf(9), DayLevel.few);
      expect(flow.slots, hasLength(2));
      expect(flow.monthLoading, isFalse);
      expect(flow.slotsLoading, isFalse);
    });

    test('changing the day reads its slots again (rule 14)', () async {
      final viewModel = await ready();
      viewModel.chooseSlot(DateTime.utc(2026, 12, 8, 13));
      repository.calls.clear();
      viewModel.chooseDate(const SalonDate(2026, 12, 9));
      expect(flowOf(viewModel).slot, isNull);
      await Future<void>.delayed(Duration.zero);
      expect(repository.calls, ['slots:2026-12-09']);
      viewModel.chooseDate(const SalonDate(2027, 1, 5));
      await Future<void>.delayed(Duration.zero);
      expect(repository.calls, contains('month:2027-1'));
    });

    test('a day gone is not chosen; a month gone is not shown', () async {
      final viewModel = await ready();
      viewModel.chooseDate(const SalonDate(2026, 12, 1));
      expect(flowOf(viewModel).date, const SalonDate(2026, 12, 7));
      viewModel.showMonth(2026, 11);
      expect(flowOf(viewModel).month, 12);
      viewModel.showMonth(2026, 13);
      expect(flowOf(viewModel).year, 2027);
      expect(flowOf(viewModel).month, 1);
    });

    test('the failures of the month and the slots, to try again', () async {
      repository
        ..monthResult = const Failure(NetworkFailure())
        ..slotsResult = const Failure(NetworkFailure());
      final viewModel = await ready();
      var flow = flowOf(viewModel);
      expect(flow.monthFailure, const NetworkFailure());
      expect(flow.slotsFailure, const NetworkFailure());
      repository
        ..monthResult = null
        ..slotsResult = Success([DateTime.utc(2026, 12, 7, 19)]);
      viewModel.retryTime();
      await Future<void>.delayed(Duration.zero);
      flow = flowOf(viewModel);
      expect(flow.monthFailure, isNull);
      expect(flow.slots, [DateTime.utc(2026, 12, 7, 19)]);
    });

    test('a fit-in needs the day and the hour', () async {
      final viewModel = await ready();
      viewModel.setMode(BookingTimeMode.fitIn);
      expect(flowOf(viewModel).timeReady, isFalse);
      viewModel.setFitInTime(const FitInTime(8, 30));
      expect(flowOf(viewModel).timeReady, isTrue);
      expect(flowOf(viewModel).canReview, isTrue);
    });
  });

  group('submit', () {
    Future<SalonBookingViewModel> review({bool fitIn = false}) async {
      final viewModel = await ready();
      if (fitIn) {
        viewModel
          ..setMode(BookingTimeMode.fitIn)
          ..setFitInTime(const FitInTime(8, 30));
      } else {
        viewModel.chooseSlot(DateTime.utc(2026, 12, 8, 13));
      }
      viewModel
        ..goTo(BookingStep.review)
        ..setStaffNote('Prefere a janela.');
      return viewModel;
    }

    test('booked: done, with the event', () async {
      repository.submitResults.add(Success(_done));
      final viewModel = await review();
      await viewModel.submit();
      expect(viewModel.state, SalonBookingState.done(_done.appointment));
      final sent = repository.submissions.single;
      expect(sent.startsAt, DateTime.utc(2026, 12, 8, 13));
      expect(sent.staffNote, 'Prefere a janela.');
      expect(sent.requestId, 'request-1');
      expect(sent.lines.single.staffMemberId, carla.id);
      expect(
        analytics.described.last,
        'salon_booking_done {fit_in: false, new_client: false, '
        'duration_ms: 0}',
      );
    });

    test(
      'while it sends everything waits and a second tap does nothing',
      () async {
        repository.submitResults.add(Success(_done));
        final viewModel = await review();
        final first = viewModel.submit();
        expect(flowOf(viewModel).submitting, isTrue);
        viewModel
          ..setStaffNote('outro')
          ..chooseStaff(0, juliana.id)
          ..goTo(BookingStep.client);
        expect(viewModel.back(), isFalse);
        expect(flowOf(viewModel).staffNote, 'Prefere a janela.');
        expect(flowOf(viewModel).step, BookingStep.review);
        await viewModel.submit();
        await first;
        expect(repository.submissions, hasLength(1));
      },
    );

    test('a refusal keeps every choice and the note (rule 13)', () async {
      repository.submitResults.add(
        const Failure(ConflictFailure(code: ConflictCodes.clientOverlap)),
      );
      final viewModel = await review();
      await viewModel.submit();
      final flow = flowOf(viewModel);
      expect(flow.refusal, const ConflictFailure(code: 'client_overlap'));
      expect(flow.submitting, isFalse);
      expect(flow.staffNote, 'Prefere a janela.');
      expect(flow.slot, DateTime.utc(2026, 12, 8, 13));
      expect(flow.requestId, isNull);
      expect(
        analytics.described.last,
        'salon_booking_refused {code: client_overlap}',
      );
    });

    test('the connection fails: the same request id next time', () async {
      repository.submitResults
        ..add(const Failure(NetworkFailure()))
        ..add(Success(_done));
      final viewModel = await review();
      await viewModel.submit();
      expect(flowOf(viewModel).refusal, const NetworkFailure());
      await viewModel.submit();
      expect(repository.submissions.map((s) => s.requestId), [
        'request-1',
        'request-1',
      ]);
    });

    test('slot_unavailable: the three nearest and the slots again', () async {
      repository.submitResults.add(
        const Failure(ConflictFailure(code: ConflictCodes.slotUnavailable)),
      );
      final viewModel = await review();
      repository.calls.clear();
      await viewModel.submit();
      await Future<void>.delayed(Duration.zero);
      final flow = flowOf(viewModel);
      expect(flow.nearest, [DateTime.utc(2026, 12, 8, 16)]);
      expect(flow.slot, isNull);
      expect(repository.calls, containsAll(['nearest', 'slots:2026-12-07']));
      viewModel.chooseSlot(DateTime.utc(2026, 12, 8, 16));
      expect(flowOf(viewModel).nearest, isEmpty);
    });

    test(
      'outside the hours: the question, then the same id confirmed',
      () async {
        repository.submitResults
          ..add(
            const Success(
              BookingNeedsConfirmation([
                OutsideHoursStaff(staffMemberId: 'staff-carla', name: 'Carla'),
              ]),
            ),
          )
          ..add(Success(_done));
        final viewModel = await review(fitIn: true);
        await viewModel.submit();
        expect(flowOf(viewModel).confirmation?.staff.single.name, 'Carla');
        await viewModel.confirm();
        expect(viewModel.state, isA<SalonBookingDone>());
        final [first, second] = repository.submissions;
        expect(first.fitIn!.confirmOutsideHours, isFalse);
        expect(second.fitIn!.confirmOutsideHours, isTrue);
        expect(second.requestId, first.requestId);
        expect(
          analytics.described.last,
          startsWith('salon_booking_done {fit_in: true'),
        );
      },
    );

    test('"Voltar e mudar" closes the question; confirm without one does '
        'nothing', () async {
      repository.submitResults.add(const Success(BookingNeedsConfirmation([])));
      final viewModel = await review(fitIn: true);
      await viewModel.submit();
      viewModel.dismissConfirmation();
      expect(flowOf(viewModel).confirmation, isNull);
      await viewModel.confirm();
      expect(repository.submissions, hasLength(1));
    });

    test('agenda_conflict: what is in the way', () async {
      repository.submitResults.add(
        Success(
          BookingConflict([
            AgendaConflictItem(
              startsAt: DateTime.utc(2026, 12, 8, 13),
              endsAt: DateTime.utc(2026, 12, 8, 14),
              kind: 'appointment',
            ),
          ]),
        ),
      );
      final viewModel = await review(fitIn: true);
      await viewModel.submit();
      expect(flowOf(viewModel).conflict, hasLength(1));
      viewModel.setFitInTime(const FitInTime(9, 0));
      expect(flowOf(viewModel).conflict, isEmpty);
    });

    test('a note too long is not sent', () async {
      final viewModel = await review();
      viewModel.setStaffNote('a' * 301);
      await viewModel.submit();
      expect(repository.submissions, isEmpty);
      expect(flowOf(viewModel).canSubmit, isFalse);
    });
  });
}
