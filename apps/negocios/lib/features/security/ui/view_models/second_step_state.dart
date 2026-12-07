import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';

part 'second_step_state.freezed.dart';

/// NGW-31, creating the second step: the QR and the key, the first code,
/// then the 10 recovery codes shown once.
@freezed
sealed class EnrollState with _$EnrollState {
  const factory EnrollState.loading() = EnrollLoading;

  /// Waiting for the first code. [wrongCode]: the last one did not match
  /// (only the code is cleared); [lockedUntil]: five wrong codes in a row.
  const factory EnrollState.scanning(
    MfaEnrollment enrollment, {
    @Default(false) bool wrongCode,
    DateTime? lockedUntil,
    AppFailure? failure,
  }) = EnrollScanning;

  /// Checking the first code: everything waits (rule 13).
  const factory EnrollState.confirming(MfaEnrollment enrollment) =
      EnrollConfirming;

  /// Created: the 10 codes to keep.
  const factory EnrollState.codes(RecoveryCodes codes) = EnrollCodes;

  /// Created, but the codes did not come; [failure] says why.
  const factory EnrollState.codesFailed(AppFailure failure) = EnrollCodesFailed;

  /// It could not start.
  const factory EnrollState.failure(AppFailure failure) = EnrollFailure;
}

/// How she answers the second step on the entry.
enum VerifyMode { app, recovery }

/// NGW-31, the second step on the entry of a new browser (or after 30
/// days).
@freezed
sealed class VerifyState with _$VerifyState {
  /// Typing. [wrongCode]: the last code did not match; [failure]: it could
  /// not be checked (no connection, or anything else).
  const factory VerifyState.ready({
    @Default(VerifyMode.app) VerifyMode mode,
    @Default(false) bool wrongCode,
    AppFailure? failure,
  }) = VerifyReady;

  /// Checking: everything waits (rule 13).
  const factory VerifyState.checking(VerifyMode mode) = VerifyChecking;

  /// Five wrong codes in a row: new attempts come back at [until] (UTC).
  const factory VerifyState.locked(DateTime until) = VerifyLocked;

  /// Entered with a recovery code: it is spent and the app was removed.
  const factory VerifyState.recovered() = VerifyRecovered;

  /// Checked: she goes on.
  const factory VerifyState.done() = VerifyDone;
}
