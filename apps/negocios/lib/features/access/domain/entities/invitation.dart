import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:meta/meta.dart';

/// The state of an invitation, as the database answers it for NGW-30.
enum InvitationStatus {
  /// Valid: it can be accepted.
  pending,

  /// Past its 7 days.
  expired,

  /// Cancelled by whoever invited (or replaced by a new one).
  cancelled,

  /// Already accepted.
  used,

  /// For another e-mail than the one of this account.
  otherEmail,

  /// The salon was closed.
  establishmentClosed,
}

/// An invitation opened by its e-mail (`get_invitation`) or by its link
/// (`get_invitation_by_token`). Outside [InvitationStatus.pending], only the
/// name of the salon and the masked e-mail come (FR-005).
@immutable
class InvitationView {
  const InvitationView({
    required this.state,
    required this.establishmentName,
    this.role,
    this.expiresAt,
    this.expiresOnLocal,
    this.invitedByName,
    this.emailMasked,
    this.establishmentId,
    this.alreadyMember = false,
  });

  final InvitationStatus state;
  final String establishmentName;

  /// The role she gets; [MembershipRole.owner] is the invitation of Horélia.
  final MembershipRole? role;

  /// When it stops being valid (UTC).
  final DateTime? expiresAt;

  /// The last valid day in the salon's zone (`YYYY-MM-DD`), as the database
  /// computed it: never the device's day.
  final DateTime? expiresOnLocal;
  final String? invitedByName;

  /// The e-mail it went to, with part hidden (`ma•••@salao.com`).
  final String? emailMasked;

  /// The salon, when she can go to it ("Ir para o salão").
  final String? establishmentId;

  /// She is already in the team of the salon.
  final bool alreadyMember;

  bool get isOwnerInvitation => role == MembershipRole.owner;

  @override
  bool operator ==(Object other) =>
      other is InvitationView &&
      other.state == state &&
      other.establishmentName == establishmentName &&
      other.role == role &&
      other.expiresAt == expiresAt &&
      other.expiresOnLocal == expiresOnLocal &&
      other.invitedByName == invitedByName &&
      other.emailMasked == emailMasked &&
      other.establishmentId == establishmentId &&
      other.alreadyMember == alreadyMember;

  @override
  int get hashCode => Object.hash(
    state,
    establishmentName,
    role,
    expiresAt,
    expiresOnLocal,
    invitedByName,
    emailMasked,
    establishmentId,
    alreadyMember,
  );

  /// Never prints the e-mail nor the names.
  @override
  String toString() => 'InvitationView(${state.name})';
}

/// What accepting an invitation gave.
@immutable
sealed class InvitationAcceptance {
  const InvitationAcceptance();
}

/// She joined the salon: [membershipId] is what `accept_invitation`
/// answers (the salon is found in the list read again).
final class JoinedEstablishment extends InvitationAcceptance {
  const JoinedEstablishment(this.membershipId);

  final String membershipId;

  @override
  bool operator ==(Object other) =>
      other is JoinedEstablishment && other.membershipId == membershipId;

  @override
  int get hashCode => membershipId.hashCode;
}

/// Accepted by the link: the owner still confirms (FR-014).
final class AwaitingOwnerConfirmation extends InvitationAcceptance {
  const AwaitingOwnerConfirmation();

  @override
  bool operator ==(Object other) => other is AwaitingOwnerConfirmation;

  @override
  int get hashCode => 0;
}
