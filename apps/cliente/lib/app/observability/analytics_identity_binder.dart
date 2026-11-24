import 'dart:async';

import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';

/// Keeps who [Analytics] sees in step with the session (spec 003,
/// contracts/app.md, "Eventos de uso"): the account id after signing in, and
/// nobody after signing out, deleting the account or a session the server
/// ended. Never a name, an e-mail nor a phone.
class AnalyticsIdentityBinder {
  AnalyticsIdentityBinder({required this._auth, required this._analytics});

  final AuthRepository _auth;
  final Analytics _analytics;

  StreamSubscription<AuthSession>? _sessions;
  String? _identified;

  /// Starts following the session.
  void start() => _sessions ??= _auth.watchSession().listen(_follow);

  void _follow(AuthSession session) {
    switch (session) {
      case AuthSession.signedIn || AuthSession.needsProfile:
        final accountId = _auth.currentAccountId();
        if (accountId == null || accountId == _identified) return;
        _identified = accountId;
        unawaited(_analytics.identify(accountId));
      case AuthSession.none || AuthSession.guest:
        if (_identified == null) return;
        _identified = null;
        unawaited(_analytics.reset());
    }
  }

  /// Stops following the session, without waiting for the stream.
  void dispose() => unawaited(_sessions?.cancel());
}
