import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/agenda/data/repositories/salon_agenda_repository_impl.dart';
import 'package:horelia_negocios/features/agenda/data/services/agenda_signals.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/agenda_fixtures.dart';

class _MockService extends Mock implements SalonAgendaService;

class _MockSignals extends Mock implements AgendaSignals;

void main() {
  late _MockService service;
  late _MockSignals signals;
  late SalonAgendaRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(DateTime.utc(2026)));

  setUp(() {
    service = _MockService();
    signals = _MockSignals();
    repository = SalonAgendaRepositoryImpl(service: service, signals: signals);
  });

  test('asks for the day or the week from the first day', () async {
    when(
      () => service.getSalonAgenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        days: any(named: 'days'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) async => agendaJson());
    final result = await repository.agenda(
      establishmentId: salonId,
      from: const SalonDate(2026, 11, 22),
      view: AgendaView.week,
      staffMemberId: ana,
    );
    expect(result.valueOrNull?.staff, hasLength(2));
    verify(
      () => service.getSalonAgenda(
        establishmentId: salonId,
        from: '2026-11-22',
        days: 7,
        staffMemberId: ana,
      ),
    ).called(1);
  });

  test('turns errors into failures', () async {
    when(
      () => service.getSalonAgenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        days: any(named: 'days'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenThrow(const PostgrestException(message: 'forbidden', code: '42501'));
    final result = await repository.agenda(
      establishmentId: salonId,
      from: const SalonDate(2026, 11, 27),
      view: AgendaView.day,
    );
    expect(result, isA<Failure<SalonAgenda>>());
    expect((result as Failure).failure, isA<PermissionFailure>());
  });

  test('a member whose account was deleted goes to the session by itself '
      '(spec 003, FR-024)', () async {
    final handed = <AppFailure>[];
    Future<bool> session(AppFailure failure) async {
      handed.add(failure);
      return true;
    }

    AccountRefusals.register(session);
    addTearDown(() => AccountRefusals.unregister(session));
    when(
      () => service.getSalonAgenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        days: any(named: 'days'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenThrow(
      const PostgrestException(message: 'account_deleted', code: 'P0001'),
    );
    when(() => service.releaseAgendaBlock(any())).thenThrow(
      const PostgrestException(message: 'block_in_past', code: 'P0001'),
    );

    final result = await repository.agenda(
      establishmentId: salonId,
      from: const SalonDate(2026, 11, 27),
      view: AgendaView.day,
    );
    await repository.releaseBlock('b1');

    expect(result.failureOrNull, isA<UnauthenticatedFailure>());
    expect(handed, [const ConflictFailure(code: ConflictCodes.accountDeleted)]);
  });

  test('an appointment it cannot read is not found', () async {
    when(() => service.getSalonAppointment(apptId)).thenAnswer((_) async => {});
    final result = await repository.appointment(apptId);
    expect((result as Failure).failure, isA<NotFoundFailure>());

    when(() => service.getSalonAppointment(apptId))
        .thenAnswer((_) async => appointmentJson());
    expect((await repository.appointment(apptId)).valueOrNull?.id, apptId);

    when(
      () => service.getSalonAppointment(apptId),
    ).thenThrow(const PostgrestException(message: 'not_found', code: 'P0002'));
    expect(
      ((await repository.appointment(apptId)) as Failure).failure,
      isA<NotFoundFailure>(),
    );
  });

  group('blockTime', () {
    Future<Result<BlockOutcome>> block() => repository.blockTime(
      establishmentId: salonId,
      staffMemberId: ana,
      startsAt: DateTime.utc(2026, 11, 27, 18),
      endsAt: DateTime.utc(2026, 11, 27, 19),
      note: 'Curso',
    );

    void answer(Object? Function() body) => when(
      () => service.blockAgendaTime(
        establishmentId: any(named: 'establishmentId'),
        staffMemberId: any(named: 'staffMemberId'),
        startsAt: any(named: 'startsAt'),
        endsAt: any(named: 'endsAt'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => body());

    test('returns the new block', () async {
      answer(() => 'block-1');
      final result = await block();
      expect((result.valueOrNull! as BlockCreated).blockId, 'block-1');
    });

    test('agenda_conflict is an answer with the list in the way', () async {
      answer(
        () => throw const PostgrestException(
          message: 'agenda_conflict',
          code: 'P0001',
          details:
              '[{"starts_at":"2026-11-27T18:00:00Z",'
              '"ends_at":"2026-11-27T18:45:00Z",'
              '"kind":"appointment","client_name":"Maria Souza"}]',
        ),
      );
      final result = await block();
      final conflict = result.valueOrNull! as BlockConflict;
      expect(conflict.items.single.clientName, 'Maria Souza');
    });

    test('another refusal is a failure with its code', () async {
      answer(
        () => throw const PostgrestException(
          message: 'block_in_past',
          code: 'P0001',
        ),
      );
      final failure = (await block()) as Failure;
      expect(failure.failure, const ConflictFailure(code: 'block_in_past'));
    });
  });

  test('releases, cancels and closes through the functions', () async {
    when(() => service.releaseAgendaBlock('b1')).thenAnswer((_) async {});
    when(() => service.cancelAppointmentByEstablishment(apptId, 'Motivo'))
        .thenAnswer((_) async => {'status': 'cancelled_by_establishment'});
    when(() => service.closeAppointment(apptId, any()))
        .thenAnswer((_) async => {'status': 'completed'});

    expect(await repository.releaseBlock('b1'), isA<Success<void>>());
    expect(
      await repository.cancelBySalon(apptId, 'Motivo'),
      isA<Success<void>>(),
    );
    await repository.close(apptId, CloseOutcome.completed);
    await repository.close(apptId, CloseOutcome.noShow);
    verify(() => service.closeAppointment(apptId, 'completed')).called(1);
    verify(() => service.closeAppointment(apptId, 'no_show')).called(1);
  });

  test('watches the topic of the salon or of the professional', () {
    final controller = StreamController<void>.broadcast();
    addTearDown(controller.close);
    when(() => signals.watch(any())).thenAnswer((_) => controller.stream);
    repository
      ..watchChanges(salonId)
      ..watchChanges(salonId, staffMemberId: ana);
    verify(() => signals.watch('agenda:$salonId')).called(1);
    verify(() => signals.watch('agenda:$salonId:$ana')).called(1);
  });
}
