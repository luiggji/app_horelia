import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';

part 'notification_dto.freezed.dart';

/// One notification of `list_my_notifications` (contracts/rpc-cliente.md).
@freezed
abstract class NotificationDto with _$NotificationDto {
  const factory NotificationDto({
    required String id,

    /// A value of `public.notification_kind`.
    required String kind,
    required String title,
    required String body,
    required DateTime deliveredAt,

    /// The IANA zone of the place it is about.
    required String timezone,
    required bool read,
    required bool hasOffer,
    String? placeSlug,
    String? appointmentId,

    /// Spec 008: the request of `client_merge_request`.
    String? mergeRequestId,
  }) = _NotificationDto;

  factory NotificationDto.read(Map<String, Object?> json) => NotificationDto(
    id: JsonFields.text(json, 'id'),
    kind: JsonFields.text(json, 'kind'),
    title: JsonFields.optionalText(json, 'title') ?? '',
    body: JsonFields.optionalText(json, 'body') ?? '',
    deliveredAt: JsonFields.instant(json, 'delivered_at'),
    timezone: JsonFields.text(json, 'timezone'),
    read: JsonFields.flag(json, 'read', fallback: false),
    hasOffer: JsonFields.flag(json, 'has_offer', fallback: false),
    placeSlug: JsonFields.optionalText(json, 'place_slug'),
    appointmentId: JsonFields.optionalText(json, 'appointment_id'),
    mergeRequestId: _mergeRequestId(json),
  );

  /// `merge_request_id` of the `payload` (spec 008, contracts/rpc-cliente.md),
  /// or beside the other ids; null when there is none.
  static String? _mergeRequestId(Map<String, Object?> json) {
    final payload = json['payload'];
    if (payload is Map) {
      final id = JsonFields.optionalText(
        Map<String, Object?>.from(payload),
        'merge_request_id',
      );
      if (id != null) return id;
    }
    return JsonFields.optionalText(json, 'merge_request_id');
  }

  /// The answer of `list_my_notifications`: a list, or an object with the
  /// list under `notifications`.
  static List<NotificationDto> readList(Object? answer) {
    final items = answer is List
        ? answer
        : JsonFields.list(JsonFields.object(answer), 'notifications');
    return [
      for (final item in items)
        NotificationDto.read(JsonFields.object(item, 'notification')),
    ];
  }
}

/// The answer of `get_waitlist_offer`: the request of the time that opened,
/// or `{ "status": "expired" }`.
@freezed
abstract class WaitlistOfferDto with _$WaitlistOfferDto {
  const factory WaitlistOfferDto({
    required bool expired,
    String? slug,

    /// The lines of the request, as `p_lines` (`service_id`, `variant_id`,
    /// `addon_ids`, `staff_member_id`).
    @Default(<Map<String, Object?>>[]) List<Map<String, Object?>> lines,

    /// The day of the calendar of the place, as midnight UTC of that date.
    DateTime? date,
    String? timezone,
  }) = _WaitlistOfferDto;

  factory WaitlistOfferDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'offer');
    if (JsonFields.optionalText(json, 'status') == 'expired') {
      return const WaitlistOfferDto(expired: true);
    }
    final date =
        JsonFields.optionalText(json, 'date') ??
        JsonFields.optionalText(json, 'local_date');
    return WaitlistOfferDto(
      expired: false,
      slug: JsonFields.text(json, 'slug'),
      lines: JsonFields.objects(json, 'lines'),
      date: date == null ? null : JsonFields.parseDate(date),
      timezone: JsonFields.text(json, 'timezone'),
    );
  }
}
