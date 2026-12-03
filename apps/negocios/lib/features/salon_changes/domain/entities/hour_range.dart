import 'package:horelia_core/horelia_core.dart';
import 'package:meta/meta.dart';

/// A range of hours on a weekday, in the salon's zone: one line of the
/// salon's hours or of a work schedule (`set_work_schedule`).
@immutable
class HourRange {
  const HourRange({required this.weekday, required this.range});

  /// 0 = Sunday ... 6 = Saturday, as the database counts.
  final int weekday;
  final WallClockRange range;

  @override
  bool operator ==(Object other) =>
      other is HourRange && other.weekday == weekday && other.range == range;

  @override
  int get hashCode => Object.hash(weekday, range);
}
