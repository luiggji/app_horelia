import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/waitlist_offer.dart';
import 'package:horelia_core/horelia_core.dart';

/// Turns the answers of the notification functions into entities.
abstract final class NotificationMapper {
  /// The notifications the app knows how to show, newest first. A kind the
  /// app does not know yet (a newer back end) is left out, never shown
  /// half.
  static List<NotificationItem> toItems(List<NotificationDto> dtos) {
    final items = [
      for (final dto in dtos)
        if (kind(dto.kind) case final kind?)
          NotificationItem(
            id: dto.id,
            kind: kind,
            title: dto.title,
            body: dto.body,
            sentAt: ZonedDateTime.fromUtc(
              dto.deliveredAt,
              AppointmentMapper.timeZone(dto.timezone),
            ),
            read: dto.read,
            placeSlug: dto.placeSlug,
            appointmentId: dto.appointmentId,
            mergeRequestId: dto.mergeRequestId,
            hasOffer: dto.hasOffer,
          ),
    ]..sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return items;
  }

  /// `public.notification_kind` for the client; null for one the app does
  /// not show.
  static NotificationKind? kind(String value) => switch (value) {
    'appointment_confirmed' => NotificationKind.appointmentConfirmed,
    'appointment_reminder' => NotificationKind.appointmentReminder,
    'appointment_cancelled_by_establishment' =>
      NotificationKind.appointmentCancelledByEstablishment,
    'waitlist_opening' => NotificationKind.waitlistOpening,
    'review_invitation' => NotificationKind.reviewInvitation,
    'review_replied' => NotificationKind.reviewReply,
    'care_reminder' => NotificationKind.careReminder,
    'appointment_booked_by_establishment' =>
      NotificationKind.appointmentBookedByEstablishment,
    'appointment_rescheduled_by_establishment' =>
      NotificationKind.appointmentRescheduledByEstablishment,
    'client_merge_request' => NotificationKind.clientMergeRequest,
    _ => null,
  };

  /// The preferences she chose (`get_notification_preferences`, spec 006):
  /// `{ "reminder_lead", "waitlist_opening", "push", "email",
  /// "review_invitation" }`. A field
  /// that does not come takes the default of Q3.
  static NotificationPreferences toPreferences(Object? answer) {
    final json = JsonFields.object(answer, 'preferences');
    return NotificationPreferences(
      reminderLead: AppointmentMapper.reminderLead(
        JsonFields.optionalText(json, 'reminder_lead') ?? 'hours_24',
      ),
      waitlist: JsonFields.flag(json, 'waitlist_opening', fallback: true),
      push: JsonFields.flag(json, 'push', fallback: true),
      email: JsonFields.flag(json, 'email', fallback: true),
      reviewInvitation: JsonFields.flag(
        json,
        'review_invitation',
        fallback: true,
      ),
    );
  }

  /// The key of `set_notification_preference` for [key].
  static String preferenceKey(PreferenceKey key) => switch (key) {
    PreferenceKey.waitlist => 'waitlist_opening',
    PreferenceKey.push => 'push',
    PreferenceKey.email => 'email',
    PreferenceKey.reviewInvitation => 'review_invitation',
  };

  /// The channels on today. The list of the app is always on.
  static NotificationChannels toChannels(Object? answer) {
    final json = JsonFields.object(answer, 'channels');
    return NotificationChannels(
      email: JsonFields.flag(json, 'email', fallback: false),
      whatsapp: JsonFields.flag(json, 'whatsapp', fallback: false),
      push: JsonFields.flag(json, 'push', fallback: false),
    );
  }

  /// The time that opened, as the booking opens it: each line as a
  /// `ServiceChoice.code` and who she was waiting for (the first line that
  /// names someone; the booking link carries one professional). A request
  /// with no day or no service is over for the app.
  static WaitlistOffer toOffer(WaitlistOfferDto dto) {
    final slug = dto.slug;
    final date = dto.date;
    if (dto.expired || slug == null || date == null) {
      return const WaitlistOffer.expired();
    }
    final codes = <String>[];
    String? professionalId;
    for (final line in dto.lines) {
      final service = JsonFields.optionalText(line, 'service_id');
      if (service == null) continue;
      final variant = JsonFields.optionalText(line, 'variant_id');
      final addOns = [
        for (final addOn in JsonFields.list(line, 'addon_ids'))
          if (addOn is String && addOn.isNotEmpty) addOn,
      ];
      codes.add(
        variant == null && addOns.isEmpty
            ? service
            : [service, variant ?? '', ...addOns].join('~'),
      );
      professionalId ??= JsonFields.optionalText(line, 'staff_member_id');
    }
    if (codes.isEmpty) return const WaitlistOffer.expired();
    final zoneName = dto.timezone;
    if (zoneName == null) return const WaitlistOffer.expired();
    final zone = AppointmentMapper.timeZone(zoneName);
    return WaitlistOffer.open(
      slug: slug,
      serviceCodes: codes,
      day: ZonedDateTime.local(zone, date.year, date.month, date.day),
      professionalId: professionalId,
    );
  }
}
