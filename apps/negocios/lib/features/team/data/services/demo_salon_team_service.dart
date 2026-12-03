import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/team/data/services/salon_team_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The team of the demonstration, answered as the functions of
/// contracts/rpc.md, in memory: Studio Bela Flor (the owner edits, plan Flor
/// full) and Espaço Dália (a professional: her own profile only). The
/// services are the ones of the demonstration of the services.
class DemoSalonTeamService implements SalonTeamService {
  DemoSalonTeamService() {
    _team = [
      _DemoStaff(
        DemoIds.anaPaula,
        'Ana Paula',
        roleShort: 'Cabeleireira',
        roleLong: 'Coloração, mechas, cortes e escova',
        bio:
            'Há 12 anos cuidando de cabelos. Adoro transformar a cor sem '
            'perder a saúde dos fios.',
        services: [
          DemoIds.escova,
          DemoIds.corte,
          DemoIds.coloracao,
          DemoIds.hidratacao,
        ],
        portfolio: 14,
      ),
      _DemoStaff(
        DemoIds.bianca,
        'Bianca',
        roleShort: 'Manicure',
        roleLong: 'Unhas em gel',
        services: [DemoIds.manicure, DemoIds.alongamento],
        access: 'linked',
      ),
      _DemoStaff(
        DemoIds.carla,
        'Carla',
        roleShort: 'Sobrancelhas e cílios',
        services: [DemoIds.escova],
        access: 'no_access',
      ),
      _DemoStaff(
        DemoIds.juliana,
        'Juliana',
        roleShort: 'Lash designer',
        roleLong: 'Extensão de cílios fio a fio e lash lifting',
        bio: 'Cílios naturais e leves, do jeito que você gosta.',
        active: false,
        portfolio: 14,
      ),
    ];
  }

  late final List<_DemoStaff> _team;
  var _next = 0;

  static const int _maxActive = 3;

  // Monday to Friday 09:00–19:00, Wednesday in two ranges, Saturday until 14h.
  static const List<Map<String, Object>> _businessHours = [
    {'weekday': 2, 'starts_at': '09:00', 'ends_at': '19:00'},
    {'weekday': 3, 'starts_at': '09:00', 'ends_at': '12:00'},
    {'weekday': 3, 'starts_at': '13:00', 'ends_at': '20:00'},
    {'weekday': 4, 'starts_at': '09:00', 'ends_at': '19:00'},
    {'weekday': 5, 'starts_at': '09:00', 'ends_at': '19:00'},
    {'weekday': 6, 'starts_at': '08:00', 'ends_at': '14:00'},
  ];

  final Map<String, List<Map<String, Object>>> _schedules = {};

  static Never _refuse(
    String code, {
    String? detail,
    String sqlState = 'P0001',
  }) =>
      throw PostgrestException(message: code, code: sqlState, details: detail);

  _DemoStaff _find(String id) {
    for (final staff in _team) {
      if (staff.id == id) return staff;
    }
    _refuse('not_found', sqlState: 'P0002');
  }

  int get _activeCount => _team.where((s) => s.active).length;

  Map<String, Object?> _plan() => {
    'code': 'flor',
    'name': 'Flor',
    'max_active_staff': _maxActive,
    'active_staff': _activeCount,
    'next': {'code': 'buque', 'name': 'Buquê', 'max_active_staff': 5},
  };

  Map<String, Object?> _row(_DemoStaff s, {required bool owner}) {
    final mine = !owner && s.id == DemoIds.bianca;
    final whole = owner || mine;
    return {
      'id': s.id,
      'display_name': s.name,
      'role_short': s.roleShort,
      'role_long': s.roleLong,
      'bio': whole ? s.bio : null,
      'active': s.active,
      'position': _team.indexOf(s) + 1,
      'access': s.access,
      'is_me': s.isMe || mine,
      'photo': null,
      'service_ids': s.services,
      'portfolio_count': whole ? s.portfolio : null,
      'data_erased_at': s.erasedAt,
      'can_edit_profile': whole,
    };
  }

  bool _owner(String establishmentId) => switch (establishmentId) {
    DemoIds.belaFlor => true,
    DemoIds.dalia => false,
    _ => _refuse('not_found', sqlState: 'P0002'),
  };

  @override
  Future<Object?> getSalonTeam(
    String establishmentId, {
    String? staffMemberId,
  }) async {
    final owner = _owner(establishmentId);
    final head = {
      'can_edit': owner,
      'can_manage_time_off': true,
      'plan': _plan(),
    };
    if (staffMemberId != null) {
      final staff = _find(staffMemberId);
      return {
        ...head,
        'staff': {..._row(staff, owner: owner), 'portfolio': <Object>[]},
      };
    }
    return {
      ...head,
      'staff': [for (final s in _team) _row(s, owner: owner)],
    };
  }

