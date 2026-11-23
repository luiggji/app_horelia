import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// How the profile of a place writes durations, prices, dates and hours, in
/// Brazilian Portuguese (CLI-20 to CLI-25).

/// "45 min", "2h" or "2h30".
String formatDuration(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.durationMinutes(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0
      ? l10n.durationHours(hours)
      : l10n.durationHoursMinutes(hours, rest.toString().padLeft(2, '0'));
}

/// "09:00", from minutes after midnight.
String formatClock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// "09:00", the wall time of [time] in its zone.
String formatWallTime(ZonedDateTime time) =>
    formatClock(time.hour * 60 + time.minute);

/// A free time as the profile writes it: "hoje às 15:00", "amanhã às 09:00".
String formatFreeSlot(
  AppLocalizations l10n,
  ZonedDateTime slot,
  DateTime nowUtc,
) => l10n.slotAt(formatRelativeDay(l10n, slot, nowUtc), formatWallTime(slot));

/// Whether [slot] is today in its own zone, seen from [nowUtc].
bool isToday(ZonedDateTime slot, DateTime nowUtc) {
  final now = ZonedDateTime.fromUtc(nowUtc, slot.zone);
  return now.year == slot.year &&
      now.month == slot.month &&
      now.day == slot.day;
}

/// "2 de nov.", the day [instant] falls on in [zone].
String formatShortDate(
  AppLocalizations l10n,
  DateTime instant,
  EstablishmentTimeZone zone,
) {
  final day = ZonedDateTime.fromUtc(instant, zone);
  return l10n.shortDate(day.day, l10n.monthAbbreviation('m${day.month}'));
}

/// The price of a service on its card: "R$ 60,00", with "a partir de" apart
/// in [servicePricePrefix], or "Sob avaliação".
String formatServicePrice(AppLocalizations l10n, Service service) =>
    service.priceMode == PriceMode.onRequest
    ? l10n.servicePriceOnRequest
    : service.price.format();

/// "a partir de" for a price that varies; null otherwise.
String? servicePricePrefix(AppLocalizations l10n, Service service) =>
    service.priceMode == PriceMode.from ? l10n.servicePriceFrom : null;

/// "09:00 às 19:00", or "Fechado" for a day without hours.
String formatDayHours(AppLocalizations l10n, DayHours? hours) =>
    hours == null || hours.isClosed
    ? l10n.placeClosed
    : l10n.aboutHoursRange(
        formatClock(hours.opensAt!),
        formatClock(hours.closesAt!),
      );

/// What comes after "Aberto" or "Fechado": "fecha às 19:00", "abre amanhã
/// às 09:00". Null when the place has no opening hours at all.
String? formatStatusChange(
  AppLocalizations l10n,
  OpenStatus status,
  DateTime nowUtc,
) {
  final at = status.changesAt;
  if (at == null) return null;
  return status.isOpen
      ? l10n.placeClosesAt(formatWallTime(at))
      : l10n.placeOpensAt(formatFreeSlot(l10n, at, nowUtc));
}

/// "Pix, cartão e dinheiro".
String formatList(AppLocalizations l10n, List<String> items) {
  if (items.isEmpty) return '';
  if (items.length == 1) return items.single;
  final head = items.sublist(0, items.length - 1).join(', ');
  return l10n.listAnd(head, items.last);
}
