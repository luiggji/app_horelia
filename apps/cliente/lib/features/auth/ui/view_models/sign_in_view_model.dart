import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/sign_in_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The sign-in screen (CLI-03): Google, Apple (iPhone only) or the code by
/// e-mail (ADR-0011).
class SignInViewModel extends Cubit<SignInState> {
  SignInViewModel(this._auth) : super(const SignInState.initial());

  final AuthRepository _auth;

  /// Reads which method was used last, for the "Último acesso" badge,
  /// without undoing what the client did in the meantime.
  Future<void> load() async {
    final result = await _auth.lastSignInMethod();
    if (isClosed) return;
    if (result case Success(:final value)) {
      emit(state.copyWith(lastMethod: value));
    }
  }

  Future<void> signInWithGoogle() =>
      _social(SignInBusy.google, _auth.signInWithGoogle);

  Future<void> signInWithApple() =>
      _social(SignInBusy.apple, _auth.signInWithApple);

  Future<void> _social(
    SignInBusy busy,
    Future<Result<bool>> Function() signIn,
  ) async {
    final last = state.lastMethod;
    emit(SignInState.loading(busy: busy, lastMethod: last));
    final result = await signIn();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => SignInState.success(
        needsProfile: value,
        lastMethod: last,
      ),
      Failure(:final failure) => SignInState.failure(
        failure: failure,
        lastMethod: last,
      ),
    });
  }

  /// Validates [input] and sends the code.
  Future<void> requestCode(String input) async {
    final last = state.lastMethod;
    switch (EmailAddress.parse(input)) {
      case Failure(failure: ValidationFailure(:final reason)):
        emit(SignInState.invalidEmail(reason: reason, lastMethod: last));
      case Failure(:final failure):
        emit(SignInState.failure(failure: failure, lastMethod: last));
      case Success(value: final email):
        emit(SignInState.loading(busy: SignInBusy.email, lastMethod: last));
        final result = await _auth.requestEmailCode(email);
        if (isClosed) return;
        emit(switch (result) {
          Success() => SignInState.codeSent(
            email: email.value,
            lastMethod: last,
          ),
          Failure(:final failure) => SignInState.failure(
            failure: failure,
            lastMethod: last,
          ),
        });
    }
  }

  /// Back to waiting, after the screen acted on a result or the e-mail
  /// changed.
  void reset() => emit(SignInState.initial(lastMethod: state.lastMethod));
}
