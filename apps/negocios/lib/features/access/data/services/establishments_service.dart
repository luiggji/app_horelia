import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the database functions of the salons of the account. Answers come
/// raw; the mapper reads them.
abstract interface class EstablishmentsService {
  /// `list_my_establishments()`.
  Future<Object?> listMyEstablishments();

  /// `accept_invitation(p_invitation_id)`: the id of the salon.
  Future<Object?> acceptInvitation(String invitationId);
}

/// [EstablishmentsService] on Supabase.
class SupabaseEstablishmentsService implements EstablishmentsService {
  SupabaseEstablishmentsService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> listMyEstablishments() =>
      _client.rpc<Object?>('list_my_establishments');

  @override
  Future<Object?> acceptInvitation(String invitationId) => _client.rpc<Object?>(
    'accept_invitation',
    params: {'p_invitation_id': invitationId},
  );
}
