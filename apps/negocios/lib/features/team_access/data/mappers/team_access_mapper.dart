import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';

/// Reads `list_team_access` and the invitations (spec 010, migration M2):
/// `[{staff_member_id, display_name, membership_id, role, access,
/// invitation: {id, expires_at, email_masked, email_failed}}]`. An
/// invitation by e-mail to someone with no record yet comes with no name:
/// the masked e-mail names it. `is_me` and `accepted_email` are read when
/// they come.
abstract final class TeamAccessMapper {
  static List<TeamAccessEntry> listFromJson(Object? json) => [
    if (json is List)
      for (final item in json)
        if (_entry(_map(item)) case final TeamAccessEntry entry) entry,
  ];

  static TeamAccessEntry? _entry(Map<String, dynamic> map) {
    final invitation = _map(map['invitation']);
    final name =
        _text(map['display_name']) ?? _text(invitation['email_masked']);
    final access = accessOf(map['access']);
    if (name == null || access == null) return null;
    final invitationId = _text(invitation['id']);
    return TeamAccessEntry(
      displayName: name,
      access: access,
      staffMemberId: _text(map['staff_member_id']),
      membershipId: _text(map['membership_id']),
      role: EstablishmentsMapper.roleOf(map['role']),
      isMe: map['is_me'] == true,
      invitation: invitationId == null
          ? null
          : TeamInvitation(
              id: invitationId,
              expiresAt: _instant(invitation['expires_at']),
              emailMasked: _text(invitation['email_masked']),
              emailFailed: invitation['email_failed'] == true,
              acceptedEmail: _text(invitation['accepted_email']),
            ),
    );
  }

  static TeamAccessStatus? accessOf(Object? value) => switch (value) {
    'none' => TeamAccessStatus.none,
    'invited' => TeamAccessStatus.invited,
    'awaiting' => TeamAccessStatus.awaiting,
    'active' => TeamAccessStatus.active,
    'inactive' => TeamAccessStatus.inactive,
    _ => null,
  };

  /// `create_invitation` and `resend_invitation`: one row
  /// `{invitation_id, token}` (a table answers a list).
  static InviteResult inviteFromJson(Object? json) {
    final row = json is List && json.isNotEmpty ? json.first : json;
    final map = _map(row);
    final id = _text(map['invitation_id']);
    if (id == null) throw const FormatException('create_invitation');
    return InviteResult(invitationId: id, token: _text(map['token']));
  }

  static String roleName(MembershipRole role) => switch (role) {
    MembershipRole.owner => 'owner',
    MembershipRole.manager => 'manager',
    MembershipRole.professional => 'professional',
  };

  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
}
