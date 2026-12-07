import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

/// Reads the answer of `get_salon_agenda` (rpc-salao.md). Instants come in
/// UTC; the zone is the one the answer itself brings.
abstract final class SalonAgendaMapper {
  static SalonAgenda fromJson(Object? json) {
    final root = JsonReader.map(json);
    final establishment = JsonReader.map(root['establishment']);
    final zone = zoneOf(establishment['timezone']);
    final viewer = JsonReader.map(root['viewer']);
    return SalonAgenda(
      establishment: AgendaEstablishment(
        id: JsonReader.string(establishment['id']) ?? '',
        name: JsonReader.string(establishment['name']) ?? '',
        zone: zone,
        status: EstablishmentsMapper.statusOf(establishment['status']),
      ),
      viewer: AgendaViewer(
        // An unknown role sees the least: her own agenda.
        role:
            EstablishmentsMapper.roleOf(viewer['role']) ??
            MembershipRole.professional,
        staffMemberId: JsonReader.string(viewer['staff_member_id']),
      ),
      staff: [
        for (final item in JsonReader.list(root['staff']))
          if (_staff(JsonReader.map(item)) case final AgendaStaff staff) staff,
      ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
      days: [
        for (final item in JsonReader.list(root['days']))
          if (_day(JsonReader.map(item)) case final AgendaDay day) day,
      ],
      entries: [
        for (final item in JsonReader.list(root['entries']))
          if (entry(JsonReader.map(item)) case final AgendaEntry entry) entry,
      ],
      unclosed: [
        for (final item in JsonReader.list(root['unclosed']))
          if (_unclosed(JsonReader.map(item)) case final UnclosedAppointment u)
            u,
      ],
    );
  }

  /// The zone named [value]; São Paulo when it is missing or unknown (every
  /// salon of the beta is there).
  static EstablishmentTimeZone zoneOf(Object? value) {
    final name = JsonReader.string(value);
    if (name == null) return EstablishmentTimeZone.saoPaulo;
    return switch (EstablishmentTimeZone.parse(name)) {
      Success(:final value) => value,
      Failure() => EstablishmentTimeZone.saoPaulo,
    };
  }

  static AgendaStaff? _staff(Map<String, dynamic> map) {
    final id = JsonReader.string(map['id']);
    final name = JsonReader.string(map['display_name']);
    if (id == null || name == null) return null;
    return AgendaStaff(
      id: id,
      displayName: name,
      active: map['active'] != false,
      sortOrder: JsonReader.integer(map['sort_order']),
      photoPath: JsonReader.string(map['photo_path']),
    );
  }

  static AgendaDay? _day(Map<String, dynamic> map) {
    final date = SalonDate.tryParse(JsonReader.string(map['date']));
    if (date == null) return null;
    return AgendaDay(
      date: date,
      open: JsonReader.boolean(map['open']),
      work: [
        for (final item in JsonReader.list(map['work']))
          if (_work(JsonReader.map(item)) case final WorkInterval work) work,
      ],
    );
  }

  static WorkInterval? _work(Map<String, dynamic> map) {
    final staff = JsonReader.string(map['staff_member_id']);
    final starts = JsonReader.instant(map['starts_at']);
    final ends = JsonReader.instant(map['ends_at']);
    if (staff == null || starts == null || ends == null) return null;
    return WorkInterval(staffMemberId: staff, startsAt: starts, endsAt: ends);
  }

  /// One entry of the agenda; null for a type the app does not know yet.
  static AgendaEntry? entry(Map<String, dynamic> map) {
    final staff = JsonReader.string(map['staff_member_id']);
    final starts = JsonReader.instant(map['starts_at']);
    final ends = JsonReader.instant(map['ends_at']);
    if (staff == null || starts == null || ends == null) return null;
    switch (map['type']) {
      case 'appointment':
        final appointmentId = JsonReader.string(map['appointment_id']);
        if (appointmentId == null) return null;
        final client = JsonReader.map(map['client']);
        return AppointmentEntry(
          appointmentId: appointmentId,
          itemId: JsonReader.string(map['item_id']) ?? appointmentId,
          staffMemberId: staff,
          startsAt: starts,
          endsAt: ends,
          serviceName: JsonReader.string(map['service_name']) ?? '',
          variantName: JsonReader.string(map['variant_name']),
          addonNames: JsonReader.strings(map['addon_names']),
          client: clientOf(client),
          status: statusOf(map['status']),
          attendance: attendanceOf(map['attendance']),
          note: JsonReader.string(map['note']),
          flags: flagsOf(map['flags']),
          clientId: JsonReader.string(map['client_id']),
          source: sourceOf(map['source']),
          fitIn: JsonReader.boolean(map['fit_in']),
        );
      case 'buffer':
        return BufferEntry(
          appointmentId: JsonReader.string(map['appointment_id']) ?? '',
          staffMemberId: staff,
          startsAt: starts,
          endsAt: ends,
        );
      case 'block':
        final blockId = JsonReader.string(map['block_id']);
        if (blockId == null) return null;
        return BlockEntry(
          blockId: blockId,
          staffMemberId: staff,
          startsAt: starts,
          endsAt: ends,
          note: JsonReader.string(map['note']),
        );
      case 'time_off':
        return TimeOffEntry(
          staffMemberId: staff,
          startsAt: starts,
          endsAt: ends,
          kind: timeOffKindOf(map['kind'] ?? map['label']),
        );
      case 'busy_elsewhere':
        return BusyElsewhereEntry(
          staffMemberId: staff,
          startsAt: starts,
          endsAt: ends,
        );
    }
    return null;
  }

  static UnclosedAppointment? _unclosed(Map<String, dynamic> map) {
    final id = JsonReader.string(map['appointment_id']);
    final starts = JsonReader.instant(map['starts_at']);
    if (id == null || starts == null) return null;
    return UnclosedAppointment(
      appointmentId: id,
      startsAt: starts,
      staffMemberIds: JsonReader.strings(map['staff_member_ids']),
      clientName: JsonReader.string(map['client_name']),
      serviceName: JsonReader.string(map['service_name']),
      clientId: JsonReader.string(map['client_id']),
    );
  }

  /// The client of an entry or a detail: the name, the WhatsApp and, since
  /// spec 008, whether she has the app. An answer without `has_app` (before
  /// spec 008) reads as having it, so "sem app" never shows by mistake.
  static AgendaClient clientOf(Map<String, dynamic> client) => AgendaClient(
    name: JsonReader.string(client['name']),
    whatsappE164: JsonReader.string(client['whatsapp_e164']),
    hasApp: client['has_app'] != false,
  );

  /// Who booked (spec 008); without the key, the client in the app.
  static BookingSource sourceOf(Object? value) => value == 'establishment'
      ? BookingSource.establishment
      : BookingSource.app;

  static AppointmentStatus statusOf(Object? value) => switch (value) {
    'attendance_confirmed' => AppointmentStatus.attendanceConfirmed,
    'completed' => AppointmentStatus.completed,
    'no_show' => AppointmentStatus.noShow,
    'cancelled_by_client' => AppointmentStatus.cancelledByClient,
    'cancelled_by_establishment' => AppointmentStatus.cancelledByEstablishment,
    _ => AppointmentStatus.confirmed,
  };

  static Attendance attendanceOf(Object? value) => switch (value) {
    'confirmed' => Attendance.confirmed,
    'no_answer' => Attendance.noAnswer,
    _ => Attendance.notRequested,
  };

  static const Map<String, AppointmentFlag> _flags = {
    'late_cancel': AppointmentFlag.lateCancel,
    'late_reschedule': AppointmentFlag.lateReschedule,
    'outside_schedule': AppointmentFlag.outsideSchedule,
    'staff_inactive': AppointmentFlag.staffInactive,
    'service_unavailable': AppointmentFlag.serviceUnavailable,
    'staff_service_removed': AppointmentFlag.staffServiceRemoved,
    'auto_closed': AppointmentFlag.autoClosed,
    'unclosed': AppointmentFlag.unclosed,
    'account_deleted': AppointmentFlag.accountDeleted,
  };

  /// The flags the app knows; new ones are left out until it does.
  static Set<AppointmentFlag> flagsOf(Object? value) => {
    for (final name in JsonReader.strings(value))
      if (_flags[name] case final AppointmentFlag flag) flag,
  };

  /// The kind of a time off of spec 004, from its key or its label. An
  /// unknown one is shown as "Ausência", the most general word.
  static TimeOffKind timeOffKindOf(Object? value) => switch (value) {
    'day_off' || 'Folga' => TimeOffKind.dayOff,
    'vacation' || 'Férias' => TimeOffKind.vacation,
    _ => TimeOffKind.absence,
  };

  /// The commitments in the way of a block, from the `detail` of
  /// `agenda_conflict`.
  static List<AgendaConflictItem> conflictItems(Object? detail) {
    var value = detail;
    if (value is String) {
      try {
        value = jsonDecode(value);
      } on FormatException {
        value = null;
      }
    }
    if (value is Map && value['items'] != null) value = value['items'];
    return [
      for (final item in JsonReader.list(value))
        if (_conflict(JsonReader.map(item)) case final AgendaConflictItem c) c,
    ];
  }

  static AgendaConflictItem? _conflict(Map<String, dynamic> map) {
    final starts = JsonReader.instant(map['starts_at']);
    final ends = JsonReader.instant(map['ends_at']);
    if (starts == null || ends == null) return null;
    return AgendaConflictItem(
      startsAt: starts,
      endsAt: ends,
      kind: JsonReader.string(map['kind']) ?? 'appointment',
      clientName: JsonReader.string(map['client_name']),
    );
  }
}
