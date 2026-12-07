import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';

/// The first steps and the review of a salon (spec 010, US-101).
abstract interface class OnboardingRepository {
  /// What is done and what is missing, from the database (FR-009).
  Future<Result<OnboardingState>> state(String establishmentId);

  /// Skips (or brings back) a recommended item, only for her (FR-010).
  Future<Result<void>> skip(
    String establishmentId,
    RecommendedItem item, {
    bool skip = true,
  });

  /// Sends the salon to the review of Horélia (FR-011); incomplete is
  /// `ConflictFailure(establishment_incomplete)` with the keys in `detail`.
  Future<Result<void>> submit(String establishmentId);
}
