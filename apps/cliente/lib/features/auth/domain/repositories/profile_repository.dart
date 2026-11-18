import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';

/// The client's account data (spec 002, contracts/repositories.md).
abstract interface class ProfileRepository {
  /// The saved profile, or null before the sign-up.
  Future<Result<ClientProfile?>> getProfile();

  /// Saves the profile and completes the sign-in.
  Future<Result<ClientProfile>> saveProfile(ClientProfile profile);
}
