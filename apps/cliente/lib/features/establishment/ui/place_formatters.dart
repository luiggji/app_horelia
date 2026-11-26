import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';

/// How the profile of a place writes prices and opening hours, in Brazilian
/// Portuguese (CLI-20 to CLI-25). Times, dates, lengths and lists are in
/// `app/l10n/formatters.dart`.

/// "09:00", from minutes after midnight.
String formatMinutesOfDay(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// The price of a service on its card: "R$ 60,00", with "a partir de" apart
/// in [servicePricePrefix], or "Sob avaliação".
String formatServicePrice(AppLocalizations l10n, Service service) =>
    service.priceMode == PriceMode.onRequest
    ? l10n.servicePriceOnRequest
    : service.price.format();

/// "a partir de" for a price that varies; null otherwise.
String? servicePricePrefix(AppLocalizations l10n, Service service) =>
    service.priceMode == PriceMode.from ? l10n.servicePriceFrom : null;

/// "09:00 às 19:00", "09:00 às 12:00 e 13:00 às 18:00" with a break, or
/// "Fechado" for a day without hours.
String formatDayHours(AppLocalizations l10n, DayHours? hours) =>
    hours == null || hours.isClosed
    ? l10n.placeClosed
    : formatList([
        for (final range in hours.ranges)
          l10n.aboutHoursRange(
            formatMinutesOfDay(range.start),
            formatMinutesOfDay(range.end),
          ),
      ], l10n.listAnd);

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
      ? l10n.placeClosesAt(formatTime(at))
      : l10n.placeOpensAt(formatSlot(l10n, at, nowUtc));
}
