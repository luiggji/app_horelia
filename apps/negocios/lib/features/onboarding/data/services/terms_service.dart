import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `accept_establishment_terms` (spec 010) and `accept_legal_terms`
/// (spec 003).
abstract interface class TermsService {
  Future<Object?> acceptEstablishmentTerms(
    String establishmentId,
    String termsVersion,
    String privacyVersion,
  );

  Future<Object?> acceptAccountTerms();
}

/// [TermsService] on Supabase.
class SupabaseTermsService implements TermsService {
  SupabaseTermsService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> acceptEstablishmentTerms(
    String establishmentId,
    String termsVersion,
    String privacyVersion,
  ) => _client.rpc<Object?>(
    'accept_establishment_terms',
    params: {
      'p_establishment_id': establishmentId,
      'p_terms_version': termsVersion,
      'p_privacy_version': privacyVersion,
    },
  );

  @override
  Future<Object?> acceptAccountTerms() =>
      _client.rpc<Object?>('accept_legal_terms');
}

/// The demonstration: accepting tells the salons of the demonstration.
class DemoTermsService implements TermsService {
  DemoTermsService({required this.onAccepted});

  final void Function() onAccepted;

  @override
  Future<Object?> acceptEstablishmentTerms(
    String establishmentId,
    String termsVersion,
    String privacyVersion,
  ) async {
    onAccepted();
    return null;
  }

  @override
  Future<Object?> acceptAccountTerms() async {
    onAccepted();
    return null;
  }
}
