import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_core/horelia_core.dart';

/// Decides where the app goes after the splash.
///
/// For now it is always the Início tab. The welcome screens (CLI-02) and the
/// restored session come with the onboarding spec, through a repository.
class GetStartDestination {
  const GetStartDestination();

  Future<Result<StartDestination>> call() async =>
      const Success(StartDestination.home);
}
