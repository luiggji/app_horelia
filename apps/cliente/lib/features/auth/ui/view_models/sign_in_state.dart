import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';

part 'sign_in_state.freezed.dart';

/// What the entry screen or its e-mail step is doing right now.
///
/// [checking] is the entry check before the code is asked for ("Conferindo…",
/// spec 010, FR-030); [email] is the request of the code itself.
enum SignInBusy { google, apple, checking, email, guest }

@freezed
sealed class SignInState with _$SignInState {
  /// Waiting for a choice. [lastMethod] marks "Último acesso".
  const factory SignInState.initial({SignInMethod? lastMethod}) = SignInInitial;

  /// Signing in or sending the code.
  const factory SignInState.loading({
    required SignInBusy busy,
    SignInMethod? lastMethod,
  }) = SignInLoading;

  /// The e-mail was not accepted; the field shows why.
  const factory SignInState.invalidEmail({
    required ValidationReason reason,
    SignInMethod? lastMethod,
  }) = SignInInvalidEmail;

  /// The e-mail with the code did not leave: too many codes asked, or the
  /// e-mail service failed. Never "sent" (FR-014); Google is the way out.
  const factory SignInState.codeNotSent({SignInMethod? lastMethod}) =
      SignInCodeNotSent;

  /// Something failed (no connection, error, too many attempts).
  const factory SignInState.failure({
    required AppFailure failure,
    SignInMethod? lastMethod,
  }) = SignInFailure;

  /// The code went to [email]: the code screen comes next.
  const factory SignInState.codeSent({
    required String email,
    SignInMethod? lastMethod,
  }) = SignInCodeSent;

  /// Signed in with Google or Apple. The sign-up comes next when
  /// [needsProfile].
  const factory SignInState.success({
    required bool needsProfile,
    SignInMethod? lastMethod,
  }) = SignInSuccess;

  /// Opened with an account already signed in, by a link: Início comes
  /// next (rule 15).
  const factory SignInState.alreadySignedIn({SignInMethod? lastMethod}) =
      SignInAlreadySignedIn;

  /// Going on as a guest ("Continuar como convidada"): Início, or the screen
  /// that opened the entry, comes next.
  const factory SignInState.guest({SignInMethod? lastMethod}) = SignInGuest;
}
