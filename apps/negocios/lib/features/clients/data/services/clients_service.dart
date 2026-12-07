import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the functions of the client records (spec 008,
/// contracts/rpc-salao.md, "Fichas"). Answers come raw. No rule here.
abstract interface class ClientsService {
  Future<Object?> listSalonClients({
    required String establishmentId,
    String? query,
    Map<String, Object?>? cursor,
    int limit = 30,
  });

  Future<Object?> getSalonClient(String clientId, {String? before});

  Future<Object?> createSalonClient({
    required String establishmentId,
    required String fullName,
    required String phoneE164,
  });

  Future<Object?> updateSalonClient({
    required String clientId,
    required String fullName,
    required String phoneE164,
  });

  Future<Object?> saveClientNote({
    required String clientId,
    required String body,
    required String? expectedUpdatedAt,
  });

  Future<Object?> eraseSalonClient(String clientId);

  Future<Object?> requestClientMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  });
}

/// [ClientsService] on Supabase.
class SupabaseClientsService implements ClientsService {
  SupabaseClientsService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> listSalonClients({
    required String establishmentId,
    String? query,
    Map<String, Object?>? cursor,
    int limit = 30,
  }) => _client.rpc<Object?>(
    'list_salon_clients',
    params: {
      'p_establishment_id': establishmentId,
      'p_query': query,
      'p_cursor': cursor,
      'p_limit': limit,
    },
  );

  @override
  Future<Object?> getSalonClient(String clientId, {String? before}) =>
      _client.rpc<Object?>(
        'get_salon_client',
        params: {'p_client_id': clientId, 'p_before': before},
      );

  @override
  Future<Object?> createSalonClient({
    required String establishmentId,
    required String fullName,
    required String phoneE164,
  }) => _client.rpc<Object?>(
    'create_salon_client',
    params: {
      'p_establishment_id': establishmentId,
      'p_full_name': fullName,
      'p_phone_e164': phoneE164,
    },
  );

  @override
  Future<Object?> updateSalonClient({
    required String clientId,
    required String fullName,
    required String phoneE164,
  }) => _client.rpc<Object?>(
    'update_salon_client',
    params: {
      'p_client_id': clientId,
      'p_full_name': fullName,
      'p_phone_e164': phoneE164,
    },
  );

  @override
  Future<Object?> saveClientNote({
    required String clientId,
    required String body,
    required String? expectedUpdatedAt,
  }) => _client.rpc<Object?>(
    'save_client_note',
    params: {
      'p_client_id': clientId,
      'p_body': body,
      'p_expected_updated_at': expectedUpdatedAt,
    },
  );

  @override
  Future<Object?> eraseSalonClient(String clientId) => _client.rpc<Object?>(
    'erase_salon_client',
    params: {'p_client_id': clientId},
  );

  @override
  Future<Object?> requestClientMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  }) => _client.rpc<Object?>(
    'request_client_merge',
    params: {
      'p_unlinked_client_id': unlinkedClientId,
      'p_linked_client_id': linkedClientId,
    },
  );
}