  void _validate(Map<String, Object?> staff) {
    final name = (staff['display_name'] as String? ?? '').trim();
    if (name.length < 2 || name.length > 40) _refuse('invalid_display_name');
    for (final (field, max) in [
      ('role_short', 40),
      ('role_long', 80),
      ('bio', 300),
    ]) {
      if ((staff[field] as String? ?? '').length > max) {
        _refuse('text_too_long', detail: field);
      }
    }
  }

  @override
  Future<Object?> saveStaffMember(
    String establishmentId,
    Map<String, Object?> staff,
  ) async {
    if (!_owner(establishmentId)) _refuse('forbidden', sqlState: '42501');
    _validate(staff);
    final id = staff['id'] as String?;
    if (id == null) {
      if (_activeCount >= _maxActive) _refuse('staff_limit_reached');
      final created = _DemoStaff(
        'demo-staff-${_next++}',
        (staff['display_name']! as String).trim(),
      );
      _team.add(created);
      _apply(created, staff);
      return created.id;
    }
    final target = _find(id)..name = (staff['display_name']! as String).trim();
    _apply(target, staff);
    return id;
  }

  void _apply(_DemoStaff target, Map<String, Object?> staff) => target
    ..roleShort = staff['role_short'] as String?
    ..roleLong = staff['role_long'] as String?
    ..bio = staff['bio'] as String?;

  @override
  Future<void> updateStaffProfile(
    String staffMemberId,
    Map<String, Object?> profile,
  ) async => _apply(_find(staffMemberId), profile);

  @override
  Future<void> setStaffMemberActive(
    String staffMemberId, {
    required bool active,
  }) async {
    final staff = _find(staffMemberId);
    if (active && !staff.active && _activeCount >= _maxActive) {
      _refuse('staff_limit_reached', detail: 'buque');
    }
    staff.active = active;
  }

  @override
  Future<void> setStaffServices(
    String staffMemberId,
    List<String> serviceIds,
  ) async => _find(staffMemberId).services = [...serviceIds];

  @override
  Future<void> reorderStaffMembers(
    String establishmentId,
    List<String> staffMemberIds,
  ) async {
    final byId = {for (final s in _team) s.id: s};
    if (byId.length != staffMemberIds.length ||
        !byId.keys.toSet().containsAll(staffMemberIds)) {
      _refuse('invalid_order');
    }
    _team
      ..clear()
      ..addAll([for (final id in staffMemberIds) byId[id]!]);
  }

  @override
  Future<Object?> addMeAsStaffMember(
    String establishmentId,
    Map<String, Object?> staff,
  ) async {
    if (_team.any((s) => s.isMe)) _refuse('account_already_linked');
    if (_activeCount >= _maxActive) {
      _refuse('staff_limit_reached', detail: 'buque');
    }
    _validate(staff);
    final me = _DemoStaff(
      'demo-staff-${_next++}',
      (staff['display_name']! as String).trim(),
      access: 'linked',
      isMe: true,
    );
    _team.add(me);
    _apply(me, staff);
    return me.id;
  }

  @override
  Future<Object?> eraseStaffMemberData(String staffMemberId) async {
    final staff = _find(staffMemberId);
    if (staff.active) _refuse('staff_member_active');
    if (staff.erasedAt != null) return <String>[];
    staff
      ..roleShort = null
      ..roleLong = null
      ..bio = null
      ..portfolio = 0
      ..erasedAt = DateTime.now().toUtc().toIso8601String();
    return <String>[];
  }

  @override
  Future<void> removeFiles(List<String> paths) async {}

  @override
  Future<Object?> getSalonSchedule(
    String establishmentId, {
    String? staffMemberId,
  }) async {
    final owner = _owner(establishmentId);
    return {
      'timezone': 'America/Sao_Paulo',
      'can_edit': owner,
      'business_hours': _businessHours,
      'work_schedules': [
        for (final s in _team)
          if (staffMemberId == null || s.id == staffMemberId)
            {
              'staff_member_id': s.id,
              'display_name': s.name,
              'active': s.active,
              'ranges': _schedules[s.id] ?? _businessHours,
            },
      ],
    };
  }

  @override
  Future<void> setWorkSchedule(
    String staffMemberId,
    List<Map<String, Object>> week,
  ) async {
    _find(staffMemberId);
    _schedules[staffMemberId] = [...week];
  }
}

class _DemoStaff {
  _DemoStaff(
    this.id,
    this.name, {
    this.roleShort,
    this.roleLong,
    this.bio,
    this.active = true,
    this.access = 'none',
    this.isMe = false,
    List<String> services = const [],
    this.portfolio = 0,
  }) : services = [...services];

  final String id;
  String name;
  String? roleShort;
  String? roleLong;
  String? bio;
  bool active;
  final String access;
  final bool isMe;
  List<String> services;
  int portfolio;
  String? erasedAt;
}
