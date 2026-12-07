import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:meta/meta.dart';

/// The days of a week as the schedule functions count them: 1 = Monday ...
/// 7 = Sunday (ISO, `extract(isodow ...)`), the same as `DateTime.weekday`.
abstract final class Weekdays {
  static const int monday = 1;
  static const int saturday = 6;
  static const int sunday = 7;

  /// The week in the order of the boards: Sunday first (DOM to SÁB).
  static const List<int> boardOrder = [7, 1, 2, 3, 4, 5, 6];

  static bool isValid(int weekday) => weekday >= monday && weekday <= sunday;
}

/// A week of hours, in the salon's zone: the hours of the salon or the work
/// schedule of a professional (`set_business_hours`, `set_work_schedule`).
/// A day with no range is closed. Kept sorted by day and start.
@immutable
class WeekHours {
  WeekHours(Iterable<HourRange> ranges)
    : ranges = List.unmodifiable(
        ranges.where((r) => Weekdays.isValid(r.weekday)).toList()
          ..sort(_byDayAndStart),
      );

  /// No day open.
  static final WeekHours closed = WeekHours(const []);

  final List<HourRange> ranges;

  static int _byDayAndStart(HourRange a, HourRange b) {
    final day = a.weekday.compareTo(b.weekday);
    return day != 0 ? day : a.range.start.compareTo(b.range.start);
  }

  /// The ranges of [weekday], by their start.
  List<WallClockRange> of(int weekday) => [
    for (final r in ranges)
      if (r.weekday == weekday) r.range,
  ];

  bool isOpen(int weekday) => ranges.any((r) => r.weekday == weekday);

  bool get isEmpty => ranges.isEmpty;

  /// When [weekday] ends (the end of its last range), or null when closed.
  WallClockTime? closesAt(int weekday) {
    WallClockTime? last;
    for (final range in of(weekday)) {
      if (last == null || range.end.isAfter(last)) last = range.end;
    }
    return last;
  }

  /// The days on which this week (a work schedule) goes beyond [salon]: a
  /// range that no range of the salon holds whole. Only anticipates the
  /// refusal `work_schedule_outside_business_hours` (spec 004, FR-024).
  List<int> daysOutside(WeekHours salon) {
    final days = <int>{};
    for (final r in ranges) {
      final fits = salon.of(r.weekday).any((s) => s.contains(r.range));
      if (!fits) days.add(r.weekday);
    }
    return days.toList()..sort();
  }

  /// This week as the functions take it: `[{weekday, starts_at, ends_at}]`.
  List<Map<String, Object>> toJson() => [
    for (final r in ranges)
      {
        'weekday': r.weekday,
        'starts_at': r.range.start.value,
        'ends_at': r.range.end.value,
      },
  ];

