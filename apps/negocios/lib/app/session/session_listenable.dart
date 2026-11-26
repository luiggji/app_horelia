import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';

/// The session as the router needs it: whether someone is signed in, read
/// once at start and followed from then on. The router listens to it, so a
/// session that starts or ends moves every screen (rule 16).
class SessionListenable extends ChangeNotifier {
  SessionListenable(this._auth) {
    _changes = _auth.watchSession().listen(_set);
  }

  final AuthRepository _auth;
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
    _session = session;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
