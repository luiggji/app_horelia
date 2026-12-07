import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// How Horélia Negócios writes times, days and roles, in Brazilian
/// Portuguese. Always in the salon's zone, never the device's (CLAUDE.md,
/// section 6, rule 7).

/// "09:30".
String formatTime(ZonedDateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// "09:30" for [instant] in [zone].
String formatInstant(DateTime instant, EstablishmentTimeZone zone) =>
    formatTime(ZonedDateTime.fromUtc(instant, zone));

/// "09:30" for [minute] of the day.
String formatMinute(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:'
    '${(minute % 60).toString().padLeft(2, '0')}';

/// Minutes from the start of the salon's day of [instant].
int minuteOfDay(DateTime instant, EstablishmentTimeZone zone) {
  final local = ZonedDateTime.fromUtc(instant, zone);
  return local.hour * 60 + local.minute;
}

String _capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// "Sexta, 27 de novembro".
String formatLongDay(AppLocalizations l10n, SalonDate date) => _capitalize(
  l10n.dateWeekdayLong(
    l10n.weekdayName('d${date.weekday}'),
    date.day,
    l10n.monthName('m${date.month}'),
  ),
);

/// "27 de novembro".
String formatDayMonth(AppLocalizations l10n, SalonDate date) =>
    l10n.dateLong(date.day, l10n.monthName('m${date.month}'));

/// "31/12", as the trial reads its last day (spec 010, NGW-36).
String formatShortDay(SalonDate date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}';

/// "1 de dezembro" for an instant in [zone].
String formatInstantDay(
  AppLocalizations l10n,
  DateTime instant,
  EstablishmentTimeZone zone,
) => formatDayMonth(l10n, SalonDate.of(instant, zone));

/// "22 a 28 de novembro", or "29 de novembro a 5 de dezembro".
String formatWeekRange(AppLocalizations l10n, SalonDate start) {
  final end = start.plusDays(6);
  final first = start.month == end.month
      ? '${start.day}'
      : formatDayMonth(l10n, start);
  return l10n.weekRange(first, formatDayMonth(l10n, end));
}

/// "Hoje", "Ontem" or "25 nov" for the history and the unclosed list.
String formatRelativeShort(
  AppLocalizations l10n,
  SalonDate date,
  SalonDate today,
) {
  if (date == today) return _capitalize(l10n.todayLower);
  if (date == today.plusDays(-1)) return _capitalize(l10n.yesterdayLower);
  return l10n.dateShort(date.day, l10n.monthShort('m${date.month}'));
}

/// "Dona", "Gerência", "Profissional".
String roleLabel(AppLocalizations l10n, MembershipRole role) => switch (role) {
  MembershipRole.owner => l10n.roleOwner,
  MembershipRole.manager => l10n.roleManager,
  MembershipRole.professional => l10n.roleProfessional,
};

/// The initials of a name: "Studio Bela Flor" → "SB", "Ana" → "AN".
String initialsOf(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return '';
  if (words.length == 1) {
    final word = words.single;
    return word.substring(0, word.length < 2 ? word.length : 2).toUpperCase();
  }
  return (words.first[0] + words.last[0]).toUpperCase();
}

/// The short name of the week cell: first name and the initial of the last
/// one ("Fernanda L.").
String shortName(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.length < 2) return name.trim();
  return '${words.first} ${words.last[0]}.';
}
