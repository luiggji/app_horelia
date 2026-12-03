import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/services/data/services/salon_services_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The services of the demonstration, answered as the functions of
/// contracts/rpc.md, in memory: Studio Bela Flor (the owner edits), Espaço
/// Dália (a professional: only to consult) and Salão Primavera (closed,
/// without services).
class DemoSalonServicesService implements SalonServicesService {
  DemoSalonServicesService() {
    _belaFlor = [
      _DemoCategory(DemoIds.nicheHair, 'Cabelo', 'cabelo', [
        _s(
          DemoIds.escova,
          'Escova modelada',
          'escova',
          'Escova',
          7000,
          50,
          staff: [DemoIds.anaPaula, DemoIds.carla],
        ),
        _s(
          DemoIds.corte,
          'Corte feminino',
          'corte',
          'Corte',
          9000,
          50,
          staff: [DemoIds.anaPaula],
        ),
        _s(
          DemoIds.coloracao,
          'Coloração',
          'coloracao',
          'Coloração',
          18000,
          120,
          mode: 'from',
          staff: [DemoIds.anaPaula],
        ),
        _s(
          DemoIds.progressiva,
          'Progressiva',
          'progressiva',
          'Progressiva',
          null,
          180,
          mode: 'on_evaluation',
        ),
        _s(
          DemoIds.hidratacao,
          'Hidratação profunda',
          'hidratacao',
          'Hidratação',
          9500,
          60,
          status: 'paused',
          staff: [DemoIds.anaPaula],
        ),
      ]),
      _DemoCategory(DemoIds.nicheNails, 'Unhas', 'unhas', [
        _s(
          DemoIds.manicure,
          'Manicure em gel',
          'manicure',
          'Manicure',
          8500,
          90,
          staff: [DemoIds.bianca],
        ),
        _s(
          DemoIds.alongamento,
          'Alongamento em gel',
          'alongamento',
          'Alongamento',
          16000,
          120,
          mode: 'from',
          staff: [DemoIds.bianca],
          takenDown: 'procedimento fora do que a Horélia atende',
        ),
      ]),
    ];
  }

  late final List<_DemoCategory> _belaFlor;
  int _created = 0;

  static const Map<String, (String, String)> _team = {
    DemoIds.anaPaula: ('Ana Paula', 'Cabeleireira'),
    DemoIds.bianca: ('Bianca', 'Manicure'),
    DemoIds.carla: ('Carla', 'Sobrancelhas e cílios'),
    DemoIds.juliana: ('Juliana', 'Cílios'),
  };

  static final Map<String, List<(String, String)>> _types = {
    DemoIds.nicheHair: [
      ('6d1e0000-0000-4000-8000-000000000001', 'Escova'),
      ('6d1e0000-0000-4000-8000-000000000002', 'Corte'),
      ('6d1e0000-0000-4000-8000-000000000003', 'Coloração'),
      ('6d1e0000-0000-4000-8000-000000000004', 'Progressiva'),
      ('6d1e0000-0000-4000-8000-000000000005', 'Hidratação'),
    ],
    DemoIds.nicheNails: [
      ('6d1e0000-0000-4000-8000-000000000011', 'Manicure'),
      ('6d1e0000-0000-4000-8000-000000000012', 'Alongamento'),
    ],
  };

  static String _typeId(String nicheId, String name) =>
      _types[nicheId]!.firstWhere((type) => type.$2 == name).$1;

  static _DemoService _s(
    String id,
    String name,
    String code,
    String type,
    int? price,
    int duration, {
    String mode = 'fixed',
    String status = 'active',
    List<String> staff = const [],
    String? takenDown,
  }) => _DemoService(
    id: id,
    name: name,
    typeName: type,
    priceMode: mode,
    priceCents: price,
    durationMinutes: duration,
    status: status,
    staff: [...staff],
    takenDown: takenDown,
  );

  static Never _refuse(
    String code, {
    String? detail,
    String sqlState = 'P0001',
  }) =>
      throw PostgrestException(message: code, code: sqlState, details: detail);

