import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/session/ended_session_notice.dart';
import 'package:horelia_negocios/features/access/ui/view_models/shared_device_notice.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_state.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';

/// NGW-01, the e-mail: only the six-digit code in the beta (P5). A second
/// tap while the code is on its way does nothing (rule 13). When the server
/// ended her session, it says so once (spec 003, FR-024).
class SignInViewModel extends Cubit<SignInState> {
  SignInViewModel(
    this._auth, {
    this._analytics = const DisabledAnalytics(),
    EndedSessionNotice? notice,
    this._session,
    SharedDeviceNotice? deviceNotice,
  }) : super(
         SignInState.initial(
           sessionEnded: notice?.take() ?? false,
           deviceNotReady: deviceNotice?.take() ?? false,
         ),
       ) {
    // The sign-in may open a moment before the end is announced.
    _ended = notice?.ended.listen((_) {
      if (state is SignInInitial && notice.take()) {
        emit(const SignInState.initial(sessionEnded: true));
      }
    });
  }

  final AuthRepository _auth;
  final Analytics _analytics;

  /// Where the session of this sign-in lives (spec 010, FR-028).
  final SessionRepository? _session;
  StreamSubscription<void>? _ended;

  @override
  Future<void> close() async {
    await _ended?.cancel();
    await super.close();
  }

  /// Sends the code to [raw], once it is a valid e-mail. [captchaToken] is
  /// the token of the entry check (ADR-0039), when it is on;
  /// [sharedDevice] keeps the session of this sign-in in the tab ("Este é
  /// o computador do salão", FR-028).
  Future<void> submit(
    String raw, {
    String? captchaToken,
    bool sharedDevice = false,
  }) async {
    if (state is SignInSending) return;
    final parsed = EmailAddress.parse(raw.trim());
    final email = switch (parsed) {
      Success(:final value) => value,
      Failure() => null,
    };
    if (email == null) {
      emit(const SignInState.invalidEmail());
      return;
    }
    emit(const SignInState.sending());
    await _session?.useSharedDevice(shared: sharedDevice);
    final result = captchaToken == null
        ? await _auth.requestEmailCode(email)
        : await _auth.requestEmailCode(email, captchaToken: captchaToken);
    if (isClosed) return;
    unawaited(switch (result) {
      Success() => _analytics.track(
        'sign_in_code_requested',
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
      Success() => SignInState.sent(email),
      Failure(:final failure) => SignInState.failure(failure),
    });
  }

  /// Clears the error while the e-mail is retyped, and gets the step ready
  /// again after going back from the code.
  void edit() {
    final current = state;
    if (current is SignInInitial && !current.sessionEnded) return;
    if (current is! SignInSending) emit(const SignInState.initial());
  }
}
