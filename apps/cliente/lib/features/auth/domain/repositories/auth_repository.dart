import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_core/horelia_core.dart';

/// Signing in and the session (spec 002, contracts/repositories.md). The
/// real version uses Supabase Auth (spec of EP-01).
abstract interface class AuthRepository {
  /// The current session.
  Future<Result<AuthSession>> currentSession();

  /// Every change of the session from now on (signed in, signed out, guest),
  /// so screens that depend on who is using the app can reload.
  Stream<AuthSession> watchSession();

  /// Ends the session on this device: the app goes back to the entry
  /// screens. The account stays as it is.
  Future<Result<void>> signOut();

  /// The method used last time on this device, if any.
  Future<Result<SignInMethod?>> lastSignInMethod();

  /// Signs in with Google. True when the profile still has to be filled.
  Future<Result<bool>> signInWithGoogle();

  /// Signs in with Apple. True when the profile still has to be filled.
  Future<Result<bool>> signInWithApple();

  /// Sends the six-digit code to [email].
  Future<Result<void>> requestEmailCode(EmailAddress email);

  /// Checks [code] for [email]. True when the profile still has to be
  /// filled. A wrong or expired code fails with
  /// `ValidationFailure(field: 'code', reason: invalidCode)`.
  Future<Result<bool>> verifyEmailCode(EmailAddress email, String code);

  /// Goes on without an account.
  Future<Result<void>> continueAsGuest();
}
