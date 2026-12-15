import 'dart:async';

import 'package:horelia_auth/src/data/mappers/profile_row_mapper.dart';
import 'package:horelia_auth/src/data/services/device_entry_store.dart';
import 'package:horelia_auth/src/data/services/profile_service.dart';
import 'package:horelia_auth/src/data/services/supabase_auth_service.dart';
import 'package:horelia_auth/src/domain/entities/auth_session.dart';
import 'package:horelia_auth/src/domain/entities/client_profile.dart';
import 'package:horelia_auth/src/domain/entities/sign_in_outcome.dart';
import 'package:horelia_auth/src/domain/repositories/auth_repository.dart';
import 'package:horelia_auth/src/domain/services/provider_sign_in.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [AuthRepository] on Supabase Auth (spec 003, research R15 and R16).
///
/// - The session lives in secure storage (ADR-0019) and is restored at
///   start; with the mark "sign-up complete" of that account, the app opens
///   signed in even without a connection (FR-022). A network error never
///   ends the session (FR-023).
/// - After each sign-in it records the current Terms and Privacy Policy,
///   without holding the sign-in when that fails.
/// - A session the server ended (refresh refused, account deleted) clears
///   the account from the device, goes on as a guest and tells the shell
///   once (FR-024).
class SupabaseAuthRepository implements AuthRepository {
  /// Creates the repository and starts listening to the session changes.
  SupabaseAuthRepository({
    required this._auth,
    required this._profiles,
    required this._device,
    this._google,
  }) {
    _changes = _auth.authStateChanges.listen(
      _onAuthState,
      // Errors of the refresh also arrive as a signed-out event, handled
      // there; a network error must not end anything (FR-023).
      onError: (Object _) {},
    );
  }

  final SupabaseAuthService _auth;
  final ProfileService _profiles;
  final DeviceEntryStore _device;

  /// The Google window; null in a build without the client of Google.
  final ProviderSignIn? _google;

  late final StreamSubscription<AuthState> _changes;
  final StreamController<AuthSession> _sessions =
      StreamController<AuthSession>.broadcast();
  final StreamController<void> _ended = StreamController<void>.broadcast();
  final StreamController<ClientProfile?> _profileChanges =
      StreamController<ClientProfile?>.broadcast();

  AuthSession _session = AuthSession.none;
  ClientProfile? _profile;

  /// True while this repository itself signs out, so its own sign-out is
  /// not taken for one the server decided.
  bool _signingOut = false;

  /// The session as last known, without asking anything.
  AuthSession get session => _session;

  /// The name and mobile of the account as last read or saved, kept in
  /// memory only, for Início and Perfil (research R16). Null without a
  /// complete sign-up.
  ClientProfile? get profile => _profile;

  /// Every change of [profile].
  Stream<ClientProfile?> watchProfile() => _profileChanges.stream;

  /// The account read or saved [profile] again.
  void profileChanged(ClientProfile? profile) {
    _profile = profile;
    _profileChanges.add(profile);
  }

  AuthSession _set(AuthSession session) {
    if (session != _session) {
      _session = session;
      _sessions.add(session);
    }
    return session;
  }

  @override
  Future<Result<AuthSession>> currentSession() async {
    final user = _auth.currentUser;
    if (_auth.currentSession == null || user == null) {
      return await guardSupabase(
        () => _set(_device.isGuest ? AuthSession.guest : AuthSession.none),
      );
    }
    unawaited(_acceptLegalTerms());
    final marked = await guardSupabase(
      () => _device.hasCompletedProfile(user.id),
    );
    if (marked case Success(value: true)) {
      return Success(_set(AuthSession.signedIn));
    }
    final row = await guardSupabase(() => _profiles.readOwn(user.id));
    switch (row) {
      case Success(:final value):
        return Success(await _settleProfile(user.id, value));
      case Failure(:final failure):
        if (await endIfRefused(failure)) return Success(_session);
        return Failure(failure);
    }
  }

  @override
  Stream<AuthSession> watchSession() => _sessions.stream;

  @override
  Stream<void> sessionEnded() => _ended.stream;

  @override
  String? currentAccountId() => _auth.currentUser?.id;

  @override
  Future<Result<SignInMethod?>> lastSignInMethod() =>
      guardSupabase(() => _device.lastSignInMethod);

