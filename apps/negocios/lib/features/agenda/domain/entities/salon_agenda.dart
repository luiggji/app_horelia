import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

/// Day or week (NGW-03).
enum AgendaView {
  day,
  week;

  /// How many days the agenda asks for.
  int get days => this == day ? 1 : 7;
}

/// The situation of an appointment (data-model, "Máquina de situações").
enum AppointmentStatus {
  confirmed,
  attendanceConfirmed,
  completed,
  noShow,
  cancelledByClient,
  cancelledByEstablishment;

  bool get isCancelled =>
      this == cancelledByClient || this == cancelledByEstablishment;

  /// Still to be attended or closed.
  bool get isOpen => this == confirmed || this == attendanceConfirmed;
}

/// The answer to "Você vem?".
enum Attendance { confirmed, noAnswer, notRequested }

/// What the salon sees about an appointment (rpc-salao.md, `flags`).
enum AppointmentFlag {
  lateCancel,
  lateReschedule,
  outsideSchedule,
  staffInactive,
  serviceUnavailable,

  /// The professional stopped doing a service of it (spec 009, FR-023).
  staffServiceRemoved,
  autoClosed,
  unclosed,
  accountDeleted;

  /// The salon has to decide something about it (amber); otherwise it only
  /// says what happened (neutral).
  bool get needsAttention => switch (this) {
    unclosed ||
    outsideSchedule ||
    staffInactive ||
    serviceUnavailable ||
    staffServiceRemoved => true,
    _ => false,
  };
}

/// Who sees the agenda and what she may see.
class AgendaViewer {
  const AgendaViewer({required this.role, this.staffMemberId});

  final MembershipRole role;

  /// Her professional record in this salon.
  final String? staffMemberId;

  /// Dona and gerência see everyone and choose a professional; the
  /// professional sees only her own agenda (PER-07).
  bool get seesEveryone => role != MembershipRole.professional;
}

class AgendaEstablishment {
  const AgendaEstablishment({
    required this.id,
    required this.name,
    required this.zone,
    required this.status,
  });

  final String id;
  final String name;
  final EstablishmentTimeZone zone;
  final EstablishmentStatus status;
}

class AgendaStaff {
  const AgendaStaff({
    required this.id,
    required this.displayName,
    required this.active,
    required this.sortOrder,
    this.photoPath,
  });

  final String id;
  final String displayName;
  final bool active;
  final int sortOrder;
  final String? photoPath;
}

/// A working interval of a professional on a day.
class WorkInterval {
  const WorkInterval({
    required this.staffMemberId,
    required this.startsAt,
    required this.endsAt,
  });

  final String staffMemberId;
  final DateTime startsAt;
  final DateTime endsAt;

  Duration get length => endsAt.difference(startsAt);
}

class AgendaDay {
  const AgendaDay({
    required this.date,
    required this.open,
    this.work = const [],
  });

  final SalonDate date;

  /// Whether the salon opens on this day.
  final bool open;

  final List<WorkInterval> work;

  /// The working intervals of [staffMemberId].
  Iterable<WorkInterval> workOf(String staffMemberId) =>
      work.where((interval) => interval.staffMemberId == staffMemberId);
}

/// The client as the salon sees her: only the current name and WhatsApp of
/// the account, both null when the account was deleted.
class AgendaClient {
  const AgendaClient({this.name, this.whatsappE164, this.hasApp = true});

  final String? name;
  final String? whatsappE164;

  /// Whether she has the app (spec 008): false for a record the salon made
  /// without an account ("sem app"). Never says more about the account
  /// (choice 5).
  final bool hasApp;
}

/// Who booked an appointment (spec 008, `source`).
enum BookingSource {
  /// The client, in the app.
  app,

  /// Someone of the salon, in Horélia Negócios ("Pelo salão").
  establishment,
}

/// A piece of the agenda (rpc-salao.md, `entries`).
sealed class AgendaEntry {
  const AgendaEntry({
    required this.staffMemberId,
    required this.startsAt,
    required this.endsAt,
  });

  final String staffMemberId;
  final DateTime startsAt;
  final DateTime endsAt;
}

