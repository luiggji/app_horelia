import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// How the app writes the day, the time and the length of an appointment,
/// in Brazilian Portuguese. Every date is read in the time zone it carries
/// (the one of the place), never in the device's (CLAUDE.md, section 6,
/// rule 7).

/// "09:30": the time with two digits, as on the time chips and the ticket.
String formatClock(ZonedDateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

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