  @override
  Future<Result<void>> continueAsGuest() => guardSupabase(() async {
    await _device.markGuest();
    _set(AuthSession.guest);
  });

  @override
  Future<Result<void>> requestEmailCode(
    EmailAddress email, {
    String? captchaToken,
  }) => guardSupabase(
    () => _auth.sendEmailCode(
      email.value,
      createUser: true,
      captchaToken: (captchaToken == null || captchaToken.isEmpty)
          ? null
          : captchaToken,
    ),
  );

  @override
  Future<Result<SignInOutcome>> verifyEmailCode(
    EmailAddress email,
    String code,
  ) async {
    final verified = await guardSupabase(
      () => _auth.verifyEmailCode(email: email.value, code: code),
    );
    return switch (verified) {
      Success(:final value) => await _afterSignIn(
        SignInMethod.emailCode,
        value.user ?? _auth.currentUser,
      ),
      Failure(:final failure) => Failure(failure),
    };
  }

  /// Signs in with the ID token of the Google window (spec 003, US-016):
  /// closing the window is [SignInOutcome.cancelled]; without the window in
  /// this build (no client of Google), `provider_unavailable`. The name
  /// Google sends fills the sign-up (`SupabaseProfileRepository`).
  @override
  Future<Result<SignInOutcome>> signInWithGoogle() async {
    final google = _google;
    if (google == null) {
      return const Failure(
        ConflictFailure(code: ConflictCodes.providerUnavailable),
      );
    }
    switch (await google.signIn()) {
      case Failure(:final failure):
        return Failure(failure);
      case Success(value: null):
        return const Success(SignInOutcome.cancelled);
      case Success(value: final token?):
        final signed = await guardSupabase(
          () => _auth.signInWithIdToken(
            provider: OAuthProvider.google,
            idToken: token.idToken,
            nonce: token.nonce,
          ),
        );
        return switch (signed) {
          Success(:final value) => await _afterSignIn(
            SignInMethod.google,
            value.user ?? _auth.currentUser,
          ),
          Failure(:final failure) => Failure(failure),
        };
    }
  }

  /// The Apple phase (P3) brings this; until then it is not offered.
  @override
  Future<Result<SignInOutcome>> signInWithApple() async =>
      const Failure(ConflictFailure(code: ConflictCodes.providerUnavailable));

  @override
  Future<Result<void>> signOut({bool everywhere = false}) async {
    if (!everywhere) return await _signOutHere(AuthSession.none);
    // The history is recorded first; without the server nothing changes
    // and the screen keeps what it shows (rule 13).
    final recorded = await guardSupabase(_profiles.signOutEverywhere);
    if (recorded case Failure(:final failure)) {
      if (await endIfRefused(failure)) return const Success(null);
      return Failure(failure);
    }
    return await _signOutHere(AuthSession.none, everywhere: true);
  }

  @override
  Future<Result<void>> abandonSignUp() => _signOutHere(AuthSession.none);

  /// The sign-up was saved for the account of the session: the mark goes to
  /// secure storage and the session is complete.
  Future<void> completeProfile(String accountId, ClientProfile profile) async {
    await guardSupabase(() => _device.markCompletedProfile(accountId));
    profileChanged(profile);
    _set(AuthSession.signedIn);
  }

  /// The account was deleted from this device: the session ends here and
  /// everything of the account goes, the "Último acesso" badge included, so
  /// the next opening is a new one (research R16).
  Future<void> accountDeleted() async {
    await _signOutHere(AuthSession.none);
    await guardSupabase(_device.clearLastSignInMethod);
  }

  /// Hands this session every call refused with `account_deleted`, from any
  /// repository that goes through `guardSupabase` (FR-024): the app calls it
  /// once at bootstrap; [dispose] stops it.
  void handleAccountRefusals() => AccountRefusals.register(_onAccountRefused);

  Future<bool> _onAccountRefused(AppFailure failure) => endIfRefused(failure);

  /// Ends the session here when [failure] says the server refused it: the
  /// account was deleted (`account_deleted`, also as the failure a guarded
  /// call returns once the session ended), or the session is not valid
  /// anymore while the device still has one. True when it ended; several
  /// refusals at once end it once.
  Future<bool> endIfRefused(AppFailure failure) async {
    final refused = switch (failure) {
      _ when AccountRefusals.refuses(failure) => true,
      UnauthenticatedFailure() => _auth.currentSession != null,
      _ => false,
    };
    if (refused) await _endedByServer();
    return refused;
  }

