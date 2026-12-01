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
  Future<Result<void>> call() async {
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
    final signedOut = await _auth.signOut();
    // Still signed in, the next opening registers this phone again.
    if (signedOut is Success) await _push.releaseToken();
    return signedOut;
  }
}
