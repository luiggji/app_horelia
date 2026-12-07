import 'package:horelia_negocios/features/access/domain/entities/membership.dart';

/// Reads the answer of `list_my_establishments` (rpc-salao.md).
abstract final class EstablishmentsMapper {
  static MyEstablishments fromJson(Object? json) {
    final map = _map(json);
    return MyEstablishments(
      establishments: [
        for (final item in _list(map['establishments']))
          if (_establishment(_map(item)) case final MyEstablishment value)
            value,
      ],
      invitations: [
        for (final item in _list(map['invitations']))
          if (_invitation(_map(item)) case final PendingInvitation value) value,
      ],
    );
  }

  static MyEstablishment? _establishment(Map<String, dynamic> map) {
    final id = map['id'];
    final name = map['name'];
    final role = roleOf(map['role']);
    if (id is! String || name is! String || role == null) return null;
    return MyEstablishment(
      id: id,
      name: name,
      status: statusOf(map['status']),
      role: role,
      staffMemberId: map['staff_member_id'] as String?,
      accentColor: colorOf(map['accent_color']),
      secondStepNeeded: map['second_step_needed'] == true,
    );
  }

  /// `#RRGGBB` as 0xFFRRGGBB; anything else reads as null.
  static int? colorOf(Object? value) {
    if (value is! String) return null;
    final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(value.trim());
    if (match == null) return null;
    return 0xFF000000 | int.parse(match.group(1)!, radix: 16);
  }

  static PendingInvitation? _invitation(Map<String, dynamic> map) {
    final id = map['id'];
    final name = map['establishment_name'];
    final role = roleOf(map['role']);
    final expires = DateTime.tryParse('${map['expires_at']}');
    if (id is! String || name is! String || role == null || expires == null) {
      return null;
    }
    return PendingInvitation(
      id: id,
      establishmentName: name,
      role: role,
      expiresAt: expires.toUtc(),
    );
  }

  /// The role named [value], or null for one the app does not know.
  static MembershipRole? roleOf(Object? value) => switch (value) {
    'owner' => MembershipRole.owner,
    'manager' => MembershipRole.manager,
    'professional' => MembershipRole.professional,
    _ => null,
  };

  /// The status named [value]; an unknown one counts as suspended, so
  /// nothing is booked in a salon the app does not understand.
  static EstablishmentStatus statusOf(Object? value) => switch (value) {
    'draft' => EstablishmentStatus.draft,
    'pending_review' => EstablishmentStatus.pendingReview,
    'approved' => EstablishmentStatus.approved,
    'closed' => EstablishmentStatus.closed,
    _ => EstablishmentStatus.suspended,
  };

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};

  static List<Object?> _list(Object? value) =>
      value is List ? value.cast<Object?>() : const [];
}
