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

  /// What happens, waiting for the confirmation. [deleting] while it is on
  /// its way; [deleteFailure] when it could not be done; [simulated] when
  /// the build only demonstrates the screens and nothing was deleted.
  const factory DeleteAccountState.ready(
    AccountDeletionSummary summary, {
    @Default(false) bool deleting,
    @Default(false) bool simulated,
    AppFailure? deleteFailure,
  }) = DeleteAccountReady;

  /// What the deletion undoes could not be read.
  const factory DeleteAccountState.failure(AppFailure failure) =
      DeleteAccountFailure;

  /// The account is gone: the first screen of the app comes next.
  const factory DeleteAccountState.deleted() = DeleteAccountDeleted;
}
