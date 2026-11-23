import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_core/horelia_core.dart';

part 'cancel_state.freezed.dart';

@freezed
sealed class CancelState with _$CancelState {
  /// Before the appointment is known.
  const factory CancelState.initial() = CancelInitial;

  /// Loading the appointment.
  const factory CancelState.loading() = CancelLoading;

  /// Asking whether she really cancels (CLI-42).
  const factory CancelState.success({
    required Appointment appointment,

    /// The notice the place asks for is over (CLI-42, "fora do prazo").
    required bool late,

    /// Whether "Remarcar" is still offered: after the notice, only while she
    /// has not moved it once already (decision of 23/11/2026).
    @Default(true) bool canReschedule,

    /// Why she cancels, when she says.
    CancelReason? reason,

    /// Cancelling.
    @Default(false) bool submitting,

    /// Why cancelling did not work.
    AppFailure? failure,
  }) = CancelSuccess;

  /// Cancelled.
  const factory CancelState.done({required Appointment appointment}) =
      CancelDone;

  /// The appointment could not load.
  const factory CancelState.failure(AppFailure failure) = CancelFailure;
}
