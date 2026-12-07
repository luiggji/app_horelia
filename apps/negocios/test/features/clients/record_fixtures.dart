import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';

ClientAppointment appointmentAt(String id, DateTime at) => ClientAppointment(
  appointmentId: id,
  startsAt: at,
  status: AppointmentStatus.completed,
  services: const ['Manicure'],
  staffNames: const ['Carla'],
);

/// The record of Dona Cida, as the owner sees it.
SalonClientRecord cidaRecord({
  ClientNote? note,
  DateTime? nextBefore,
  ClientRecordActions actions = const ClientRecordActions(
    canBook: true,
    canEditContact: true,
    canEditNote: true,
    canRequestMerge: true,
    canErase: true,
    upcomingCount: 1,
  ),
  MergeState? merge = const MergeState(
    status: ClientMergeStatus.suggested,
    otherClientId: 'c3',
    otherName: 'Aparecida Lima',
  ),
  bool hasApp = false,
  bool deleted = false,
  List<ClientAppointment>? appointments,
}) => SalonClientRecord(
  id: 'c2',
  establishmentId: 'e1',
  zone: EstablishmentTimeZone.saoPaulo,
  name: deleted ? null : 'Dona Cida',
  whatsappE164: deleted ? null : '+5543988887777',
  hasApp: hasApp,
  accountDeleted: deleted,
  since: DateTime.utc(2026, 10, 2, 12),
  stats: const ClientStats(completed: 6, noShow: 1, cancelledByClient: 1),
  note: note,
  appointments:
      appointments ??
      [
        appointmentAt('a1', DateTime.utc(2026, 12, 8, 13)),
        appointmentAt('a2', DateTime.utc(2026, 11, 12, 13)),
      ],
  nextBefore: nextBefore,
  merge: merge,
  actions: actions,
);
