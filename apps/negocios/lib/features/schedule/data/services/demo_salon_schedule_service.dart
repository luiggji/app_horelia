import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/data/services/salon_schedule_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The hours and time off of the demonstration, answered as the functions
/// of contracts/rpc.md, in memory: Studio Bela Flor (the owner edits),
/// Espaço Dália (Bianca, a professional: her own schedule and time off) and
/// Salão Primavera (closed: only to consult). Days follow the [Clock], in
/// São Paulo time.
class DemoSalonScheduleService implements SalonScheduleService {
  DemoSalonScheduleService({Clock clock = const SystemClock()})
    : _today = SalonDate.of(clock.nowUtc(), EstablishmentTimeZone.saoPaulo) {
    _hours = _week(
      tuesdayToFriday: [('09:00', '19:00')],
      wednesday: [('09:00', '12:00'), ('13:00', '20:00')],
      saturday: [('08:00', '18:00')],
    );
    _staff = {
      DemoIds.anaPaula: _DemoStaff('Ana Paula', [..._hours]),
      DemoIds.bianca: _DemoStaff('Bianca', [..._hours]),
      DemoIds.carla: _DemoStaff('Carla', [
        for (final r in _hours)
          if (r.weekday == 6) _range(6, '10:00', '18:00') else r,
      ]),
      DemoIds.juliana: _DemoStaff('Juliana', [], active: false),
    };
    final year = _today.year;
    _closures = [
      _DemoClosure(
        'c1000000-0000-4000-8000-000000000001',
        SalonDate(year, 12, 24),
        SalonDate(year + 1, 1, 2),
        'Recesso de fim de ano',
      ),
      _DemoClosure(
        'c1000000-0000-4000-8000-000000000002',
        SalonDate(year + 1, 6, 13),
        SalonDate(year + 1, 6, 13),
        'Aniversário da cidade',
      ),
    ];
    for (final y in [year, year + 1]) {
      for (final (index, (month, day, name)) in _nationalHolidays.indexed) {
        _holidays.add(
          _DemoHoliday(
            'e${y.toString().substring(2)}00000-0000-4000-8000-'
            '0000000000${index.toString().padLeft(2, '0')}',
            SalonDate(y, month, day),
            name,
            opens: month == 4 && day == 21,
          ),
        );
      }
    }
    _timeOff = [
      _DemoTimeOff(
        'd1000000-0000-4000-8000-000000000001',
        DemoIds.carla,
        'vacation',
        _dayStart(_today.plusDays(-2)),
        _dayStart(_today.plusDays(3)),
        allDay: true,
        reason: 'viagem',
      ),
      _DemoTimeOff(
        'd1000000-0000-4000-8000-000000000002',
        DemoIds.bianca,
        'day_off',
        _dayStart(_today.plusDays(16)),
        _dayStart(_today.plusDays(17)),
        allDay: true,
      ),
      _DemoTimeOff(
        'd1000000-0000-4000-8000-000000000003',
        DemoIds.bianca,
        'other',
        _at(_today.plusDays(21), 14),
        _at(_today.plusDays(21), 17),
        reason: 'consulta médica',
      ),
      _DemoTimeOff(
        'd1000000-0000-4000-8000-000000000004',
        DemoIds.anaPaula,
        'vacation',
        _dayStart(SalonDate(year + 1, 1, 6)),
        _dayStart(SalonDate(year + 1, 1, 16)),
        allDay: true,
        reason: 'viagem',
      ),
    ];
  }

  static final EstablishmentTimeZone _zone = EstablishmentTimeZone.saoPaulo;

  static const List<(int, int, String)> _nationalHolidays = [
    (1, 1, 'Confraternização Universal'),
    (4, 21, 'Tiradentes'),
    (5, 1, 'Dia do Trabalho'),
    (9, 7, 'Independência do Brasil'),
    (10, 12, 'Nossa Senhora Aparecida'),
    (11, 2, 'Finados'),
    (11, 15, 'Proclamação da República'),
    (11, 20, 'Dia Nacional de Zumbi e da Consciência Negra'),
    (12, 25, 'Natal'),
  ];

