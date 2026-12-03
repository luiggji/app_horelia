import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';

part 'cancel_by_salon_state.freezed.dart';

/// Why the server refused to cancel, read from the appointment fetched again
/// after `invalid_appointment_status` (rule 17: the agenda decides).
enum CancelRefusal {
  /// It started meanwhile and is still to be closed.
  alreadyStarted,

  /// The client cancelled it first.
  cancelledByClient,

  /// Someone else of the salon cancelled it first.
  cancelledBySalon,

  /// Someone of the salon closed it as completed first.
  completed,

  /// Someone of the salon marked it as a no show first.
  noShow;

  /// Whether the appointment is no longer open, so the panel goes back to the
  /// detail, where its new status shows.
  bool get leavesTheSheet => this != alreadyStarted;
}

/// "Cancelar horário" (NGW-04, folha). The reason stays after a failure.
@freezed
sealed class CancelBySalonState with _$CancelBySalonState {
  /// [refusal] and [current] come together, when a refusal was explained by
  /// reading the appointment again; [current] is that fresh reading.
  const factory CancelBySalonState.editing({
    @Default('') String reason,
    AppFailure? failure,
    CancelRefusal? refusal,
    SalonAppointment? current,
  }) = CancelEditing;

  /// Sending: the field, closing and Esc are locked (rule 13).
  const factory CancelBySalonState.sending({required String reason}) =
      CancelSending;

  const factory CancelBySalonState.done() = CancelDone;
}
