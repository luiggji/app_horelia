import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:meta/meta.dart';

/// The marks a change of the salon leaves on a booked time and that ask
/// for a decision (NGW-17): the only ones "Para decidir" lists.
const Set<AppointmentFlag> decisionFlags = {
  AppointmentFlag.staffInactive,
  AppointmentFlag.outsideSchedule,
  AppointmentFlag.serviceUnavailable,
  AppointmentFlag.staffServiceRemoved,
};

/// A future booked time with a mark to decide (NGW-17,
/// `list_flagged_appointments`). It keeps valid until the salon decides
/// (FR-002).
@immutable
class FlaggedAppointment {
  const FlaggedAppointment({
    required this.appointmentId,
    required this.startsAt,
    required this.endsAt,
    required this.clientLabel,
    this.staffNames = const [],
    this.services = const [],
    this.flags = const {},
  });

  final String appointmentId;

  /// UTC.
  final DateTime startsAt;
  final DateTime endsAt;

  /// The client as the agenda names her.
  final String clientLabel;
  final List<String> staffNames;
  final List<String> services;

  /// Never empty in a list read from the database.
  final Set<AppointmentFlag> flags;

  @override
  bool operator ==(Object other) =>
      other is FlaggedAppointment &&
      other.appointmentId == appointmentId &&
      other.startsAt == startsAt &&
      other.endsAt == endsAt &&
      other.clientLabel == clientLabel &&
      _same(other.staffNames, staffNames) &&
      _same(other.services, services) &&
      other.flags.length == flags.length &&
      other.flags.containsAll(flags);

  @override
  int get hashCode => Object.hash(
    appointmentId,
    startsAt,
    endsAt,
    clientLabel,
    Object.hashAll(staffNames),
    Object.hashAll(services),
    Object.hashAllUnordered(flags),
  );
}

bool _same<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The list "Para decidir" of a salon, in the order of the time, with the
/// salon's zone to write the days and the hours (never the browser's).
@immutable
class FlaggedAppointments {
  const FlaggedAppointments({required this.zone, this.appointments = const []});

  final EstablishmentTimeZone zone;
  final List<FlaggedAppointment> appointments;

  int get total => appointments.length;
  bool get isEmpty => appointments.isEmpty;

  /// How many carry [flag] (the numbers of the filter).
  int countOf(AppointmentFlag flag) =>
      appointments.where((a) => a.flags.contains(flag)).length;

  /// The ones with [flag]; all of them when [flag] is null.
  List<FlaggedAppointment> withFlag(AppointmentFlag? flag) => flag == null
      ? appointments
      : [
          for (final appointment in appointments)
            if (appointment.flags.contains(flag)) appointment,
        ];

  /// The list without [appointmentId].
  FlaggedAppointments without(String appointmentId) => FlaggedAppointments(
    zone: zone,
    appointments: [
      for (final appointment in appointments)
        if (appointment.appointmentId != appointmentId) appointment,
    ],
  );

  /// Whether [appointmentId] is still on the list.
  bool has(String appointmentId) =>
      appointments.any((a) => a.appointmentId == appointmentId);

  @override
  bool operator ==(Object other) =>
      other is FlaggedAppointments &&
      other.zone == zone &&
      _same(other.appointments, appointments);

  @override
  int get hashCode => Object.hash(zone, Object.hashAll(appointments));
}