  final SalonDate _today;
  late List<_DemoRange> _hours;
  late Map<String, _DemoStaff> _staff;
  late List<_DemoClosure> _closures;
  final List<_DemoHoliday> _holidays = [];
  late List<_DemoTimeOff> _timeOff;
  int _created = 0;

  static Never _refuse(
    String code, {
    String? detail,
    String sqlState = 'P0001',
  }) =>
      throw PostgrestException(message: code, code: sqlState, details: detail);

  static DateTime _dayStart(SalonDate day) => day.startIn(_zone);

  static DateTime _at(SalonDate day, int hour) =>
      ZonedDateTime.local(_zone, day.year, day.month, day.day, hour).utc;

  static _DemoRange _range(int weekday, String start, String end) =>
      _DemoRange(weekday, _minutes(start), _minutes(end));

  /// Minutes of a time; "24:00" (1440) only ends a range, as in the
  /// database.
  static int _minutes(String value) {
    final time = WallClockTime.parseEnd(value).valueOrNull;
    if (time == null) _refuse('invalid_time_range');
    return time.minutesOfDay;
  }

  static List<_DemoRange> _week({
    required List<(String, String)> tuesdayToFriday,
    required List<(String, String)> wednesday,
    required List<(String, String)> saturday,
  }) => [
    for (final day in [2, 4, 5])
      for (final (start, end) in tuesdayToFriday) _range(day, start, end),
    for (final (start, end) in wednesday) _range(3, start, end),
    for (final (start, end) in saturday) _range(6, start, end),
  ];

  /// Who reads which salon: `(can_edit, can_manage_time_off, staff seen)`.
  (bool, bool, List<String>) _viewer(String establishmentId) =>
      switch (establishmentId) {
        DemoIds.belaFlor => (true, true, _staff.keys.toList()),
        DemoIds.dalia => (false, true, [DemoIds.bianca]),
        DemoIds.primavera => (false, false, <String>[]),
        _ => _refuse('not_found', sqlState: 'P0002'),
      };

  static List<Map<String, Object>> _rangesJson(List<_DemoRange> ranges) => [
    for (final r in [...ranges]..sort())
      {
        'weekday': r.weekday,
        'starts_at': _hhmm(r.start),
        'ends_at': _hhmm(r.end),
      },
  ];

  static String _hhmm(int minutes) => minutes >= 24 * 60
      ? WallClockTime.endOfDay.value
      : WallClockTime(minutes ~/ 60, minutes % 60).value;

  @override
  Future<Object?> getSalonSchedule(
    String establishmentId, {
    String? staffMemberId,
  }) async {
    final (canEdit, canManage, seen) = _viewer(establishmentId);
    if (staffMemberId != null && !seen.contains(staffMemberId)) {
      _refuse('not_found', sqlState: 'P0002');
    }
    final scope = staffMemberId == null ? seen : [staffMemberId];
    final now = _dayStart(_today).add(const Duration(hours: 12));
    return {
      'timezone': _zone.name,
      'can_edit': canEdit,
      'can_manage_time_off': canManage,
      'business_hours': _rangesJson(_hours),
      'work_schedules': [
        for (final id in scope)
          {
            'staff_member_id': id,
            'display_name': _staff[id]!.name,
            'active': _staff[id]!.active,
            'ranges': _rangesJson(_staff[id]!.ranges),
          },
      ],
      'closures': [
        for (final c in _closures)
          if (!c.endsOn.isBefore(_today))
            {
              'id': c.id,
              'starts_on': c.startsOn.toIso(),
              'ends_on': c.endsOn.toIso(),
              'note': c.note,
            },
      ],
      'holidays': [
        for (final h in _holidays)
          {
            'id': h.id,
            'date': h.date.toIso(),
            'name': h.name,
            'opens': h.opens,
          },
      ],
      'time_off': [
        for (final t in [
          ..._timeOff,
        ]..sort((a, b) => a.startsAt.compareTo(b.startsAt)))
          if (scope.contains(t.staffId) && t.endsAt.isAfter(now))
            {
              'id': t.id,
              'staff_member_id': t.staffId,
              'kind': t.kind,
              'starts_at': t.startsAt.toIso8601String(),
              'ends_at': t.endsAt.toIso8601String(),
              'all_day': t.allDay,
              'reason': t.reason,
              'started': !t.startsAt.isAfter(now),
            },
      ],
    };
  }

