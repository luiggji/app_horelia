import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';

/// The registration data of a salon (spec 010, US-108).
abstract interface class RegistrationRepository {
  /// What her role may read (FR-056); a professional is
  /// `PermissionFailure`.
  Future<Result<SalonRegistration>> get(String establishmentId);

  /// Saves [draft] (the owner); [requestId] makes a repeated tap one save.
  /// A refusal points at its field ([fieldOfRefusal]).
  Future<Result<SalonRegistration>> save(
    String establishmentId,
    RegistrationDraft draft, {
    required String requestId,
  });

  /// "Aparecer na busca", only approved (`establishment_not_approved`).
  Future<Result<void>> setListed(
    String establishmentId, {
    required bool listed,
  });
}
