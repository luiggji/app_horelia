import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';

part 'appointment_dto.freezed.dart';

/// The place of an appointment, as `get_my_appointment` sends it
/// (contracts/rpc-cliente.md).
@freezed
abstract class AppointmentPlaceDto with _$AppointmentPlaceDto {
  const factory AppointmentPlaceDto({
    required String id,
    required String slug,
    required String name,
    required String initials,
    required String addressLine,

    /// `#RRGGBB`.
    String? accentColor,

    /// The path of the logo in the bucket of the catalog.
    String? logoPath,

    /// `+55...`.
    String? whatsappE164,
    @Default(true) bool acceptsBookings,
  }) = _AppointmentPlaceDto;

  factory AppointmentPlaceDto.read(Map<String, Object?> json) =>
      AppointmentPlaceDto(
        id: JsonFields.text(json, 'id'),
        slug: JsonFields.text(json, 'slug'),
        name: JsonFields.text(json, 'name'),
        initials: JsonFields.optionalText(json, 'initials') ?? '',
        addressLine: JsonFields.optionalText(json, 'address_line') ?? '',
        accentColor: JsonFields.optionalText(json, 'accent_color'),
        logoPath: JsonFields.optionalText(json, 'logo_path'),
        whatsappE164: JsonFields.optionalText(json, 'whatsapp_e164'),
        acceptsBookings: JsonFields.flag(
          json,
          'accepts_bookings',
          fallback: true,
        ),
      );
}

/// One service of an appointment.
@freezed
abstract class AppointmentServiceDto with _$AppointmentServiceDto {
  const factory AppointmentServiceDto({
    required String name,
    required DateTime startsAt,
    required int durationMinutes,
    required int priceCents,

    /// `fixed`, `from` or `on_evaluation`.
    required String priceMode,
    String? variantName,
    @Default(<String>[]) List<String> addonNames,
    String? professionalId,
    String? professionalName,
    String? imagePath,
  }) = _AppointmentServiceDto;

  factory AppointmentServiceDto.read(Map<String, Object?> json) =>
      AppointmentServiceDto(
        name: JsonFields.text(json, 'name'),
        startsAt: JsonFields.instant(json, 'starts_at'),
        durationMinutes: JsonFields.integer(json, 'duration_minutes'),
        priceCents: JsonFields.optionalInteger(json, 'price_cents') ?? 0,
        priceMode: JsonFields.optionalText(json, 'price_mode') ?? 'fixed',
        variantName: JsonFields.optionalText(json, 'variant_name'),
        addonNames: [
          for (final name in JsonFields.list(json, 'addon_names'))
            if (name is String && name.trim().isNotEmpty) name.trim(),
        ],
        professionalId: JsonFields.optionalText(json, 'professional_id'),
        professionalName: JsonFields.optionalText(json, 'professional_name'),
        imagePath: JsonFields.optionalText(json, 'image_path'),
      );
}

/// An appointment of the client: the answer of `get_my_appointment`,
/// `book_appointment` and the actions on it.
@freezed
abstract class AppointmentDto with _$AppointmentDto {
  const factory AppointmentDto({
    required String id,
    required String displayStatus,
    required DateTime startsAt,
    required DateTime endsAt,

    /// The IANA zone of the place.
    required String timezone,
    required AppointmentPlaceDto place,
    required List<AppointmentServiceDto> services,
    required int totalCents,
    required DateTime freeCancelUntil,
    required int cancelNoticeHours,
    required String reminderLead,
    required bool attendanceRequested,
    required bool lateRescheduleAvailable,
    String? note,
    int? rating,

    /// Spec 007: decided by the database (rule 17).
    @Default(false) bool canReview,
    DateTime? reviewDeadline,
    AppointmentReviewDto? review,

    /// Spec 008: the salon booked it (`booked_by_establishment`).
    @Default(false) bool bookedByEstablishment,
  }) = _AppointmentDto;

