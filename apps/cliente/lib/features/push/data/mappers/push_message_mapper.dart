import 'package:horelia_cliente/features/push/data/models/push_message_dto.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_core/horelia_core.dart';

/// Turns the `data` of a push into a [PushMessage]. A message of another
/// version, of a kind the app does not know or with a field missing is
/// dropped (null): it never shows half.
abstract final class PushMessageMapper {
  /// The only version of the message this app reads.
  static const String version = '1';

  static PushMessage? toMessage(PushMessageDto dto) {
    if (dto.version != version) return null;
    final kind = kindOf(dto.kind);
    final notificationId = dto.notificationId;
    final deviceId = dto.deviceId;
    final place = dto.establishmentName;
    final zone = dto.timezone;
    final expiresAt = _instant(dto.expiresAt);
    if (kind == null ||
        notificationId == null ||
        deviceId == null ||
        place == null ||
        zone == null ||
        expiresAt == null ||
        EstablishmentTimeZone.parse(zone) is Failure) {
      return null;
    }
    final startsAt = _instant(dto.startsAt);
    final appointmentId = dto.appointmentId;
    final localDate = _date(dto.localDate);
    final period = dto.periodLabel;
    final mergeRequestId = dto.mergeRequestId;
    final complete = switch (kind) {
      PushKind.appointmentReminder ||
      PushKind.appointmentCancelled ||
      PushKind.appointmentBookedByEstablishment ||
      PushKind.appointmentRescheduledByEstablishment =>
        startsAt != null && appointmentId != null,
      // The request only (contracts/avisos.md): never the counts or the
      // salon's note.
      PushKind.clientMergeRequest => mergeRequestId != null,
      // Hour and place only (Q7): the visit to review, never the service.
      PushKind.reviewInvitation => appointmentId != null,
      PushKind.waitlistOpening => localDate != null && period != null,
    };
    if (!complete) return null;
    return PushMessage(
      notificationId: notificationId,
      kind: kind,
      deviceId: deviceId,
      establishmentName: place,
      timezone: zone,
      expiresAt: expiresAt,
      startsAt: startsAt,
      appointmentId: appointmentId,
      askAttendance: switch (dto.askAttendance?.toLowerCase()) {
        '1' || 'true' => true,
        _ => false,
      },
      localDate: localDate,
      periodLabel: period,
      mergeRequestId: mergeRequestId,
    );
  }

  /// `public.notification_kind` of the kinds that go by push; null for any
  /// other.
  static PushKind? kindOf(String? value) => switch (value) {
    'appointment_reminder' => PushKind.appointmentReminder,
    'appointment_cancelled_by_establishment' => PushKind.appointmentCancelled,
    'waitlist_opening' => PushKind.waitlistOpening,
    'review_invitation' => PushKind.reviewInvitation,
    'appointment_booked_by_establishment' =>
      PushKind.appointmentBookedByEstablishment,
    'appointment_rescheduled_by_establishment' =>
      PushKind.appointmentRescheduledByEstablishment,
    'client_merge_request' => PushKind.clientMergeRequest,
    _ => null,
  };

  /// The kind as the database writes it, the inverse of [kindOf].
  static String kindName(PushKind kind) => switch (kind) {
    PushKind.appointmentReminder => 'appointment_reminder',
    PushKind.appointmentCancelled => 'appointment_cancelled_by_establishment',
    PushKind.waitlistOpening => 'waitlist_opening',
    PushKind.reviewInvitation => 'review_invitation',
    PushKind.appointmentBookedByEstablishment =>
      'appointment_booked_by_establishment',
    PushKind.appointmentRescheduledByEstablishment =>
      'appointment_rescheduled_by_establishment',
    PushKind.clientMergeRequest => 'client_merge_request',
  };

  /// An instant with its zone (`Z` or an offset), read in UTC. One with no
  /// zone would be read in the zone of the phone: dropped (FR-028).
  static DateTime? _instant(String? value) =>
      switch (DateTime.tryParse(value ?? '')) {
        final parsed? when parsed.isUtc => parsed,
        _ => null,
      };

  /// `2026-12-05`.
  static ({int year, int month, int day})? _date(String? value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value ?? '');
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final check = DateTime.utc(year, month, day);
    if (check.month != month || check.day != day) return null;
    return (year: year, month: month, day: day);
  }
}
