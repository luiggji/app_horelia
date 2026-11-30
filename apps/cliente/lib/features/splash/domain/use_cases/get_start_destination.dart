import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_core/horelia_core.dart';

/// Decides where the app goes after the splash: the entry screen when
/// nobody is using it yet, the sign-up for an account that has not finished
/// it, Início for a guest or a signed-in client.
class GetStartDestination {
  const GetStartDestination(this._auth);

  final AuthRepository _auth;

  Future<Result<StartDestination>> call() async =>
      (await _auth.currentSession()).map(
        (session) => switch (session) {
          AuthSession.none => StartDestination.entry,
          AuthSession.needsProfile => StartDestination.signUp,
          AuthSession.guest || AuthSession.signedIn => StartDestination.home,
        },
      );
}
