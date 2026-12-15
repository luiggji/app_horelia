import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/flagged_appointment.dart';

part 'to_decide_state.freezed.dart';

/// What is being sent for one time of the list.
enum ToDecideAction { keeping, cancelling }

/// What the last action did, for the quick notice; cleared by the next one.
enum ToDecideOutcome {
  /// "Manter": it left the list; the mark stays on the agenda.
  kept,

  /// "Cancelar com aviso": the client got the notice; the time is free.
  cancelled,

  /// Someone else of the salon cancelled, closed or kept it first: the list
  /// was read again (rule 17).
  resolvedElsewhere,
}

/// NGW-17, "Para decidir".
@freezed
sealed class ToDecideState with _$ToDecideState {
  const factory ToDecideState.loading() = ToDecideLoading;

  /// Could not read; offline told apart from an error (FR-050).
  const factory ToDecideState.failure(AppFailure failure) = ToDecideFailure;

  /// "Nada para decidir". [outcome]: the last time just left the list.
  const factory ToDecideState.empty(
    FlaggedAppointments list, {
    ToDecideOutcome? outcome,
  }) = ToDecideEmpty;

  /// The list, filtered by [filter] (null: all). [busyId] and [action]: the
  /// time being kept or cancelled, which locks the other actions (rule 13).
  /// [failure]: the last action failed; nothing changed.
  const factory ToDecideState.success(
    FlaggedAppointments list, {
    AppointmentFlag? filter,
    String? busyId,
    ToDecideAction? action,
    ToDecideOutcome? outcome,
    AppFailure? failure,
  }) = ToDecideSuccess;
}

/// The failure says there is no connection.
extension ToDecideFailureX on ToDecideFailure {
  bool get offline => failure is NetworkFailure;
}
