import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/salon_changes/data/services/to_decide_service.dart';

/// "Para decidir" of the demonstration, answered as
/// `list_flagged_appointments`: the first open times of the demonstration
/// agenda, each with one of the four marks in turn, so "Cancelar com aviso"
/// goes through the same agenda. "Manter" takes a time off the list.
class DemoToDecideService implements ToDecideService {
  DemoToDecideService(this._agenda);

  final DemoSalonAgendaService _agenda;
  final Set<String> _kept = {};

  /// How many times of the agenda the demonstration marks.
  static const int marked = 5;

  static const List<String> _marks = [
    'staff_inactive',
    'outside_schedule',
    'staff_inactive',
    'service_unavailable',
    'staff_service_removed',
  ];

  @override
  Future<Object?> listFlaggedAppointments(String establishmentId) async {
    final open = _agenda.openFutureAppointments(establishmentId);
    final marks = {
      for (final (index, row) in open.take(marked).indexed)
        row['appointment_id']: _marks[index % _marks.length],
    };
    final appointments = [
      for (final row in open)
        if (marks[row['appointment_id']] case final String mark
            when !_kept.contains(row['appointment_id']))
          {
            ...row,
            'flags': [mark],
          },
    ];
    return {'total': appointments.length, 'appointments': appointments};
  }

  @override
  Future<void> keepFlaggedAppointment(String appointmentId) async =>
      _kept.add(appointmentId);
}
