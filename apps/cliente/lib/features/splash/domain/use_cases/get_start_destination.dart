import 'dart:async';

import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_core/horelia_core.dart';

/// Decides where the app goes after the splash: the entry screen when
/// nobody is using it yet, the sign-up for an account that has not finished
/// it, Início for a guest or a signed-in client.
///
/// A client reopening the app is signed in by the mark on the device alone
/// (FR-022), which does not carry her name. Before Início, it reads her
/// account once, so Início greets her by her real name (spec 003, research
/// R17). Without internet, or when the server is slow, it goes on after
/// [profileWait] at most: the opening never waits for the network.
class GetStartDestination {
  const GetStartDestination(
    this._auth, [
    this._account,
    this.profileWait = defaultProfileWait,
  ]);

  final AuthRepository _auth;
  final AccountRepository? _account;

  /// The longest the opening waits for the name of the account.
  final Duration profileWait;

  /// Inside the 2 s the splash stays on screen anyway.
  static const Duration defaultProfileWait = Duration(seconds: 2);

  Future<Result<StartDestination>> call() async {
    final result = await _auth.currentSession();
    if (result case Success(value: AuthSession.signedIn)) {
      await _readAccount();
    }
    return result.map(
      (session) => switch (session) {
        AuthSession.none => StartDestination.entry,
        AuthSession.needsProfile => StartDestination.signUp,
        AuthSession.guest || AuthSession.signedIn => StartDestination.home,
      },
    );
  }

  /// Reads the account, which keeps her name for Início; its failure is the
  /// account screens' to tell, not the opening's.
  Future<void> _readAccount() async {
    final account = _account;
    if (account == null) return;
    await Future.any<void>([
      account.getAccount(),
      Future<void>.delayed(profileWait),
    ]);
  }
}
