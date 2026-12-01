import 'dart:async';

import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_data/horelia_data.dart';

/// Signing out in one tab signs out the other tabs of the same browser
/// (T136, finding 5; ADR-0031, "Risco aceito").
///
/// On the web the session lives in `localStorage`, shared by every tab of
/// the site. When another tab changes the key of the session (or clears the
/// storage) and the session is no longer stored, this tab signs out too, so
/// the router goes to the sign-in (rule 16) instead of showing the agenda
/// until the token runs out.
class CrossTabSignOut {
  CrossTabSignOut({
    required this._auth,
    required this._storageChanges,
    required this._sessionStored,
  });

  final AuthRepository _auth;
  final Stream<String?> _storageChanges;
  final Future<bool> Function() _sessionStored;
  StreamSubscription<String?>? _subscription;
  bool _checking = false;

  /// Starts listening to the other tabs.
  void start() {
    _subscription ??= _storageChanges.listen((key) => unawaited(_changed(key)));
  }

  /// Whether [key] (null: all of the storage) can be the session's.
  static bool touchesSession(String? key) =>
      key == null || key.endsWith(SecureSessionStorage.sessionKey);

  Future<void> _changed(String? key) async {
    if (_checking || !touchesSession(key)) return;
    if (_auth.currentAccountId() == null) return;
    _checking = true;
    try {
      if (await _sessionStored()) return;
      await _auth.signOut();
    } on Object {
      // Reading the storage failed: the session stays, and the server still
      // refuses it once the other tab revoked it.
    } finally {
      _checking = false;
    }
  }

  /// Stops listening. Not awaited: the reset of the service locator must
  /// not wait on a stream of a zone that is gone (tests).
  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
  }
}
