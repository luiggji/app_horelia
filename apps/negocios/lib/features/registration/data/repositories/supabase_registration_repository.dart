import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/registration/data/mappers/registration_mapper.dart';
import 'package:horelia_negocios/features/registration/data/services/registration_service.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';
import 'package:horelia_negocios/features/registration/domain/repositories/registration_repository.dart';

/// [RegistrationRepository] over a [RegistrationService]. The document
/// and the e-mail never go to a log.
class SupabaseRegistrationRepository implements RegistrationRepository {
  SupabaseRegistrationRepository(this._service);

  final RegistrationService _service;

  @override
  Future<Result<SalonRegistration>> get(String establishmentId) =>
      guardSupabase(
        () async =>
            RegistrationMapper.fromJson(await _service.get(establishmentId)),
      );

  @override
  Future<Result<SalonRegistration>> save(
    String establishmentId,
    RegistrationDraft draft, {
    required String requestId,
  }) => guardSupabase(() async {
    final json = RegistrationMapper.toJson(draft);
    final answer = await _service.save(
      establishmentId,
      json.public,
      json.private,
      requestId,
    );
    return RegistrationMapper.fromJson(answer);
  });

  @override
  Future<Result<void>> setListed(
    String establishmentId, {
    required bool listed,
  }) =>
      guardSupabase(() => _service.setListed(establishmentId, listed: listed));
}
