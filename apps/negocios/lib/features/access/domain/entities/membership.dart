import 'package:meta/meta.dart';

/// The role of a person in a salon (spec 001, `membership_role`).
enum MembershipRole {
  /// Dona: everything of the salon.
  owner,

  /// Gerência: the agenda of everyone.
  manager,

  /// Profissional: only her own agenda (PER-07).
  professional,
}

/// The situation of a salon (spec 001, `establishment_status`).
enum EstablishmentStatus {
  /// Being set up.
  draft,

  /// Waiting for the Horélia review.
  pendingReview,

  /// Open.
  approved,

  /// Suspended by Horélia.
  suspended,

  /// Closed: the agenda is read-only (NEG-08).
  closed;

  /// A closed salon opens read-only: the history, nothing to book.
  bool get readOnly => this == closed;
}

/// A salon the person belongs to (`list_my_establishments`, rpc-salao.md).
@immutable
class MyEstablishment {
  const MyEstablishment({
    required this.id,
    required this.name,
    required this.status,
    required this.role,
    this.staffMemberId,
    this.accentColor,
    this.secondStepNeeded = false,
  });

  final String id;
  final String name;
  final EstablishmentStatus status;
  final MembershipRole role;

  /// Her professional record in this salon, when she attends there.
  final String? staffMemberId;

  /// The color the salon chose (DS-02), as 0xAARRGGBB; null when it has
  /// none or it cannot be read. Only for details, such as the border of
  /// the salon's reply to a review.
  final int? accentColor;

  /// Entering it asks for the second step (spec 010,
  /// `second_step_needed`): "Pede o segundo passo" beside it (NGW-02).
  final bool secondStepNeeded;

  @override
  bool operator ==(Object other) =>
      other is MyEstablishment &&
      other.secondStepNeeded == secondStepNeeded &&
      other.id == id &&
      other.name == name &&
      other.status == status &&
      other.role == role &&
      other.staffMemberId == staffMemberId &&
      other.accentColor == accentColor;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    status,
    role,
    staffMemberId,
    accentColor,
    secondStepNeeded,
  );
}

/// An invitation to a salon's team, for the confirmed e-mail of the account
/// (question P7).
@immutable
class PendingInvitation {
  const PendingInvitation({
    required this.id,
    required this.establishmentName,
    required this.role,
    required this.expiresAt,
  });

  final String id;
  final String establishmentName;
  final MembershipRole role;

  /// When the invitation stops being valid (UTC).
  final DateTime expiresAt;

  @override
  bool operator ==(Object other) =>
      other is PendingInvitation &&
      other.id == id &&
      other.establishmentName == establishmentName &&
      other.role == role &&
      other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(id, establishmentName, role, expiresAt);
}

/// The salons of the account and the invitations waiting for her.
class MyEstablishments {
  const MyEstablishments({
    this.establishments = const [],
    this.invitations = const [],
  });

  final List<MyEstablishment> establishments;
  final List<PendingInvitation> invitations;

  bool get isEmpty => establishments.isEmpty && invitations.isEmpty;

  /// The one salon in this list that was not in [before]: the salon an
  /// accepted invitation joined (`accept_invitation` answers the id of the
  /// membership, never the salon). Null when none or more than one.
  String? joinedSince(MyEstablishments before) {
    final known = {for (final salon in before.establishments) salon.id};
    final added = [
      for (final salon in establishments)
        if (!known.contains(salon.id)) salon.id,
    ];
    return added.length == 1 ? added.single : null;
  }

  /// The salon with [id], or null when she has no link to it.
  MyEstablishment? byId(String id) {
    for (final establishment in establishments) {
      if (establishment.id == id) return establishment;
    }
    return null;
  }
}
