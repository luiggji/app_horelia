import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/identity/data/services/salon_identity_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _DemoPhoto {
  _DemoPhoto({
    required this.id,
    required this.kind,
    required this.path,
    this.description,
    this.title,
    this.tag,
    this.serviceId,
    this.staffId,
    this.position = 0,
    this.takenDown,
  });

  final String id;
  final String kind;
  final String path;
  String? description;
  String? title;
  String? tag;
  String? serviceId;
  final String? staffId;
  int position;
  final String? takenDown;

  Map<String, Object?> toJson() => {
    'id': id,
    'path': path,
    'small_path': path.replaceFirst(RegExp(r'\.jpg$'), '.sm.jpg'),
    'description': description,
    'title': title,
    'tag': tag,
    'service_id': serviceId,
    'position': position,
    'taken_down': takenDown == null
        ? null
        : {'at': '2026-11-30T15:00:00Z', 'reason': takenDown},
  };
}

/// The identity and the photos of the demonstration, answered as the
/// functions of contracts/rpc.md, in memory: Studio Bela Flor (the owner
/// edits), Espaço Dália (Ana Paula, a professional: only her own photo and
/// portfolio) and Salão Primavera (closed: only to consult).
class DemoSalonIdentityService implements SalonIdentityService {
  int _next = 100;

  static const String _bela = DemoIds.belaFlor;

  static const Map<String, String> _serviceNames = {
    DemoIds.escova: 'Escova modelada',
    DemoIds.corte: 'Corte feminino',
    DemoIds.coloracao: 'Coloração',
    DemoIds.manicure: 'Manicure',
  };

  static const Map<String, (String, List<String>)> _team = {
    DemoIds.anaPaula: (
      'Ana Paula',
      [DemoIds.escova, DemoIds.corte, DemoIds.coloracao],
    ),
    DemoIds.bianca: ('Bianca', [DemoIds.manicure]),
    DemoIds.carla: ('Carla', [DemoIds.escova]),
  };

  final Map<String, Map<String, Object?>> _identity = {
    DemoIds.belaFlor: {
      'name': 'Studio Bela Flor',
      'accent_color': '#5E7A64',
      'tagline': 'Beleza que floresce no seu tempo',
      'initials': 'BF',
      'description': 'Salão de bairro com atendimento sem pressa.',
      'instagram_handle': 'studiobelaflor',
      'amenities': ['wifi', 'coffee'],
      'payment_methods': ['pix', 'card'],
    },
    DemoIds.dalia: {
      'name': 'Espaço Dália',
      'accent_color': '#8A4F6B',
      'tagline': null,
      'initials': null,
      'description': null,
      'instagram_handle': null,
      'amenities': <String>[],
      'payment_methods': ['pix'],
    },
    DemoIds.primavera: {
      'name': 'Salão Primavera',
      'accent_color': null,
      'tagline': null,
      'initials': 'SP',
      'description': null,
      'instagram_handle': null,
      'amenities': <String>[],
      'payment_methods': <String>[],
    },
  };

  late final List<_DemoPhoto> _photos = [
    _DemoPhoto(
      id: 'a1e0c000-0000-4000-8000-000000000001',
      kind: 'cover',
      path: '$_bela/brand/a1e0c000-0000-4000-8000-000000000001.jpg',
    ),
    _DemoPhoto(
      id: 'a1e0c000-0000-4000-8000-000000000002',
      kind: 'gallery',
      path: '$_bela/gallery/a1e0c000-0000-4000-8000-000000000002.jpg',
      description: 'Bancada de manicure com luz natural',
      position: 1,
    ),
    _DemoPhoto(
      id: 'a1e0c000-0000-4000-8000-000000000003',
      kind: 'gallery',
      path: '$_bela/gallery/a1e0c000-0000-4000-8000-000000000003.jpg',
      description: 'Salão com espelhos iluminados',
      position: 2,
    ),
    _DemoPhoto(
      id: 'a1e0c000-0000-4000-8000-000000000004',
      kind: 'gallery',
      path: '$_bela/gallery/a1e0c000-0000-4000-8000-000000000004.jpg',
      description: 'Salão visto da entrada',
      position: 3,
      takenDown: 'aparece o rosto de uma cliente que não autorizou a foto',
    ),
    _DemoPhoto(
      id: 'a1e0c000-0000-4000-8000-000000000005',
      kind: 'service',
      path: '$_bela/services/a1e0c000-0000-4000-8000-000000000005.jpg',
      serviceId: DemoIds.escova,
      description: 'Escova modelada em cabelo castanho',
    ),
    _DemoPhoto(
      id: 'a1e0c000-0000-4000-8000-000000000006',
      kind: 'portfolio',
      path:
          '$_bela/staff/${DemoIds.anaPaula}/'
          'a1e0c000-0000-4000-8000-000000000006.jpg',
      staffId: DemoIds.anaPaula,
      serviceId: DemoIds.coloracao,
      title: 'Morena iluminada',
      tag: 'Antes e depois',
      description: 'Cabelo castanho com mechas douradas',
      position: 1,
    ),
  ];

