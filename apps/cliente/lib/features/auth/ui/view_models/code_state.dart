import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'code_state.freezed.dart';

@freezed
sealed class CodeState with _$CodeState {
  /// Typing the code. [secondsToResend] counts down to "enviar um código
  /// novo".
  const factory CodeState.initial({required int secondsToResend}) = CodeInitial;

  /// Checking the code.
  const factory CodeState.loading({required int secondsToResend}) = CodeLoading;

  /// The code is wrong or expired (CLI-04 erro).
  const factory CodeState.wrongCode({required int secondsToResend}) = CodeWrong;

  /// Something else failed (no connection, error, too many attempts).
  const factory CodeState.failure({
    required AppFailure failure,
    required int secondsToResend,
  }) = CodeFailure;

  /// Accepted. The sign-up comes next when [needsProfile].
  const factory CodeState.success({
    required bool needsProfile,
    required int secondsToResend,
  }) = CodeSuccess;
}
