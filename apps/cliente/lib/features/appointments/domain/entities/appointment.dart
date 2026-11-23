import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointment.freezed.dart';

/// How long before the appointment the client is reminded (CLI-46).
enum ReminderLead {
  /// The day before.
  hours24(Duration(hours: 24)),

  /// Six hours before.
  hours6(Duration(hours: 6)),

  /// Two hours before.
  hours2(Duration(hours: 2)),

  /// Half an hour before.
  minutes30(Duration(minutes: 30));

  ReminderLead(this.before);

  /// How long before the start the reminder is sent.
  final Duration before;
}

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

/// What the client liked most about a visit (CLI-44).
enum ReviewPraise {
  /// "Atendimento".
  service,

  /// "Pontualidade".
  punctuality,

  /// "Resultado".
  result,

  /// "Ambiente".
  ambience,

  /// "Preço justo".
  fairPrice,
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
    @Default(ReminderLead.hours24) ReminderLead reminder,

    /// The place asked her to say whether she is coming.
    @Default(false) bool attendanceRequested,

    /// The rating she gave to the place, from 1 to 5; null while she has not
    /// reviewed the visit.
    int? rating,
  }) = _Appointment;

  const Appointment._();

  /// Still to come: waiting for the place, confirmed or with her presence
  /// confirmed.
  bool get isUpcoming => switch (status) {
    AppointmentStatus.pending ||
    AppointmentStatus.confirmed ||
    AppointmentStatus.attendanceConfirmed => true,
    AppointmentStatus.completed || AppointmentStatus.cancelledByClient => false,
  };

  /// The place is waiting for her to say whether she is coming.
  bool get asksAttendance =>
      status == AppointmentStatus.confirmed && attendanceRequested;

  /// The visit happened and she has not rated it yet.
  bool get canReview => status == AppointmentStatus.completed && rating == null;

  /// Whether, at [nowUtc], there is still the notice the place asks for to
  /// cancel or reschedule.
  bool isWithinNotice(DateTime nowUtc) => nowUtc.isBefore(freeCancelUntil.utc);

  /// From the start of the first service to the end of the last, in minutes.
  int get durationMinutes => end.utc.difference(start.utc).inMinutes;

  /// The names of the services, in order.
  List<String> get serviceNames => [
    for (final service in services) service.name,
  ];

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
