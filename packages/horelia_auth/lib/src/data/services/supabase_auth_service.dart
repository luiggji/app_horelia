import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps Supabase Auth (spec 003, contracts/app.md, "Camada de dados"): the
/// code by e-mail, the id token of Google and Apple, signing out on this
/// device and the session. No rule here; the repository decides.
class SupabaseAuthService {
  /// Creates the service over Supabase Auth.
  SupabaseAuthService(this._auth);

  final GoTrueClient _auth;

  /// The session kept on the device, restored at start.
  Session? get currentSession => _auth.currentSession;

  /// The account of the session.
  User? get currentUser => _auth.currentUser;

  /// Every change of the session, with the reason of a sign-out.
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  /// Sends the six-digit code to [email]. With [createUser], an e-mail with
  /// no account gets one (the sign-in); without it, the call fails for such
  /// an e-mail (deleting the account). [captchaToken] is the Turnstile
  /// token, which the Auth asks for once the CAPTCHA is on (ADR-0039).
  Future<void> sendEmailCode(
    String email, {
    required bool createUser,
    String? captchaToken,
  }) => _auth.signInWithOtp(
    email: email,
    shouldCreateUser: createUser,
    captchaToken: captchaToken,
  );

  /// Checks the six digits sent to [email] and starts the session.
  Future<AuthResponse> verifyEmailCode({
    required String email,
    required String code,
  }) => _auth.verifyOTP(email: email, token: code, type: OtpType.email);

  /// Starts the session with the id token of [provider] (the native window
  /// of Google or Apple), checked against [nonce].
  Future<AuthResponse> signInWithIdToken({
    required OAuthProvider provider,
    required String idToken,
    String? nonce,
  }) => _auth.signInWithIdToken(
    provider: provider,
    idToken: idToken,
    nonce: nonce,
  );

  /// Ends the session on this device only, also without a connection: the
  /// local session goes first, then the server is told (FR-026, FR-027).
  Future<void> signOutHere() => _auth.signOut();

  /// Ends every session of the account, this one included (`scope:
  /// global`): the local session goes first, then the server deletes the
  /// others (spec 010, FR-029). Throws when the server could not be told.
  Future<void> signOutEverywhere() => _auth.signOut(scope: SignOutScope.global);
}
