import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the database functions of the invitations (spec 010,
/// contracts/rpc.md). Answers come raw; the mapper reads them.
abstract interface class InvitationsService {
  /// `get_invitation(p_invitation_id)`.
  Future<Object?> getInvitation(String invitationId);

  /// `get_invitation_by_token(p_token)`.
  Future<Object?> getInvitationByToken(String token);

  /// `accept_invitation(p_invitation_id)`, then the salon of the
  /// membership it made ([acceptInvitationOn]): the id of the salon.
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
  Future<Object?> acceptInvitation(String invitationId) =>
      acceptInvitationOn(_client, invitationId);

  @override
  Future<Object?> acceptInvitationLink(String token) => _client.rpc<Object?>(
    'accept_invitation_link',
    params: {'p_token': token},
  );
}

/// Accepts [invitationId] on [client] and answers the id of the salon.
///
/// `accept_invitation` answers the id of the membership it made (spec 001),
/// never the salon: the salon is read from that membership, which is hers
/// and so readable (RLS `memberships_select_own`). Anything that is not an
/// id goes back as it came, for the mapper to refuse.
Future<Object?> acceptInvitationOn(
  SupabaseClient client,
  String invitationId,
) async {
  final membershipId = await client.rpc<Object?>(
    'accept_invitation',
    params: {'p_invitation_id': invitationId},
  );
  if (membershipId is! String || membershipId.isEmpty) return membershipId;
  final row = await client
      .from('memberships')
      .select('establishment_id')
      .eq('id', membershipId)
      .single();
  return row['establishment_id'];
}
