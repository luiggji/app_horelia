import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';

/// Monday, 7 December 2026, 10:00 in São Paulo.
final DateTime toDecideNow = DateTime.utc(2026, 12, 7, 13);

FlaggedAppointment flagged(
  String id, {
  required DateTime startsAt,
  String client = 'Fernanda Lima',
  Set<AppointmentFlag> flags = const {AppointmentFlag.staffInactive},
  List<String> staff = const ['Juliana'],
  List<String> services = const ['Extensão de cílios'],
}) => FlaggedAppointment(
  appointmentId: id,
  startsAt: startsAt,
  endsAt: startsAt.add(const Duration(hours: 1)),
  clientLabel: client,
  staffNames: staff,
  services: services,
  flags: flags,
);

/// Four times on two days: two of Juliana, deactivated; one outside the
/// schedule; one of a paused service.
final FlaggedAppointments toDecideList = FlaggedAppointments(
  zone: EstablishmentTimeZone.saoPaulo,
  appointments: [
    // Tuesday 8/12, 10:00 and 15:30 in São Paulo.
    flagged('a1', startsAt: DateTime.utc(2026, 12, 8, 13)),
    flagged(
      'a2',
      startsAt: DateTime.utc(2026, 12, 8, 18, 30),
      client: 'Renata Alves',
      services: const ['Lash lifting'],
    ),
    // Wednesday 9/12, 09:00 and 11:00.
    flagged(
      'a3',
      startsAt: DateTime.utc(2026, 12, 9, 12),
      client: 'Paula Ramos',
      flags: const {AppointmentFlag.serviceUnavailable},
      staff: const ['Ana Paula'],
      services: const ['Escova modelada'],
    ),
    flagged(
      'a4',
      startsAt: DateTime.utc(2026, 12, 9, 14),
      client: 'Aline Duarte',
      flags: const {
        AppointmentFlag.outsideSchedule,
        AppointmentFlag.staffServiceRemoved,
      },
      staff: const ['Ana Paula'],
      services: const ['Coloração'],
    ),
  ],
);