  @override
  bool operator ==(Object other) {
    if (other is! WeekHours || other.ranges.length != ranges.length) {
      return false;
    }
    for (var i = 0; i < ranges.length; i++) {
      if (other.ranges[i] != ranges[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(ranges);

  @override
  String toString() => ranges
      .map((r) => '${r.weekday} ${r.range.start}-${r.range.end}')
      .join(', ');
}

/// What is wrong with a range typed in the form. Only anticipates the
/// refusal of the database (`invalid_time_range`, `hours_overlap`, FR-001):
/// the form points at the range and keeps the rest (US3, scenario 7).
enum RangeIssue {
  /// Not a time `HH:MM` from 00:00 to 23:59 (the end may be `24:00`).
  invalidTime,

  /// Ends before it starts, or at the same time.
  inverted,

  /// Ends early in the morning after starting the day before: it crosses
  /// midnight, which two times of the same day cannot write.
  pastMidnight,

  /// Starts before the previous range of the same day ends.
  overlaps,
}

/// The latest end that reads as "crossing midnight" instead of "inverted":
/// 09:00 to 01:00 crosses midnight; 19:00 to 09:00 is inverted. Only picks
/// the words of the warning; the database refuses both alike.
const WallClockTime pastMidnightLimit = WallClockTime(6, 0);

/// One range as typed: two texts, `"HH:MM"`.
@immutable
class RangeDraft {
  const RangeDraft({required this.start, required this.end});

  factory RangeDraft.of(WallClockRange range) =>
      RangeDraft(start: range.start.value, end: range.end.value);

  final String start;
  final String end;

  RangeDraft copyWith({String? start, String? end}) =>
      RangeDraft(start: start ?? this.start, end: end ?? this.end);

  /// The range, or null when it has an [issue]. The end may be `24:00`,
  /// until midnight.
  WallClockRange? get range {
    final from = WallClockTime.parse(start).valueOrNull;
    final to = WallClockTime.parseEnd(end).valueOrNull;
    if (from == null || to == null) return null;
    return WallClockRange.of(from, to).valueOrNull;
  }

  /// What is wrong with this range alone (not with its neighbours), or
  /// null.
  RangeIssue? get issue {
    final from = WallClockTime.parse(start).valueOrNull;
    final to = WallClockTime.parseEnd(end).valueOrNull;
    if (from == null || to == null) return RangeIssue.invalidTime;
    if (to.isAfter(from)) return null;
    if (to.isBefore(from) && !to.isAfter(pastMidnightLimit)) {
      return RangeIssue.pastMidnight;
    }
    return RangeIssue.inverted;
  }

  @override
  bool operator ==(Object other) =>
      other is RangeDraft && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// One day as typed: open or closed, and its ranges.
@immutable
class DayDraft {
  const DayDraft({required this.open, this.ranges = const []});

  final bool open;
  final List<RangeDraft> ranges;

  DayDraft copyWith({bool? open, List<RangeDraft>? ranges}) =>
      DayDraft(open: open ?? this.open, ranges: ranges ?? this.ranges);

  @override
  bool operator ==(Object other) {
    if (other is! DayDraft ||
        other.open != open ||
        other.ranges.length != ranges.length) {
      return false;
    }
    for (var i = 0; i < ranges.length; i++) {
      if (other.ranges[i] != ranges[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(open, Object.hashAll(ranges));
}

/// Where a typed range has an issue: the day and the place of the range.
typedef RangeIssueAt = ({int weekday, int index, RangeIssue issue});

/// The week as typed in NGW-11 (and the work schedule of NGW-10), before it
/// is a [WeekHours]. A closed day keeps the ranges typed, so opening it
/// again brings them back.
@immutable
class HoursDraft {
  HoursDraft(Map<int, DayDraft> days)
    : days = Map.unmodifiable({
        for (final weekday in Weekdays.boardOrder)
          weekday: days[weekday] ?? const DayDraft(open: false),
      });

  /// The draft of [week]: an open day with its ranges, a closed day empty.
  factory HoursDraft.of(WeekHours week) => HoursDraft({
    for (final weekday in Weekdays.boardOrder)
      weekday: DayDraft(
        open: week.isOpen(weekday),
        ranges: [for (final range in week.of(weekday)) RangeDraft.of(range)],
      ),
  });

  /// The range a newly opened day starts with.
  static const RangeDraft newRange = RangeDraft(start: '09:00', end: '18:00');

  final Map<int, DayDraft> days;

  DayDraft day(int weekday) => days[weekday]!;

  HoursDraft _with(int weekday, DayDraft day) =>
      HoursDraft({...days, weekday: day});

  /// Opens or closes [weekday]; opening a day without ranges gives it
  /// [newRange].
  HoursDraft setOpen(int weekday, {required bool open}) {
    final current = day(weekday);
    final ranges = open && current.ranges.isEmpty
        ? const [newRange]
        : current.ranges;
    return _with(weekday, current.copyWith(open: open, ranges: ranges));
  }

  /// Changes the range [index] of [weekday].
  HoursDraft setRange(int weekday, int index, RangeDraft range) {
    final ranges = [...day(weekday).ranges];
    if (index < 0 || index >= ranges.length) return this;
    ranges[index] = range;
    return _with(weekday, day(weekday).copyWith(ranges: ranges));
  }

  /// Adds a range after the last one of [weekday] (from its end, one hour
  /// long, when that fits the day).
  HoursDraft addRange(int weekday) {
    final current = day(weekday);
    final last = current.ranges.isEmpty ? null : current.ranges.last.range;
    var next = newRange;
    if (last != null && last.end.hour < 23) {
      final start = last.end;
      next = RangeDraft(
        start: start.value,
        end: WallClockTime(start.hour + 1, start.minute).value,
      );
    }
    return _with(
      weekday,
      current.copyWith(open: true, ranges: [...current.ranges, next]),
    );
  }

  /// Takes out the range [index] of [weekday]; the last one closes the day.
  HoursDraft removeRange(int weekday, int index) {
    final ranges = [...day(weekday).ranges];
    if (index < 0 || index >= ranges.length) return this;
    ranges.removeAt(index);
    return _with(
      weekday,
      day(weekday).copyWith(open: ranges.isNotEmpty, ranges: ranges),
    );
  }

  /// Every typed range with an issue, in the order of the board. Empty
  /// means [toWeek] gives the week.
  List<RangeIssueAt> issues() {
    final found = <RangeIssueAt>[];
    for (final weekday in Weekdays.boardOrder) {
      final current = day(weekday);
      if (!current.open) continue;
      final parsed = <(int, WallClockRange)>[];
      for (final (index, draft) in current.ranges.indexed) {
        final issue = draft.issue;
        if (issue == null) {
          parsed.add((index, draft.range!));
        } else {
          found.add((weekday: weekday, index: index, issue: issue));
        }
      }
      for (final (index, range) in parsed) {
        final earlier = parsed.where((p) => p.$1 < index);
        if (earlier.any((p) => p.$2.overlaps(range))) {
          found.add((
            weekday: weekday,
            index: index,
            issue: RangeIssue.overlaps,
          ));
        }
      }
    }
    return found;
  }

  /// The week typed, or null while [issues] is not empty.
  WeekHours? toWeek() {
    if (issues().isNotEmpty) return null;
    return WeekHours([
      for (final weekday in Weekdays.boardOrder)
        if (day(weekday).open)
          for (final draft in day(weekday).ranges)
            HourRange(weekday: weekday, range: draft.range!),
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (other is! HoursDraft) return false;
    for (final weekday in Weekdays.boardOrder) {
      final mine = day(weekday);
      final theirs = other.day(weekday);
      // A closed day is the same whatever ranges it keeps typed.
      if (!mine.open && !theirs.open) continue;
      if (mine != theirs) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll([
    for (final weekday in Weekdays.boardOrder)
      if (day(weekday).open) day(weekday) else false,
  ]);
}
