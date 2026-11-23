import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

part 'delete_account_state.freezed.dart';

@freezed
sealed class DeleteAccountState with _$DeleteAccountState {
  /// Before the first load.
  const factory DeleteAccountState.initial() = DeleteAccountInitial;

  /// Reading what the deletion undoes.
  const factory DeleteAccountState.loading() = DeleteAccountLoading;

  /// What happens, waiting for the confirmation, which the final sheet
  /// asks with a code (FR-028). [simulated] when the build only
  /// demonstrates the screens and nothing was deleted.
  const factory DeleteAccountState.ready(
    AccountDeletionSummary summary, {
    @Default(false) bool simulated,
  }) = DeleteAccountReady;

  /// What the deletion undoes could not be read.
  const factory DeleteAccountState.failure(AppFailure failure) =
      DeleteAccountFailure;

  /// The account is gone: the first screen of the app comes next.
  const factory DeleteAccountState.deleted() = DeleteAccountDeleted;
}
