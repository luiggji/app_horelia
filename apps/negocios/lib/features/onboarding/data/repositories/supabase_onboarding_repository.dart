import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/onboarding/data/mappers/onboarding_mapper.dart';
import 'package:horelia_negocios/features/onboarding/data/services/onboarding_service.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [OnboardingRepository] over an [OnboardingService].
class SupabaseOnboardingRepository implements OnboardingRepository {
  SupabaseOnboardingRepository(this._service);

  final OnboardingService _service;

  @override
  Future<Result<OnboardingState>> state(String establishmentId) =>
      guardSupabase(
        () async =>
            OnboardingMapper.fromJson(await _service.state(establishmentId)),
      );

  @override
  Future<Result<void>> skip(
    String establishmentId,
    RecommendedItem item, {
    bool skip = true,
  }) => guardSupabase(
    () => _service.skip(
      establishmentId,
      OnboardingMapper.nameOf(item),
      skip: skip,
    ),
  );

  @override
  Future<Result<void>> submit(String establishmentId) async {
    final result = await guardSupabase(() => _service.submit(establishmentId));
    // The keys still missing go with the refusal (FR-011).
    if (result case Failure(
      failure: ConflictFailure(:final code, cause: final PostgrestException e),
    )) {
      return Failure(
        ConflictFailure(code: code, detail: e.details?.toString()),
      );
    }
    return result;
  }
}