  Future<Result<SignInOutcome>> _afterSignIn(
    SignInMethod method,
    User? user,
  ) async {
    if (user == null) return const Failure(UnauthenticatedFailure());
    await guardSupabase(() async {
      await _device.saveLastSignInMethod(method);
      await _device.clearEntryChoice();
    });
    unawaited(_acceptLegalTerms());
    final row = await guardSupabase(() => _profiles.readOwn(user.id));
    switch (row) {
      case Success(:final value):
        final session = await _settleProfile(user.id, value);
        return Success(
          session == AuthSession.signedIn
              ? SignInOutcome.signedIn
              : SignInOutcome.needsProfile,
        );
      case Failure(:final failure):
        if (await endIfRefused(failure)) return Failure(failure);
        // Signed in, but the profile could not be read: the sign-up reads
        // it again and saving completes it.
        _set(AuthSession.needsProfile);
        return const Success(SignInOutcome.needsProfile);
    }
  }

  Future<AuthSession> _settleProfile(
    String accountId,
    Map<String, dynamic>? row,
  ) async {
    final profile = ProfileRowMapper.toProfile(row);
    if (profile == null) return _set(AuthSession.needsProfile);
    await guardSupabase(() => _device.markCompletedProfile(accountId));
    profileChanged(profile);
    return _set(AuthSession.signedIn);
  }

  /// Records the current Terms and Privacy Policy. A failure does not hold
  /// anything: the next opening with a session tries again (contracts/rpc.md).
  Future<void> _acceptLegalTerms() async {
    final result = await guardSupabase(_profiles.acceptLegalTerms);
    if (result case Failure(:final failure)) await endIfRefused(failure);
  }

  Future<Result<void>> _signOutHere(
    AuthSession next, {
    bool everywhere = false,
  }) async {
    _signingOut = true;
    Result<void> told;
    try {
      // The session on the device goes first, so this works offline too; a
      // failure to tell the server changes nothing here (FR-027). Ending
      // every session needs the server, so that failure comes back.
      told = await guardSupabase(
        everywhere ? _auth.signOutEverywhere : _auth.signOutHere,
      );
    } finally {
      _signingOut = false;
    }
    await guardSupabase(() async {
      await _device.clearCompletedProfile();
      await _device.clearEntryChoice();
      await _device.clearPersonalData();
    });
    if (_profile != null) profileChanged(null);
    _set(next);
    return switch (told) {
      Failure(:final failure) when everywhere => Failure(failure),
      _ => const Success(null),
    };
  }

  void _onAuthState(AuthState state) {
    if (state.event != AuthChangeEvent.signedOut || _signingOut) return;
    if (state.signOutReason == SignOutReason.userInitiated) return;
    unawaited(_endedByServer());
  }

  /// The end the server decided, while it runs: several refusals at once
  /// end the session once and tell the shell once.
  Future<void>? _ending;

  /// The server ended the session: the device forgets the account, goes on
  /// as a guest and the shell shows the notice once (research R16).
  Future<void> _endedByServer() =>
      _ending ??= _endHere().whenComplete(() => _ending = null);

  Future<void> _endHere() async {
    final hadAccount =
        _session == AuthSession.signedIn ||
        _session == AuthSession.needsProfile ||
        _auth.currentSession != null;
    if (!hadAccount) return;
    if (_profile != null) profileChanged(null);
    _set(AuthSession.guest);
    if (_auth.currentSession != null) {
      _signingOut = true;
      try {
        await guardSupabase(_auth.signOutHere);
      } finally {
        _signingOut = false;
      }
    }
    await guardSupabase(() async {
      await _device.clearCompletedProfile();
      await _device.clearPersonalData();
      await _device.markGuest();
    });
    _ended.add(null);
  }

  /// Stops listening; for tests and the end of the app.
  Future<void> dispose() async {
    AccountRefusals.unregister(_onAccountRefused);
    await _changes.cancel();
    await _sessions.close();
    await _ended.close();
    await _profileChanges.close();
  }
}
