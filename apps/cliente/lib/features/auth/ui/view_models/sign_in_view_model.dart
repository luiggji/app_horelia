import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The entry screen (CLI-03) and its e-mail step: Google, Apple (iPhone
/// only), the code by e-mail (ADR-0011) or going on as a guest.
///
/// The code is asked for only after the entry check (Turnstile, spec 010,
/// FR-030) hands over a token; without the check in this build, as before.
///
/// A second tap while one way in is on its way does nothing (rule 13). The
/// funnel events carry only the method and the kind of failure (FR-041).
class SignInViewModel extends Cubit<SignInState> {
  SignInViewModel(
    this._auth, {
    this._analytics = const DisabledAnalytics(),
    this._check = const NoEntryCheck(),
  }) : super(const SignInState.initial());

  final AuthRepository _auth;
  final Analytics _analytics;
  final EntryCheck _check;

  static String _methodName(SignInMethod method) => switch (method) {
    SignInMethod.google => 'google',
    SignInMethod.apple => 'apple',
    SignInMethod.emailCode => 'email_code',
  };

  void _track(String event, SignInMethod method, [AppFailure? failure]) =>
      unawaited(
        _analytics.track(
          event,
          properties: {
            'method': _methodName(method),
            'failure': ?(failure == null ? null : failureEventName(failure)),
          },
        ),
      );

  /// Reads which method was used last, for the "Último acesso" badge,
  /// without undoing what the client did in the meantime. Opened with an
  /// account already signed in, it sends her to Início instead.
  Future<void> load() async {
    final (session, result) = await (
      _auth.currentSession(),
      _auth.lastSignInMethod(),
    ).wait;
    if (isClosed) return;
    if (session case Success(value: AuthSession.signedIn)) {
      emit(SignInState.alreadySignedIn(lastMethod: state.lastMethod));
      return;
    }
    if (result case Success(:final value)) {
      emit(state.copyWith(lastMethod: value));
    }
  }

  Future<void> signInWithGoogle() =>
      _social(SignInBusy.google, SignInMethod.google, _auth.signInWithGoogle);

  Future<void> signInWithApple() =>
      _social(SignInBusy.apple, SignInMethod.apple, _auth.signInWithApple);

  Future<void> _social(
    SignInBusy busy,
    SignInMethod method,
    Future<Result<SignInOutcome>> Function() signIn,
  ) async {
    if (state is SignInLoading) return;
    final last = state.lastMethod;
    _track('sign_in_started', method);
    emit(SignInState.loading(busy: busy, lastMethod: last));
    final result = await signIn();
    if (isClosed) return;
    switch (result) {
      case Success(value: SignInOutcome.cancelled):
        break;
      case Success(:final value):
        unawaited(
          _analytics.track(
            'sign_in_completed',
            properties: {
              'method': _methodName(method),
              'account': value == SignInOutcome.needsProfile
                  ? 'new'
                  : 'existing',
            },
          ),
        );
      case Failure(:final failure):
        _track('sign_in_failed', method, failure);
    }
    emit(switch (result) {
      // She closed the window: back to the choice, with no message (FR-015).
      Success(value: SignInOutcome.cancelled) => SignInState.initial(
        lastMethod: last,
      ),
      Success(:final value) => SignInState.success(
        needsProfile: value == SignInOutcome.needsProfile,
        lastMethod: last,
      ),
      Failure(:final failure) => SignInState.failure(
        failure: failure,
        lastMethod: last,
      ),
    });
  }

  /// "Continuar como convidada": browses without an account, which is asked
  /// only to book, save and review.
  Future<void> continueAsGuest() async {
    if (state is SignInLoading) return;
    final last = state.lastMethod;
    emit(SignInState.loading(busy: SignInBusy.guest, lastMethod: last));
    final result = await _auth.continueAsGuest();
    if (isClosed) return;
    emit(switch (result) {
      Success() => SignInState.guest(lastMethod: last),
      Failure(:final failure) => SignInState.failure(
        failure: failure,
        lastMethod: last,
      ),
    });
  }

  /// Validates [input] and sends the code. A limit on codes or a failure of
  /// the e-mail service says the code did not leave, with Google as the way
  /// out (FR-014); never that it was sent.
  Future<void> requestCode(String input) async {
    if (state is SignInLoading) return;
    final last = state.lastMethod;
    switch (EmailAddress.parse(input)) {
      case Failure(failure: ValidationFailure(:final reason)):
        emit(SignInState.invalidEmail(reason: reason, lastMethod: last));
      case Failure(:final failure):
        emit(SignInState.failure(failure: failure, lastMethod: last));
      case Success(value: final email):
        _track('sign_in_started', SignInMethod.emailCode);
        String? token;
        if (_check.enabled) {
          emit(
            SignInState.loading(busy: SignInBusy.checking, lastMethod: last),
          );
          final checked = await _check.token();
          if (isClosed) return;
          switch (checked) {
            case Success(:final value):
              token = value;
            // She closed the challenge: back to the e-mail, with no message.
            case Failure(
              failure: ConflictFailure(code: EntryCheckCodes.cancelled),
            ):
              emit(SignInState.initial(lastMethod: last));
              return;
            // No code is asked for without the check (SC-010).
            case Failure(:final failure):
              _track('sign_in_failed', SignInMethod.emailCode, failure);
              emit(SignInState.failure(failure: failure, lastMethod: last));
              return;
          }
        }
        emit(SignInState.loading(busy: SignInBusy.email, lastMethod: last));
        final result = token == null
            ? await _auth.requestEmailCode(email)
            : await _auth.requestEmailCode(email, captchaToken: token);
        if (isClosed) return;
        switch (result) {
          case Success():
            _track('sign_in_code_requested', SignInMethod.emailCode);
            emit(SignInState.codeSent(email: email.value, lastMethod: last));
          case Failure(:final failure):
            _track('sign_in_failed', SignInMethod.emailCode, failure);
            emit(switch (failure) {
              // The Auth refused the token: the check failed, not the
              // e-mail.
              _ when EntryCheckCodes.isFailure(failure) => SignInState.failure(
                failure: failure,
                lastMethod: last,
              ),
              ConflictFailure(code: ConflictCodes.rateLimited) ||
              ServerFailure() => SignInState.codeNotSent(lastMethod: last),
              _ => SignInState.failure(failure: failure, lastMethod: last),
            });
        }
    }
  }

  /// Back to waiting, after the screen acted on a result or the e-mail
  /// changed.
  void reset() => emit(SignInState.initial(lastMethod: state.lastMethod));
}