  void _requireOwner(String establishmentId) {
    final (canEdit, _, _) = _viewer(establishmentId);
    if (establishmentId == DemoIds.primavera) _refuse('establishment_closed');
    if (!canEdit) _refuse('forbidden', sqlState: '42501');
  }

  static List<_DemoRange> _readWeek(List<Map<String, Object>> week) {
    final ranges = <_DemoRange>[];
    for (final item in week) {
      final weekday = item['weekday'];
      if (weekday is! int || weekday < 1 || weekday > 7) {
        _refuse('invalid_weekday');
      }
      final range = _DemoRange(
        weekday,
        _minutes(item['starts_at']! as String),
        _minutes(item['ends_at']! as String),
      );
      if (range.end <= range.start) {
        _refuse('invalid_time_range', detail: '$weekday');
      }
      if (ranges.any((r) => r.overlaps(range))) _refuse('hours_overlap');
      ranges.add(range);
    }
    return ranges;
  }

  static bool _inside(_DemoRange r, List<_DemoRange> salon) =>
      salon.any((s) => s.weekday == r.weekday && s.contains(r));

  @override
  Future<Object?> updateBusinessHours(
    String establishmentId,
    List<Map<String, Object>> week, {
    required bool trim,
  }) async {
    _requireOwner(establishmentId);
    final hours = _readWeek(week);
    final outside = <Map<String, Object>>[];
    final trimmed = <Map<String, Object>>[];
    for (final MapEntry(key: id, value: staff) in _staff.entries) {
      final off = staff.ranges.where((r) => !_inside(r, hours)).toList();
      if (off.isEmpty) continue;
      for (final day in {for (final r in off) r.weekday}) {
        outside.add({
          'weekday': day,
          'display_name': staff.name,
          'staff_member_id': id,
        });
      }
      trimmed.add({'staff_member_id': id, 'display_name': staff.name});
    }
    if (outside.isNotEmpty && !trim) {
      final list = outside
          .map(
            (o) =>
                '{"weekday": ${o['weekday']}, '
                '"display_name": "${o['display_name']}", '
                '"staff_member_id": "${o['staff_member_id']}"}',
          )
          .join(', ');
      _refuse('work_schedule_outside_business_hours', detail: '[$list]');
    }
    _hours = hours;
    for (final staff in _staff.values) {
      staff.ranges = [
        for (final r in staff.ranges)
          for (final s in hours)
            if (s.weekday == r.weekday && r.intersect(s) != null)
              r.intersect(s)!,
      ];
    }
    return {'schedules_trimmed': trimmed};
  }

