import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_core/horelia_core.dart';

/// Decides where the app goes after the splash: the welcome screens when
/// nobody is using it yet, Início for a guest or a signed-in client.
class GetStartDestination {
  const GetStartDestination(this._auth);

  final AuthRepository _auth;

  Future<Result<StartDestination>> call() async =>
      (await _auth.currentSession()).map(
        (session) => switch (session) {
          AuthSession.none => StartDestination.welcome,
          AuthSession.guest || AuthSession.signedIn => StartDestination.home,
        },
      );
}