  factory AppointmentDto.read(Object? answer) {
    final json = JsonFields.object(answer, 'appointment');
    return AppointmentDto(
      id: JsonFields.text(json, 'id'),
      displayStatus: JsonFields.text(json, 'display_status'),
      startsAt: JsonFields.instant(json, 'starts_at'),
      endsAt: JsonFields.instant(json, 'ends_at'),
      timezone: JsonFields.text(json, 'timezone'),
      place: AppointmentPlaceDto.read(
        JsonFields.object(json['place'], 'place'),
      ),
      services: [
        for (final service in JsonFields.objects(json, 'services'))
          AppointmentServiceDto.read(service),
      ],
      totalCents: JsonFields.optionalInteger(json, 'total_cents') ?? 0,
      freeCancelUntil: JsonFields.instant(json, 'free_cancel_until'),
      cancelNoticeHours: JsonFields.integer(json, 'cancel_notice_hours'),
      reminderLead:
          JsonFields.optionalText(json, 'reminder_lead') ?? 'hours_24',
      attendanceRequested: JsonFields.flag(
        json,
        'attendance_requested',
        fallback: false,
      ),
      lateRescheduleAvailable: JsonFields.flag(
        json,
        'late_reschedule_available',
        fallback: false,
      ),
      note: JsonFields.optionalText(json, 'note'),
      rating: JsonFields.optionalInteger(json, 'rating'),
      canReview: JsonFields.flag(json, 'can_review', fallback: false),
      reviewDeadline: JsonFields.optionalInstant(json, 'review_deadline'),
      bookedByEstablishment: JsonFields.flag(
        json,
        'booked_by_establishment',
        fallback: false,
      ),
      review: json['review'] == null
          ? null
          : AppointmentReviewDto.read(JsonFields.object(json['review'])),
    );
  }
}

/// Her review of an appointment, as `appointment_json` sends it (spec 007,
/// contracts/rpc-cliente.md, "Cartões de Anteriores").
@freezed
abstract class AppointmentReviewDto with _$AppointmentReviewDto {
  const factory AppointmentReviewDto({
    required String id,

    /// `published`, `replaced`, `cancelled_no_show` or `taken_down`.
    required String status,
    required int rating,
    required DateTime publishedAt,
    String? takenDownReason,
    DateTime? replacedByPublishedAt,
  }) = _AppointmentReviewDto;

  factory AppointmentReviewDto.read(Map<String, Object?> json) =>
      AppointmentReviewDto(
        id: JsonFields.text(json, 'id'),
        status: JsonFields.text(json, 'status'),
        rating: JsonFields.integer(json, 'rating'),
        publishedAt: JsonFields.instant(json, 'published_at'),
        takenDownReason: JsonFields.optionalText(json, 'taken_down_reason'),
        replacedByPublishedAt: JsonFields.optionalInstant(
          json,
          'replaced_by_published_at',
        ),
      );
}

/// A day she is on the waitlist for.
@freezed
abstract class WaitlistItemDto with _$WaitlistItemDto {
  const factory WaitlistItemDto({
    required String id,
    required String placeName,
    required String serviceName,

    /// The day of the calendar of the place, as midnight UTC of that date.
    required DateTime localDate,

    /// `morning`, `afternoon` or `evening`.
    required List<String> periods,

    /// The IANA zone of the place.
    required String timezone,
    String? professionalName,
  }) = _WaitlistItemDto;

  factory WaitlistItemDto.read(Map<String, Object?> json) => WaitlistItemDto(
    id: JsonFields.text(json, 'id'),
    placeName: JsonFields.text(json, 'place_name'),
    serviceName: JsonFields.text(json, 'service_name'),
    localDate: JsonFields.date(json, 'local_date'),
    periods: [
      for (final period in JsonFields.list(json, 'periods'))
        if (period is String) period,
    ],
    timezone: JsonFields.text(json, 'timezone'),
    professionalName: JsonFields.optionalText(json, 'professional_name'),
  );
}

/// The answer of `list_my_appointments`.
@freezed
abstract class MyAppointmentsDto with _$MyAppointmentsDto {
  const factory MyAppointmentsDto({
    required List<AppointmentDto> appointments,
    @Default(<WaitlistItemDto>[]) List<WaitlistItemDto> waitlist,
  }) = _MyAppointmentsDto;

  factory MyAppointmentsDto.read(Object? answer) {
    final json = JsonFields.object(answer);
    return MyAppointmentsDto(
      appointments: [
        for (final item in JsonFields.list(json, 'appointments'))
          AppointmentDto.read(item),
      ],
      waitlist: [
        for (final item in JsonFields.objects(json, 'waitlist'))
          WaitlistItemDto.read(item),
      ],
    );
  }
}
