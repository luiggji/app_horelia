import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

/// Turns the appointments of the agenda functions into entities
/// (contracts/rpc-cliente.md, "Agendamentos da cliente"). Every instant
/// comes in UTC and is read in the zone the answer itself brings, never in
/// the one of the device.
abstract final class AppointmentMapper {
  /// The color of the place when it chose none: the Framboesa of Horélia,
  /// as 0xAARRGGBB (a value of the data, not a color of the interface).
  static const int defaultAccent = 0xFFB63B64;

  /// An appointment. [mediaUrl] turns a path of the bucket of the catalog
  /// into its address.
  static Appointment toAppointment(
    AppointmentDto dto, {
    required String Function(String path) mediaUrl,
  }) {
    final zone = timeZone(dto.timezone);
    ZonedDateTime at(DateTime instant) => ZonedDateTime.fromUtc(instant, zone);
    final place = dto.place;
    final logo = place.logoPath;
    return Appointment(
      id: dto.id,
      place: AppointmentPlace(
        id: place.id,
        slug: place.slug,
        name: place.name,
        initials: place.initials,
        accentColor: accent(place.accentColor),
        addressLine: place.addressLine,
        logoRef: logo == null ? null : mediaUrl(logo),
        whatsapp: whatsapp(place.whatsappE164),
      ),
      services: [
        for (final service in dto.services)
          AppointmentService(
            name: serviceName(service),
            start: at(service.startsAt),
            durationMinutes: service.durationMinutes,
            price: Money.fromCents(service.priceCents),
            professionalName: service.professionalName,
            professionalId: service.professionalId,
            imageRef: switch (service.imagePath) {
              final path? => mediaUrl(path),
              null => null,
            },
            priceMode: priceMode(service.priceMode),
            addOnNames: service.addonNames,
          ),
      ],
      start: at(dto.startsAt),
      end: at(dto.endsAt),
      status: status(dto.displayStatus),
      freeCancelUntil: at(dto.freeCancelUntil),
      cancelNoticeHours: dto.cancelNoticeHours,
      total: Money.fromCents(dto.totalCents),
      reminder: reminderLead(dto.reminderLead),
      attendanceRequested: dto.attendanceRequested,
      rating: dto.rating,
      canReview: dto.canReview,
      reviewDeadline: switch (dto.reviewDeadline) {
        final deadline? => at(deadline),
        null => null,
      },
      review: switch (dto.review) {
        final review? => MyReviewSummary(
          id: review.id,
          status: ReviewMapper.status(review.status),
          rating: review.rating,
          publishedAt: at(review.publishedAt),
          takenDownReason: review.takenDownReason,
          replacedByPublishedAt: switch (review.replacedByPublishedAt) {
            final replaced? => at(replaced),
            null => null,
          },
        ),
        null => null,
      },
      lateRescheduleAvailable: dto.lateRescheduleAvailable,
      placeAcceptsBookings: place.acceptsBookings,
      note: dto.note,
      bookedByEstablishment: dto.bookedByEstablishment,
    );
  }

  /// "Próximos": the appointments soonest first, and the waitlist.
  static UpcomingAppointments toUpcoming(
    MyAppointmentsDto dto, {
    required String Function(String path) mediaUrl,
  }) {
    final appointments = [
      for (final item in dto.appointments)
        toAppointment(item, mediaUrl: mediaUrl),
    ]..sort((a, b) => a.start.compareTo(b.start));
    final waitlist = [for (final item in dto.waitlist) toWaitlistItem(item)]
      ..sort((a, b) => a.day.compareTo(b.day));
    return UpcomingAppointments(appointments: appointments, waitlist: waitlist);
  }

  /// "Anteriores": latest first.
  static List<Appointment> toPast(
    MyAppointmentsDto dto, {
    required String Function(String path) mediaUrl,
  }) => [
    for (final item in dto.appointments)
      toAppointment(item, mediaUrl: mediaUrl),
  ]..sort((a, b) => b.start.compareTo(a.start));

