import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';

part 'upcoming_appointments.freezed.dart';

/// What the "Próximos" of Agendamentos shows (CLI-40): the appointments
/// still to come, soonest first, and the days she is on the waitlist for.
@freezed
abstract class UpcomingAppointments with _$UpcomingAppointments {
  const factory UpcomingAppointments({
    @Default(<Appointment>[]) List<Appointment> appointments,
    @Default(<WaitlistItem>[]) List<WaitlistItem> waitlist,
  }) = _UpcomingAppointments;

  const UpcomingAppointments._();

  /// Nothing booked and nothing on the waitlist (CLI-45).
  bool get isEmpty => appointments.isEmpty && waitlist.isEmpty;
}
