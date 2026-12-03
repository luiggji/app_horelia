import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointment.freezed.dart';

/// Why the client cancelled, when she wants to say (CLI-42).
enum CancelReason {
  /// "Tive um imprevisto".
  unforeseen,

  /// "Mudei de ideia".
  changedMind,

  /// "Achei outro horário".
  foundOtherTime,

  /// "Outro".
  other,
}

/// The place of an appointment, with what its card shows.
@freezed
abstract class AppointmentPlace with _$AppointmentPlace {
  const factory AppointmentPlace({
    required String id,
    required String slug,
    required String name,

    /// The two letters shown while the place has no logo: "BF".
    required String initials,

    /// The color the place chose, as 0xAARRGGBB. It only goes on details,
    /// such as the ring of the logo (DS-02).
    required int accentColor,

    /// Street, number and neighborhood, in one line.
    required String addressLine,

    /// Where the logo of the place is: an asset path or a URL.
    String? logoRef,

    /// The WhatsApp of the place, digits only with the country code; null
    /// hides the link.
    String? whatsapp,
  }) = _AppointmentPlace;
}

/// One service of an appointment, with who does it and when it starts.
@freezed
abstract class AppointmentService with _$AppointmentService {
  const factory AppointmentService({
    required String name,

    /// When this service starts, in the time zone of the place.
    required ZonedDateTime start,
    required int durationMinutes,
    required Money price,

    /// Who attends; null when the client had no preference.
    String? professionalName,

    /// Whose agenda this service takes: the professional she chose or, with
    /// no preference, the one the place assigned. Null when nobody is known.
    String? professionalId,

    /// Where the photo of the service is: a URL; null when it has none.
    String? imageRef,

    /// How the price is set: one price, "a partir de" or "sob avaliação"
    /// (spec 005, frozen when she booked).
    @Default(PriceMode.fixed) PriceMode priceMode,

    /// The add-ons she chose, in order.
    @Default(<String>[]) List<String> addOnNames,
  }) = _AppointmentService;
}

/// An appointment of the client, whole (CLI-40 to CLI-46). The rules that
/// change it (cancel, reschedule, confirm, review) are the back end's: the
/// app asks through the repository and shows what comes back.
@freezed
abstract class Appointment with _$Appointment {
  const factory Appointment({
    required String id,
    required AppointmentPlace place,

    /// The services, in the order they happen.
    required List<AppointmentService> services,

    /// When it starts and ends, in the time zone of the place.
    required ZonedDateTime start,
    required ZonedDateTime end,
    required AppointmentStatus status,

    /// Until when she can cancel or reschedule with the notice the place
    /// asks for.
    required ZonedDateTime freeCancelUntil,

    /// The notice the place asks for, in hours.
    required int cancelNoticeHours,

    /// What she pays at the place.
    required Money total,

    /// How long before the start she is reminded: the same choice as in the
    /// notification preferences (CLI-62).
    @Default(ReminderLead.hours24) ReminderLead reminder,

    /// The place asked her to say whether she is coming.
    @Default(false) bool attendanceRequested,

    /// The rating of her review on the profile of the place, from 1 to 5;
    /// null while there is none published (spec 007).
    int? rating,

    /// Whether she can review the visit now: done, within the 30 days and
    /// with no review. Decided by the back end (rule 17).
    @Default(false) bool canReview,

    /// Until when the visit can be reviewed, in the time zone of the place.
    ZonedDateTime? reviewDeadline,

    /// Her review of the visit, in whatever situation; null when none.
    MyReviewSummary? review,

    /// Whether she can still move it once after the notice is over. The
    /// back end turns it off when she does (decision of 23/11/2026: once
    /// per appointment).
    @Default(true) bool lateRescheduleAvailable,

    /// Whether the place still takes bookings. A place that was suspended or
    /// closed keeps her appointment, but it cannot be moved (spec 005,
    /// research R20).
    @Default(true) bool placeAcceptsBookings,

    /// What she wrote to the place when she booked.
    String? note,

    /// The salon booked it for her (spec 008, FR-025): the discreet tag
    /// "Marcado pelo salão". It behaves as any other appointment.
    @Default(false) bool bookedByEstablishment,
  }) = _Appointment;

  const Appointment._();

  /// Still to come: confirmed, or with her presence confirmed.
  bool get isUpcoming => switch (status) {
    AppointmentStatus.confirmed ||
    AppointmentStatus.attendanceConfirmed => true,
    AppointmentStatus.completed ||
    AppointmentStatus.cancelledByClient ||
    AppointmentStatus.cancelledByEstablishment ||
    AppointmentStatus.noShow ||
    AppointmentStatus.awaitingClose => false,
  };

  /// Cancelled, by her or by the place.
  bool get isCancelled =>
      status == AppointmentStatus.cancelledByClient ||
      status == AppointmentStatus.cancelledByEstablishment;

  /// The place is waiting for her to say whether she is coming.
  bool get asksAttendance =>
      status == AppointmentStatus.confirmed && attendanceRequested;

  /// Whether, at [nowUtc], there is still the notice the place asks for to
  /// cancel or reschedule.
  bool isWithinNotice(DateTime nowUtc) => nowUtc.isBefore(freeCancelUntil.utc);

  /// Whether, at [nowUtc], she can still move it: freely while there is the
  /// notice, and once after it. Without it, only cancelling is left; and a
  /// place that no longer takes bookings cannot receive it at another time.
  bool canReschedule(DateTime nowUtc) =>
      isUpcoming &&
      placeAcceptsBookings &&
      (isWithinNotice(nowUtc) || lateRescheduleAvailable);

  /// From the start of the first service to the end of the last, in minutes.
  int get durationMinutes => end.utc.difference(start.utc).inMinutes;

  /// The names of the services, in order.
  List<String> get serviceNames => [
    for (final service in services) service.name,
  ];

  /// Some service has a price that varies: the total is the lowest.
  bool get hasPriceFrom =>
      services.any((service) => service.priceMode == PriceMode.from);

  /// Some service is priced by the salon after seeing her.
  bool get hasPriceOnRequest =>
      services.any((service) => service.priceMode == PriceMode.onRequest);

  /// Who attends, each name once, in the order of the services.
  List<String> get professionalNames {
    final names = <String>[];
    for (final service in services) {
      final name = service.professionalName;
      if (name != null && !names.contains(name)) names.add(name);
    }
    return names;
  }
}
