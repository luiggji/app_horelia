import 'dart:async';

import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';

/// Copies the real session and account into the [DemoController], so the
/// demonstration data of the places (Início, Descobrir, a place, booking,
/// appointments, favorites, notifications) follows who is really using the
/// app until specs 004 and 005 bring the real data (spec 003, research R17).
///
/// An account with the sign-up still open counts as a guest (FR-019), and
/// Início greets her by her real name.
class DemoSessionBridge {
  DemoSessionBridge({required this._auth, required this._demo, this._profiles});

  final AuthRepository _auth;
  final DemoController _demo;
  final Stream<ClientProfile?>? _profiles;

  StreamSubscription<AuthSession>? _session;
  StreamSubscription<ClientProfile?>? _profile;

  /// What the demonstration data sees for [session].
  static DemoSession demoSessionOf(AuthSession session) => switch (session) {
    AuthSession.none => DemoSession.none,
    AuthSession.guest || AuthSession.needsProfile => DemoSession.guest,
    AuthSession.signedIn => DemoSession.signedIn,
  };

  /// Starts copying. Called before any screen listens to the session, so
  /// the demonstration data is in step when they reload.
  void start() {
    _profile ??= _profiles?.listen((profile) => _demo.accountProfile = profile);
    _session ??= _auth.watchSession().listen(
      (session) => _demo.session.value = demoSessionOf(session),
    );
  }

  /// Stops copying. It does not wait for the streams: a reset of the
  /// dependencies inside a widget test would wait forever.
  void dispose() {
    unawaited(_session?.cancel());
    unawaited(_profile?.cancel());
  }
}
