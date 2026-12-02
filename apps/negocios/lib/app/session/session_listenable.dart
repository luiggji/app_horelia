import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';

/// The session as the router needs it: whether someone is signed in, read
/// once at start and followed from then on. The router listens to it, so a
/// session that starts or ends moves every screen (rule 16).
///
/// When a session ends, by "Sair", in another tab or by the server, the
/// images kept in memory go too (`onEnded`, by default
/// [clearImageCache]): the computer of a salon is
/// often shared, and the review photos of one account must not stay
/// behind for the next (review of the second wave, 5.8).
class SessionListenable extends ChangeNotifier {
  SessionListenable(this._auth, {VoidCallback? onEnded})
    : _onEnded = onEnded ?? clearImageCache {
    _changes = _auth.watchSession().listen(_set);
  }

  final AuthRepository _auth;
  final VoidCallback _onEnded;

  /// Forgets every image Flutter keeps in memory, live ones included.
  static void clearImageCache() {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  }

  late final StreamSubscription<AuthSession> _changes;

  AuthSession? _session;

  /// Null until the first read finishes.
  AuthSession? get session => _session;

  /// Whether the first read finished.
  bool get ready => _session != null;

  /// Signed in. A salon account with the sign-up of the client app still to
  /// finish (name and mobile) also enters: Horélia Negócios asks neither
  /// (question to the owner).
  bool get signedIn =>
      _session == AuthSession.signedIn || _session == AuthSession.needsProfile;

  /// Reads the session kept on the device.
  Future<void> start() async {
    final result = await _auth.currentSession();
    _set(switch (result) {
      Success(:final value) => value,
      Failure() => AuthSession.none,
    });
  }

  void _set(AuthSession session) {
    if (session == _session) return;
    final wasSignedIn = signedIn;
    _session = session;
    if (wasSignedIn && !signedIn) _onEnded();
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
