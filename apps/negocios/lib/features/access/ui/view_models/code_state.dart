import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'code_state.freezed.dart';

/// The code step of NGW-01 (the same as CLI-04).
@freezed
sealed class CodeState with _$CodeState {
  const factory CodeState.initial({required int secondsToResend}) = CodeInitial;

  /// Checking the code: the field is locked (rule 13).
  const factory CodeState.loading({required int secondsToResend}) = CodeLoading;

  /// Wrong or expired code.
  const factory CodeState.wrongCode({required int secondsToResend}) = CodeWrong;

  /// No connection, too many attempts or anything else.
  const factory CodeState.failure({
    required AppFailure failure,
    required int secondsToResend,
  }) = CodeFailure;

  /// Accepted: the session changes and the router takes her on.
  const factory CodeState.success({required int secondsToResend}) = CodeSuccess;
}
