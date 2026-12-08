import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';

/// Reads the answers of `get_my_access`, `get_invitation`,
/// `get_invitation_by_token`, `accept_invitation_link` and
/// `mark_shared_device_session` (spec 010, contracts/rpc.md).
abstract final class AccessMapper {
  /// `get_my_access`. A role the app does not know is a format error: the
  /// gate then lets the database refuse.
  static SalonAccess accessFromJson(Object? json) {
    final map = _map(json);
    final role = EstablishmentsMapper.roleOf(map['role']);
    if (role == null) throw const FormatException('get_my_access');
    return SalonAccess(
      role: role,
      active: map['active'] != false,
      staffMemberId: _text(map['staff_member_id']),
      secondStep: switch (map['second_step']) {
        'enroll' => SecondStepNeed.enroll,
        'verify' => SecondStepNeed.verify,
        _ => SecondStepNeed.ok,
      },
      sessionEnded: map['session'] == 'ended',
      clientOutdated: map['client'] == 'outdated',
      minBuild: map['min_build'] is int ? map['min_build'] as int : null,
      terms: map['terms'] == 'accept' ? TermsNeed.accept : TermsNeed.ok,
      termsVersion: _text(map['terms_version']),
      privacyVersion: _text(map['privacy_version']),
      changeSummary: _lines(map['change_summary']),
      establishmentStatus: EstablishmentsMapper.statusOf(
        map['establishment_status'],
      ),
      suspensionReason: _text(map['suspension_reason']),
    );
  }

  /// `get_invitation` and `get_invitation_by_token`.
  static InvitationView invitationFromJson(Object? json) {
    final map = _map(json);
    final name = _text(map['establishment_name']);
    final state = stateOf(map['state']);
    if (name == null || state == null) {
      throw const FormatException('get_invitation');
    }
    return InvitationView(
      state: state,
      establishmentName: name,
      role: EstablishmentsMapper.roleOf(map['role']),
      expiresAt: _instant(map['expires_at']),
      expiresOnLocal: _day(map['expires_on_local']),
      invitedByName: _text(map['invited_by_name']),
      emailMasked: _text(map['email_masked']),
      establishmentId: _text(map['establishment_id']),
      alreadyMember: map['already_member'] == true,
    );
  }

  /// The state named [value], or null for one the app does not know.
  static InvitationStatus? stateOf(Object? value) => switch (value) {
    'pending' => InvitationStatus.pending,
    'expired' => InvitationStatus.expired,
    'cancelled' => InvitationStatus.cancelled,
    'used' => InvitationStatus.used,
    'other_email' => InvitationStatus.otherEmail,
    'establishment_closed' => InvitationStatus.establishmentClosed,
    _ => null,
  };

  /// `accept_invitation`: the id of the membership she got (spec 001).
  static InvitationAcceptance acceptanceFromJson(Object? json) {
    if (json is String && json.isNotEmpty) return JoinedEstablishment(json);
    throw const FormatException('accept_invitation');
  }

  /// `accept_invitation_link`: the id of the invitation, now waiting for
  /// the owner (spec 001); it is never the salon.
  static InvitationAcceptance linkAcceptanceFromJson(Object? json) {
    if (json is String && json.isNotEmpty) {
      return const AwaitingOwnerConfirmation();
    }
    throw const FormatException('accept_invitation_link');
  }

  /// `mark_shared_device_session`: when the session of the tab ends (UTC).
  static DateTime sharedDeviceFromJson(Object? json) {
    final expires = _instant(_map(json)['expires_at']);
    if (expires == null) {
      throw const FormatException('mark_shared_device_session');
    }
    return expires;
  }

  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static DateTime? _day(Object? value) {
    if (value is! String) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    return DateTime.utc(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static List<String> _lines(Object? value) => switch (value) {
    final List<Object?> list => [
      for (final line in list)
        if (_text(line) case final String text) text,
    ],
    final String text when text.trim().isNotEmpty => [text],
    _ => const [],
  };

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};
}
