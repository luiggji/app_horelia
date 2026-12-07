import 'package:horelia_core/horelia_core.dart';

/// The terms she accepts before using a salon (spec 010, FR-006, FR-007).
/// Which ones and which version are the database's call (`get_my_access`).
abstract interface class TermsRepository {
  /// The owner accepts the establishment terms and the privacy policy of
  /// the versions she read; a version changed meanwhile is
  /// `ConflictFailure(terms_version_outdated)`.
  Future<Result<void>> acceptEstablishmentTerms({
    required String establishmentId,
    required String termsVersion,
    required String privacyVersion,
  });

  /// The team accepts the terms of the account (spec 003).
  Future<Result<void>> acceptAccountTerms();
}
