import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';

part 'account_security_state.freezed.dart';

/// What NGW-39 is doing right now.
enum AccountSecurityAction { none, creatingCodes, leaving }

/// NGW-39, "Conta e segurança".
@freezed
sealed class AccountSecurityState with _$AccountSecurityState {
  const factory AccountSecurityState.loading() = AccountSecurityLoading;

  /// The second step of the account and this browser. [codes]: the new
  /// recovery codes, shown once; [failure]: the last action failed;
  /// [signedOutHereOnly]: this device signed out but the others could not
  /// be ended.
  const factory AccountSecurityState.ready({
    required SecondStepStatus status,
    required bool sharedDevice,
    @Default(AccountSecurityAction.none) AccountSecurityAction action,
    RecoveryCodes? codes,
    AppFailure? failure,
    @Default(false) bool signedOutHereOnly,
  }) = AccountSecurityReady;

  const factory AccountSecurityState.failure(AppFailure failure) =
      AccountSecurityFailure;
}
