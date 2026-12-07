import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/data/mappers/salon_schedule_mapper.dart';
import 'package:horelia_negocios/features/schedule/data/models/salon_schedule_dto.dart';
import 'package:horelia_negocios/features/schedule/data/repositories/supabase_salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/data/services/demo_salon_schedule_service.dart';
import 'package:horelia_negocios/features/schedule/data/services/salon_schedule_service.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/schedule_refusal.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../schedule_fixtures.dart';

class _MockService extends Mock implements SalonScheduleService;

void main() {
  group('SalonScheduleMapper', () {
    test('reads the answer of get_salon_schedule, leaving odd rows out', () {
      final schedule = SalonScheduleMapper.schedule(
        SalonScheduleDto.fromJson(salonScheduleAnswer),
      );
      expect(schedule.zone, EstablishmentTimeZone.saoPaulo);
      expect(schedule.canEdit, isTrue);
      expect(schedule.canManageTimeOff, isTrue);
      expect(schedule.businessHours.ranges, [
        hourRange(1, '09:00', '12:00'),
        hourRange(1, '13:00', '19:00'),
        hourRange(6, '08:00', '18:00'),
      ]);
      expect(schedule.staff.map((s) => s.displayName), ['Ana', 'Paula']);
      expect(schedule.staff.first.week.of(6).single.end, wall('18:00'));
      expect(schedule.staff.last.active, isFalse);
      expect(schedule.closures.map((c) => c.id), ['c1', 'c2']);
      expect(schedule.closures.first.endsOn, const SalonDate(2027, 1, 2));
      expect(schedule.closures.first.note, 'Recesso');
      expect(schedule.closures.last.note, isNull);
      expect(schedule.holidays.map((h) => h.name), ['Natal', 'Tiradentes']);
      expect(schedule.holidays.last.opens, isTrue);
      expect(schedule.timeOff.length, 2);
      final first = schedule.timeOff.first;
      expect(first.kind, TimeOffKind.dayOff);
      expect(first.startsAt, DateTime.utc(2026, 12, 13, 3));
      expect(first.allDay, isTrue);
      expect(first.reason, 'Consulta médica');
      expect(schedule.timeOff.last.started, isTrue);
      expect(schedule.timeOff.last.reason, isNull);
    });

    test('a range until midnight ends at 24:00 and is kept', () {
      final range = SalonScheduleMapper.range(
        const HourRangeDto(weekday: 5, startsAt: '18:00', endsAt: '24:00'),
      );
      expect(range?.range.end, WallClockTime.endOfDay);
      final week = WeekHours([range!]);
      expect(week.toJson().single['ends_at'], '24:00');
      expect(week.closesAt(5), WallClockTime.endOfDay);
      // Never as a start.
      expect(
        SalonScheduleMapper.range(
          const HourRangeDto(weekday: 5, startsAt: '24:00', endsAt: '24:00'),
        ),
        isNull,
      );
    });

    test('an unknown or missing zone falls back to São Paulo', () {
      expect(
        SalonScheduleMapper.schedule(
          const SalonScheduleDto(timezone: 'Mars/Olympus'),
        ).zone,
        EstablishmentTimeZone.saoPaulo,
      );
      expect(
        SalonScheduleMapper.schedule(SalonScheduleDto.fromJson(null)).zone,
        EstablishmentTimeZone.saoPaulo,
      );
      expect(
        SalonScheduleMapper.schedule(
          const SalonScheduleDto(timezone: 'America/Manaus'),
        ).zone.name,
        'America/Manaus',
      );
    });

    test('writes each kind of absence', () {
      expect(TimeOffKind.values.map(SalonScheduleMapper.kindCode), [
        'day_off',
        'vacation',
        'block',
        'other',
      ]);
    });

    test('reads the schedules cut', () {
      expect(
        SalonScheduleMapper.trimmed(
          TrimmedScheduleDto.listFrom({
            'schedules_trimmed': [
              {'display_name': 'Lívia', 'staff_member_id': 'l'},
              {'display_name': 'sem id'},
            ],
          }),
        ).map((t) => (t.staffMemberId, t.displayName)),
        [('l', 'Lívia')],
      );
    });

    test('the end of whole days is an instant inside the last day', () {
      final request = TimeOffRequest(
        staffMemberId: 'ana',
        kind: TimeOffKind.vacation,
        startsAt: DateTime.utc(2027, 1, 6, 3),
        endsAt: DateTime.utc(2027, 1, 16, 3),
        allDay: true,
      );
      expect(
        SalonScheduleMapper.endParameter(request),
        DateTime.utc(2027, 1, 16, 2, 59),
      );
      final hours = TimeOffRequest(
        staffMemberId: 'ana',
        kind: TimeOffKind.other,
        startsAt: DateTime.utc(2027, 1, 6, 17),
        endsAt: DateTime.utc(2027, 1, 6, 20),
      );
      expect(SalonScheduleMapper.endParameter(hours), hours.endsAt);
    });
  });

  group('SupabaseSalonScheduleRepository', () {
    late _MockService service;
    late SupabaseSalonScheduleRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseSalonScheduleRepository(service);
    });

    test('loads and passes the professional', () async {
      when(() => service.getSalonSchedule('e', staffMemberId: 'ana'))
          .thenAnswer((_) async => salonScheduleAnswer);
      final result = await repository.load('e', staffMemberId: 'ana');
      expect(result.valueOrNull?.staff.length, 2);
    });

    test('saves the hours with the trim and reads who was cut', () async {
      when(() => service.updateBusinessHours('e', any(), trim: true))
          .thenAnswer(
            (_) async => {
              'schedules_trimmed': [
                {'display_name': 'Ana', 'staff_member_id': 'ana'},
              ],
            },
          );
      final week = WeekHours([hourRange(6, '08:00', '14:00')]);
      final result = await repository.saveBusinessHours('e', week, trim: true);
      expect(result.valueOrNull?.single.displayName, 'Ana');
      verify(
        () => service.updateBusinessHours('e', [
          {'weekday': 6, 'starts_at': '08:00', 'ends_at': '14:00'},
        ], trim: true),
      ).called(1);
    });

    test('a refusal keeps the list it points at, as JSON', () async {
      final detail = [
        {'weekday': 6, 'display_name': 'Ana', 'staff_member_id': 'ana'},
      ];
      when(() => service.updateBusinessHours('e', any(), trim: false))
          .thenThrow(
            PostgrestException(
              message: 'work_schedule_outside_business_hours',
              code: 'P0001',
              details: detail,
            ),
          );
      final result = await repository.saveBusinessHours('e', boardHours);
      final failure = result.failureOrNull! as ConflictFailure;
      expect(failure.code, ConflictCodes.workScheduleOutsideBusinessHours);
      expect(jsonDecode(failure.detail!), detail);
      expect(ScheduleRefusal.outsideDays(failure).single.displayName, 'Ana');
    });

    test('a refusal with a text detail keeps it; without, none', () async {
      when(() => service.setWorkSchedule('ana', any())).thenThrow(
        const PostgrestException(
          message: 'invalid_time_range',
          code: 'P0001',
          details: ' 6 ',
        ),
      );
      final refused = await repository.saveWorkSchedule('ana', boardHours);
      expect((refused.failureOrNull! as ConflictFailure).detail, '6');
      when(() => service.removeClosure('c')).thenThrow(
        const PostgrestException(message: 'agenda_conflict', code: 'P0001'),
      );
      final plain = await repository.removeClosure('c');
      expect((plain.failureOrNull! as ConflictFailure).detail, isNull);
    });

    test('adds a closure by its days, without an empty note', () async {
      when(
        () => service.addClosure(
          'e',
          startsOn: '2026-12-24',
          endsOn: '2027-01-02',
        ),
      ).thenAnswer((_) async => 'c1');
      final result = await repository.addClosure(
        'e',
        startsOn: const SalonDate(2026, 12, 24),
        endsOn: const SalonDate(2027, 1, 2),
        note: '  ',
      );
      expect(result.valueOrNull, 'c1');
      when(
        () => service.addClosure(
          'e',
          startsOn: '2026-12-24',
          endsOn: '2026-12-24',
          note: 'Natal',
        ),
      ).thenAnswer((_) async => 7);
      final odd = await repository.addClosure(
        'e',
        startsOn: const SalonDate(2026, 12, 24),
        endsOn: const SalonDate(2026, 12, 24),
        note: 'Natal',
      );
      expect(odd.isFailure, isTrue);
    });

    test('opens a holiday, creates and cancels time off', () async {
      when(() => service.setHolidayOpening('e', 'h', opens: true))
          .thenAnswer((_) async {});
      expect(
        (await repository.setHolidayOpening('e', 'h', opens: true)).isSuccess,
        isTrue,
      );
      when(
        () => service.createTimeOff(
          staffMemberId: 'ana',
          kind: 'vacation',
          startsAt: '2027-01-06T03:00:00.000Z',
          endsAt: '2027-01-16T02:59:00.000Z',
          allDay: true,
          reason: 'viagem',
        ),
      ).thenAnswer((_) async => 't');
      final created = await repository.createTimeOff(
        TimeOffRequest(
          staffMemberId: 'ana',
          kind: TimeOffKind.vacation,
          startsAt: DateTime.utc(2027, 1, 6, 3),
          endsAt: DateTime.utc(2027, 1, 16, 3),
          allDay: true,
          reason: 'viagem',
        ),
      );
      expect(created.valueOrNull, 't');
      when(
        () => service.createTimeOff(
          staffMemberId: 'ana',
          kind: 'block',
          startsAt: any(named: 'startsAt'),
          endsAt: any(named: 'endsAt'),
          allDay: false,
        ),
      ).thenAnswer((_) async => null);
      final odd = await repository.createTimeOff(
        TimeOffRequest(
          staffMemberId: 'ana',
          kind: TimeOffKind.block,
          startsAt: DateTime.utc(2027, 1, 6, 17),
          endsAt: DateTime.utc(2027, 1, 6, 20),
        ),
      );
      expect(odd.isFailure, isTrue);
      when(() => service.cancelTimeOff('t')).thenAnswer((_) async {});
      expect((await repository.cancelTimeOff('t')).isSuccess, isTrue);
    });
  });

  group('the demonstration', () {
    late SupabaseSalonScheduleRepository repository;
    final today = DateTime.utc(2026, 12, 3, 15);

    setUp(
      () => repository = SupabaseSalonScheduleRepository(
        DemoSalonScheduleService(clock: FixedClock(today)),
      ),
    );

    test('each salon as its person sees it', () async {
      final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(bela.canEdit, isTrue);
      expect(bela.staff.length, 4);
      expect(bela.businessHours.of(3).length, 2);
      expect(bela.closures.first.note, 'Recesso de fim de ano');
      expect(bela.holidays.where((h) => h.opens).length, 2);
      expect(bela.timeOff.first.started, isTrue);
      final dalia = (await repository.load(DemoIds.dalia)).valueOrNull!;
      expect(dalia.canEdit, isFalse);
      expect(dalia.canManageTimeOff, isTrue);
      expect(dalia.staff.single.staffMemberId, DemoIds.bianca);
      expect(
        dalia.timeOff.every((t) => t.staffMemberId == DemoIds.bianca),
        isTrue,
      );
      final primavera = (await repository.load(DemoIds.primavera)).valueOrNull!;
      expect(primavera.canManageTimeOff, isFalse);
      expect(
        (await repository.load('other')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await repository.load(
          DemoIds.dalia,
          staffMemberId: DemoIds.anaPaula,
        )).failureOrNull,
        isA<NotFoundFailure>(),
      );
      final one = await repository.load(
        DemoIds.belaFlor,
        staffMemberId: DemoIds.carla,
      );
      expect(one.valueOrNull?.staff.single.displayName, 'Carla');
    });

    test('lowering a day refuses without the trim, and cuts with it', () async {
      final saturday = WeekHours([
        for (final r in boardHours.ranges)
          if (r.weekday == 6) hourRange(6, '08:00', '14:00') else r,
      ]);
      final refused = await repository.saveBusinessHours(
        DemoIds.belaFlor,
        saturday,
      );
      final failure = refused.failureOrNull!;
      expect(ScheduleRefusal.outsideDays(failure).map((o) => o.displayName), [
        'Ana Paula',
        'Bianca',
        'Carla',
      ]);
      final saved = await repository.saveBusinessHours(
        DemoIds.belaFlor,
        saturday,
        trim: true,
      );
      expect(saved.valueOrNull?.length, 3);
      final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(bela.businessHours.closesAt(6), wall('14:00'));
      expect(
        bela.staffById(DemoIds.carla)!.week.of(6).single.start,
        wall('10:00'),
      );
      expect(bela.staffById(DemoIds.carla)!.week.closesAt(6), wall('14:00'));
      expect(
        (await repository.saveBusinessHours(
          DemoIds.dalia,
          saturday,
        )).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect(
        ((await repository.saveBusinessHours(
                  DemoIds.primavera,
                  saturday,
                )).failureOrNull!
                as ConflictFailure)
            .code,
        ConflictCodes.establishmentClosed,
      );
    });

    test('the week is checked as the database does', () async {
      final inverted = await repository.saveBusinessHours(
        DemoIds.belaFlor,
        WeekHours([
          hourRange(1, '09:00', '12:00'),
          hourRange(1, '11:00', '13:00'),
        ]),
      );
      expect(
        (inverted.failureOrNull! as ConflictFailure).code,
        ConflictCodes.hoursOverlap,
      );
      final schedule = await repository.saveWorkSchedule(
        DemoIds.anaPaula,
        WeekHours([hourRange(7, '09:00', '12:00')]),
      );
      expect(
        ScheduleRefusal.outsideDays(schedule.failureOrNull!).single.weekday,
        7,
      );
      expect(
        (await repository.saveWorkSchedule(
          DemoIds.anaPaula,
          WeekHours([hourRange(6, '09:00', '12:00')]),
        )).isSuccess,
        isTrue,
      );
      expect(
        (await repository.saveWorkSchedule('x', boardHours)).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('closures and holidays', () async {
      final added = await repository.addClosure(
        DemoIds.belaFlor,
        startsOn: const SalonDate(2027, 2, 16),
        endsOn: const SalonDate(2027, 2, 17),
        note: 'Carnaval',
      );
      expect(added.isSuccess, isTrue);
      final refused = await repository.addClosure(
        DemoIds.belaFlor,
        startsOn: const SalonDate(2027, 2, 17),
        endsOn: const SalonDate(2027, 2, 16),
      );
      expect(
        (refused.failureOrNull! as ConflictFailure).code,
        ConflictCodes.invalidClosureRange,
      );
      expect(
        (await repository.removeClosure(added.valueOrNull!)).isSuccess,
        isTrue,
      );
      expect(
        (await repository.removeClosure('gone')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      final christmas = bela.holidays.firstWhere((h) => h.name == 'Natal');
      expect(
        (await repository.setHolidayOpening(
          DemoIds.belaFlor,
          christmas.id,
          opens: true,
        )).isSuccess,
        isTrue,
      );
      final again = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      expect(
        again.holidays.firstWhere((h) => h.id == christmas.id).opens,
        isTrue,
      );
      expect(
        (await repository.setHolidayOpening(
          DemoIds.belaFlor,
          'gone',
          opens: true,
        )).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('time off: created, refused and cancelled', () async {
      final request = TimeOffRequest(
        staffMemberId: DemoIds.anaPaula,
        kind: TimeOffKind.dayOff,
        startsAt: DateTime.utc(2026, 12, 9, 3),
        endsAt: DateTime.utc(2026, 12, 10, 3),
        allDay: true,
      );
      final created = await repository.createTimeOff(request);
      expect(created.isSuccess, isTrue);
      final bela = (await repository.load(DemoIds.belaFlor)).valueOrNull!;
      final kept = bela.timeOff.firstWhere((t) => t.id == created.valueOrNull);
      expect(kept.endsAt, DateTime.utc(2026, 12, 10, 3));
      expect(
        ((await repository.createTimeOff(request)).failureOrNull!
                as ConflictFailure)
            .code,
        ConflictCodes.timeOffOverlaps,
      );
      expect(
        ((await repository.createTimeOff(
                  TimeOffRequest(
                    staffMemberId: DemoIds.juliana,
                    kind: TimeOffKind.dayOff,
                    startsAt: request.startsAt,
                    endsAt: request.endsAt,
                  ),
                )).failureOrNull!
                as ConflictFailure)
            .code,
        ConflictCodes.staffInactive,
      );
      expect(
        ((await repository.createTimeOff(
                  TimeOffRequest(
                    staffMemberId: DemoIds.bianca,
                    kind: TimeOffKind.block,
                    startsAt: request.endsAt,
                    endsAt: request.startsAt,
                  ),
                )).failureOrNull!
                as ConflictFailure)
            .code,
        ConflictCodes.invalidTimeOffRange,
      );
      expect(
        (await repository.createTimeOff(
          TimeOffRequest(
            staffMemberId: 'x',
            kind: TimeOffKind.block,
            startsAt: request.startsAt,
            endsAt: request.endsAt,
          ),
        )).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await repository.cancelTimeOff(created.valueOrNull!)).isSuccess,
        isTrue,
      );
      expect(
        (await repository.cancelTimeOff('gone')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });
  });
}
