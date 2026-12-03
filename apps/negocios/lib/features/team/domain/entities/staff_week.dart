import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/hour_range.dart';
import 'package:meta/meta.dart';

/// The work schedule of a professional beside the salon's hours, both in
/// the salon's zone (`get_salon_schedule`, NGW-10 "Jornada").
@immutable
class StaffWeek {
  const StaffWeek({
    required this.zone,
    this.businessHours = const [],
    this.workSchedule = const [],
    this.canEdit = false,
  });

  /// The salon's zone, always written on the screen (R15).
  final EstablishmentTimeZone zone;
  final List<HourRange> businessHours;
  final List<HourRange> workSchedule;

  /// The owner may change the work schedule.
  final bool canEdit;

  /// The ranges of [weekday] (0 = Sunday) in [week], in order.
  static List<HourRange> of(List<HourRange> week, int weekday) => [
    for (final line in week)
      if (line.weekday == weekday) line,
  ]..sort((a, b) => a.range.start.compareTo(b.range.start));
}
