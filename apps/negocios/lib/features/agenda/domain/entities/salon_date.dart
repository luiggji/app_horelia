import 'package:horelia_core/horelia_core.dart';
import 'package:meta/meta.dart';

/// A day of the salon's calendar, in its own time zone. Never the device's
/// day (CLAUDE.md, section 6, rule 7): "today" comes from the clock and the
/// zone of the salon.
@immutable
class SalonDate implements Comparable<SalonDate> {
  const SalonDate(this.year, this.month, this.day);

  /// The day of [instant] in [zone].
  factory SalonDate.of(DateTime instant, EstablishmentTimeZone zone) {
    final local = ZonedDateTime.fromUtc(instant.toUtc(), zone);
    return SalonDate(local.year, local.month, local.day);
  }

  /// Reads `YYYY-MM-DD`; null for anything else or a day that does not
  /// exist (rule 15: a bad date in a link opens today).
  static SalonDate? tryParse(String? value) {
    if (value == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      return null;
    }
    return SalonDate(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  /// 1 = Monday ... 7 = Sunday.
  int get weekday => _utc.weekday;

  SalonDate plusDays(int days) {
    final next = _utc.add(Duration(days: days));
    return SalonDate(next.year, next.month, next.day);
  }

  /// The Sunday that starts the week of this day (the salon week of the
  /// boards: DOM to SÁB).
  SalonDate get startOfWeek => plusDays(-(weekday % 7));

  /// The first instant of this day in [zone].
  DateTime startIn(EstablishmentTimeZone zone) =>
      ZonedDateTime.local(zone, year, month, day).utc;

  /// `YYYY-MM-DD`.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(SalonDate other) => _utc.compareTo(other._utc);

  bool isBefore(SalonDate other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) =>
      other is SalonDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}