  /// A day on the waitlist, at its first instant in the zone of the place.
  static WaitlistItem toWaitlistItem(WaitlistItemDto dto) {
    final zone = timeZone(dto.timezone);
    final date = dto.localDate;
    return WaitlistItem(
      id: dto.id,
      placeName: dto.placeName,
      serviceName: dto.serviceName,
      day: ZonedDateTime.local(zone, date.year, date.month, date.day),
      periods: [for (final period in dto.periods) ?dayPart(period)],
      professionalName: dto.professionalName,
    );
  }

  /// The zone of the place; an unknown one breaks the contract.
  static EstablishmentTimeZone timeZone(String name) =>
      switch (EstablishmentTimeZone.parse(name)) {
        Success(:final value) => value,
        Failure() => throw FormatException('unknown time zone $name'),
      };

  /// `display_status` as the client sees it.
  static AppointmentStatus status(String value) => switch (value) {
    'confirmed' => AppointmentStatus.confirmed,
    'attendance_confirmed' => AppointmentStatus.attendanceConfirmed,
    'awaiting_close' => AppointmentStatus.awaitingClose,
    'completed' => AppointmentStatus.completed,
    'no_show' => AppointmentStatus.noShow,
    'cancelled_by_client' => AppointmentStatus.cancelledByClient,
    'cancelled_by_establishment' => AppointmentStatus.cancelledByEstablishment,
    _ => throw FormatException('unknown display_status $value'),
  };

  /// The price mode of a service: `fixed`, `from` or `on_evaluation`; an
  /// unknown one reads as one price.
  static PriceMode priceMode(String value) => switch (value) {
    'from' => PriceMode.from,
    'on_evaluation' => PriceMode.onRequest,
    _ => PriceMode.fixed,
  };

  /// `public.reminder_lead`; an unknown one is the default, 24 hours.
  static ReminderLead reminderLead(String value) => switch (value) {
    'minutes_30' => ReminderLead.minutes30,
    'hours_2' => ReminderLead.hours2,
    'hours_6' => ReminderLead.hours6,
    _ => ReminderLead.hours24,
  };

  /// [lead] as `public.reminder_lead`.
  static String reminderLeadParam(ReminderLead lead) => switch (lead) {
    ReminderLead.minutes30 => 'minutes_30',
    ReminderLead.hours2 => 'hours_2',
    ReminderLead.hours6 => 'hours_6',
    ReminderLead.hours24 => 'hours_24',
  };

  /// [reason] as `public.cancel_reason`.
  static String cancelReasonParam(CancelReason reason) => switch (reason) {
    CancelReason.unforeseen => 'unforeseen',
    CancelReason.changedMind => 'changed_mind',
    CancelReason.foundOtherTime => 'found_other_time',
    CancelReason.other => 'other',
  };

  /// `public.day_period`; null for one the app does not know.
  static DayPart? dayPart(String value) => switch (value) {
    'morning' => DayPart.morning,
    'afternoon' => DayPart.afternoon,
    'evening' => DayPart.evening,
    _ => null,
  };

  /// [part] as `public.day_period`.
  static String dayPartParam(DayPart part) => switch (part) {
    DayPart.morning => 'morning',
    DayPart.afternoon => 'afternoon',
    DayPart.evening => 'evening',
  };

  /// `#RRGGBB` as 0xAARRGGBB; [defaultAccent] when it is not a color.
  static int accent(String? hex) {
    final digits = hex?.trim().replaceFirst('#', '');
    if (digits == null || !RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(digits)) {
      return defaultAccent;
    }
    return 0xFF000000 | int.parse(digits, radix: 16);
  }

  /// `+55 43 99999-0000` as digits only; null when there are none.
  static String? whatsapp(String? e164) {
    final digits = e164?.replaceAll(RegExp(r'\D'), '');
    return digits == null || digits.isEmpty ? null : digits;
  }

  /// The name of a service with the option she chose: "Escova · Longo".
  static String serviceName(AppointmentServiceDto service) {
    final variant = service.variantName;
    return variant == null ? service.name : '${service.name} · $variant';
  }
}
