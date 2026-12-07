import 'package:horelia_core/horelia_core.dart';
import 'package:meta/meta.dart';

/// A range of hours on a weekday, in the salon's zone: one line of the
/// salon's hours or of a work schedule (`set_work_schedule`).
@immutable
class HourRange {
  const HourRange({required this.weekday, required this.range});

  /// 1 = Monday ... 7 = Sunday, as the database counts (ISO,
  /// `extract(isodow ...)`), the same as `DateTime.weekday`.
  final int weekday;
  final WallClockRange range;

  /// A day of the week as the database counts it, 1 to 7.
  static bool isWeekday(int weekday) => weekday >= 1 && weekday <= 7;

  @override
  bool operator ==(Object other) =>
      other is HourRange && other.weekday == weekday && other.range == range;

  @override
  int get hashCode => Object.hash(weekday, range);
}
