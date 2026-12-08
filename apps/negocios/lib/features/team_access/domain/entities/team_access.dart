import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:meta/meta.dart';

/// The situation of access of a person or a professional record (FR-062).
enum TeamAccessStatus {
  /// A professional record that does not use Horélia Negócios.
  none,

  /// An invitation is on its way.
  invited,

  /// Accepted by the link: the owner confirms.
  awaiting,

  /// Enters Horélia Negócios.
  active,

  /// Access taken away; the record and the agenda stay.
  inactive,
}

/// The invitation of a line, if any.
@immutable
class TeamInvitation {
  const TeamInvitation({
    required this.id,
    this.expiresAt,
    this.emailMasked,
    this.emailFailed = false,
    this.acceptorName,
    this.acceptorEmail,
  });

  final String id;
  final DateTime? expiresAt;
  final String? emailMasked;

  /// The e-mail could not be sent: "Copiar link".
  final bool emailFailed;

  /// Who accepted by the link, while the owner confirms (US-103 scenario 5,
  /// FR-060): the name and the whole e-mail of the account.
  final String? acceptorName;
  final String? acceptorEmail;

  @override
  bool operator ==(Object other) =>
      other is TeamInvitation &&
      other.id == id &&
      other.expiresAt == expiresAt &&
      other.emailMasked == emailMasked &&
      other.emailFailed == emailFailed &&
      other.acceptorName == acceptorName &&
      other.acceptorEmail == acceptorEmail;

  @override
  int get hashCode => Object.hash(
    id,
    expiresAt,
    emailMasked,
    emailFailed,
    acceptorName,
    acceptorEmail,
  );

  @override
  String toString() => 'TeamInvitation(***)';
}

/// One line of the team access (`list_team_access`): a person, a
/// professional record, or both.
@immutable
class TeamAccessEntry {
  const TeamAccessEntry({
    required this.displayName,
    required this.access,
    this.staffMemberId,
    this.membershipId,
    this.role,
    this.invitation,
    this.isMe = false,
  });

  final String displayName;
  final TeamAccessStatus access;
  final String? staffMemberId;
  final String? membershipId;
  final MembershipRole? role;
  final TeamInvitation? invitation;

  /// The line of the owner herself.
  final bool isMe;

  @override
  bool operator ==(Object other) =>
      other is TeamAccessEntry &&
      other.displayName == displayName &&
      other.access == access &&
      other.staffMemberId == staffMemberId &&
      other.membershipId == membershipId &&
      other.role == role &&
      other.invitation == invitation &&
      other.isMe == isMe;

  @override
  int get hashCode => Object.hash(
    displayName,
    access,
    staffMemberId,
    membershipId,
    role,
    invitation,
    isMe,
  );
}

/// What an invitation gave: its link (the token, shown once) and whether
/// the e-mail went.
@immutable
class InviteResult {
  const InviteResult({required this.invitationId, this.token});

  final String invitationId;

  /// The token of the link; never logged.
  final String? token;

  @override
  bool operator ==(Object other) =>
      other is InviteResult &&
      other.invitationId == invitationId &&
      other.token == token;

  @override
  int get hashCode => Object.hash(invitationId, token);

  @override
  String toString() => 'InviteResult(***)';
}
