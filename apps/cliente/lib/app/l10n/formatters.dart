import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// How the app writes distances, ratings, days, times, lengths and lists,
/// in Brazilian Portuguese: the one place for it, so that every screen reads
/// the same. Days are relative to "now" in the time zone of the place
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

/// [formatDistance] of [meters], or null when the distance is not known
/// (no location, Q10a).
String? formatDistanceOrNull(AppLocalizations l10n, int? meters) =>
    meters == null ? null : formatDistance(l10n, meters);

/// The pieces that are there, joined by " · ": "Cabelo · Unhas · 450 m".
String joinDetails(Iterable<String?> parts) => [
  for (final part in parts)
    if (part != null && part.isNotEmpty) part,
].join(' · ');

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

/// Whether [a] and [b] are the same day of the calendar.
bool isSameDay(ZonedDateTime a, ZonedDateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Whether [day] is today in its own zone (the one of the place), seen from
/// [nowUtc]: never the day of the phone.
bool isToday(ZonedDateTime day, DateTime nowUtc) =>
    isSameDay(day, ZonedDateTime.fromUtc(nowUtc, day.zone));

/// "13 de novembro".
String formatLongDate(AppLocalizations l10n, ZonedDateTime day) =>
    l10n.dateLong(day.day, l10n.monthName('m${day.month}'));

/// "2 de nov." (and "2 de maio", which has no shorter form): a day that is
/// gone, on a past appointment or on a review.
String formatShortDate(AppLocalizations l10n, ZonedDateTime day) =>
    l10n.dateLong(day.day, l10n.monthAbbreviation('m${day.month}'));

/// "sex, 13 nov".
String formatWeekdayDate(AppLocalizations l10n, ZonedDateTime day) =>
    l10n.dateWeekdayShort(
      l10n.weekdayShort('d${day.weekday}'),
      day.day,
      l10n.monthShort('m${day.month}'),
    );

/// "quinta, 12 nov": the weekday in full and the day with the short month,
/// as in "Você pode cancelar ou remarcar até quinta, 12 nov".
String formatDeadlineDay(AppLocalizations l10n, ZonedDateTime day) =>
    l10n.dateWeekdayShort(
      l10n.weekdayName('d${day.weekday}'),
      day.day,
      l10n.monthShort('m${day.month}'),
    );

/// "sexta, 13 de novembro".
String formatLongWeekdayDate(AppLocalizations l10n, ZonedDateTime day) =>
    l10n.dateWeekdayLong(
      l10n.weekdayName('d${day.weekday}'),
      formatLongDate(l10n, day),
    );

/// "Novembro de 2026": the title of the calendar.
String formatMonthYear(AppLocalizations l10n, int year, int month) =>
    capitalize(l10n.monthYear(l10n.monthName('m$month'), year));

/// "40 min", "2h" or "1h15".
String formatDuration(AppLocalizations l10n, int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return l10n.durationMinutes(rest);
  if (rest == 0) return l10n.durationHours(hours);
  return l10n.durationHoursMinutes(hours, rest.toString().padLeft(2, '0'));
}

/// "Ana Paula e Bianca" or "manhã, tarde ou noite": [items] in a sentence,
/// with [join] between the last two (`l10n.listAnd` or `l10n.listOr`).
String formatList(
  List<String> items,
  String Function(String first, String last) join,
) {
  if (items.isEmpty) return '';
  if (items.length == 1) return items.single;
  final head = items.sublist(0, items.length - 1).join(', ');
  return join(head, items.last);
}

/// [text] with its first letter in uppercase.
String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

// Whole days from [from] to [to], both at midnight in the same zone. A day
// with a clock change has 23 or 25 hours, so the hours are rounded.
int _daysBetween(ZonedDateTime from, ZonedDateTime to) =>
    (to.utc.difference(from.utc).inHours / 24).round();
