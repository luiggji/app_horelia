import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the database functions of the invitations (spec 010,
/// contracts/rpc.md). Answers come raw; the mapper reads them.
abstract interface class InvitationsService {
  /// `get_invitation(p_invitation_id)`.
  Future<Object?> getInvitation(String invitationId);

  /// `get_invitation_by_token(p_token)`.
  Future<Object?> getInvitationByToken(String token);

  /// `accept_invitation(p_invitation_id)`: the id of the salon.
  Future<Object?> acceptInvitation(String invitationId);

  /// `accept_invitation_link(p_token)`.
  Future<Object?> acceptInvitationLink(String token);
}

/// [InvitationsService] on Supabase.
class SupabaseInvitationsService implements InvitationsService {
  SupabaseInvitationsService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> getInvitation(String invitationId) => _client.rpc<Object?>(
    'get_invitation',
    params: {'p_invitation_id': invitationId},
  );

  @override
  Future<Object?> getInvitationByToken(String token) => _client.rpc<Object?>(
    'get_invitation_by_token',
    params: {'p_token': token},
  );

  @override
  Future<Object?> acceptInvitation(String invitationId) => _client.rpc<Object?>(
    'accept_invitation',
    params: {'p_invitation_id': invitationId},
  );

  @override
  Future<Object?> acceptInvitationLink(String token) => _client.rpc<Object?>(
    'accept_invitation_link',
    params: {'p_token': token},
  );
}