  static Never _refuse(
    String code, {
    String? detail,
    String sqlState = 'P0001',
  }) =>
      throw PostgrestException(message: code, code: sqlState, details: detail);

  Map<String, Object?> _salon(String id) =>
      _identity[id] ?? _refuse('not_found', sqlState: 'P0002');

  bool _owner(String establishmentId) => establishmentId == _bela;

  Iterable<_DemoPhoto> _live(String kind, {String? staffId}) =>
      _photos.where((p) => p.kind == kind && p.staffId == staffId);

  Map<String, Object?>? _single(
    String kind, {
    String? serviceId,
    String? staffId,
  }) {
    for (final photo in _photos.reversed) {
      if (photo.kind == kind &&
          (serviceId == null || photo.serviceId == serviceId) &&
          (staffId == null || photo.staffId == staffId)) {
        return photo.toJson();
      }
    }
    return null;
  }

  @override
  Future<Object?> getSalonIdentity(String establishmentId) async {
    final salon = _salon(establishmentId);
    final mine = _owner(establishmentId);
    return {
      ...salon,
      'can_edit': mine,
      'status': establishmentId == DemoIds.primavera ? 'closed' : 'approved',
      'suggested_initials': (salon['name']! as String)
          .split(' ')
          .where((w) => w.isNotEmpty)
          .map((w) => w[0])
          .take(2)
          .join(),
      'logo': mine ? _single('logo') : null,
      'cover': mine ? _single('cover') : null,
      'photos': {
        'gallery': [
          if (mine)
            for (final photo in _live(
              'gallery',
            ).toList()..sort((a, b) => a.position.compareTo(b.position)))
              photo.toJson(),
        ],
        'limits': {'gallery': 12, 'portfolio': 30, 'service': 1},
      },
    };
  }

  @override
  Future<Object?> updateEstablishment(
    String establishmentId,
    Map<String, Object?> fields,
  ) async {
    final salon = _salon(establishmentId);
    if (!_owner(establishmentId)) return <Object?>[];
    final color = fields['accent_color'] as String?;
    if (color != null && !_readable(color)) _refuse('invalid_accent_color');
    final tagline = fields['tagline'] as String?;
    if ((tagline?.length ?? 0) > 80) _refuse('invalid_tagline');
    if (tagline != null && tagline.toLowerCase().contains('botox')) {
      _refuse('vetoed_term', detail: 'tagline');
    }
    final instagram = fields['instagram_handle'] as String?;
    if (instagram != null &&
        !RegExp(r'^[a-z0-9._]{1,30}$').hasMatch(instagram)) {
      _refuse('invalid_instagram');
    }
    final initials = fields['initials'] as String?;
    if (initials != null && !RegExp(r'^[A-Z]{1,3}$').hasMatch(initials)) {
      _refuse('invalid_initials');
    }
    salon.addAll(fields);
    return [
      {'id': establishmentId},
    ];
  }

