import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

/// Codes of the `ConflictFailure`s of this repository (ADR-0019).
abstract final class AppointmentConflicts {
  /// The notice the place asks for to cancel is over. Cancelling is still
  /// possible, but she has to confirm it knowing that (CLI-42, "fora do
  /// prazo").
  static const String cancelNoticePassed = 'cancel_notice_passed';

  /// The appointment is not in a status that allows the action, such as
  /// rating a visit that did not happen.
  static const String invalidStatus = 'invalid_appointment_status';

  /// The notice is over and she already moved the appointment once after
  /// it: only cancelling is left (decision of 23/11/2026).
  static const String lateRescheduleUsed = 'late_reschedule_used';

  /// The notice is over: moving it is still possible once, but she has to
  /// confirm it knowing that (spec 005, research R7).
  static const String rescheduleNoticePassed = 'reschedule_notice_passed';

  /// Presence was asked for before the place opened the request (24 h
  /// before the start).
  static const String attendanceNotOpen = 'attendance_not_open';

  /// Reviews arrive with their own spec; until then "Avaliar" says "Em
  /// breve" (spec 005, research R21).
  static const String reviewsUnavailable = 'reviews_unavailable';

  /// The appointment does not exist or is not hers, as some functions say
  /// it with a rule code instead of `P0002`.
  static const String notFound = 'not_found';
}

/// The appointments of the client (spec 002, contracts/repositories.md).
/// The demonstration keeps them in memory; the real version calls the RPCs
/// of the agenda (`cancel_appointment`, `reschedule_appointment`,
/// `confirm_attendance`), where every rule lives.
///
/// Without an account every method fails with `UnauthenticatedFailure`.
abstract interface class AppointmentsRepository {
  /// Fires after anything here changes an appointment or the waitlist, so
  /// the screens that show them can load again.
  Stream<void> watchChanges();

  /// What is still to come, soonest first, and the waitlist.
  Future<Result<UpcomingAppointments>> upcoming();

  /// What is over or was cancelled, latest first.
  Future<Result<List<Appointment>>> past();

  /// One appointment. `NotFoundFailure` when it is not hers.
  Future<Result<Appointment>> get(String id);

  /// Tells the place she is coming.
  Future<Result<Appointment>> confirmAttendance(String id);

  /// Cancels. After the notice the place asks for, it fails with
  /// `ConflictFailure(cancel_notice_passed)` unless [acceptLate] says she
  /// was told and cancels anyway.
  Future<Result<Appointment>> cancel(
    String id, {
    CancelReason? reason,
    bool acceptLate = false,
  });

  /// How free each day of [month] of [year] is to move this appointment to,
  /// with the same services and professionals.
  Future<Result<MonthAvailability>> rescheduleDays(
    String id, {
    required int year,
    required int month,
  });

  /// The free times of [day] for this appointment, in order. Empty when the
  /// day is full.
  Future<Result<List<ZonedDateTime>>> rescheduleSlots(
    String id,
    ZonedDateTime day,
  );

  /// Moves the appointment to [start], with the same services and
  /// professionals. `ConflictFailure(slot_unavailable)` when someone took
  /// the time first. Within the notice it is free; after it, once per
  /// appointment, and the place is told at once. A second time after the
  /// notice, this and the two above fail with
  /// `ConflictFailure(late_reschedule_used)`. After the notice, without
  /// [acceptLate], it fails with `ConflictFailure(reschedule_notice_passed)`
  /// so she is told first.
  Future<Result<Appointment>> reschedule(
    String id,
    ZonedDateTime start, {
    bool acceptLate = false,
  });

  /// Rates a visit that happened, once. The rating is of the place.
  Future<Result<Appointment>> review(
    String id, {
    required int rating,
    List<ReviewPraise> praises = const [],
    String? text,
    List<String> photoRefs = const [],
  });

  /// Changes when she is reminded.
  Future<Result<Appointment>> setReminder(String id, ReminderLead lead);

  /// Takes her off the waitlist of that day.
  Future<Result<void>> leaveWaitlist(String itemId);
}