  @override
  Future<void> setWorkSchedule(
    String staffMemberId,
    List<Map<String, Object>> week,
  ) async {
    final staff = _staff[staffMemberId];
    if (staff == null) _refuse('not_found', sqlState: 'P0002');
    final ranges = _readWeek(week);
    final off = ranges.where((r) => !_inside(r, _hours)).toList();
    if (off.isNotEmpty) {
      _refuse(
        'work_schedule_outside_business_hours',
        detail:
            '[${off.map((r) => '{"weekday": ${r.weekday}, '
                '"display_name": "${staff.name}", '
                '"staff_member_id": "$staffMemberId"}').toSet().join(', ')}]',
      );
    }
    staff.ranges = ranges;
  }

  @override
  Future<Object?> addClosure(
    String establishmentId, {
    required String startsOn,
    required String endsOn,
    String? note,
  }) async {
    _requireOwner(establishmentId);
    final from = SalonDate.tryParse(startsOn);
    final to = SalonDate.tryParse(endsOn);
    if (from == null || to == null || to.isBefore(from)) {
      _refuse('invalid_closure_range');
    }
    if ((note?.length ?? 0) > 120) _refuse('text_too_long', detail: 'note');
    final id =
        'c1000000-0000-4000-8000-0000000001'
        '${(_created++).toString().padLeft(2, '0')}';
    _closures
      ..add(_DemoClosure(id, from, to, note))
      ..sort((a, b) => a.startsOn.compareTo(b.startsOn));
    return id;
  }

  @override
  Future<void> removeClosure(String closureId) async {
    final found = _closures.where((c) => c.id == closureId).firstOrNull;
    if (found == null) _refuse('not_found', sqlState: 'P0002');
    _closures.remove(found);
  }

  @override
  Future<void> setHolidayOpening(
    String establishmentId,
    String holidayId, {
    required bool opens,
  }) async {
    _requireOwner(establishmentId);
    final found = _holidays.where((h) => h.id == holidayId).firstOrNull;
    if (found == null) _refuse('not_found', sqlState: 'P0002');
    found.opens = opens;
  }

  @override
  Future<Object?> createTimeOff({
    required String staffMemberId,
    required String kind,
    required String startsAt,
    required String endsAt,
    required bool allDay,
    String? reason,
  }) async {
    final staff = _staff[staffMemberId];
    if (staff == null) _refuse('not_found', sqlState: 'P0002');
    if (!staff.active) _refuse('staff_inactive');
    var start = DateTime.parse(startsAt).toUtc();
    var end = DateTime.parse(endsAt).toUtc();
    if (allDay) {
      start = _dayStart(SalonDate.of(start, _zone));
      end = _dayStart(SalonDate.of(end, _zone).plusDays(1));
    }
    if (!end.isAfter(start) || end.difference(start).inDays > 366) {
      _refuse('invalid_time_off_range');
    }
    if ((reason?.length ?? 0) > 200) _refuse('text_too_long', detail: 'reason');
    final overlaps = _timeOff.any(
      (t) =>
          t.staffId == staffMemberId &&
          t.startsAt.isBefore(end) &&
          start.isBefore(t.endsAt),
    );
    if (overlaps) _refuse('time_off_overlaps');
    final id =
        'd1000000-0000-4000-8000-0000000001'
        '${(_created++).toString().padLeft(2, '0')}';
    _timeOff.add(
      _DemoTimeOff(
        id,
        staffMemberId,
        kind,
        start,
        end,
        allDay: allDay,
        reason: reason,
      ),
    );
    return id;
  }

  @override
  Future<void> cancelTimeOff(String timeOffId) async {
    final found = _timeOff.where((t) => t.id == timeOffId).firstOrNull;
    if (found == null) _refuse('not_found', sqlState: 'P0002');
    _timeOff.remove(found);
  }
}

class _DemoRange implements Comparable<_DemoRange> {
  _DemoRange(this.weekday, this.start, this.end);

  final int weekday;

  /// Minutes of the day.
  final int start;
  final int end;

  bool overlaps(_DemoRange other) =>
      other.weekday == weekday && start < other.end && other.start < end;

  bool contains(_DemoRange other) => start <= other.start && other.end <= end;

  _DemoRange? intersect(_DemoRange other) {
    final from = start > other.start ? start : other.start;
    final to = end < other.end ? end : other.end;
    return to > from ? _DemoRange(weekday, from, to) : null;
  }

  @override
  int compareTo(_DemoRange other) => weekday != other.weekday
      ? weekday.compareTo(other.weekday)
      : start.compareTo(other.start);
}

class _DemoStaff {
  _DemoStaff(this.name, this.ranges, {this.active = true});

  final String name;
  final bool active;
  List<_DemoRange> ranges;
}

class _DemoClosure {
  _DemoClosure(this.id, this.startsOn, this.endsOn, this.note);

  final String id;
  final SalonDate startsOn;
  final SalonDate endsOn;
  final String? note;
}

class _DemoHoliday {
  _DemoHoliday(this.id, this.date, this.name, {required this.opens});

  final String id;
  final SalonDate date;
  final String name;
  bool opens;
}

class _DemoTimeOff {
  _DemoTimeOff(
    this.id,
    this.staffId,
    this.kind,
    this.startsAt,
    this.endsAt, {
    this.allDay = false,
    this.reason,
  });

  final String id;
  final String staffId;
  final String kind;
  final DateTime startsAt;
  final DateTime endsAt;
  final bool allDay;
  final String? reason;
}
