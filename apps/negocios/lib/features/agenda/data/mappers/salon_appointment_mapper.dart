import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';

/// Reads the answer of `get_salon_appointment` (rpc-salao.md): the header,
/// the services, the history read from `audit_log` and the actions allowed
/// now.
///
/// The contract names the parts but not every key; the shape read here is
/// `{ appointment, items, history, actions }`, to be checked against the
/// function of the database when it lands (question to Frente 37).
abstract final class SalonAppointmentMapper {
  static SalonAppointment? fromJson(Object? json) {
    final root = JsonReader.map(json);
    final head = JsonReader.map(root['appointment']);
    final id = JsonReader.string(head['id']);
    final starts = JsonReader.instant(head['starts_at']);
    final ends = JsonReader.instant(head['ends_at']);
    if (id == null || starts == null || ends == null) return null;
    final client = JsonReader.map(head['client']);
    final actions = JsonReader.map(root['actions']);
    final history = [
      for (final item in JsonReader.list(root['history']))
        if (_history(JsonReader.map(item)) case final AgendaHistoryItem h) h,
    ]..sort((a, b) => b.at.compareTo(a.at));
    return SalonAppointment(
      id: id,
      establishmentId: JsonReader.string(head['establishment_id']) ?? '',
      zone: SalonAgendaMapper.zoneOf(head['timezone']),
      startsAt: starts,
      endsAt: ends,
      status: SalonAgendaMapper.statusOf(head['status']),
      attendance: SalonAgendaMapper.attendanceOf(head['attendance']),
      client: SalonAgendaMapper.clientOf(client),
      note: JsonReader.string(head['note']),
      clientReason: JsonReader.string(head['client_reason']),
      flags: SalonAgendaMapper.flagsOf(head['flags']),
      services: [
        for (final item in JsonReader.list(root['items']))
          if (_service(JsonReader.map(item)) case final AppointmentService s) s,
      ]..sort((a, b) => a.startsAt.compareTo(b.startsAt)),
      history: history,
      actions: AppointmentActions(
        canCancel: JsonReader.boolean(actions['can_cancel']),
        canComplete: JsonReader.boolean(actions['can_complete']),
        canMarkNoShow: JsonReader.boolean(actions['can_mark_no_show']),
        canCorrect: JsonReader.boolean(actions['can_correct']),
        canReschedule: JsonReader.boolean(actions['can_reschedule']),
        canOpenRecord: JsonReader.boolean(actions['can_open_record']),
      ),
      clientId: JsonReader.string(head['client_id']),
      source: SalonAgendaMapper.sourceOf(head['source']),
      fitIn: JsonReader.boolean(head['fit_in']),
      bookedByName: JsonReader.string(head['booked_by_name']),
      staffNote: JsonReader.string(head['staff_note']),
    );
  }

  static AppointmentService? _service(Map<String, dynamic> map) {
    final id = JsonReader.string(map['id']);
    final starts = JsonReader.instant(map['starts_at']);
    final ends = JsonReader.instant(map['ends_at']);
    if (id == null || starts == null || ends == null) return null;
    return AppointmentService(
      itemId: id,
      serviceName: JsonReader.string(map['service_name']) ?? '',
      variantName: JsonReader.string(map['variant_name']),
      addonNames: JsonReader.strings(map['addon_names']),
      staffMemberId: JsonReader.string(map['staff_member_id']) ?? '',
      staffName: JsonReader.string(map['staff_display_name']) ?? '',
      startsAt: starts,
      endsAt: ends,
      bufferMinutes: JsonReader.integer(map['buffer_minutes']),
      serviceId: JsonReader.string(map['service_id']),
    );
  }

  static AgendaHistoryItem? _history(Map<String, dynamic> map) {
    final at = JsonReader.instant(map['at']);
    if (at == null) return null;
    return AgendaHistoryItem(
      at: at,
      actor: _actor(map['actor_role']),
      actorName: JsonReader.string(map['actor_name']),
      action: _action(map['action']),
      late: JsonReader.boolean(map['late']),
      reason: JsonReader.string(map['reason']),
    );
  }

  static HistoryActor _actor(Object? value) => switch (value) {
    'client' => HistoryActor.client,
    'owner' => HistoryActor.owner,
    'manager' => HistoryActor.manager,
    'professional' => HistoryActor.professional,
    'platform_admin' => HistoryActor.platformAdmin,
    _ => HistoryActor.system,
  };

  static HistoryAction _action(Object? value) => switch (value) {
    'appointment.booked' => HistoryAction.booked,
    'appointment.rescheduled' => HistoryAction.rescheduled,
    'appointment.attendance_confirmed' => HistoryAction.attendanceConfirmed,
    'appointment.cancelled_by_client' => HistoryAction.cancelledByClient,
    'appointment.cancelled_by_establishment' =>
      HistoryAction.cancelledByEstablishment,
    'appointment.completed' => HistoryAction.completed,
    'appointment.no_show' => HistoryAction.noShow,
    'appointment.corrected' => HistoryAction.corrected,
    'appointment.booked_by_establishment' =>
      HistoryAction.bookedByEstablishment,
    'appointment.fit_in' => HistoryAction.fitIn,
    'appointment.rescheduled_by_establishment' =>
      HistoryAction.rescheduledByEstablishment,
    _ => HistoryAction.other,
  };
}
