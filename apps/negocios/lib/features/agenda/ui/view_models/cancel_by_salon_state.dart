import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'cancel_by_salon_state.freezed.dart';

/// "Cancelar horário" (NGW-04, folha). The reason stays after a failure.
@freezed
sealed class CancelBySalonState with _$CancelBySalonState {
  const factory CancelBySalonState.editing({
    @Default('') String reason,
    AppFailure? failure,
  }) = CancelEditing;

  /// Sending: the field, closing and Esc are locked (rule 13).
  const factory CancelBySalonState.sending({required String reason}) =
      CancelSending;

  const factory CancelBySalonState.done() = CancelDone;
}