  static (int, int, int)? _rgb(String color) {
    final match = RegExp(r'^#([0-9A-Fa-f]{6})$').firstMatch(color);
    if (match == null) return null;
    final value = int.parse(match.group(1)!, radix: 16);
    return ((value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF);
  }

  /// The demonstration's stand-in for the rule of the database: a light
  /// color gives no reading.
  static bool _readable(String color) {
    final rgb = _rgb(color);
    return rgb != null && rgb.$1 + rgb.$2 + rgb.$3 <= 450;
  }

  @override
  Future<Object?> suggestAccentColor(String color) async {
    final rgb = _rgb(color);
    if (rgb == null) _refuse('invalid_accent_color');
    if (_readable(color)) {
      return {'chosen': color.toUpperCase(), 'valid': true, 'suggested': null};
    }
    String hex(int channel) =>
        (channel * 0.6).round().toRadixString(16).padLeft(2, '0');
    return {
      'chosen': color.toUpperCase(),
      'valid': false,
      'suggested': '#${hex(rgb.$1)}${hex(rgb.$2)}${hex(rgb.$3)}'.toUpperCase(),
    };
  }

  @override
  Future<Object?> getSalonServices(String establishmentId) async {
    _salon(establishmentId);
    if (!_owner(establishmentId)) return {'categories': <Object?>[]};
    return {
      'can_edit': true,
      'categories': [
        {
          'services': [
            for (final MapEntry(:key, :value) in _serviceNames.entries)
              {
                'id': key,
                'name': value,
                'status': 'active',
                'photo': _single('service', serviceId: key),
              },
          ],
        },
      ],
    };
  }

  Map<String, Object?> _staff(String id, {required bool full}) {
    final (name, services) = _team[id]!;
    return {
      'id': id,
      'display_name': name,
      'active': true,
      'photo': _single('staff', staffId: id),
      'service_ids': services,
      'portfolio_count': _live('portfolio', staffId: id).length,
      'can_edit_profile': true,
      if (full)
        'portfolio': [
          for (final photo in _live(
            'portfolio',
            staffId: id,
          ).toList()..sort((a, b) => a.position.compareTo(b.position)))
            photo.toJson(),
        ],
    };
  }

  @override
  Future<Object?> getSalonTeam(
    String establishmentId, {
    String? staffMemberId,
  }) async {
    _salon(establishmentId);
    if (establishmentId == DemoIds.primavera) {
      return {'can_edit': false, 'staff': <Object?>[]};
    }
    // In Dália she is Ana Paula, a professional: only her own record.
    final ids = _owner(establishmentId)
        ? _team.keys.toList()
        : [DemoIds.anaPaula];
    if (staffMemberId != null) {
      if (!ids.contains(staffMemberId)) _refuse('not_found', sqlState: 'P0002');
      return {
        'can_edit': _owner(establishmentId),
        'staff': _staff(staffMemberId, full: true),
      };
    }
    return {
      'can_edit': _owner(establishmentId),
      'staff': [for (final id in ids) _staff(id, full: false)],
    };
  }

  @override
  Future<Object?> addPhoto(
    String establishmentId,
    Map<String, Object?> photo,
  ) async {
    _salon(establishmentId);
    final kind = photo['kind']! as String;
    final staffId = photo['staff_member_id'] as String?;
    final staffKinds = kind == 'staff' || kind == 'portfolio';
    if (!_owner(establishmentId) &&
        !(staffKinds &&
            establishmentId == DemoIds.dalia &&
            staffId == DemoIds.anaPaula)) {
      _refuse('forbidden', sqlState: '42501');
    }
    if (photo['authorization'] == null) {
      _refuse('photo_authorization_required');
    }
    final serviceId = photo['service_id'] as String?;
    if (kind == 'portfolio') {
      if (serviceId == null) _refuse('portfolio_service_required');
      if (!_team[staffId]!.$2.contains(serviceId)) {
        _refuse('portfolio_service_not_done');
      }
      if (photo['title'] == null) _refuse('title_required');
      if (_live('portfolio', staffId: staffId).length >= 30) {
        _refuse('photo_limit_reached', detail: 'portfolio');
      }
    }
    if (kind == 'gallery' && _live('gallery').length >= 12) {
      _refuse('photo_limit_reached', detail: 'gallery');
    }
    final replaced = <String>[];
    if (kind != 'gallery' && kind != 'portfolio') {
      _photos.removeWhere((old) {
        final same =
            old.kind == kind &&
            old.takenDown == null &&
            (kind != 'service' || old.serviceId == serviceId) &&
            (kind != 'staff' || old.staffId == staffId);
        if (same) {
          replaced.addAll([
            old.path,
            old.path.replaceFirst(RegExp(r'\.jpg$'), '.sm.jpg'),
          ]);
        }
        return same;
      });
    }
    final id =
        'a1e0c000-0000-4000-8000-${(_next++).toString().padLeft(12, '0')}';
    _photos.add(
      _DemoPhoto(
        id: id,
        kind: kind,
        path: photo['path']! as String,
        description: photo['description'] as String?,
        title: photo['title'] as String?,
        tag: photo['tag'] as String?,
        serviceId: serviceId,
        staffId: staffKinds ? staffId : null,
        position: _live(kind, staffId: staffKinds ? staffId : null).length + 1,
      ),
    );
    return [
      {'photo_id': id, 'replaced_paths': replaced},
    ];
  }

  _DemoPhoto _photo(String id) => _photos.firstWhere(
    (p) => p.id == id,
    orElse: () => _refuse('not_found', sqlState: 'P0002'),
  );

  @override
  Future<void> updatePhoto(String photoId, Map<String, Object?> fields) async {
    final photo = _photo(photoId);
    if (fields.containsKey('description')) {
      photo.description = fields['description'] as String?;
    }
    if (photo.kind == 'portfolio') {
      final serviceId = fields['service_id'] as String?;
      if (fields.containsKey('service_id')) {
        if (serviceId == null) _refuse('portfolio_service_required');
        if (!_team[photo.staffId]!.$2.contains(serviceId)) {
          _refuse('portfolio_service_not_done');
        }
        photo.serviceId = serviceId;
      }
      if (fields['title'] case final String title) photo.title = title;
      if (fields.containsKey('tag')) photo.tag = fields['tag'] as String?;
    }
  }

  @override
  Future<Object?> deletePhoto(String photoId) async {
    final photo = _photo(photoId);
    if (photo.takenDown != null) _refuse('taken_down');
    _photos.remove(photo);
    return [photo.path, photo.path.replaceFirst(RegExp(r'\.jpg$'), '.sm.jpg')];
  }

  @override
  Future<void> reorderPhotos(
    String establishmentId,
    String kind,
    List<String> photoIds, {
    String? staffMemberId,
  }) async {
    final live = _live(kind, staffId: staffMemberId).map((p) => p.id).toSet();
    if (live.length != photoIds.length || !live.containsAll(photoIds)) {
      _refuse('invalid_order');
    }
    for (final (index, id) in photoIds.indexed) {
      _photo(id).position = index + 1;
    }
  }
}
