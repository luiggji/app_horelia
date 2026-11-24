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
  /// asks with a code (FR-028). The drafts in [summary] are closed with the
  /// account (P1).
  const factory DeleteAccountState.ready(AccountDeletionSummary summary) =
      DeleteAccountReady;

  /// She is the only active owner of an establishment that is still open:
  /// the account cannot be deleted yet, and no code is sent (spec 003, Q2,
  /// research R3).
  const factory DeleteAccountState.blocked(AccountDeletionSummary summary) =
      DeleteAccountBlocked;

  /// What the deletion undoes could not be read.
  const factory DeleteAccountState.failure(AppFailure failure) =
      DeleteAccountFailure;

  /// The account is gone: the first screen of the app comes next.
  const factory DeleteAccountState.deleted() = DeleteAccountDeleted;
}
