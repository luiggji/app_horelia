import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';

/// A time of day with no date, such as the salon opening at `08:00`.
///
/// The hours of a salon and the work schedules are wall-clock times in the
/// salon's own zone (spec 004, `time` columns), so they carry no day and no
/// zone: the zone is the salon's, written on the screen (spec 009, R15).
/// Valid from 00:00 to 23:59, as the database takes them, plus
/// [endOfDay] (`"24:00"`), which only ends a range: the database takes it as
/// the end of a range that goes until midnight (`ends_at <= '24:00'`).
@immutable
final class WallClockTime implements Comparable<WallClockTime> {
  /// [hour] from 0 to 23 and [minute] from 0 to 59.
  const WallClockTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24, 'hour out of range'),
      assert(minute >= 0 && minute < 60, 'minute out of range');

  const WallClockTime._endOfDay() : hour = 24, minute = 0;

  /// `"24:00"`: midnight at the end of the day. Only the end of a range
  /// ([parseEnd], [WallClockRange.of]); never a start nor a time alone.
  static const WallClockTime endOfDay = WallClockTime._endOfDay();

  /// Reads `"HH:MM"` (or the `"HH:MM:SS"` Postgres sends, whose seconds
  /// must be zero), from 00:00 to 23:59.
  static Result<WallClockTime> parse(String value) {
    final match = _pattern.firstMatch(value.trim());
    if (match == null) return const Failure(_invalid);
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final seconds = match.group(3);
    if (hour > 23 || minute > 59 || (seconds != null && seconds != '00')) {
      return const Failure(_invalid);
    }
    return Success(WallClockTime(hour, minute));
  }

  /// Reads the end of a range: what [parse] reads, or `"24:00"` (also
  /// `"24:00:00"`) as [endOfDay].
  static Result<WallClockTime> parseEnd(String value) {
    final text = value.trim();
    if (text == '24:00' || text == '24:00:00') return const Success(endOfDay);
    return parse(text);
  }

  static final RegExp _pattern = RegExp(r'^(\d{2}):(\d{2})(?::(\d{2}))?$');

  static const ValidationFailure _invalid = ValidationFailure(
    field: 'time',
    reason: ValidationReason.invalidFormat,
  );

  /// From 0 to 23; 24 only for [endOfDay].
  final int hour;

  /// From 0 to 59.
  final int minute;

  /// Minutes since midnight (1440 for [endOfDay]).
  int get minutesOfDay => hour * 60 + minute;

  /// `"24:00"`, the end of a range that goes until midnight.
  bool get isEndOfDay => hour == 24;

  /// Earlier in the day than [other].
  bool isBefore(WallClockTime other) => compareTo(other) < 0;

  /// Later in the day than [other].
  bool isAfter(WallClockTime other) => compareTo(other) > 0;

  /// `"HH:MM"`, the shape the database functions take.
  String get value =>
      '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(WallClockTime other) =>
      minutesOfDay.compareTo(other.minutesOfDay);

  @override
  bool operator ==(Object other) =>
      other is WallClockTime && other.minutesOfDay == minutesOfDay;

  @override
  int get hashCode => minutesOfDay.hashCode;

  @override
  String toString() => value;
}

/// A range of a day, from [start] to [end], in the salon's zone.
///
/// Only anticipates the refusals of the database (`invalid_time_range`): an
/// inverted or empty range, and one that would cross midnight, which has
/// no way to be written with two wall-clock times of the same day.
@immutable
final class WallClockRange {
  const WallClockRange._(this.start, this.end);

  /// The range from [start] to [end]; refused when [end] is not after
  /// [start] or [start] is [WallClockTime.endOfDay]. [end] may be
  /// [WallClockTime.endOfDay]: the range goes until midnight.
  static Result<WallClockRange> of(WallClockTime start, WallClockTime end) {
    if (start.isEndOfDay || !end.isAfter(start)) {
      return const Failure(
        ValidationFailure(
          field: 'timeRange',
          reason: ValidationReason.invalidFormat,
        ),
      );
    }
    return Success(WallClockRange._(start, end));
  }

  /// When it starts.
  final WallClockTime start;

  /// When it ends, always after [start].
  final WallClockTime end;

  /// How long it lasts.
  Duration get duration =>
      Duration(minutes: end.minutesOfDay - start.minutesOfDay);

  /// Whether this range and [other] share any minute (touching ends do not).
  bool overlaps(WallClockRange other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  /// Whether [other] is entirely inside this range.
  bool contains(WallClockRange other) =>
      !other.start.isBefore(start) && !other.end.isAfter(end);

  @override
  bool operator ==(Object other) =>
      other is WallClockRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '$start–$end';
}
