import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_core/horelia_core.dart';

part 'reschedule_state.freezed.dart';

@freezed
sealed class RescheduleState with _$RescheduleState {
  /// Before the first load.
  const factory RescheduleState.initial() = RescheduleInitial;

  /// Loading the appointment and the calendar.
  const factory RescheduleState.loading() = RescheduleLoading;

  /// Choosing a new day and time (CLI-43).
  const factory RescheduleState.success({
    required Appointment appointment,

    /// The month on the calendar.
    required MonthAvailability month,

    /// The notice is over: this is the one time she can move it after it,
    /// and the place is told at once (decision of 23/11/2026).
    @Default(false) bool late,

    /// Changing month.
    @Default(false) bool monthLoading,

    /// The chosen day.
    ZonedDateTime? day,

    /// The free times of the chosen day; null while they load. Empty on a
    /// full day.
    List<ZonedDateTime>? slots,

    /// Why the free times of the chosen day did not load.
    AppFailure? slotsFailure,

    /// The chosen time.
    ZonedDateTime? slot,

    /// Moving the appointment.
    @Default(false) bool submitting,

    /// Why moving the appointment did not work.
    AppFailure? failure,
  }) = RescheduleSuccess;

  /// Moved.
  const factory RescheduleState.done({required Appointment appointment}) =
      RescheduleDone;

  /// The appointment or the calendar could not load.
  const factory RescheduleState.failure(AppFailure failure) = RescheduleFailure;
}