  Map<String, Object?> _service(_DemoService s, String nicheId) {
    final active = [
      for (final id in s.staff)
        if (id != DemoIds.juliana) id,
    ];
    return {
      'id': s.id,
      'name': s.name,
      'service_type': {'id': _typeId(nicheId, s.typeName), 'name': s.typeName},
      'status': s.status,
      'taken_down': s.takenDown == null
          ? null
          : {'at': '2026-11-30T15:00:00Z', 'reason': s.takenDown},
      'price_mode': s.priceMode,
      'price_cents': s.priceCents,
      'price_from_cents': s.priceCents,
      'duration_minutes': s.durationMinutes,
      'photo': null,
      'staff': [
        for (final id in s.staff)
          {
            'id': id,
            'display_name': _team[id]!.$1,
            'active': id != DemoIds.juliana,
          },
      ],
      'warnings': [if (active.isEmpty) 'no_staff'],
      'description': s.description,
      'preparation_note': s.preparationNote,
      'options_title': s.optionsTitle,
      'buffer_after_minutes': s.bufferMinutes,
      'maintenance_cycle_days': s.maintenanceDays,
      'variants': s.variants,
      'addons': s.addons,
    };
  }

  @override
  Future<Object?> getSalonServices(
    String establishmentId, {
    String? serviceId,
  }) async {
    final (canEdit, status, categories) = switch (establishmentId) {
      DemoIds.belaFlor => (true, 'approved', _belaFlor),
      DemoIds.dalia => (false, 'approved', _belaFlor.sublist(1)),
      DemoIds.primavera => (false, 'closed', <_DemoCategory>[]),
      _ => _refuse('not_found', sqlState: 'P0002'),
    };
    return {
      'establishment': {
        'id': establishmentId,
        'status': status,
        'timezone': 'America/Sao_Paulo',
      },
      'can_edit': canEdit,
      'categories': [
        for (final category in categories)
          {
            'niche': {
              'id': category.id,
              'name': category.name,
              'slug': category.slug,
            },
            'services': [
              for (final service in category.services)
                if (serviceId == null || service.id == serviceId)
                  _service(service, category.id),
            ],
          },
      ],
    };
  }

  (_DemoCategory, _DemoService)? _find(String id) {
    for (final category in _belaFlor) {
      for (final service in category.services) {
        if (service.id == id) return (category, service);
      }
    }
    return null;
  }

  @override
  Future<Object?> saveService(
    String establishmentId,
    Map<String, Object?> service,
  ) async {
    if (establishmentId != DemoIds.belaFlor) {
      _refuse('forbidden', sqlState: '42501');
    }
    final name = (service['name'] as String? ?? '').trim();
    if (name.length < 2 || name.length > 60) {
      _refuse('invalid_service_name');
    }
    final typeId = service['service_type_id'];
    final niche = _types.entries
        .where((entry) => entry.value.any((type) => type.$1 == typeId))
        .map((entry) => entry.key)
        .firstOrNull;
    if (niche == null) _refuse('service_type_inactive');
    final mode = service['price_mode'] as String? ?? 'fixed';
    final variants = (service['variants'] as List?) ?? const [];
    final price = service['price_cents'] as int?;
    if (mode != 'on_evaluation' && variants.isEmpty && price == null) {
      _refuse('price_required');
    }
    if (mode == 'on_evaluation' && price != null) _refuse('price_not_allowed');
    if (variants.length == 1) _refuse('variants_too_few');
    final id = service['id'] as String?;
    final category = _belaFlor.firstWhere((c) => c.id == niche);
    final taken = category.services.any(
      (s) => s.id != id && s.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken) _refuse('service_name_taken');
    final typeName = _types[niche]!.firstWhere((t) => t.$1 == typeId).$2;
    final saved = id == null ? null : _find(id);
    if (id != null && saved == null) _refuse('service_deleted');
    final target =
        saved?.$2 ??
        _DemoService(
          id:
              '3f4b8a20-3333-4d2e-8f00-0000000001'
              '${(_created++).toString().padLeft(2, '0')}',
          name: name,
          typeName: typeName,
          priceMode: mode,
          status: 'active',
          staff: [],
        );
    target
      ..name = name
      ..typeName = typeName
      ..priceMode = mode
      ..priceCents = price
      ..durationMinutes = service['duration_minutes'] as int?
      ..description = service['description'] as String?
      ..preparationNote = service['preparation_note'] as String?
      ..optionsTitle = service['options_title'] as String?
      ..bufferMinutes = service['buffer_after_minutes'] as int? ?? 0
      ..maintenanceDays = service['maintenance_cycle_days'] as int?
      ..variants = [
        for (final (index, item) in variants.indexed)
          {
            ...(item as Map).cast<String, Object?>(),
            'id': item['id'] ?? '${target.id}-v$index',
          },
      ]
      ..addons = [
        for (final (index, item)
            in ((service['addons'] as List?) ?? const []).indexed)
          {
            ...(item as Map).cast<String, Object?>(),
            'id': item['id'] ?? '${target.id}-a$index',
          },
      ];
    if (saved == null) {
      category.services.add(target);
    } else if (saved.$1 != category) {
      saved.$1.services.remove(target);
      category.services.add(target);
    }
    return target.id;
  }

