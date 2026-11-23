import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

part 'account_state.freezed.dart';

@freezed
sealed class AccountState with _$AccountState {
  /// Before the first load.
  const factory AccountState.initial() = AccountInitial;

  /// Loading the account.
  const factory AccountState.loading() = AccountLoading;

  /// The form with the account. Errors show under each field after
  /// "Salvar"; [saving] while it is on its way; [saveFailure] when the
  /// account could not be saved.
  const factory AccountState.form(
    Account account, {
    ValidationReason? nameError,
    ValidationReason? phoneError,
    @Default(false) bool saving,
    AppFailure? saveFailure,
  }) = AccountForm;

  /// The account could not load.
  const factory AccountState.failure(AppFailure failure) = AccountFailure;

  /// Saved: the screen closes.
  const factory AccountState.saved(Account account) = AccountSaved;
}
