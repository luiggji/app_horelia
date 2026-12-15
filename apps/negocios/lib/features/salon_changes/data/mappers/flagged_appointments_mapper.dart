import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';

/// Reads the answer of `list_flagged_appointments`:
/// `{total, appointments: [{appointment_id, starts_at, ends_at,
/// client_label, staff: [{id, display_name}], services: [..], flags: [..]}]}`.
///
/// The function does not send the salon's zone (yet): a `timezone` in the
/// answer is used, else São Paulo time, as the other reads of the salon do
/// when theirs is missing. A row without id or time is left out, and only
/// the marks that ask for a decision are kept.
abstract final class FlaggedAppointmentsMapper {
  static FlaggedAppointments fromJson(Object? raw) {
    final map = JsonReader.map(raw);
    final zoneName = JsonReader.string(map['timezone']);
    final zone = zoneName == null
        ? EstablishmentTimeZone.saoPaulo
        : EstablishmentTimeZone.parse(zoneName).valueOrNull ??
              EstablishmentTimeZone.saoPaulo;
    final appointments = <FlaggedAppointment>[];
    for (final item in JsonReader.list(map['appointments'])) {
      final row = JsonReader.map(item);
      final id = JsonReader.string(row['appointment_id']);
      final startsAt = JsonReader.instant(row['starts_at']);
      final endsAt = JsonReader.instant(row['ends_at']);
      if (id == null || startsAt == null || endsAt == null) continue;
      final flags = SalonAgendaMapper.flagsOf(row['flags'])
          .intersection(decisionFlags);
      if (flags.isEmpty) continue;
      appointments.add(
        FlaggedAppointment(
          appointmentId: id,
          startsAt: startsAt,
          endsAt: endsAt,
          clientLabel: JsonReader.string(row['client_label']) ?? '',
          staffNames: [
            for (final staff in JsonReader.list(row['staff']))
              ?JsonReader.string(JsonReader.map(staff)['display_name']),
          ],
          services: JsonReader.strings(row['services']),
          flags: flags,
        ),
      );
    }
    appointments.sort((a, b) {
      final byTime = a.startsAt.compareTo(b.startsAt);
      return byTime != 0 ? byTime : a.appointmentId.compareTo(b.appointmentId);
    });
    return FlaggedAppointments(zone: zone, appointments: appointments);
  }
}
