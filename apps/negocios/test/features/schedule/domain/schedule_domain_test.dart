import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/schedule_refusal.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';

WallClockTime _t(String value) => WallClockTime.parse(value).valueOrNull!;

HourRange _r(int weekday, String start, String end) => HourRange(
  weekday: weekday,
  range: WallClockRange.of(_t(start), _t(end)).valueOrNull!,
);

final EstablishmentTimeZone _saoPaulo = EstablishmentTimeZone.saoPaulo;
final EstablishmentTimeZone _manaus = EstablishmentTimeZone.parse(
  'America/Manaus',
).valueOrNull!;
final EstablishmentTimeZone _tokyo = EstablishmentTimeZone.parse('Asia/Tokyo')
    .valueOrNull!;

void main() {
  group('WeekHours', () {
    final salon = WeekHours([
      _r(6, '08:00', '18:00'),
      _r(3, '13:00', '20:00'),
      _r(3, '09:00', '12:00'),
      _r(9, '08:00', '09:00'),
    ]);

    test('keeps the ranges by day and start, without a day that does not '
        'exist', () {
      expect(salon.ranges, [
        _r(3, '09:00', '12:00'),
        _r(3, '13:00', '20:00'),
        _r(6, '08:00', '18:00'),
      ]);
      expect(salon.of(3).length, 2);
      expect(salon.isOpen(7), isFalse);
      expect(salon.isEmpty, isFalse);
      expect(WeekHours.closed.isEmpty, isTrue);
    });

    test('says when a day closes', () {
      expect(salon.closesAt(3), _t('20:00'));
      expect(salon.closesAt(6), _t('18:00'));
      expect(salon.closesAt(1), isNull);
    });

    test('finds the days a schedule goes beyond the salon', () {
      final schedule = WeekHours([
        _r(3, '09:00', '12:00'),
        _r(3, '12:00', '14:00'),
        _r(6, '08:00', '18:00'),
        _r(1, '09:00', '10:00'),
      ]);
      expect(schedule.daysOutside(salon), [1, 3]);
      expect(WeekHours([_r(6, '10:00', '14:00')]).daysOutside(salon), isEmpty);
    });

    test('writes the shape of the functions', () {
      expect(WeekHours([_r(7, '08:00', '12:00')]).toJson(), [
        {'weekday': 7, 'starts_at': '08:00', 'ends_at': '12:00'},
      ]);
    });

    test('compares by its ranges', () {
      expect(
        WeekHours([_r(1, '09:00', '10:00')]),
        WeekHours([_r(1, '09:00', '10:00')]),
      );
      expect(
        WeekHours([_r(1, '09:00', '10:00')]).hashCode,
        WeekHours([_r(1, '09:00', '10:00')]).hashCode,
      );
      expect(
        WeekHours([_r(1, '09:00', '10:00')]),
        isNot(WeekHours([_r(1, '09:00', '11:00')])),
      );
      expect(WeekHours([_r(1, '09:00', '10:00')]), isNot(WeekHours.closed));
      expect(WeekHours([_r(1, '09:00', '10:00')]).toString(), '1 09:00-10:00');
    });
  });

  group('RangeDraft', () {
    test('reads a range', () {
      const draft = RangeDraft(start: '09:00', end: '12:00');
      expect(draft.issue, isNull);
      expect(
        draft.range,
        WallClockRange.of(_t('09:00'), _t('12:00')).valueOrNull,
      );
      expect(RangeDraft.of(draft.range!), draft);
      expect(draft.copyWith(end: '13:00').end, '13:00');
    });

    test('tells an inverted range from one past midnight', () {
      expect(
        const RangeDraft(start: '19:00', end: '09:00').issue,
        RangeIssue.inverted,
      );
      expect(
        const RangeDraft(start: '09:00', end: '09:00').issue,
        RangeIssue.inverted,
      );
      expect(
        const RangeDraft(start: '09:00', end: '01:00').issue,
        RangeIssue.pastMidnight,
      );
      expect(
        const RangeDraft(start: '22:00', end: '06:00').issue,
        RangeIssue.pastMidnight,
      );
      expect(
        const RangeDraft(start: '9h', end: '12:00').issue,
        RangeIssue.invalidTime,
      );
      // 24:00 only ends a range, until midnight.
      expect(const RangeDraft(start: '18:00', end: '24:00').issue, isNull);
      expect(
        const RangeDraft(start: '18:00', end: '24:00').range?.end,
        WallClockTime.endOfDay,
      );
      expect(
        const RangeDraft(start: '24:00', end: '09:00').issue,
        RangeIssue.invalidTime,
      );
      expect(
        const RangeDraft(start: '09:00', end: '24:30').issue,
        RangeIssue.invalidTime,
      );
      expect(const RangeDraft(start: '19:00', end: '09:00').range, isNull);
    });
  });

  group('HoursDraft', () {
    final week = WeekHours([
      _r(3, '09:00', '12:00'),
      _r(3, '13:00', '20:00'),
      _r(6, '08:00', '18:00'),
    ]);

    test('starts from the week, every day in the order of the board', () {
      final draft = HoursDraft.of(week);
      expect(draft.days.keys, Weekdays.boardOrder);
      expect(draft.day(3).open, isTrue);
      expect(draft.day(3).ranges.length, 2);
      expect(draft.day(7).open, isFalse);
      expect(draft.toWeek(), week);
      expect(draft, HoursDraft.of(week));
      expect(draft.hashCode, HoursDraft.of(week).hashCode);
    });

    test(
      'opens a day with a first range, and closing keeps what was typed',
      () {
        final opened = HoursDraft.of(week).setOpen(7, open: true);
        expect(opened.day(7).ranges, [HoursDraft.newRange]);
        final closed = opened
            .setRange(7, 0, const RangeDraft(start: '10:00', end: '14:00'))
            .setOpen(7, open: false);
        expect(closed.day(7).ranges.single.start, '10:00');
        // A closed day is the same whatever it keeps typed.
        expect(closed, HoursDraft.of(week));
        expect(closed.setOpen(7, open: true).day(7).ranges.single.end, '14:00');
      },
    );

    test('adds a range after the last, and removing the last closes', () {
      final draft = HoursDraft.of(week).addRange(6);
      expect(
        draft.day(6).ranges.last,
        const RangeDraft(start: '18:00', end: '19:00'),
      );
      expect(
        HoursDraft.of(week).addRange(1).day(1).ranges.single,
        HoursDraft.newRange,
      );
      final late = HoursDraft.of(week)
          .setRange(6, 0, const RangeDraft(start: '20:00', end: '23:30'))
          .addRange(6);
      expect(late.day(6).ranges.last, HoursDraft.newRange);
      final removed = HoursDraft.of(week).removeRange(6, 0);
      expect(removed.day(6).open, isFalse);
      expect(HoursDraft.of(week).removeRange(6, 4), HoursDraft.of(week));
      expect(
        HoursDraft.of(week).setRange(6, 4, HoursDraft.newRange),
        HoursDraft.of(week),
      );
      expect(removed, isNot(HoursDraft.of(week)));
    });

    test('points at every range with an issue, and gives no week', () {
      final draft = HoursDraft.of(week)
          .setOpen(2, open: true)
          .setRange(2, 0, const RangeDraft(start: '19:00', end: '09:00'))
          .setRange(3, 1, const RangeDraft(start: '11:30', end: '20:00'))
          .setOpen(5, open: true)
          .setRange(5, 0, const RangeDraft(start: '09:00', end: '01:00'));
      expect(draft.issues(), [
        (weekday: 2, index: 0, issue: RangeIssue.inverted),
        (weekday: 3, index: 1, issue: RangeIssue.overlaps),
        (weekday: 5, index: 0, issue: RangeIssue.pastMidnight),
      ]);
      expect(draft.toWeek(), isNull);
      // A closed day is not checked.
      expect(draft.setOpen(2, open: false).issues().length, 2);
    });

    test('a range touching the one before does not overlap', () {
      final draft = HoursDraft.of(week)
          .setRange(3, 1, const RangeDraft(start: '12:00', end: '20:00'));
      expect(draft.issues(), isEmpty);
    });
  });

  group('ClosureDraft', () {
    test('needs both days in order, within a year', () {
      expect(const ClosureDraft().issues(), {
        ClosureIssue.startMissing,
        ClosureIssue.endMissing,
      });
      expect(
        const ClosureDraft(
          startsOn: SalonDate(2026, 12, 24),
          endsOn: SalonDate(2027, 1, 2),
          note: 'Recesso',
        ).issues(),
        isEmpty,
      );
      expect(
        const ClosureDraft(
          startsOn: SalonDate(2026, 12, 24),
          endsOn: SalonDate(2026, 12, 20),
        ).issues(),
        {ClosureIssue.endBeforeStart},
      );
      expect(
        const ClosureDraft(
          startsOn: SalonDate(2026, 1, 1),
          endsOn: SalonDate(2027, 1, 2),
        ).issues(),
        {ClosureIssue.tooLong},
      );
      expect(
        ClosureDraft(
          startsOn: const SalonDate(2026, 1, 1),
          endsOn: const SalonDate(2026, 1, 1),
          note: 'x' * 121,
        ).issues(),
        {ClosureIssue.note},
      );
      expect(
        daysBetween(const SalonDate(2026, 12, 31), const SalonDate(2027, 1, 2)),
        2,
      );
    });
  });

  group('TimeOffDraft', () {
    const active = {'ana'};

    test('whole days run from midnight to the midnight after the last day, '
        'in the salon zone', () {
      const draft = TimeOffDraft(
        staffMemberId: 'ana',
        kind: TimeOffKind.vacation,
        startsOn: SalonDate(2027, 1, 6),
        endsOn: SalonDate(2027, 1, 15),
        reason: '  viagem ',
      );
      final request = draft.toRequest(_saoPaulo, activeStaff: active)!;
      expect(request.startsAt, DateTime.utc(2027, 1, 6, 3));
      expect(request.endsAt, DateTime.utc(2027, 1, 16, 3));
      expect(request.allDay, isTrue);
      expect(request.reason, 'viagem');
      expect(request.kind, TimeOffKind.vacation);
      // A salon in another zone: its own midnight, never the browser's.
      final manaus = draft.toRequest(_manaus, activeStaff: active)!;
      expect(manaus.startsAt, DateTime.utc(2027, 1, 6, 4));
      final tokyo = draft.toRequest(_tokyo, activeStaff: active)!;
      expect(tokyo.startsAt, DateTime.utc(2027, 1, 5, 15));
    });

    test('hours are of one day of the salon', () {
      const draft = TimeOffDraft(
        staffMemberId: 'ana',
        kind: TimeOffKind.other,
        allDay: false,
        startsOn: SalonDate(2026, 12, 18),
        startTime: '14:00',
        endTime: '17:00',
      );
      final request = draft.toRequest(_saoPaulo, activeStaff: active)!;
      expect(request.startsAt, DateTime.utc(2026, 12, 18, 17));
      expect(request.endsAt, DateTime.utc(2026, 12, 18, 20));
      expect(request.allDay, isFalse);
      expect(request.reason, isNull);
      expect(request, draft.toRequest(_saoPaulo, activeStaff: active));
      expect(
        request.hashCode,
        draft.toRequest(_saoPaulo, activeStaff: active).hashCode,
      );
    });

    test('anticipates the refusals', () {
      expect(const TimeOffDraft().issues(_saoPaulo, activeStaff: active), {
        TimeOffIssue.staffMissing,
        TimeOffIssue.startMissing,
        TimeOffIssue.endMissing,
      });
      expect(
        const TimeOffDraft(
          staffMemberId: 'juliana',
          startsOn: SalonDate(2027, 1, 6),
          endsOn: SalonDate(2027, 1, 5),
        ).issues(_saoPaulo, activeStaff: active),
        {TimeOffIssue.staffInactive, TimeOffIssue.endBeforeStart},
      );
      expect(
        const TimeOffDraft(
          staffMemberId: 'ana',
          allDay: false,
          startsOn: SalonDate(2027, 1, 6),
          startTime: '14h',
          endTime: '17:00',
        ).issues(_saoPaulo, activeStaff: active),
        {TimeOffIssue.invalidTime},
      );
      expect(
        const TimeOffDraft(
          staffMemberId: 'ana',
          allDay: false,
          startsOn: SalonDate(2027, 1, 6),
          startTime: '17:00',
          endTime: '14:00',
        ).issues(_saoPaulo, activeStaff: active),
        {TimeOffIssue.endBeforeStart},
      );
      expect(
        TimeOffDraft(
          staffMemberId: 'ana',
          startsOn: const SalonDate(2027, 1, 6),
          endsOn: const SalonDate(2028, 1, 8),
          reason: 'x' * 201,
        ).issues(_saoPaulo, activeStaff: active),
        {TimeOffIssue.tooLong, TimeOffIssue.reasonTooLong},
      );
      expect(
        const TimeOffDraft(staffMemberId: 'juliana')
            .toRequest(_saoPaulo, activeStaff: active),
        isNull,
      );
    });

    test('another professional clears the days (rule 14)', () {
      const draft = TimeOffDraft(
        staffMemberId: 'ana',
        kind: TimeOffKind.vacation,
        startsOn: SalonDate(2027, 1, 6),
        endsOn: SalonDate(2027, 1, 15),
        reason: 'viagem',
      );
      expect(draft.forStaff('ana'), same(draft));
      final other = draft.forStaff('bianca');
      expect(other.staffMemberId, 'bianca');
      expect(other.startsOn, isNull);
      expect(other.endsOn, isNull);
      expect(other.kind, TimeOffKind.vacation);
      expect(other.reason, 'viagem');
      expect(draft.copyWith(kind: TimeOffKind.block).kind, TimeOffKind.block);
      expect(draft.withStart(null).startsOn, isNull);
      expect(draft.withStart(null).endsOn, draft.endsOn);
      expect(draft.withEnd(null).endsOn, isNull);
      expect(draft.withEnd(null).reason, 'viagem');
      expect(draft, draft.copyWith());
      expect(draft.hashCode, draft.copyWith().hashCode);
      expect(draft, isNot(other));
    });
  });

  group('TimeOff', () {
    test('reads its days in the salon calendar', () {
      final item = TimeOff(
        id: 't',
        staffMemberId: 'ana',
        kind: TimeOffKind.vacation,
        startsAt: DateTime.utc(2026, 12, 1, 3),
        endsAt: DateTime.utc(2026, 12, 6, 3),
        allDay: true,
      );
      expect(item.firstDay(_saoPaulo), const SalonDate(2026, 12, 1));
      expect(item.lastDay(_saoPaulo), const SalonDate(2026, 12, 5));
    });
  });

  group('SalonSchedule', () {
    final schedule = SalonSchedule(
      zone: _saoPaulo,
      businessHours: WeekHours.closed,
      staff: [
        StaffSchedule(
          staffMemberId: 'ana',
          displayName: 'Ana',
          week: WeekHours.closed,
        ),
        StaffSchedule(
          staffMemberId: 'ju',
          displayName: 'Juliana',
          week: WeekHours.closed,
          active: false,
        ),
      ],
      holidays: const [
        HolidayOpening(
          id: 'h1',
          date: SalonDate(2026, 11, 20),
          name: 'Consciência Negra',
          opens: false,
        ),
        HolidayOpening(
          id: 'h2',
          date: SalonDate(2026, 12, 25),
          name: 'Natal',
          opens: false,
        ),
      ],
      timeOff: [
        TimeOff(
          id: 't1',
          staffMemberId: 'ana',
          kind: TimeOffKind.dayOff,
          startsAt: DateTime.utc(2026, 12, 13, 3),
          endsAt: DateTime.utc(2026, 12, 14, 3),
        ),
        TimeOff(
          id: 't2',
          staffMemberId: 'ju',
          kind: TimeOffKind.dayOff,
          startsAt: DateTime.utc(2026, 12, 13, 3),
          endsAt: DateTime.utc(2026, 12, 14, 3),
        ),
      ],
      closures: const [
        Closure(
          id: 'c',
          startsOn: SalonDate(2026, 12, 24),
          endsOn: SalonDate(2026, 12, 24),
        ),
      ],
    );

    test('finds people, holidays ahead and time off by professional', () {
      expect(schedule.staffById('ana')?.displayName, 'Ana');
      expect(schedule.staffById('x'), isNull);
      expect(schedule.activeStaff.map((s) => s.staffMemberId), ['ana']);
      expect(
        schedule.holidaysFrom(const SalonDate(2026, 12, 3)).map((h) => h.id),
        ['h2'],
      );
      expect(schedule.timeOffOf('ana').map((t) => t.id), ['t1']);
      expect(schedule.timeOffOf(null).length, 2);
      expect(schedule.closures.single.oneDay, isTrue);
    });
  });

  group('ScheduleRefusal', () {
    test('reads the day of invalid_time_range', () {
      expect(
        ScheduleRefusal.weekday(
          const ConflictFailure(
            code: ConflictCodes.invalidTimeRange,
            detail: '6',
          ),
        ),
        6,
      );
      expect(
        ScheduleRefusal.weekday(
          const ConflictFailure(
            code: ConflictCodes.invalidTimeRange,
            detail: '9',
          ),
        ),
        isNull,
      );
      expect(ScheduleRefusal.weekday(const NetworkFailure()), isNull);
    });

    test('reads the schedules of work_schedule_outside_business_hours', () {
      final detail = jsonEncode([
        {'weekday': 6, 'display_name': 'Ana', 'staff_member_id': 'ana'},
        {'weekday': 9, 'display_name': 'Paula', 'staff_member_id': 'p'},
        'odd',
      ]);
      expect(
        ScheduleRefusal.outsideDays(
          ConflictFailure(
            code: ConflictCodes.workScheduleOutsideBusinessHours,
            detail: detail,
          ),
        ),
        [(staffMemberId: 'ana', displayName: 'Ana', weekday: 6)],
      );
      for (final failure in [
        const ConflictFailure(
          code: ConflictCodes.workScheduleOutsideBusinessHours,
        ),
        const ConflictFailure(
          code: ConflictCodes.workScheduleOutsideBusinessHours,
          detail: 'not json',
        ),
        const ConflictFailure(
          code: ConflictCodes.workScheduleOutsideBusinessHours,
          detail: '{}',
        ),
        const ConflictFailure(code: ConflictCodes.agendaConflict),
      ]) {
        expect(ScheduleRefusal.outsideDays(failure), isEmpty);
      }
    });
  });
}
