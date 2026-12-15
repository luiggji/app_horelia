import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// "Sair da conta" with the notifications of this phone (FR-020, research
/// R5), in order: the device id is forgotten and the tray cleared at once,
/// without the network; with a connection, the server forgets the device,
/// waiting [unregisterTimeout] at most; the session ends; the code of the
/// installation goes, or stays pending for the next opening. Switching
/// account goes through the same steps.
class SignOutAndForgetDevice {
  const SignOutAndForgetDevice(
    this._push,
    this._auth, {
    this.unregisterTimeout = const Duration(seconds: 2),
  });

  final PushRepository _push;
  final AuthRepository _auth;

  /// How long the server may take to forget the device.
  final Duration unregisterTimeout;

  /// The answer of the sign-out itself: the steps of the push never hold it.
  ///
  /// With [everywhere] ("Sair de todos os lugares", spec 010, FR-029) every
  /// session of the account ends. Its failure may come with this phone
  /// already signed out (the server ended this session but not the others):
  /// then the token goes too.
  Future<Result<void>> call({bool everywhere = false}) async {
    final forgotten = (await _push.forgetDevice()).valueOrNull;
    if (forgotten != null) {
      // Typed here, so a fallback failure fits whatever the future holds.
      await _push
          .unregisterDevice(forgotten)
          .then<Result<void>>((result) => result)
          .timeout(
            unregisterTimeout,
            onTimeout: () => const Failure(NetworkFailure()),
          );
    }
    final signedOut = everywhere
        ? await _auth.signOut(everywhere: true)
        : await _auth.signOut();
    // Still signed in, the next opening registers this phone again.
    final endedHere = switch (signedOut) {
      Success() => true,
      Failure() when everywhere => !await _stillSignedIn(),
      Failure() => false,
    };
    if (endedHere) await _push.releaseToken();
    return signedOut;
  }

  Future<bool> _stillSignedIn() async => switch (await _auth.currentSession()) {
    Success(value: AuthSession.signedIn || AuthSession.needsProfile) => true,
    Success() => false,
    // Unknown: as if still signed in, so the phone is not forgotten.
    Failure() => true,
  };
}
