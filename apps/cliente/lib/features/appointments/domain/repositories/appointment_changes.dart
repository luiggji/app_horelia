/// Lets another feature tell the appointments that one of them changed
/// outside the agenda functions, such as a review sent or deleted (spec
/// 007): every screen that shows the appointments loads again (rule 17).
/// The database sends no live signal for a review.
abstract interface class AppointmentChanges {
  /// Appointment [appointmentId] changed.
  void appointmentChanged(String appointmentId);
}
