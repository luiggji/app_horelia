import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_core/horelia_core.dart';

part 'appointment_detail_state.freezed.dart';

/// How a tap on "Pôr no calendário do celular" ended (FR-071).
enum CalendarAdd {
  /// The new-event screen of the phone opened.
  opened,

  /// The phone cannot open it: the screen says so.
  unavailable,

  /// Nothing to add (cancelled, past), or one is on its way.
  ignored,
}

@freezed
sealed class AppointmentDetailState with _$AppointmentDetailState {
  /// Before the first load.
  const factory AppointmentDetailState.initial() = AppointmentDetailInitial;

  /// Loading the appointment.
  const factory AppointmentDetailState.loading() = AppointmentDetailLoading;

  /// The appointment (CLI-41).
  const factory AppointmentDetailState.success({
    required Appointment appointment,

    /// Whether she can still cancel or move it within the notice the place
    /// asks for; after it, the screen says so and suggests rescheduling.
    @Default(true) bool withinNotice,

    /// Whether "Remarcar" is still offered: always within the notice, and
    /// once after it (decision of 23/11/2026).
    @Default(true) bool canReschedule,

    /// Whether "Pôr no calendário do celular" is offered: only for one
    /// still to come and not started (spec 005, FR-071).
    @Default(true) bool canAddToCalendar,

    /// Telling the place she is coming.
    @Default(false) bool confirming,

    /// Why confirming her presence did not work.
    AppFailure? actionFailure,
  }) = AppointmentDetailSuccess;

  /// The appointment could not load, or is not hers.
  const factory AppointmentDetailState.failure(AppFailure failure) =
      AppointmentDetailFailure;
}
