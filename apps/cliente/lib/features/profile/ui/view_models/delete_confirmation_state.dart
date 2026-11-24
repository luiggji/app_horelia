import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

part 'delete_confirmation_state.freezed.dart';

/// The final sheet of "Excluir a sua conta?" (FR-028). `secondsToResend`
/// counts down to "Enviar um código novo", as on the code screen (CLI-04).
@freezed
sealed class DeleteConfirmationState with _$DeleteConfirmationState {
  /// The code is on its way to the e-mail of the account.
  const factory DeleteConfirmationState.sending() = DeleteConfirmationSending;

  /// The code was sent: waiting for the six digits and "Sim, excluir".
  const factory DeleteConfirmationState.typing({required int secondsToResend}) =
      DeleteConfirmationTyping;

  /// The code could not be sent (no connection, too many, error).
  const factory DeleteConfirmationState.failure({
    required AppFailure failure,
    required int secondsToResend,
  }) = DeleteConfirmationFailure;

  /// Checking the code and deleting: the sheet is locked until it answers.
  const factory DeleteConfirmationState.deleting({
    required int secondsToResend,
  }) = DeleteConfirmationDeleting;

  /// The code is wrong or expired: nothing was deleted.
  const factory DeleteConfirmationState.wrongCode({
    required int secondsToResend,
  }) = DeleteConfirmationWrongCode;

  /// The code was right but is no longer recent enough for the database
  /// (`reauthentication_required`): "O código venceu. Peça outro."
  const factory DeleteConfirmationState.codeExpired({
    required int secondsToResend,
  }) = DeleteConfirmationCodeExpired;

  /// The database refused: she is the only owner of an open establishment
  /// (`sole_owner`). The sheet closes and CLI-64 shows the refusal.
  const factory DeleteConfirmationState.refused() = DeleteConfirmationRefused;

  /// The deletion failed: nothing was deleted, and she can try again with
  /// the code she typed.
  const factory DeleteConfirmationState.deleteFailed({
    required AppFailure failure,
    required int secondsToResend,
  }) = DeleteConfirmationDeleteFailed;

  /// Done: the sheet closes with [deletion].
  const factory DeleteConfirmationState.done(AccountDeletion deletion) =
      DeleteConfirmationDone;
}
