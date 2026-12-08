import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/team_access/data/services/team_access_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The team access of the demonstration (Studio Bela Flor, the board
/// NGW-35): the owner, the management, a professional with access, one who
/// accepted by the link, one invited and one without access. Only the
/// owner of Studio Bela Flor and of Clínica Lírio reads it.
class DemoTeamAccessService implements TeamAccessService {
  DemoTeamAccessService({this._clock = const SystemClock()}) {
    _rows = [
      _row('Marina Alves', 'active', role: 'owner', membership: 'm-marina')
        ..['is_me'] = true,
      _row('Renata Lopes', 'active', role: 'manager', membership: 'm-renata'),
      _row(
        'Carla Souza',
        'active',
        role: 'professional',
        membership: 'm-carla',
        staff: DemoIds.carla,
      ),
      _row(
        'Bianca Reis',
        'awaiting',
        role: 'professional',
        staff: DemoIds.bianca,
        invitation: {
          'id': 'i-bianca',
          'acceptor_name': 'Bianca Reis',
          'acceptor_email': 'bianca.reis@email.com',
        },
      ),
      _row(
        'Juliana Martins',
        'invited',
        role: 'professional',
        staff: DemoIds.juliana,
        invitation: {
          'id': 'i-juliana',
          'expires_at': _in(const Duration(days: 3)),
          'email_masked': 'ju•••@email.com',
        },
      ),
      _row('Ana Paula', 'none', staff: DemoIds.anaPaula),
    ];
  }

  final Clock _clock;
  late final List<Map<String, Object?>> _rows;
  int _next = 0;

  static const PostgrestException _forbidden = PostgrestException(
    message: 'forbidden',
    code: '42501',
  );

  String _in(Duration duration) =>
      _clock.nowUtc().add(duration).toIso8601String();

  Map<String, Object?> _row(
    String name,
    String access, {
    String? role,
    String? membership,
    String? staff,
    Map<String, Object?>? invitation,
  }) => {
    'display_name': name,
    'access': access,
    'role': role,
    'membership_id': membership,
    'staff_member_id': staff,
    'invitation': invitation,
  };

  void _owner(String establishmentId) {
    if (establishmentId != DemoIds.belaFlor &&
        establishmentId != DemoIds.lirio) {
      throw _forbidden;
    }
  }

  Map<String, Object?> _byInvitation(String id) => _rows.firstWhere(
    (row) => (row['invitation'] as Map?)?['id'] == id,
    orElse: () =>
        throw const PostgrestException(message: 'not_found', code: 'P0002'),
  );

  Map<String, Object?> _byMembership(String id) => _rows.firstWhere(
    (row) => row['membership_id'] == id,
    orElse: () =>
        throw const PostgrestException(message: 'not_found', code: 'P0002'),
  );

  @override
  Future<Object?> list(String establishmentId) async {
    _owner(establishmentId);
    if (establishmentId == DemoIds.lirio) return [_rows.first];
    return [for (final row in _rows) Map.of(row)];
  }

  @override
  Future<Object?> invite(
    String establishmentId,
    String role,
    String? email,
    String? staffMemberId,
  ) async {
    _owner(establishmentId);
    if (role == 'professional' && staffMemberId == null) {
      throw const PostgrestException(
        message: 'staff_member_required',
        code: 'P0001',
      );
    }
    final id = 'i-new-${_next++}';
    final invitation = {
      'id': id,
      'expires_at': _in(const Duration(days: 7)),
      'email_masked': email == null ? null : '${email.substring(0, 2)}•••',
    };
    final existing = _rows.indexWhere(
      (row) => staffMemberId != null && row['staff_member_id'] == staffMemberId,
    );
    if (existing >= 0) {
      _rows[existing] = {
        ..._rows[existing],
        'access': 'invited',
        'role': role,
        'invitation': invitation,
      };
    } else {
      _rows.add(
        _row(
          email ?? 'Convite por link',
          'invited',
          role: role,
          staff: staffMemberId,
          invitation: invitation,
        ),
      );
    }
    return [
      {'invitation_id': id, 'token': 'link-$id'},
    ];
  }

  @override
  Future<Object?> resend(String invitationId) async {
    final row = _byInvitation(invitationId);
    final id = 'i-new-${_next++}';
    row['invitation'] = {
      ...(row['invitation']! as Map),
      'id': id,
      'expires_at': _in(const Duration(days: 7)),
    };
    return [
      {'invitation_id': id, 'token': 'link-$id'},
    ];
  }

  @override
  Future<Object?> cancel(String invitationId) async {
    final row = _byInvitation(invitationId);
    if (row['staff_member_id'] == null) {
      _rows.remove(row);
    } else {
      row
        ..['access'] = 'none'
        ..['invitation'] = null;
    }
    return null;
  }

  @override
  Future<Object?> confirm(String invitationId) async {
    final row = _byInvitation(invitationId)
      ..['access'] = 'active'
      ..['invitation'] = null;
    row['membership_id'] = 'm-${_next++}';
    return null;
  }

  @override
  Future<Object?> decline(String invitationId) async {
    _byInvitation(invitationId)
      ..['access'] = 'none'
      ..['invitation'] = null;
    return null;
  }

  @override
  Future<Object?> changeRole(String membershipId, String role) async {
    final row = _byMembership(membershipId);
    if (row['is_me'] == true) {
      throw const PostgrestException(message: 'last_owner', code: 'P0001');
    }
    row['role'] = role;
    return null;
  }

  @override
  Future<Object?> deactivate(String membershipId) async {
    final row = _byMembership(membershipId);
    if (row['is_me'] == true) {
      throw const PostgrestException(message: 'last_owner', code: 'P0001');
    }
    row['access'] = 'inactive';
    return null;
  }

  @override
  Future<Object?> reactivate(String membershipId) async {
    _byMembership(membershipId)['access'] = 'active';
    return null;
  }

  @override
  Future<Object?> leave(String establishmentId) async {
    if (establishmentId == DemoIds.belaFlor ||
        establishmentId == DemoIds.lirio) {
      throw const PostgrestException(message: 'last_owner', code: 'P0001');
    }
    return null;
  }
}