/// One service of an appointment, with one professional.
final class AppointmentEntry extends AgendaEntry {
  const AppointmentEntry({
    required this.appointmentId,
    required this.itemId,
    required super.staffMemberId,
    required super.startsAt,
    required super.endsAt,
    required this.serviceName,
    required this.client,
    required this.status,
    required this.attendance,
    this.variantName,
    this.addonNames = const [],
    this.note,
    this.flags = const {},
    this.clientId,
    this.source = BookingSource.app,
    this.fitIn = false,
  });

  final String appointmentId;
  final String itemId;
  final String serviceName;
  final String? variantName;
  final List<String> addonNames;
  final AgendaClient client;
  final AppointmentStatus status;
  final Attendance attendance;
  final String? note;
  final Set<AppointmentFlag> flags;

  /// The client record in the salon (spec 008).
  final String? clientId;

  /// Who booked it (spec 008): "Pelo salão" when the salon did.
  final BookingSource source;

  /// Booked as a fit-in, outside the free slots (spec 008, "Encaixe").
  final bool fitIn;

  /// Whether the client has the app ("sem app" when not).
  bool get hasApp => client.hasApp;
}

/// The cleaning time after a service.
final class BufferEntry extends AgendaEntry {
  const BufferEntry({
    required this.appointmentId,
    required super.staffMemberId,
    required super.startsAt,
    required super.endsAt,
  });

  final String appointmentId;
}

/// Time blocked in the agenda.
final class BlockEntry extends AgendaEntry {
  const BlockEntry({
    required this.blockId,
    required super.staffMemberId,
    required super.startsAt,
    required super.endsAt,
    this.note,
  });

  final String blockId;
  final String? note;
}

/// The kind of a time off of spec 004.
enum TimeOffKind { dayOff, vacation, absence }

/// A time off of spec 004: "Folga", "Férias" or "Ausência".
final class TimeOffEntry extends AgendaEntry {
  const TimeOffEntry({
    required super.staffMemberId,
    required super.startsAt,
    required super.endsAt,
    required this.kind,
  });

  final TimeOffKind kind;
}

/// Busy in another salon: no detail at all.
final class BusyElsewhereEntry extends AgendaEntry {
  const BusyElsewhereEntry({
    required super.staffMemberId,
    required super.startsAt,
    required super.endsAt,
  });
}

/// An appointment that started and nobody closed ("Ficou sem fechar").
class UnclosedAppointment {
  const UnclosedAppointment({
    required this.appointmentId,
    required this.startsAt,
    required this.staffMemberIds,
    this.clientName,
    this.serviceName,
    this.clientId,
  });

  final String appointmentId;
  final DateTime startsAt;
  final List<String> staffMemberIds;

  /// The client record in the salon (spec 008).
  final String? clientId;

  /// Not in the contract yet (question to the owner): the list shows the
  /// client and the service when the server sends them, or when the
  /// appointment is in the period shown.
  final String? clientName;
  final String? serviceName;
}

/// The agenda of a salon for a day or a week (`get_salon_agenda`).
class SalonAgenda {
  const SalonAgenda({
    required this.establishment,
    required this.viewer,
    required this.staff,
    required this.days,
    required this.entries,
    this.unclosed = const [],
  });

  final AgendaEstablishment establishment;
  final AgendaViewer viewer;
  final List<AgendaStaff> staff;
  final List<AgendaDay> days;
  final List<AgendaEntry> entries;
  final List<UnclosedAppointment> unclosed;

  EstablishmentTimeZone get zone => establishment.zone;

  /// The appointments (services) of the period, without cleaning, blocks or
  /// time off.
  Iterable<AppointmentEntry> get appointments =>
      entries.whereType<AppointmentEntry>();

  /// Whether nothing at all is booked or blocked in the period.
  bool get isEmpty =>
      entries.every((entry) => entry is TimeOffEntry) && unclosed.isEmpty;

  /// The entries of [staffMemberId] on [date], in time order.
  List<AgendaEntry> entriesOf(String staffMemberId, SalonDate date) =>
      entries
          .where(
            (entry) =>
                entry.staffMemberId == staffMemberId &&
                SalonDate.of(entry.startsAt, zone) == date,
          )
          .toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  /// The services of the appointment [appointmentId], in time order.
  List<AppointmentEntry> servicesOf(String appointmentId) =>
      appointments
          .where((entry) => entry.appointmentId == appointmentId)
          .toList()
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
}
