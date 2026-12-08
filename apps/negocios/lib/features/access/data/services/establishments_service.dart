import 'package:horelia_negocios/features/access/data/services/invitations_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the database functions of the salons of the account. Answers come
/// raw; the mapper reads them.
abstract interface class EstablishmentsService {
  /// `list_my_establishments()`.
  Future<Object?> listMyEstablishments();

  /// `accept_invitation(p_invitation_id)`, then the salon of the
  /// membership it made: the id of the salon.
  Future<Object?> acceptInvitation(String invitationId);

  /// `get_my_access(p_establishment_id)` (spec 010).
  Future<Object?> getMyAccess(String establishmentId);

  /// `mark_shared_device_session()` (spec 010): `{expires_at}`.
  Future<Object?> markSharedDeviceSession();
}

/// [EstablishmentsService] on Supabase.
class SupabaseEstablishmentsService implements EstablishmentsService {
  SupabaseEstablishmentsService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> listMyEstablishments() =>
      _client.rpc<Object?>('list_my_establishments');

  @override
  Future<Object?> acceptInvitation(String invitationId) =>
      acceptInvitationOn(_client, invitationId);

  @override
  Future<Object?> getMyAccess(String establishmentId) => _client.rpc<Object?>(
    'get_my_access',
    params: {'p_establishment_id': establishmentId},
  );

  @override
  Future<Object?> markSharedDeviceSession() =>
      _client.rpc<Object?>('mark_shared_device_session');
}
