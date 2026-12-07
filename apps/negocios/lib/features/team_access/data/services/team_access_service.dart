import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps the functions of the team access (specs 001, 004 and 010).
abstract interface class TeamAccessService {
  Future<Object?> list(String establishmentId);

  Future<Object?> invite(
    String establishmentId,
    String role,
    String? email,
    String? staffMemberId,
  );

  Future<Object?> resend(String invitationId);

  Future<Object?> cancel(String invitationId);

  Future<Object?> confirm(String invitationId);

  Future<Object?> decline(String invitationId);

  Future<Object?> changeRole(String membershipId, String role);

  Future<Object?> deactivate(String membershipId);

  Future<Object?> reactivate(String membershipId);

  Future<Object?> leave(String establishmentId);
}

/// [TeamAccessService] on Supabase.
class SupabaseTeamAccessService implements TeamAccessService {
  SupabaseTeamAccessService(this._client);

  final SupabaseClient _client;

  Future<Object?> _call(String name, Map<String, Object?> params) =>
      _client.rpc<Object?>(name, params: params);

  @override
  Future<Object?> list(String establishmentId) =>
      _call('list_team_access', {'p_establishment_id': establishmentId});

  @override
  Future<Object?> invite(
    String establishmentId,
    String role,
    String? email,
    String? staffMemberId,
  ) => _call('create_invitation', {
    'p_establishment_id': establishmentId,
    'p_role': role,
    'p_email': email,
    'p_staff_member_id': staffMemberId,
  });

  @override
  Future<Object?> resend(String invitationId) =>
      _call('resend_invitation', {'p_invitation_id': invitationId});

  @override
  Future<Object?> cancel(String invitationId) =>
      _call('cancel_invitation', {'p_invitation_id': invitationId});

  @override
  Future<Object?> confirm(String invitationId) =>
      _call('confirm_invitation', {'p_invitation_id': invitationId});

  @override
  Future<Object?> decline(String invitationId) =>
      _call('decline_invitation', {'p_invitation_id': invitationId});

  @override
  Future<Object?> changeRole(String membershipId, String role) => _call(
    'change_membership_role',
    {'p_membership_id': membershipId, 'p_role': role},
  );

  @override
  Future<Object?> deactivate(String membershipId) =>
      _call('deactivate_membership', {'p_membership_id': membershipId});

  @override
  Future<Object?> reactivate(String membershipId) =>
      _call('reactivate_membership', {'p_membership_id': membershipId});

  @override
  Future<Object?> leave(String establishmentId) =>
      _call('leave_establishment', {'p_establishment_id': establishmentId});
}
