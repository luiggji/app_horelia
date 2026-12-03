import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// How the hours and time off screens write their words. Every day and hour
/// is of the salon's zone, whose name is always written (R15).

const Set<String> _brasilia = {
  'America/Sao_Paulo',
  'America/Bahia',
  'America/Fortaleza',
  'America/Recife',
  'America/Belem',
  'America/Maceio',
  'America/Araguaina',
  'America/Santarem',
};

const Set<String> _amazonas = {
  'America/Manaus',
  'America/Cuiaba',
  'America/Campo_Grande',
  'America/Porto_Velho',
  'America/Boa_Vista',
};

const Set<String> _acre = {'America/Rio_Branco', 'America/Eirunepe'};

/// "horário de Brasília", or "fuso Europe/Lisbon" for a zone without a name
/// of its own.
String zoneLabel(AppLocalizations l10n, EstablishmentTimeZone zone) {
  final name = zone.name;
  final key = _brasilia.contains(name)
      ? 'brasilia'
      : _amazonas.contains(name)
      ? 'amazonas'
      : _acre.contains(name)
      ? 'acre'
      : name == 'America/Noronha'
      ? 'noronha'
      : 'other';
  return l10n.scheduleZoneName(key, name);
}

/// "segunda" (1) ... "domingo" (7).
String weekdayLower(AppLocalizations l10n, int weekday) =>
    l10n.weekdayName('d$weekday');

/// "Segunda" (1) ... "Domingo" (7).
String weekdayTitle(AppLocalizations l10n, int weekday) {
  final name = weekdayLower(l10n, weekday);
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

String _two(int value) => value.toString().padLeft(2, '0');

/// "24/12".
String dayMonthShort(SalonDate date) => '${_two(date.day)}/${_two(date.month)}';

/// "24/12/2026", the shape the date fields take.
String dateInput(SalonDate date) =>
    '${dayMonthShort(date)}/${date.year.toString().padLeft(4, '0')}';

/// Reads "24/12/2026" (or "24/12/26"); null for anything else or a day
/// that does not exist.
SalonDate? parseDateInput(String text) {
  final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{2}|\d{4})$')
      .firstMatch(text.trim());
  if (match == null) return null;
  final day = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  var year = int.parse(match[3]!);
  if (match[3]!.length == 2) year += 2000;
  return SalonDate.tryParse(
    '${year.toString().padLeft(4, '0')}-'
    '${_two(month)}-${_two(day)}',
  );
}

/// "Sáb, 13/12".
String shortDay(AppLocalizations l10n, SalonDate date) {
  final short = l10n.weekdayShort('d${date.weekday}');
  final weekday = short.isEmpty
      ? short
      : short[0] + short.substring(1).toLowerCase();
  return l10n.previewDay(weekday, _two(date.day), _two(date.month));
}

/// "Folga", "Férias", "Bloqueio do dia", "Outra ausência".
String timeOffKindName(AppLocalizations l10n, TimeOffKind kind) =>
    l10n.timeOffKindName(kind.name);

/// "a folga", "as férias", ...
String timeOffKindWithArticle(AppLocalizations l10n, TimeOffKind kind) =>
    l10n.timeOffKindWithArticle(kind.name);

/// "01/12 a 05/12 · dia inteiro", "Sáb, 13/12 · dia inteiro" or
/// "Qui, 18/12 · 14:00 às 17:00", in the salon's calendar.
String timeOffWhen(
  AppLocalizations l10n,
  TimeOff item,
  EstablishmentTimeZone zone,
) {
  final first = item.firstDay(zone);
  if (item.allDay) {
    final last = item.lastDay(zone);
    return first == last
        ? l10n.timeOffOneDay(shortDay(l10n, first))
        : l10n.timeOffDays(dayMonthShort(first), dayMonthShort(last));
  }
  final last = item.lastDay(zone);
  if (first != last) {
    return l10n.hoursClosureRange(
      '${dayMonthShort(first)} ${formatInstant(item.startsAt, zone)}',
      '${dayMonthShort(last)} ${formatInstant(item.endsAt, zone)}',
    );
  }
  return l10n.timeOffHours(
    shortDay(l10n, first),
    formatInstant(item.startsAt, zone),
    formatInstant(item.endsAt, zone),
  );
}

/// The warning under a range typed wrong.
String rangeIssueText(
  AppLocalizations l10n,
  RangeIssueAt at,
  HoursDraft draft,
) => switch (at.issue) {
  RangeIssue.invalidTime => l10n.hoursIssueInvalidTime,
  RangeIssue.inverted => l10n.hoursIssueInverted,
  RangeIssue.pastMidnight => l10n.hoursIssuePastMidnight,
  RangeIssue.overlaps => l10n.hoursIssueOverlaps(
    weekdayLower(l10n, at.weekday),
    draft.day(at.weekday).ranges[at.index].start,
  ),
};

/// One line for a refusal of the schedule functions; anything else falls
/// back to [salonRefusalLine].
String scheduleRefusalLine(AppLocalizations l10n, AppFailure failure) {
  if (failure is! ConflictFailure) return salonRefusalLine(l10n, failure);
  return switch (failure.code) {
    ConflictCodes.invalidWeekday => l10n.scheduleRefusalInvalidWeekday,
    ConflictCodes.invalidTimeRange => l10n.scheduleRefusalInvalidTimeRange,
    ConflictCodes.hoursOverlap => l10n.scheduleRefusalHoursOverlap,
    ConflictCodes.workScheduleOutsideBusinessHours =>
      l10n.scheduleRefusalOutsideHours,
    ConflictCodes.invalidClosureRange =>
      l10n.scheduleRefusalInvalidClosureRange,
    ConflictCodes.invalidTimeOffRange =>
      l10n.scheduleRefusalInvalidTimeOffRange,
    ConflictCodes.timeOffOverlaps => l10n.scheduleRefusalTimeOffOverlaps,
    ConflictCodes.staffInactive => l10n.scheduleRefusalStaffInactive,
    _ => salonRefusalLine(l10n, failure),
  };
}

/// "Ana e Paula", "Ana, Bia e Paula".
String joinNames(AppLocalizations l10n, List<String> names) {
  if (names.length <= 1) return names.join();
  return l10n.listAnd(
    names.sublist(0, names.length - 1).join(', '),
    names.last,
  );
}
