import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';

/// One service of the appointment in the detail: the professional only sees
/// her own (rpc-salao.md, `get_salon_appointment`).
class AppointmentService {
  const AppointmentService({
    required this.itemId,
    required this.serviceName,
    required this.staffMemberId,
    required this.staffName,
    required this.startsAt,
    required this.endsAt,
    this.variantName,
    this.addonNames = const [],
    this.bufferMinutes = 0,
    this.serviceId,
  });

  final String itemId;

  /// The service of the salon, when the answer brings it (spec 008, to
  /// offer who else does it when rescheduling).
  final String? serviceId;
  final String serviceName;
  final String? variantName;
  final List<String> addonNames;
  final String staffMemberId;
  final String staffName;
  final DateTime startsAt;
  final DateTime endsAt;

  /// The cleaning time after it.
  final int bufferMinutes;
}

/// Who did something in the history.
enum HistoryActor {
  client,
  owner,
  manager,
  professional,
  system,
  platformAdmin,
}

/// What happened, in the history of the appointment (`audit_log`).
enum HistoryAction {
  booked,
  rescheduled,
  attendanceConfirmed,
  cancelledByClient,
  cancelledByEstablishment,
  completed,
  noShow,
  corrected,
  other,

  /// Booked by the salon (spec 008, `appointment.booked_by_establishment`).
  bookedByEstablishment,

  /// Booked by the salon as a fit-in (`appointment.fit_in`).
  fitIn,

  /// Rescheduled by the salon
  /// (`appointment.rescheduled_by_establishment`).
  rescheduledByEstablishment,
}

/// A line of the history of the appointment.
class AgendaHistoryItem {
  const AgendaHistoryItem({
    required this.at,
    required this.actor,
    required this.action,
    this.actorName,
    this.late = false,
    this.reason,
  });

  final DateTime at;
  final HistoryActor actor;
  final HistoryAction action;

  /// The name of who did it, when it was a person.
  final String? actorName;

  /// Done outside the deadline (cancel or reschedule).
  final bool late;

  /// The salon's reason to cancel; only the salon reads it.
  final String? reason;
}

/// What the person may do now, decided by the server (rule 17).
class AppointmentActions {
  const AppointmentActions({
    this.canCancel = false,
    this.canComplete = false,
    this.canMarkNoShow = false,
    this.canCorrect = false,
    this.canReschedule = false,
    this.canOpenRecord = false,
  });

  static const AppointmentActions none = AppointmentActions();

  final bool canCancel;
  final bool canComplete;
  final bool canMarkNoShow;
  final bool canCorrect;

  /// Open, before the start, the salon approved and the role allows it
  /// (spec 008, NGW-26).
  final bool canReschedule;

  /// The client record is alive and she sees it (spec 008, NGW-25).
  final bool canOpenRecord;

  bool get any =>
      canCancel || canComplete || canMarkNoShow || canCorrect || canReschedule;
}

/// The detail of an appointment for the salon (NGW-04).
class SalonAppointment {
  const SalonAppointment({
    required this.id,
    required this.establishmentId,
    required this.zone,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    required this.attendance,
    required this.client,
    required this.services,
    required this.actions,
    this.note,
    this.clientReason,
    this.flags = const {},
    this.history = const [],
    this.clientId,
    this.source = BookingSource.app,
    this.fitIn = false,
    this.bookedByName,
    this.staffNote,
  });

  final String id;
  final String establishmentId;
  final EstablishmentTimeZone zone;
  final DateTime startsAt;
  final DateTime endsAt;
  final AppointmentStatus status;
  final Attendance attendance;
  final AgendaClient client;
  final List<AppointmentService> services;
  final AppointmentActions actions;

  /// The client's note for the salon.
  final String? note;

  /// The reason the client gave when she cancelled (CLI-42).
  final String? clientReason;

  final Set<AppointmentFlag> flags;

  /// Newest first.
  final List<AgendaHistoryItem> history;

  /// The client record in the salon (spec 008).
  final String? clientId;

  /// Who booked it (spec 008).
  final BookingSource source;

  /// Booked as a fit-in (spec 008).
  final bool fitIn;

  /// The name of whoever of the salon booked it, when the salon did.
  final String? bookedByName;

  /// The note of the salon for the team ("Recado da equipe"); never for the
  /// client.
  final String? staffNote;
}