  @override
  Future<void> setServiceStatus(String serviceId, String status) async {
    final found = _find(serviceId);
    if (found == null) _refuse('service_deleted');
    final (category, service) = found;
    if (service.takenDown != null && status == 'active') _refuse('taken_down');
    if (status == 'deleted') {
      category.services.remove(service);
    } else {
      service.status = status;
    }
  }

  @override
  Future<void> reorderServices(
    String establishmentId,
    String nicheId,
    List<String> serviceIds,
  ) async {
    final category = _belaFlor.firstWhere((c) => c.id == nicheId);
    final current = {for (final s in category.services) s.id};
    if (current.length != serviceIds.length ||
        !current.containsAll(serviceIds)) {
      _refuse('invalid_order');
    }
    final byId = {for (final s in category.services) s.id: s};
    category.services
      ..clear()
      ..addAll([for (final id in serviceIds) byId[id]!]);
  }

  @override
  Future<void> reorderNiches(
    String establishmentId,
    List<String> nicheIds,
  ) async {
    final byId = {for (final c in _belaFlor) c.id: c};
    if (byId.length != nicheIds.length ||
        !byId.keys.toSet().containsAll(nicheIds)) {
      _refuse('invalid_order');
    }
    _belaFlor
      ..clear()
      ..addAll([for (final id in nicheIds) byId[id]!]);
  }

  @override
  Future<void> setServiceStaff(String serviceId, List<String> staffIds) async {
    final found = _find(serviceId);
    if (found == null) _refuse('service_deleted');
    if (staffIds.contains(DemoIds.juliana)) _refuse('staff_member_inactive');
    found.$2.staff = [...staffIds];
  }

  @override
  Future<Object?> listNiches() async => [
    {'id': DemoIds.nicheHair, 'name': 'Cabelo', 'code': 'cabelo'},
    {'id': DemoIds.nicheNails, 'name': 'Unhas', 'code': 'unhas'},
  ];

  @override
  Future<Object?> listServiceTypes(String nicheId) async => [
    for (final (id, name) in _types[nicheId] ?? const <(String, String)>[])
      {'id': id, 'name': name},
  ];

  @override
  Future<Object?> getSalonTeam(String establishmentId) async => {
    'staff': [
      for (final MapEntry(key: id, value: (name, role)) in _team.entries)
        {
          'id': id,
          'display_name': name,
          'role_short': role,
          'active': id != DemoIds.juliana,
        },
    ],
  };
}

class _DemoCategory {
  _DemoCategory(this.id, this.name, this.slug, this.services);

  final String id;
  final String name;
  final String slug;
  final List<_DemoService> services;
}

class _DemoService {
  _DemoService({
    required this.id,
    required this.name,
    required this.typeName,
    required this.priceMode,
    required this.status,
    required this.staff,
    this.priceCents,
    this.durationMinutes,
    this.takenDown,
  });

  final String id;
  String name;
  String typeName;
  String priceMode;
  int? priceCents;
  int? durationMinutes;
  String status;
  List<String> staff;
  final String? takenDown;
  String? description;
  String? preparationNote;
  String? optionsTitle;
  int bufferMinutes = 0;
  int? maintenanceDays;
  List<Map<String, Object?>> variants = [];
  List<Map<String, Object?>> addons = [];
}
