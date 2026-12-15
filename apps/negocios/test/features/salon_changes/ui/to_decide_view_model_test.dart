import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/to_decide_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_count_view_model.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_state.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/to_decide_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../to_decide_fixtures.dart';

class _MockRepository extends Mock implements ToDecideRepository;

class _MockAgenda extends Mock implements SalonAgendaRepository;

final _empty = FlaggedAppointments(zone: EstablishmentTimeZone.saoPaulo);

const _resolved = ConflictFailure(
  code: SalonConflictCodes.invalidAppointmentStatus,
);

void main() {
  late _MockRepository repository;
  late _MockAgenda agenda;
  late RecordingAnalytics analytics;

  setUp(() {
    repository = _MockRepository();
    agenda = _MockAgenda();
    analytics = RecordingAnalytics();
  });

  ToDecideViewModel build() => ToDecideViewModel(
    repository,
    agenda,
    establishmentId: 'e',
    analytics: analytics,
  );

  void list(Result<FlaggedAppointments> result) =>
      when(() => repository.listFlagged('e')).thenAnswer((_) async => result);

  group('reading', () {
    blocTest<ToDecideViewModel, ToDecideState>(
      'loading, then the list',
      setUp: () => list(Success(toDecideList)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ToDecideState.loading(),
        ToDecideState.success(toDecideList),
      ],
      verify: (viewModel) => expect(viewModel.total, 4),
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'nothing to decide: empty',
      setUp: () => list(Success(_empty)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ToDecideState.loading(),
        ToDecideState.empty(_empty),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a failure, offline told apart; "Tentar de novo" reads again',
      setUp: () => list(const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        expect((viewModel.state as ToDecideFailure).offline, isTrue);
        list(Success(toDecideList));
        await viewModel.retry();
      },
      expect: () => [
        const ToDecideState.loading(),
        const ToDecideState.failure(NetworkFailure()),
        const ToDecideState.loading(),
        ToDecideState.success(toDecideList),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'another role or salon: the refusal, never an empty list',
      setUp: () => list(const Failure(PermissionFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ToDecideState.loading(),
        const ToDecideState.failure(PermissionFailure()),
      ],
      verify: (viewModel) => expect(viewModel.total, isNull),
    );
  });

  group('the filter', () {
    blocTest<ToDecideViewModel, ToDecideState>(
      'shows one mark, then all again',
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) => viewModel
        ..select(AppointmentFlag.outsideSchedule)
        ..select(null),
      expect: () => [
        ToDecideState.success(
          toDecideList,
          filter: AppointmentFlag.outsideSchedule,
        ),
        ToDecideState.success(toDecideList),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a mark no time carries falls back to all',
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) => viewModel.select(AppointmentFlag.lateCancel),
      // The same state as before: nothing new is emitted.
      expect: () => <ToDecideState>[],
      verify: (viewModel) =>
          expect(viewModel.state, ToDecideState.success(toDecideList)),
    );

    test('the numbers of the filter', () {
      expect(toDecideList.countOf(AppointmentFlag.staffInactive), 2);
      expect(toDecideList.countOf(AppointmentFlag.outsideSchedule), 1);
      expect(
        toDecideList.withFlag(AppointmentFlag.staffServiceRemoved).single,
        toDecideList.appointments.last,
      );
      expect(toDecideList.withFlag(null), hasLength(4));
    });
  });

  group('"Manter"', () {
    blocTest<ToDecideViewModel, ToDecideState>(
      'locks, then takes the time off the list, keeping the filter',
      setUp: () =>
          when(() => repository.keep('a1'))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => ToDecideState.success(
        toDecideList,
        filter: AppointmentFlag.staffInactive,
      ),
      act: (viewModel) => viewModel.keep('a1'),
      expect: () => [
        ToDecideState.success(
          toDecideList,
          filter: AppointmentFlag.staffInactive,
          busyId: 'a1',
          action: ToDecideAction.keeping,
        ),
        ToDecideState.success(
          toDecideList.without('a1'),
          filter: AppointmentFlag.staffInactive,
          outcome: ToDecideOutcome.kept,
        ),
      ],
      verify: (_) => verify(() => repository.keep('a1')).called(1),
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'the last one kept: "Nada para decidir"',
      setUp: () =>
          when(() => repository.keep('a1'))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => ToDecideState.success(
        FlaggedAppointments(
          zone: EstablishmentTimeZone.saoPaulo,
          appointments: [toDecideList.appointments.first],
        ),
      ),
      act: (viewModel) => viewModel.keep('a1'),
      skip: 1,
      expect: () => [
        ToDecideState.empty(_empty, outcome: ToDecideOutcome.kept),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a double tap keeps once (rule 13)',
      setUp: () {
        final answer = Completer<Result<void>>();
        when(() => repository.keep(any())).thenAnswer((_) => answer.future);
        addTearDown(() => answer.complete(const Success(null)));
      },
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) {
        unawaited(viewModel.keep('a1'));
        unawaited(viewModel.keep('a1'));
        unawaited(viewModel.keep('a2'));
        unawaited(viewModel.cancel('a2', 'motivo'));
        viewModel.select(AppointmentFlag.outsideSchedule);
        expect(viewModel.busy, isTrue);
      },
      expect: () => [
        ToDecideState.success(
          toDecideList,
          busyId: 'a1',
          action: ToDecideAction.keeping,
        ),
      ],
      verify: (_) {
        verify(() => repository.keep('a1')).called(1);
        verifyNever(() => repository.keep('a2'));
        verifyNever(() => agenda.cancelBySalon(any(), any()));
      },
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a failure keeps the list, with why',
      setUp: () =>
          when(() => repository.keep('a1'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) => viewModel.keep('a1'),
      skip: 1,
      expect: () => [
        ToDecideState.success(toDecideList, failure: const NetworkFailure()),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'resolved by someone else: the list is read again, with the notice',
      setUp: () {
        when(() => repository.keep('a1'))
            .thenAnswer((_) async => const Failure(_resolved));
        list(Success(toDecideList.without('a1')));
      },
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) => viewModel.keep('a1'),
      skip: 1,
      expect: () => [
        ToDecideState.success(
          toDecideList.without('a1'),
          outcome: ToDecideOutcome.resolvedElsewhere,
        ),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a closed salon refuses; nothing changes',
      setUp: () => when(() => repository.keep('a1')).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: ConflictCodes.establishmentClosed),
        ),
      ),
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) => viewModel.keep('a1'),
      skip: 1,
      expect: () => [
        ToDecideState.success(
          toDecideList,
          failure: const ConflictFailure(
            code: ConflictCodes.establishmentClosed,
          ),
        ),
      ],
    );
  });

  group('"Cancelar com aviso"', () {
    blocTest<ToDecideViewModel, ToDecideState>(
      'cancelling, then the time leaves the list; the reason is clean',
      setUp: () =>
          when(() => agenda.cancelBySalon('a3', 'O serviço foi pausado.'))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) async {
        expect(
          await viewModel.cancel('a3', '  O serviço foi pausado.  '),
          isNull,
        );
      },
      expect: () => [
        ToDecideState.success(
          toDecideList,
          busyId: 'a3',
          action: ToDecideAction.cancelling,
        ),
        ToDecideState.success(
          toDecideList.without('a3'),
          outcome: ToDecideOutcome.cancelled,
        ),
      ],
      verify: (_) =>
          expect(analytics.described, ['appointment_cancelled_by_salon {}']),
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'no reason, or too long: refused before sending',
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) async {
        expect(
          await viewModel.cancel('a3', '   '),
          const ConflictFailure(code: SalonConflictCodes.reasonRequired),
        );
        expect(
          await viewModel.cancel('a3', 'x' * 301),
          const ConflictFailure(code: SalonConflictCodes.reasonTooLong),
        );
      },
      expect: () => <ToDecideState>[],
      verify: (_) => verifyNever(() => agenda.cancelBySalon(any(), any())),
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a failure answers why and keeps the list (the sheet shows it)',
      setUp: () =>
          when(() => agenda.cancelBySalon(any(), any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) async {
        expect(await viewModel.cancel('a3', 'motivo'), const NetworkFailure());
      },
      skip: 1,
      expect: () => [ToDecideState.success(toDecideList)],
      verify: (_) => expect(analytics.described, [
        'appointment_cancel_failed {failure: network}',
      ]),
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'resolved by someone else: no failure, the list is read again',
      setUp: () {
        when(() => agenda.cancelBySalon(any(), any()))
            .thenAnswer((_) async => const Failure(_resolved));
        list(Success(_empty));
      },
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) async {
        expect(await viewModel.cancel('a3', 'motivo'), isNull);
      },
      skip: 1,
      expect: () => [
        ToDecideState.empty(_empty, outcome: ToDecideOutcome.resolvedElsewhere),
      ],
    );

    blocTest<ToDecideViewModel, ToDecideState>(
      'a time not on the list is not sent',
      build: build,
      seed: () => ToDecideState.success(toDecideList),
      act: (viewModel) async {
        expect(
          await viewModel.cancel('zz', 'motivo'),
          const UnexpectedFailure(),
        );
        await viewModel.keep('zz');
      },
      expect: () => <ToDecideState>[],
    );
  });

  group('the counter of the menu', () {
    test('the total, or null when it cannot be read', () async {
      list(Success(toDecideList));
      final counter = ToDecideCountViewModel(repository, establishmentId: 'e');
      addTearDown(counter.close);
      await counter.load();
      expect(counter.state, 4);
      list(const Failure(NetworkFailure()));
      final failing = ToDecideCountViewModel(repository, establishmentId: 'e');
      addTearDown(failing.close);
      await failing.load();
      expect(failing.state, isNull);
    });
  });
}
