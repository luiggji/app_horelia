import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/shared_device_notice.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';

/// The code step: checks the six digits as soon as the last one is typed and
/// allows a new code after [resendAfter], the wait of the server (FR-010).
class CodeViewModel extends Cubit<CodeState> {
  CodeViewModel(
    this._auth, {
    required this.email,
    this._analytics = const DisabledAnalytics(),
    this.resendAfter = EmailCodePolicy.resendInterval,
    this.afterSignIn,
    this._session,
    this._salons,
    this._deviceNotice,
  }) : super(CodeState.initial(secondsToResend: resendAfter.inSeconds));

  final AuthRepository _auth;
  final Analytics _analytics;

  /// Whether this sign-in is on the salon computer (spec 010, FR-028).
  final SessionRepository? _session;

  /// Marks the salon computer, so its session ends in 8 hours.
  final EstablishmentsRepository? _salons;

  /// Tells the sign-in why she was signed out.
  final SharedDeviceNotice? _deviceNotice;

  /// Where the code went.
  final EmailAddress email;

  /// Wait before a new code can be asked.
  final Duration resendAfter;

  /// What follows a right code before the screen moves on, such as
  /// forgetting the PKCE verifier. Its failure does not stop her.
  final Future<void> Function()? afterSignIn;

  static final RegExp _sixDigits = RegExp(r'^\d{6}$');

  Timer? _countdown;
  bool _resending = false;

  /// Starts the countdown to "Enviar um código novo".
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
    CodeSuccess() => CodeState.success(secondsToResend: seconds),
  });

  /// Clears the error while the code is retyped.
  void edit() {
    if (state is CodeWrong || state is CodeFailure) {
      emit(CodeState.initial(secondsToResend: state.secondsToResend));
    }
  }

  /// Checks the six digits; anything else is ignored, and so is a second
  /// call while one is on its way or after it went through (rule 13).
  Future<void> verify(String code) async {
    if (state is CodeLoading || state is CodeSuccess) return;
    if (!_sixDigits.hasMatch(code)) return;
    emit(CodeState.loading(secondsToResend: state.secondsToResend));
    final verified = await _auth.verifyEmailCode(email, code);
    var result = verified;
    if (verified is Success) {
      await afterSignIn?.call();
      final marked = await _markSharedDevice();
      if (marked case Failure(:final failure)) {
        // Without the mark the session of the salon computer would not end
        // in 8 hours (FR-028): she enters again, told why.
        _deviceNotice?.markFailed();
        await _auth.signOut();
        result = Failure(failure);
      }
    }
    if (isClosed) return;
    final left = state.secondsToResend;
    unawaited(switch (result) {
      Success() => _analytics.track(
        'sign_in_completed',
        properties: {'method': 'email_code'},
      ),
      Failure(:final failure) => _analytics.track(
        'sign_in_failed',
        properties: {
          'method': 'email_code',
          'failure': failureEventName(failure),
        },
      ),
    });
    emit(switch (result) {
      Success() => CodeState.success(secondsToResend: left),
      Failure(failure: ValidationFailure()) => CodeState.wrongCode(
        secondsToResend: left,
      ),
      Failure(:final failure) => CodeState.failure(
        failure: failure,
        secondsToResend: left,
      ),
    });
  }

  /// Marks the salon computer when this sign-in is on it, trying once
  /// more when the first try fails.
  Future<Result<void>> _markSharedDevice() async {
    final salons = _salons;
    if (salons == null || !(_session?.sharedDevice ?? false)) {
      return const Success(null);
    }
    final first = await salons.markSharedDevice();
    if (first is Success) return const Success(null);
    return switch (await salons.markSharedDevice()) {
      Success() => const Success(null),
      Failure(:final failure) => Failure(failure),
    };
  }

  /// Sends a new code and restarts the countdown. A failure keeps the
  /// countdown where it was.
  Future<void> resend() async {
    if (_resending || state is CodeLoading || state.secondsToResend > 0) {
      return;
    }
    _resending = true;
    final result = await _auth.requestEmailCode(email);
    _resending = false;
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
