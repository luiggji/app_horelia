import 'package:horelia_auth/src/domain/entities/auth_session.dart';
import 'package:horelia_auth/src/domain/entities/sign_in_outcome.dart';
import 'package:horelia_core/horelia_core.dart';

/// Signing in and the session (spec 003, contracts/app.md, "Interfaces de
/// domínio").
abstract interface class AuthRepository {
  /// The current session.
  Future<Result<AuthSession>> currentSession();

  /// Every change of the session from now on (signed in, signed out, guest),
  /// so screens that depend on who is using the app can reload (rule 16).
  Stream<AuthSession> watchSession();

  /// Once per session ended by the server (account deleted, session
  /// revoked, refresh refused), so the shell shows the notice (FR-024). The
  /// app goes on as a guest.
  Stream<void> sessionEnded();

  /// The id of the account of the session, only for analytics; null without
  /// one.
  String? currentAccountId();

  /// Ends the session on this device, also without a connection: the app
  /// goes back to the entry screens. The account stays as it is.
  ///
  /// With [everywhere] ("Sair de todos os lugares", spec 010, FR-029) every
  /// session of the account ends, on every device. It needs the server:
  /// without it nothing changes and the failure comes back. When the
  /// session here ended but the server could not end the others, the
  /// failure comes back too, with the device already signed out.
  Future<Result<void>> signOut({bool everywhere = false});

  /// Back from the sign-up before finishing it: ends the session, and the
  /// entry screen comes next (FR-019).
  Future<Result<void>> abandonSignUp();

  /// The method used last time on this device, if any.
  Future<Result<SignInMethod?>> lastSignInMethod();

  /// Signs in with Google.
  Future<Result<SignInOutcome>> signInWithGoogle();

  /// Signs in with Apple (iPhone only).
  Future<Result<SignInOutcome>> signInWithApple();

  /// Sends the six-digit code to [email]. [captchaToken] is the token of
  /// the entry check (Turnstile, ADR-0039); without it, or empty, the code
  /// is asked for as before the check existed. Checking the code never
  /// takes it: the CAPTCHA of the Auth does not cover `/verify` (T006).
  Future<Result<void>> requestEmailCode(
    EmailAddress email, {
    String? captchaToken,
  });

  /// Checks [code] for [email]. A wrong or expired code fails with
  /// `ValidationFailure(field: 'code', reason: invalidCode)`. Never
  /// [SignInOutcome.cancelled].
  Future<Result<SignInOutcome>> verifyEmailCode(
    EmailAddress email,
    String code,
  );

  /// Goes on without an account, asking nothing of a server.
  Future<Result<void>> continueAsGuest();
}
