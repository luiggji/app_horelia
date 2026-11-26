/// Her other appointment at the same time, as the agenda said it when it
/// refused a booking or a move (`client_overlap`, spec 005). It rides as the
/// cause of that `ConflictFailure`, so the screen can link to it.
final class OtherAppointment {
  const OtherAppointment(this.appointmentId);

  /// The id of her other appointment.
  final String appointmentId;

  @override
  String toString() => 'OtherAppointment($appointmentId)';
}
