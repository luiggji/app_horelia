import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/code_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The code screen (CLI-04): checks the six digits as soon as the last one
/// is typed, and allows a new code after [resendAfter], the same wait as the
/// server (FR-010).
class CodeViewModel extends Cubit<CodeState> {
  CodeViewModel(
    this._auth, {
    required this.email,
    this._analytics = const DisabledAnalytics(),
    this._check = const NoEntryCheck(),
    this.resendAfter = EmailCodePolicy.resendInterval,
  }) : super(CodeState.initial(secondsToResend: resendAfter.inSeconds));

  final AuthRepository _auth;
  final Analytics _analytics;
  final EntryCheck _check;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  bool _resending = false;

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

  /// Checks the six digits. Anything but six digits is ignored, and so is a
  /// second call while one is on its way or after it went through (rule 13).
  Future<void> verify(String code) async {
    if (state is CodeLoading || state is CodeSuccess) return;
    if (!_sixDigits.hasMatch(code)) return;
    final seconds = state.secondsToResend;
    emit(CodeState.loading(secondsToResend: seconds));
    final result = await _auth.verifyEmailCode(email, code);
    if (isClosed) return;
    final left = state.secondsToResend;
    _track(result);
    // Accepted, the screen leaves: the countdown stops, so no tick emits
    // the success again and moves on a second time over the next step.
    if (result is Success) _countdown?.cancel();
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

  void _track(Result<SignInOutcome> result) {
    const method = 'email_code';
    switch (result) {
      case Success(:final value):
        final account = value == SignInOutcome.needsProfile
            ? 'new'
            : 'existing';
        unawaited(
          _analytics.track(
            'sign_in_completed',
            properties: {'method': method, 'account': account},
          ),
        );
      case Failure(:final failure):
        unawaited(
          _analytics.track(
            'sign_in_failed',
            properties: {
              'method': method,
              'failure': failureEventName(failure),
            },
          ),
        );
    }
  }

  /// Sends a new code and restarts the countdown. A second tap while it is
  /// on its way does nothing; a failure keeps the countdown where it was.
  /// The new code also goes through the entry check (spec 010, FR-030).
  Future<void> resend() async {
    // Once the code went through the screen is leaving: no new code.
    if (_resending || state is CodeLoading || state is CodeSuccess) return;
    _resending = true;
    final Result<void> result;
    switch (await _check.token()) {
      case Success(value: final token?):
        result = await _auth.requestEmailCode(email, captchaToken: token);
      case Success():
        result = await _auth.requestEmailCode(email);
      // She closed the challenge: nothing changes.
      case Failure(failure: ConflictFailure(code: EntryCheckCodes.cancelled)):
        _resending = false;
        return;
      case Failure(:final failure):
        result = Failure(failure);
    }
    _resending = false;
    if (isClosed) return;
    switch (result) {
      case Success():
        unawaited(
          _analytics.track(
            'sign_in_code_requested',
            properties: {'method': 'email_code'},
          ),
        );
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
