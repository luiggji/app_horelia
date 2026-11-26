import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/data/repositories/salon_agenda_repository_impl.dart';
import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

/// The demonstration answers as the contract and applies the same rules the
/// database will, read through the real repository and mappers.
void main() {
  // Friday 27 November 2026, 14:20 in São Paulo.
  final now = DateTime.utc(2026, 11, 27, 17, 20);
  const today = SalonDate(2026, 11, 27);
  late DemoSalonAgendaService demo;
  late SalonAgendaRepositoryImpl repository;

  setUp(() {
    demo = DemoSalonAgendaService(clock: FixedClock(now));
    repository = SalonAgendaRepositoryImpl(service: demo, signals: demo);
  });
  tearDown(() => demo.dispose());

  Future<SalonAgenda> agendaOf(
    String salon, {
    AgendaView view = AgendaView.day,
    String? staff,
  }) async => (await repository.agenda(
    establishmentId: salon,
    from: view == AgendaView.day ? today : today.startOfWeek,
    view: view,
    staffMemberId: staff,
  )).valueOrNull!;

  test('the owner sees the whole salon, with the unclosed ones', () async {
    final agenda = await agendaOf(DemoIds.belaFlor);
    expect(agenda.viewer.seesEveryone, isTrue);
    expect(agenda.staff, hasLength(4));
    expect(agenda.entries.whereType<BusyElsewhereEntry>(), hasLength(1));
    expect(agenda.unclosed, hasLength(2));
    final week = await agendaOf(DemoIds.belaFlor, view: AgendaView.week);
    expect(week.days, hasLength(7));
    expect(week.days.first.open, isFalse);
  });

  test('the professional sees only her own agenda', () async {
    final agenda = await agendaOf(DemoIds.dalia);
    expect(agenda.viewer.seesEveryone, isFalse);
    expect(agenda.staff.single.id, DemoIds.bianca);
    expect(
      agenda.entries.every((entry) => entry.staffMemberId == DemoIds.bianca),
      isTrue,
    );
    final other = await repository.agenda(
      establishmentId: DemoIds.dalia,
      from: today,
      view: AgendaView.day,
      staffMemberId: DemoIds.anaPaula,
    );
    expect((other as Failure).failure, isA<PermissionFailure>());
  });

  test('a salon without a link is not found', () async {
    final result = await repository.agenda(
      establishmentId: 'other',
      from: today,
      view: AgendaView.day,
    );
    expect((result as Failure).failure, isA<NotFoundFailure>());
  });

  test('the actions of the detail follow the time and the role', () async {
    final agenda = await agendaOf(DemoIds.belaFlor);
    String idOf(String client) => agenda.appointments
        .firstWhere((entry) => entry.client.name == client)
        .appointmentId;
    final later = (await repository.appointment(idOf('Beatriz Costa')))
        .valueOrNull!;
    expect(later.actions.canCancel, isTrue);
    expect(later.actions.canComplete, isFalse);
    final ended = (await repository.appointment(idOf('Paula Ramos')))
        .valueOrNull!;
    expect(ended.actions.canComplete, isTrue);
    expect(ended.actions.canMarkNoShow, isTrue);
    final closed = (await repository.appointment(idOf('Fernanda Lima')))
        .valueOrNull!;
    expect(closed.actions.canCorrect, isTrue);
    expect(closed.history, isNotEmpty);
  });

  test('a block over an appointment is refused with the list', () async {
    final result = await repository.blockTime(
      establishmentId: DemoIds.belaFlor,
      staffMemberId: DemoIds.anaPaula,
      startsAt: DateTime.utc(2026, 11, 27, 18),
      endsAt: DateTime.utc(2026, 11, 27, 19),
    );
    final conflict = result.valueOrNull! as BlockConflict;
    expect(conflict.items.first.clientName, 'Maria Souza');
  });

  test('a block in the past or too long is refused', () async {
    final past = await repository.blockTime(
      establishmentId: DemoIds.belaFlor,
      staffMemberId: DemoIds.carla,
      startsAt: DateTime.utc(2026, 11, 27, 12),
      endsAt: DateTime.utc(2026, 11, 27, 13),
    );
    expect(
      (past as Failure).failure,
      const ConflictFailure(code: 'block_in_past'),
    );
    final long = await repository.blockTime(
      establishmentId: DemoIds.belaFlor,
      staffMemberId: DemoIds.carla,
      startsAt: DateTime.utc(2026, 11, 28, 12),
      endsAt: DateTime.utc(2026, 11, 29, 13),
    );
    expect(
      (long as Failure).failure,
      const ConflictFailure(code: 'invalid_period'),
    );
  });

  test(
    'a free block goes in, signals the agenda and can be released',
    () async {
      final signals = <void>[];
      final subscription = repository
          .watchChanges(DemoIds.belaFlor)
          .listen(signals.add);
      addTearDown(subscription.cancel);
      final result = await repository.blockTime(
        establishmentId: DemoIds.belaFlor,
        staffMemberId: DemoIds.carla,
        startsAt: DateTime.utc(2026, 11, 28, 22),
        endsAt: DateTime.utc(2026, 11, 28, 23),
        note: 'Médico',
      );
      final id = (result.valueOrNull! as BlockCreated).blockId;
      expect(await repository.releaseBlock(id), isA<Success<void>>());
      // Releasing again is no error.
      expect(await repository.releaseBlock(id), isA<Success<void>>());
      await Future<void>.delayed(Duration.zero);
      expect(signals, hasLength(2));
    },
  );

  test('cancelling needs a reason and only works before the start', () async {
    final agenda = await agendaOf(DemoIds.belaFlor);
    String idOf(String client) => agenda.appointments
        .firstWhere((entry) => entry.client.name == client)
        .appointmentId;
    final empty = await repository.cancelBySalon(idOf('Beatriz Costa'), '  ');
    expect(
      (empty as Failure).failure,
      const ConflictFailure(code: 'reason_required'),
    );
    final started = await repository.cancelBySalon(idOf('Paula Ramos'), 'X');
    expect(
      (started as Failure).failure,
      const ConflictFailure(code: 'invalid_appointment_status'),
    );
    final ok = await repository.cancelBySalon(idOf('Beatriz Costa'), 'Saiu');
    expect(ok, isA<Success<void>>());
    // The same request again returns the state, without an error.
    final again = await repository.cancelBySalon(idOf('Beatriz Costa'), 'Saiu');
    expect(again, isA<Success<void>>());
    final detail = (await repository.appointment(idOf('Beatriz Costa')))
        .valueOrNull!;
    expect(detail.status, AppointmentStatus.cancelledByEstablishment);
    expect(detail.history.first.reason, 'Saiu');
  });

  test('closing follows the start, the tolerance and the window', () async {
    final agenda = await agendaOf(DemoIds.belaFlor);
    String idOf(String client) => agenda.appointments
        .firstWhere((entry) => entry.client.name == client)
        .appointmentId;
    final early = await repository.close(
      idOf('Beatriz Costa'),
      CloseOutcome.completed,
    );
    expect(
      (early as Failure).failure,
      const ConflictFailure(code: 'appointment_not_started'),
    );
    final aline = await repository.close(
      idOf('Aline Duarte'),
      CloseOutcome.noShow,
    );
    expect(aline, isA<Success<void>>());
    final correct = await repository.close(
      idOf('Fernanda Lima'),
      CloseOutcome.noShow,
    );
    expect(correct, isA<Success<void>>());
    final cancelled = await repository.close(
      idOf('Júlia Prado'),
      CloseOutcome.completed,
    );
    expect(
      (cancelled as Failure).failure,
      const ConflictFailure(code: 'invalid_appointment_status'),
    );
  });

  test('the closed salon is read-only', () async {
    final result = await repository.blockTime(
      establishmentId: DemoIds.primavera,
      staffMemberId: DemoIds.anaPaula,
      startsAt: DateTime.utc(2026, 11, 28, 12),
      endsAt: DateTime.utc(2026, 11, 28, 13),
    );
    expect(
      (result as Failure).failure,
      const ConflictFailure(code: 'establishment_unavailable'),
    );
  });
}
