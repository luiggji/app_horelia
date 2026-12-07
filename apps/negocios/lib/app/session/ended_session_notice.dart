import 'dart:async';

import 'package:horelia_auth/horelia_auth.dart';

/// Remembers that the server ended the session of a signed-in member (her
/// account was refused, spec 003, FR-024), so the sign-in tells her once,
/// even when it opens before the end is announced. A sign-out of her own,
/// or a start with nobody signed in, never sets it.
class EndedSessionNotice {
  EndedSessionNotice(AuthRepository auth) {
    _subscription = auth.sessionEnded().listen((_) {
      _pending = true;
      _ended.add(null);
    });
  }

  late final StreamSubscription<void> _subscription;
  final StreamController<void> _ended = StreamController<void>.broadcast();
  bool _pending = false;

  /// Every session the server ended.
  Stream<void> get ended => _ended.stream;

  /// The database said the session ended ("Sair de todos os lugares" or
  /// the 8 hours of the salon computer, spec 010): tell it on the sign-in.
  void markEnded() {
    _pending = true;
    _ended.add(null);
  }

  /// Whether the notice is still to be shown; reading it marks it shown.
  bool take() {
    final pending = _pending;
    _pending = false;
    return pending;
  }

  /// Stops listening. Not awaited, as in the other session helpers.
  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(_ended.close());
  }
}
