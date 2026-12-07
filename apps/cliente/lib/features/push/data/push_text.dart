import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// The title and the text of a notification (FR-003, Q7): the kind, the
/// day, the time in the zone of the place and the name of the place; never
/// the service, the professional or the address.
typedef PushTexts = ({String title, String body});

/// Writes the short text of a push at the moment it shows, in pt-BR (the
/// texts of the ARB, whatever the language of the phone). The day is
/// "hoje", "amanhã" or the weekday with the date, seen from the clock in the
/// zone of the place, never in the zone of the phone (ADR-0016).
class PushText {
  const PushText(this._l10n, {required this._clock});

  final AppLocalizations _l10n;
  final Clock _clock;

  PushTexts of(PushMessage message) {
    final zone = switch (EstablishmentTimeZone.parse(message.timezone)) {
      Success(:final value) => value,
      Failure() => EstablishmentTimeZone.saoPaulo,
    };
    final place = message.establishmentName;
    switch (message.kind) {
      case PushKind.appointmentReminder ||
          PushKind.appointmentCancelled ||
          PushKind.appointmentBookedByEstablishment ||
          PushKind.appointmentRescheduledByEstablishment:
        final start = ZonedDateTime.fromUtc(
          message.startsAt ?? message.expiresAt,
          zone,
        );
        final day = dayOf(start);
        final time = formatTime(start);
        return switch (message.kind) {
          PushKind.appointmentReminder => (
            title: _l10n.pushReminderTitle(day, time, place),
            body: message.askAttendance
                ? _l10n.pushReminderAskBody
                : _l10n.pushReminderBody,
          ),
          PushKind.appointmentBookedByEstablishment => (
            title: _l10n.pushBookedTitle(day, time, place),
            body: _l10n.pushBookedBody,
          ),
          // The new time only: the old one stays in the notice of the list.
          PushKind.appointmentRescheduledByEstablishment => (
            title: _l10n.pushRescheduledTitle(day, time, place),
            body: _l10n.pushRescheduledBody,
          ),
          _ => (
            title: _l10n.pushCancelledTitle(day, time, place),
            body: _l10n.pushCancelledBody,
          ),
        };
      // The request only, never the counts or the note of the salon.
      case PushKind.clientMergeRequest:
        return (
          title: _l10n.pushMergeRequestTitle,
          body: _l10n.pushMergeRequest(place),
        );
      // The same neutral sentence as the notice, without the service
      // (avisos.md).
      case PushKind.reviewInvitation:
        return (
          title: _l10n.pushReviewInvitationTitle,
          body: _l10n.pushReviewInvitation(place),
        );
      case PushKind.waitlistOpening:
        final date = message.localDate;
        final day = date == null
            ? ''
            : dayOf(ZonedDateTime.local(zone, date.year, date.month, date.day));
        return (
          title: _l10n.pushWaitlistTitle(day, message.periodLabel ?? '', place),
          body: _l10n.pushWaitlistBody,
        );
    }
  }

  /// "hoje", "amanhã" or "sexta, 5/12": [day] against today in its own zone.
  String dayOf(ZonedDateTime day) {
    final today = ZonedDateTime.fromUtc(_clock.nowUtc(), day.zone).startOfDay();
    final target = day.startOfDay();
    // Days of the calendar, not 24-hour periods: a change of the clock in
    // the zone does not move the day.
    final ahead = DateTime.utc(
      target.year,
      target.month,
      target.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    if (ahead == 0) return _l10n.dayToday;
    if (ahead == 1) return _l10n.dayTomorrow;
    return _l10n.pushWeekdayDate(
      _l10n.weekdayName('d${day.weekday}'),
      day.day,
      day.month,
    );
  }
}
