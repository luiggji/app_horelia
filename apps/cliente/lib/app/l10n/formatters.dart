import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// How the app writes distances, ratings, days and times, in Brazilian
/// Portuguese. Days are relative to "now" in the time zone of the place
/// (CLAUDE.md, section 6, rule 7), never to the device.

/// "450 m" up to a kilometer, then "1,2 km".
String formatDistance(AppLocalizations l10n, int meters) {
  if (meters < 1000) return l10n.distanceInMeters(meters);
  final km = (meters / 100).round() / 10;
  final text = km == km.roundToDouble()
      ? km.toStringAsFixed(0)
      : km.toStringAsFixed(1).replaceAll('.', ',');
  return l10n.distanceInKm(text);
}

/// "4,9".
String formatRating(double rating) =>
    rating.toStringAsFixed(1).replaceAll('.', ',');

/// "09:30": hour and minute always with two figures, the same on every
/// screen (cards, chips, tickets and notifications).
String formatTime(ZonedDateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// "hoje", "amanhã", the weekday within a week, or "25/11".
String formatRelativeDay(
  AppLocalizations l10n,
  ZonedDateTime day,
  DateTime nowUtc,
) {
  final today = ZonedDateTime.fromUtc(nowUtc, day.zone).startOfDay();
  final ahead = _daysBetween(today, day.startOfDay());
  if (ahead == 0) return l10n.dayToday;
  if (ahead == 1) return l10n.dayTomorrow;
  if (ahead > 1 && ahead < 7) return l10n.weekdayName('d${day.weekday}');
  return '${day.day.toString().padLeft(2, '0')}/'
      '${day.month.toString().padLeft(2, '0')}';
}

/// The next free time of a place: "hoje às 16:30".
String formatSlot(AppLocalizations l10n, ZonedDateTime slot, DateTime nowUtc) =>
    l10n.slotAt(formatRelativeDay(l10n, slot, nowUtc), formatTime(slot));

/// The day and time of an appointment: "Hoje, às 16:00".
String formatDayTime(
  AppLocalizations l10n,
  ZonedDateTime start,
  DateTime nowUtc,
) => capitalize(
  l10n.dayCommaTime(formatRelativeDay(l10n, start, nowUtc), formatTime(start)),
);

/// [text] with its first letter in uppercase.
String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

// Whole days from [from] to [to], both at midnight in the same zone. A day
// with a clock change has 23 or 25 hours, so the hours are rounded.
int _daysBetween(ZonedDateTime from, ZonedDateTime to) =>
    (to.utc.difference(from.utc).inHours / 24).round();
