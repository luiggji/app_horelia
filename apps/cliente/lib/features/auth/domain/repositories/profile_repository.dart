import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';

/// The client's account data at the sign-up (spec 003, contracts/app.md).
abstract interface class ProfileRepository {
  /// What the sign-up form starts with: the saved name and mobile, or the
  /// name Google or Apple sent.
  Future<Result<ClientProfileDraft>> getProfile();

  /// Saves the profile and completes the sign-in.
  Future<Result<ClientProfile>> saveProfile(ClientProfile profile);
}
