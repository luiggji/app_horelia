import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The code screen (CLI-04): checks the six digits as soon as the last one
/// is typed, and allows a new code after [resendAfter].
class CodeViewModel extends Cubit<CodeState> {
  CodeViewModel(
    this._auth, {
    required this.email,
    this.resendAfter = const Duration(seconds: 45),
  }) : super(CodeState.initial(secondsToResend: resendAfter.inSeconds));

  final AuthRepository _auth;

  /// Where the code went.
  final EmailAddress email;

  /// Wait before a new code can be asked.
  final Duration resendAfter;

  Timer? _countdown;

  /// Starts the countdown to "enviar um código novo".
  void start() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.secondsToResend - 1;
      _emitSeconds(left < 0 ? 0 : left);
      if (left <= 0) timer.cancel();
    });
  }

  void _emitSeconds(int seconds) => emit(switch (state) {
    CodeInitial() => CodeState.initial(secondsToResend: seconds),
    CodeLoading() => CodeState.loading(secondsToResend: seconds),
    CodeWrong() => CodeState.wrongCode(secondsToResend: seconds),
    CodeFailure(:final failure) => CodeState.failure(
      failure: failure,
      secondsToResend: seconds,
    ),
    CodeSuccess(:final needsProfile) => CodeState.success(
      needsProfile: needsProfile,
      secondsToResend: seconds,
    ),
  });

  /// Clears the error while the code is being retyped.
  void edit() {
    if (state is CodeWrong || state is CodeFailure) {
      emit(CodeState.initial(secondsToResend: state.secondsToResend));
    }
  }

  /// Checks the six digits.
  Future<void> verify(String code) async {
    final seconds = state.secondsToResend;
    emit(CodeState.loading(secondsToResend: seconds));
    final result = await _auth.verifyEmailCode(email, code);
    if (isClosed) return;
    final left = state.secondsToResend;
    emit(switch (result) {
      Success(:final value) => CodeState.success(
        needsProfile: value == SignInOutcome.needsProfile,
        secondsToResend: left,
      ),
      Failure(failure: ValidationFailure()) => CodeState.wrongCode(
        secondsToResend: left,
      ),
      Failure(:final failure) => CodeState.failure(
        failure: failure,
        secondsToResend: left,
      ),
    });
  }

  /// Sends a new code and restarts the countdown.
  Future<void> resend() async {
    final result = await _auth.requestEmailCode(email);
    if (isClosed) return;
    switch (result) {
      case Success():
        emit(CodeState.initial(secondsToResend: resendAfter.inSeconds));
        start();
      case Failure(:final failure):
        emit(
          CodeState.failure(
            failure: failure,
            secondsToResend: state.secondsToResend,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _countdown?.cancel();
    return super.close();
  }
}
