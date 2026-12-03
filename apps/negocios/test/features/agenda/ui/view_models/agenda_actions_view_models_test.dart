import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/agenda_preferences_repository.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/block_time_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/cancel_by_salon_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/legend_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/release_block_view_model.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/salon_appointment_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/agenda_fixtures.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

class _MockPreferences extends Mock implements AgendaPreferencesRepository;

void main() {
  late _MockRepository repository;
  late StreamController<void> signals;
  final appointment = SalonAppointmentMapper.fromJson(appointmentJson())!;
  final cancelled = SalonAppointmentMapper.fromJson(
    appointmentJson(status: 'cancelled_by_establishment', actions: const {}),
  )!;

  setUpAll(() {
    registerFallbackValue(CloseOutcome.completed);
    registerFallbackValue(DateTime.utc(2026));
  });

  setUp(() {
    repository = _MockRepository();
    signals = StreamController<void>.broadcast();
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => signals.stream);
  });
  tearDown(() => signals.close());

  group('SalonAppointmentViewModel', () {
    const owner = AgendaViewer(role: MembershipRole.owner);
    const manager = AgendaViewer(role: MembershipRole.manager);
    const professional = AgendaViewer(
      role: MembershipRole.professional,
      staffMemberId: 'staff-ana',
    );

    SalonAppointmentViewModel build() => SalonAppointmentViewModel(
      repository,
      establishmentId: salonId,
      appointmentId: apptId,
    );

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'reads the detail',
      setUp: () =>
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => Success(appointment)),
      build: build,
      act: (vm) => vm.load(),
      expect: () => [
        const SalonAppointmentState.loading(),
        SalonAppointmentState.success(appointment: appointment),
      ],
    );

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'another salon, not found or out of reach is "não encontrado"',
      setUp: () {
        var call = 0;
        final other = SalonAppointmentMapper.fromJson(
          appointmentJson(establishmentId: 'other-salon'),
        )!;
        when(() => repository.appointment(apptId)).thenAnswer(
          (_) async => switch (call++) {
            0 => Success(other),
            1 => const Failure(NotFoundFailure()),
            _ => const Failure(PermissionFailure()),
          },
        );
      },
      build: build,
      act: (vm) async {
        await vm.load();
        await vm.load();
        await vm.load();
      },
      expect: () => const [
        SalonAppointmentState.loading(),
        SalonAppointmentState.notFound(),
        SalonAppointmentState.loading(),
        SalonAppointmentState.notFound(),
        SalonAppointmentState.loading(),
        SalonAppointmentState.notFound(),
      ],
    );

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'a failure to open shows, with retry',
      setUp: () =>
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (vm) => vm.load(),
      expect: () => const [
        SalonAppointmentState.loading(),
        SalonAppointmentState.failure(NetworkFailure()),
      ],
    );

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'someone else of the salon acting first reloads the detail',
      setUp: () {
        var call = 0;
        when(() => repository.appointment(apptId)).thenAnswer(
          (_) async => Success(call++ == 0 ? appointment : cancelled),
        );
      },
      build: build,
      act: (vm) async {
        await vm.load(viewer: owner);
        signals.add(null);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const SalonAppointmentState.loading(),
        SalonAppointmentState.success(appointment: appointment),
        SalonAppointmentState.success(appointment: cancelled),
      ],
    );

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'shows a fresh reading from a refused cancellation without fetching '
      'again; one of another salon is ignored',
      setUp: () =>
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => Success(appointment)),
      build: build,
      act: (vm) async {
        await vm.load();
        vm
          ..show(cancelled)
          ..show(
            SalonAppointmentMapper.fromJson(
              appointmentJson(establishmentId: 'other-salon'),
            )!,
          );
      },
      expect: () => [
        const SalonAppointmentState.loading(),
        SalonAppointmentState.success(appointment: appointment),
        SalonAppointmentState.success(appointment: cancelled),
      ],
      verify: (_) => verify(() => repository.appointment(apptId)).called(1),
    );

    group('the agenda topic it follows', () {
      setUp(
        () =>
            when(() => repository.appointment(apptId))
                .thenAnswer((_) async => Success(appointment)),
      );

      test('dona and gerência follow the whole salon', () async {
        for (final viewer in [owner, manager]) {
          final vm = build();
          await vm.load(viewer: viewer);
          await vm.close();
        }
        verify(() => repository.watchChanges(salonId)).called(2);
      });

      test('a professional follows only her own agenda', () async {
        final vm = build();
        await vm.load(viewer: professional);
        verify(
          () => repository.watchChanges(salonId, staffMemberId: 'staff-ana'),
        ).called(1);
        verifyNever(() => repository.watchChanges(salonId));
        await vm.close();
      });

      test('a professional without her record follows nothing', () async {
        final vm = build();
        await vm.load(
          viewer: const AgendaViewer(role: MembershipRole.professional),
        );
        verifyNever(
          () => repository.watchChanges(
            any(),
            staffMemberId: any(named: 'staffMemberId'),
          ),
        );
        await vm.close();
      });

      test('nothing is followed until the viewer is known', () async {
        final vm = build();
        await vm.load();
        verifyNever(
          () => repository.watchChanges(
            any(),
            staffMemberId: any(named: 'staffMemberId'),
          ),
        );
        vm.follow(professional);
        verify(
          () => repository.watchChanges(salonId, staffMemberId: 'staff-ana'),
        ).called(1);
        await vm.close();
      });

      test('the same viewer again does not subscribe twice', () async {
        final vm = build();
        await vm.load(viewer: professional);
        vm
          ..follow(professional)
          ..follow(professional);
        await vm.load(viewer: professional);
        verify(
          () => repository.watchChanges(
            any(),
            staffMemberId: any(named: 'staffMemberId'),
          ),
        ).called(1);
        expect(signals.hasListener, isTrue);
        await vm.close();
        expect(signals.hasListener, isFalse);
      });

      blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
        'a signal of her own topic reloads the detail of a professional',
        setUp: () {
          var call = 0;
          when(() => repository.appointment(apptId)).thenAnswer(
            (_) async => Success(call++ == 0 ? appointment : cancelled),
          );
        },
        build: build,
        act: (vm) async {
          await vm.load(viewer: professional);
          signals.add(null);
          await Future<void>.delayed(Duration.zero);
        },
        expect: () => [
          const SalonAppointmentState.loading(),
          SalonAppointmentState.success(appointment: appointment),
          SalonAppointmentState.success(appointment: cancelled),
        ],
      );
    });

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'closes once, then reads the detail again',
      setUp: () {
        when(() => repository.appointment(apptId))
            .thenAnswer((_) async => Success(appointment));
        when(() => repository.close(apptId, any()))
            .thenAnswer((_) async => const Success(null));
      },
      build: build,
      seed: () => SalonAppointmentState.success(appointment: appointment),
      act: (vm) async {
        final results = await Future.wait([
          vm.finish(CloseOutcome.noShow),
          vm.finish(CloseOutcome.noShow),
        ]);
        expect(results, [true, false]);
      },
      expect: () => [
        SalonAppointmentState.success(
          appointment: appointment,
          closing: CloseOutcome.noShow,
        ),
        SalonAppointmentState.success(appointment: appointment),
      ],
      verify: (_) =>
          verify(() => repository.close(apptId, CloseOutcome.noShow)).called(1),
    );

    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'a refusal to close stays on the panel with the reason',
      setUp: () => when(() => repository.close(apptId, any())).thenAnswer(
        (_) async => const Failure(ConflictFailure(code: 'no_show_too_early')),
      ),
      build: build,
      seed: () => SalonAppointmentState.success(appointment: appointment),
      act: (vm) => vm.finish(CloseOutcome.noShow),
      expect: () => [
        SalonAppointmentState.success(
          appointment: appointment,
          closing: CloseOutcome.noShow,
        ),
        SalonAppointmentState.success(
          appointment: appointment,
          closeFailure: const ConflictFailure(code: 'no_show_too_early'),
        ),
      ],
    );
    blocTest<SalonAppointmentViewModel, SalonAppointmentState>(
      'someone of the salon acting first while it closes: the signal waits '
      'for the answer, the refusal says why, and the next signal reads the '
      'detail again (T142)',
      setUp: () {
        var call = 0;
        when(() => repository.appointment(apptId)).thenAnswer(
          (_) async => Success(call++ == 0 ? appointment : cancelled),
        );
      },
      build: build,
      act: (vm) async {
        final answer = Completer<Result<void>>();
        when(() => repository.close(apptId, any()))
            .thenAnswer((_) => answer.future);
        await vm.load(viewer: professional);
        final closing = vm.finish(CloseOutcome.completed);
        signals.add(null);
        await Future<void>.delayed(Duration.zero);
        answer.complete(
          const Failure(
            ConflictFailure(code: SalonConflictCodes.invalidAppointmentStatus),
          ),
        );
        expect(await closing, isFalse);
        signals.add(null);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const SalonAppointmentState.loading(),
        SalonAppointmentState.success(appointment: appointment),
        SalonAppointmentState.success(
          appointment: appointment,
          closing: CloseOutcome.completed,
        ),
        SalonAppointmentState.success(
          appointment: appointment,
          closeFailure: const ConflictFailure(
            code: SalonConflictCodes.invalidAppointmentStatus,
          ),
        ),
        SalonAppointmentState.success(appointment: cancelled),
      ],
      verify: (_) => verify(() => repository.appointment(apptId)).called(2),
    );
  });

  group('CancelBySalonViewModel', () {
    CancelBySalonViewModel build() =>
        CancelBySalonViewModel(repository, appointmentId: apptId);

    blocTest<CancelBySalonViewModel, CancelBySalonState>(
      'the reason is required',
      build: build,
      act: (vm) => vm.submit(),
      expect: () => const [
        CancelBySalonState.editing(
          failure: ConflictFailure(code: SalonConflictCodes.reasonRequired),
        ),
      ],
      verify: (_) => verifyNever(() => repository.cancelBySalon(any(), any())),
    );

    blocTest<CancelBySalonViewModel, CancelBySalonState>(
      'sends once and keeps the reason after a failure (rule 13)',
      setUp: () =>
          when(() => repository.cancelBySalon(apptId, 'Saiu cedo'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (vm) async {
        vm.edit('Saiu cedo ');
        await Future.wait([vm.submit(), vm.submit()]);
        expect(vm.reason, 'Saiu cedo ');
      },
      expect: () => const [
        CancelBySalonState.editing(reason: 'Saiu cedo '),
        CancelBySalonState.sending(reason: 'Saiu cedo '),
        CancelBySalonState.editing(
          reason: 'Saiu cedo ',
          failure: NetworkFailure(),
        ),
      ],
      verify: (_) =>
          verify(() => repository.cancelBySalon(apptId, 'Saiu cedo')).called(1),
    );

    group('refused with invalid_appointment_status, the appointment is read '
        'again to tell why (T142)', () {
      const refused = Failure<void>(
        ConflictFailure(code: SalonConflictCodes.invalidAppointmentStatus),
      );
      const failure = ConflictFailure(
        code: SalonConflictCodes.invalidAppointmentStatus,
      );
      final started = SalonAppointmentMapper.fromJson(
        appointmentJson(
          actions: const {
            'can_cancel': false,
            'can_complete': true,
            'can_mark_no_show': true,
            'can_correct': false,
          },
        ),
      )!;

      blocTest<CancelBySalonViewModel, CancelBySalonState>(
        'cancelled meanwhile: already cancelled, with the fresh reading; '
        'the reason stays and a double tap sends once',
        setUp: () {
          when(() => repository.cancelBySalon(apptId, 'Saiu cedo'))
              .thenAnswer((_) async => refused);
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => Success(cancelled));
        },
        build: build,
        act: (vm) async {
          vm.edit('Saiu cedo');
          await Future.wait([vm.submit(), vm.submit()]);
          expect(vm.reason, 'Saiu cedo');
        },
        expect: () => [
          const CancelBySalonState.editing(reason: 'Saiu cedo'),
          const CancelBySalonState.sending(reason: 'Saiu cedo'),
          CancelBySalonState.editing(
            reason: 'Saiu cedo',
            failure: failure,
            refusal: CancelRefusal.cancelledBySalon,
            current: cancelled,
          ),
        ],
        verify: (_) {
          verify(() => repository.cancelBySalon(apptId, 'Saiu cedo')).called(1);
          verify(() => repository.appointment(apptId)).called(1);
        },
      );

      // Each status someone else left it in has its own refusal (T150).
      for (final (status, refusal) in [
        ('cancelled_by_client', CancelRefusal.cancelledByClient),
        ('completed', CancelRefusal.completed),
        ('no_show', CancelRefusal.noShow),
      ]) {
        final current = SalonAppointmentMapper.fromJson(
          appointmentJson(status: status, actions: const {}),
        )!;
        blocTest<CancelBySalonViewModel, CancelBySalonState>(
          '$status meanwhile: ${refusal.name}, with the fresh reading',
          setUp: () {
            when(() => repository.cancelBySalon(apptId, 'Saiu cedo'))
                .thenAnswer((_) async => refused);
            when(() => repository.appointment(apptId))
                .thenAnswer((_) async => Success(current));
          },
          build: build,
          act: (vm) async {
            vm.edit('Saiu cedo');
            await vm.submit();
          },
          skip: 2,
          expect: () => [
            CancelBySalonState.editing(
              reason: 'Saiu cedo',
              failure: failure,
              refusal: refusal,
              current: current,
            ),
          ],
          verify: (_) => expect(refusal.leavesTheSheet, isTrue),
        );
      }

      blocTest<CancelBySalonViewModel, CancelBySalonState>(
        'started meanwhile: already started, with the fresh reading; the '
        'reason stays',
        setUp: () {
          when(() => repository.cancelBySalon(apptId, 'Saiu cedo'))
              .thenAnswer((_) async => refused);
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => Success(started));
        },
        build: build,
        act: (vm) async {
          vm.edit('Saiu cedo');
          await vm.submit();
          expect(vm.reason, 'Saiu cedo');
          expect(vm.canSend, isTrue);
        },
        expect: () => [
          const CancelBySalonState.editing(reason: 'Saiu cedo'),
          const CancelBySalonState.sending(reason: 'Saiu cedo'),
          CancelBySalonState.editing(
            reason: 'Saiu cedo',
            failure: failure,
            refusal: CancelRefusal.alreadyStarted,
            current: started,
          ),
        ],
      );

      blocTest<CancelBySalonViewModel, CancelBySalonState>(
        'the reading fails: the refusal alone, as before, with the reason',
        setUp: () {
          when(() => repository.cancelBySalon(apptId, 'Saiu cedo'))
              .thenAnswer((_) async => refused);
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => const Failure(NetworkFailure()));
        },
        build: build,
        act: (vm) async {
          vm.edit('Saiu cedo');
          await vm.submit();
          expect(vm.canSend, isTrue);
        },
        expect: () => const [
          CancelBySalonState.editing(reason: 'Saiu cedo'),
          CancelBySalonState.sending(reason: 'Saiu cedo'),
          CancelBySalonState.editing(reason: 'Saiu cedo', failure: failure),
        ],
      );

      blocTest<CancelBySalonViewModel, CancelBySalonState>(
        'other refusals are not read again',
        setUp: () => when(() => repository.cancelBySalon(apptId, 'Saiu cedo'))
            .thenAnswer(
              (_) async => const Failure(
                ConflictFailure(code: SalonConflictCodes.reasonTooLong),
              ),
            ),
        build: build,
        act: (vm) async {
          vm.edit('Saiu cedo');
          await vm.submit();
        },
        skip: 2,
        expect: () => const [
          CancelBySalonState.editing(
            reason: 'Saiu cedo',
            failure: ConflictFailure(code: SalonConflictCodes.reasonTooLong),
          ),
        ],
        verify: (_) => verifyNever(() => repository.appointment(any())),
      );
    });

    blocTest<CancelBySalonViewModel, CancelBySalonState>(
      'too long a reason is not sent; a good one finishes',
      setUp: () =>
          when(() => repository.cancelBySalon(apptId, 'Ok'))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      act: (vm) async {
        vm.edit('x' * 301);
        expect(vm.canSend, isFalse);
        await vm.submit();
        vm.edit('Ok');
        await vm.submit();
        vm.edit('ignored');
        expect(vm.reason, '');
      },
      expect: () => [
        CancelBySalonState.editing(reason: 'x' * 301),
        const CancelBySalonState.editing(reason: 'Ok'),
        const CancelBySalonState.sending(reason: 'Ok'),
        const CancelBySalonState.done(),
      ],
    );
  });

  group('BlockTimeViewModel', () {
    const form = BlockForm(
      staffMemberId: ana,
      date: SalonDate(2026, 11, 28),
      startMinute: 15 * 60,
      endMinute: 16 * 60,
    );

    BlockTimeViewModel build({BlockForm initial = form}) => BlockTimeViewModel(
      repository,
      establishmentId: salonId,
      zone: EstablishmentTimeZone.saoPaulo,
      initial: initial,
    );

    void answer(Result<BlockOutcome> result) => when(
      () => repository.blockTime(
        establishmentId: any(named: 'establishmentId'),
        staffMemberId: any(named: 'staffMemberId'),
        startsAt: any(named: 'startsAt'),
        endsAt: any(named: 'endsAt'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => result);

    blocTest<BlockTimeViewModel, BlockTimeState>(
      'sends the wall times of the salon in UTC, once',
      setUp: () => answer(const Success(BlockCreated('b1'))),
      build: build,
      act: (vm) async {
        vm.edit((form) => form.copyWith(note: ' Curso '));
        await Future.wait([vm.submit(), vm.submit()]);
      },
      expect: () => [
        BlockTimeState.editing(form: form.copyWith(note: ' Curso ')),
        BlockTimeState.sending(form: form.copyWith(note: ' Curso ')),
        const BlockTimeState.done(),
      ],
      verify: (_) => verify(
        () => repository.blockTime(
          establishmentId: salonId,
          staffMemberId: ana,
          startsAt: DateTime.utc(2026, 11, 28, 18),
          endsAt: DateTime.utc(2026, 11, 28, 19),
          note: 'Curso',
        ),
      ).called(1),
    );

    // Midnight in the salon zone is already the next day in UTC (T149).
    for (final (name, start, end, startsAt, endsAt) in [
      (
        'the last hour of the day ends at midnight of the salon',
        23 * 60,
        24 * 60,
        DateTime.utc(2026, 11, 29, 2),
        DateTime.utc(2026, 11, 29, 3),
      ),
      (
        'the first hour of the day starts at midnight of the salon',
        0,
        60,
        DateTime.utc(2026, 11, 28, 3),
        DateTime.utc(2026, 11, 28, 4),
      ),
    ]) {
      blocTest<BlockTimeViewModel, BlockTimeState>(
        '$name, sent in UTC',
        setUp: () => answer(const Success(BlockCreated('b1'))),
        build: () => build(
          initial: form.copyWith(startMinute: start, endMinute: end),
        ),
        act: (vm) => vm.submit(),
        skip: 1,
        expect: () => [const BlockTimeState.done()],
        verify: (_) => verify(
          () => repository.blockTime(
            establishmentId: salonId,
            staffMemberId: ana,
            startsAt: startsAt,
            endsAt: endsAt,
          ),
        ).called(1),
      );
    }

    final item = AgendaConflictItem(
      startsAt: DateTime.utc(2026, 11, 28, 18),
      endsAt: DateTime.utc(2026, 11, 28, 18, 45),
      kind: 'appointment',
      clientName: 'Maria Souza',
    );

    blocTest<BlockTimeViewModel, BlockTimeState>(
      'a conflict shows the list and keeps the form; changing it clears it',
      setUp: () => answer(Success(BlockConflict([item]))),
      build: build,
      act: (vm) async {
        await vm.submit();
        vm.edit(
          (form) => form.copyWith(startMinute: 17 * 60, endMinute: 18 * 60),
        );
      },
      expect: () => [
        const BlockTimeState.sending(form: form),
        BlockTimeState.editing(form: form, conflicts: [item]),
        BlockTimeState.editing(
          form: form.copyWith(startMinute: 17 * 60, endMinute: 18 * 60),
        ),
      ],
    );

    blocTest<BlockTimeViewModel, BlockTimeState>(
      'another refusal keeps the form with the reason',
      setUp: () =>
          answer(const Failure(ConflictFailure(code: 'block_in_past'))),
      build: build,
      act: (vm) => vm.submit(),
      expect: () => const [
        BlockTimeState.sending(form: form),
        BlockTimeState.editing(
          form: form,
          failure: ConflictFailure(code: 'block_in_past'),
        ),
      ],
    );

    blocTest<BlockTimeViewModel, BlockTimeState>(
      'without a professional, or with the end before the start, nothing goes',
      build: () => build(initial: form.copyWith(staffMemberId: null)),
      act: (vm) async {
        expect(vm.canSend, isFalse);
        await vm.submit();
        vm.edit(
          (form) => form.copyWith(staffMemberId: ana, endMinute: 14 * 60),
        );
        expect(vm.canSend, isFalse);
        await vm.submit();
      },
      expect: () => [
        BlockTimeState.editing(form: form.copyWith(endMinute: 14 * 60)),
      ],
    );
  });

  group('ReleaseBlockViewModel', () {
    blocTest<ReleaseBlockViewModel, ReleaseBlockState>(
      'releases once',
      setUp: () =>
          when(() => repository.releaseBlock('b1'))
              .thenAnswer((_) async => const Success(null)),
      build: () => ReleaseBlockViewModel(repository, blockId: 'b1'),
      act: (vm) async {
        await Future.wait([vm.release(), vm.release()]);
        await vm.release();
      },
      expect: () => const [
        ReleaseBlockState.sending(),
        ReleaseBlockState.done(),
      ],
      verify: (_) => verify(() => repository.releaseBlock('b1')).called(1),
    );

    blocTest<ReleaseBlockViewModel, ReleaseBlockState>(
      'a failure lets her try again',
      setUp: () =>
          when(() => repository.releaseBlock('b1'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () => ReleaseBlockViewModel(repository, blockId: 'b1'),
      act: (vm) => vm.release(),
      expect: () => const [
        ReleaseBlockState.sending(),
        ReleaseBlockState.idle(failure: NetworkFailure()),
      ],
    );

    // release_agenda_block raises not_found for a block that is not there
    // (rpc-salao.md): it ends as gone, sent once, and nothing more (T149).
    blocTest<ReleaseBlockViewModel, ReleaseBlockState>(
      'a block that no longer exists ends as gone, sent once',
      setUp: () =>
          when(() => repository.releaseBlock('gone'))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: () => ReleaseBlockViewModel(repository, blockId: 'gone'),
      act: (vm) async {
        await Future.wait([vm.release(), vm.release()]);
        await vm.release();
      },
      expect: () => const [
        ReleaseBlockState.sending(),
        ReleaseBlockState.gone(),
      ],
      verify: (_) => verify(() => repository.releaseBlock('gone')).called(1),
    );
  });

  group('LegendViewModel', () {
    blocTest<LegendViewModel, bool>(
      'starts as remembered and remembers the choice',
      setUp: () {},
      build: () {
        final preferences = _MockPreferences();
        when(() => preferences.legendOpen).thenReturn(true);
        when(() => preferences.setLegendOpen(open: any(named: 'open')))
            .thenAnswer((_) async {});
        return LegendViewModel(preferences);
      },
      act: (vm) => vm.setOpen(open: false),
      expect: () => const [false],
    );
  });

  test('the actions of an appointment', () {
    expect(AppointmentActions.none.any, isFalse);
    expect(appointment.actions.canCancel, isTrue);
  });
}
