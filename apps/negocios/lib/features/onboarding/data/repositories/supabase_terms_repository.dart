import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/onboarding/data/services/terms_service.dart';
import 'package:horelia_negocios/features/onboarding/domain/repositories/terms_repository.dart';

/// [TermsRepository] over a [TermsService].
class SupabaseTermsRepository implements TermsRepository {
  SupabaseTermsRepository(this._service);

  final TermsService _service;

  @override
  Future<Result<void>> acceptEstablishmentTerms({
    required String establishmentId,
    required String termsVersion,
    required String privacyVersion,
  }) => guardSupabase(
    () => _service.acceptEstablishmentTerms(
      establishmentId,
      termsVersion,
      privacyVersion,
    ),
  );

  @override
  Future<Result<void>> acceptAccountTerms() =>
      guardSupabase(_service.acceptAccountTerms);
}
