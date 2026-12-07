import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// A phone as the salon reads it: `(43) 98888-7777` for a Brazilian mobile,
/// the E.164 for another country.
String formatPhone(String? e164) {
  if (e164 == null) return '';
  if (e164.startsWith('+55') && e164.length == 14) {
    final digits = e164.substring(3);
    return '(${digits.substring(0, 2)}) '
        '${digits.substring(2, 7)}-${digits.substring(7)}';
  }
  return e164;
}

/// The line of a refusal of "Marcar": `client_overlap` says when her other
/// appointment is; anything else is [salonBookingRefusalLine].
String bookingRefusalLine(
  AppLocalizations l10n,
  AppFailure failure, {
  required EstablishmentTimeZone zone,
  String? clientName,
}) {
  if (failure
      case ConflictFailure(code: ConflictCodes.clientOverlap, :final detail?)
      when clientName != null) {
    final at = DateTime.tryParse(detail);
    if (at != null) {
      return l10n.bookClientOverlap(clientName, formatInstant(at, zone));
    }
  }
  return salonBookingRefusalLine(l10n, failure);
}

/// What a commitment in the way of a fit-in is: the client of this salon,
/// a block, a time off, or only "Ocupado" (another salon, FR-009).
String conflictWhat(AppLocalizations l10n, AgendaConflictItem item) =>
    switch (item.kind) {
      'appointment' when item.clientName != null => item.clientName!,
      'block' => l10n.bookConflictBlock,
      'time_off' => l10n.bookConflictTimeOff,
      _ => l10n.bookBusyElsewhere,
    };
