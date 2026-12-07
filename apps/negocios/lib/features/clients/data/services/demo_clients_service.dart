import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The client records of the demonstration, answering as the functions of
/// spec 008 do (contracts/rpc-salao.md, "Fichas"), for Studio Bela Flor,
/// seen by its owner. Nothing leaves the browser.
class DemoClientsService implements ClientsService {
  DemoClientsService({this._clock = const SystemClock()});

  final Clock _clock;
  final Map<String, _Record> _records = {};
  bool _seeded = false;
  int _nextId = 1;

  DateTime get _now => _clock.nowUtc();

  static const String _zone = 'America/Sao_Paulo';

  String _id() =>
      'c1e00000-0000-4000-8000-${(_nextId++).toString().padLeft(12, '0')}';

  static PostgrestException _refusal(String code, [Object? detail]) =>
      PostgrestException(
        message: code,
        code: 'P0001',
        details: detail == null ? null : jsonEncode(detail),
      );

  static const PostgrestException _notFound = PostgrestException(
    message: 'not_found',
    code: 'P0002',
  );

  void _seed() {
    if (_seeded) return;
    _seeded = true;
    void add(
      String name,
      String phone, {
      bool hasApp = true,
      int? lastVisitDaysAgo,
      int completed = 0,
      int noShow = 0,
      String? note,
    }) {
      final id = _id();
      _records[id] = _Record(
        id: id,
        name: name,
        phone: phone,
        hasApp: hasApp,
        since: _now.subtract(const Duration(days: 120)),
        lastVisitAt: lastVisitDaysAgo == null
            ? null
            : _now.subtract(Duration(days: lastVisitDaysAgo)),
        completed: completed,
        noShow: noShow,
        note: note == null
            ? null
            : _Note(
                body: note,
                updatedAt: _now.subtract(const Duration(days: 20)),
                updatedByName: 'Ana Paula',
              ),
      );
    }

    add('Fernanda Lima', '+5543999990101', lastVisitDaysAgo: 0, completed: 8);
    add('Camila Rocha', '+5543999990102', lastVisitDaysAgo: 0, completed: 5);
    add('Luana Martins', '+5543999990103', lastVisitDaysAgo: 0, completed: 3);
    add(
      'Maria Souza',
      '+5543999990104',
      lastVisitDaysAgo: 14,
      completed: 6,
      note: 'Alergia a amônia: usar os produtos sem cheiro.',
    );
    add('Paula Ramos', '+5543999990105', lastVisitDaysAgo: 21, completed: 2);
    add(
      'Dona Cida',
      '+5543988887777',
      hasApp: false,
      lastVisitDaysAgo: 25,
      completed: 1,
      noShow: 1,
      note: 'Prefere esmalte claro e horário de manhã.',
    );
    add(
      'Aparecida Souza',
      '+5543977776666',
      hasApp: false,
      lastVisitDaysAgo: 40,
      completed: 6,
    );
    add('Aparecida Souza', '+5543977776666', lastVisitDaysAgo: 60);
    add('Débora Nunes', '+5543999990106', lastVisitDaysAgo: 75, completed: 4);
    add('Renata Alves', '+5543999990107', noShow: 1);
    add('Ana Paula Rocha', '+351912345678', hasApp: false);
  }

  /// The name, the phone and whether she has the app, for the agenda of
  /// the demonstration (spec 008); null for an unknown or erased record.
  ({String name, String phone, bool hasApp})? contactOf(String clientId) {
    _seed();
    final record = _records[clientId];
    if (record == null || record.erased || record.mergedInto != null) {
      return null;
    }
    return (name: record.name, phone: record.phone, hasApp: record.hasApp);
  }

  void _checkSalon(String establishmentId) {
    if (establishmentId != DemoIds.belaFlor) throw _notFound;
  }

  _Record _alive(String clientId) {
    _seed();
    final record = _records[clientId];
    if (record == null) throw _notFound;
    if (record.mergedInto != null || record.erased) {
      throw _refusal('client_unavailable');
    }
    return record;
  }

  /// The pair suggested for a merge: the same phone, one without the app
  /// and one with it.
  _Record? _pairOf(_Record record) {
    for (final other in _records.values) {
      if (other.id != record.id &&
          !other.erased &&
          other.mergedInto == null &&
          other.phone == record.phone &&
          other.hasApp != record.hasApp) {
        return other;
      }
    }
    return null;
  }

  static String _fold(String value) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const to = 'aaaaaeeeeiiiiooooouuuucAAAAAEEEEIIIIOOOOOUUUUC';
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index < 0 ? char : to[index]);
    }
    return buffer.toString().toLowerCase();
  }

  bool _matches(_Record record, String query) {
    final digits = query.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 2 && record.phone.contains(digits)) return true;
    return _fold(record.name).contains(_fold(query.trim()));
  }

  @override
  Future<Object?> listSalonClients({
    required String establishmentId,
    String? query,
    Map<String, Object?>? cursor,
    int limit = 30,
  }) async {
    _seed();
    _checkSalon(establishmentId);
    final q = query?.trim() ?? '';
    final alive =
        _records.values
            .where((r) => !r.erased && r.mergedInto == null)
            .where((r) => q.length < 2 || _matches(r, q))
            .toList()
          ..sort((a, b) {
            final byVisit = switch ((a.lastVisitAt, b.lastVisitAt)) {
              (null, null) => 0,
              (null, _) => 1,
              (_, null) => -1,
              (final x?, final y?) => y.compareTo(x),
            };
            return byVisit != 0
                ? byVisit
                : _fold(a.name).compareTo(_fold(b.name));
          });
    var start = 0;
    final after = cursor?['client_id'];
    if (after is String) {
      start = alive.indexWhere((r) => r.id == after) + 1;
    }
    final page = alive.skip(start).take(limit.clamp(1, 50)).toList();
    final more = start + page.length < alive.length;
    // Like list_salon_clients: no zone (the app reads it from the agenda).
    return {
      'items': [
        for (final record in page)
          {
            'client_id': record.id,
            'name': record.name,
            'whatsapp_e164': record.phone,
            'has_app': record.hasApp,
            'last_visit_at': record.lastVisitAt?.toIso8601String(),
            'possible_duplicate': _pairOf(record) != null,
          },
      ],
      'next_cursor': more && page.isNotEmpty
          ? {
              'last_visit_at': page.last.lastVisitAt?.toIso8601String(),
              'client_id': page.last.id,
            }
          : null,
    };
  }

  @override
  Future<Object?> getSalonClient(String clientId, {String? before}) async {
    _seed();
    final record = _records[clientId];
    if (record == null) throw _notFound;
    if (record.mergedInto case final String into) {
      return {'merged_into_client_id': into};
    }
    if (record.erased) throw _refusal('client_unavailable');
    final pair = _pairOf(record);
    final merge = record.merge;
    return {
      'client': {
        'id': record.id,
        'establishment_id': DemoIds.belaFlor,
        'timezone': _zone,
        'name': record.name,
        'whatsapp_e164': record.phone,
        'has_app': record.hasApp,
        'account_deleted': false,
        'since': record.since.toIso8601String(),
      },
      'stats': {
        'completed': record.completed,
        'no_show': record.noShow,
        'cancelled_by_client': 0,
        'cancelled_by_establishment': 0,
        'last_visit_at': record.lastVisitAt?.toIso8601String(),
      },
      'note': record.note?.toJson(),
      'appointments': [
        if (record.lastVisitAt case final DateTime last)
          {
            'appointment_id': '${record.id}-last',
            'starts_at': last.toIso8601String(),
            'status': 'completed',
            'display_status': 'completed',
            'services': ['Escova'],
            'staff_display_names': ['Ana Paula'],
            'source': record.hasApp ? 'app' : 'establishment',
            'fit_in': false,
          },
      ],
      'next_before': null,
      'merge': {
        'state': merge?.state ?? (pair == null ? 'none' : 'suggested'),
        'other_client_id': pair?.id,
        'other_name': pair?.name,
        'expires_at': merge?.expiresAt?.toIso8601String(),
        'next_request_at': null,
      },
      'actions': {
        'can_book': true,
        'can_edit_contact': !record.hasApp,
        'can_edit_note': true,
        'can_request_merge':
            pair != null && !record.hasApp && merge?.state != 'pending',
        'can_erase': !record.hasApp,
        'upcoming_count': 0,
      },
    };
  }

  _Record? _withPhone(String phone, {String? except}) {
    for (final record in _records.values) {
      if (record.id != except &&
          !record.erased &&
          record.mergedInto == null &&
          record.phone == phone) {
        return record;
      }
    }
    return null;
  }

  static void _checkContact(String fullName, String phoneE164) {
    final name = fullName.trim();
    if (name.isEmpty || name.length > 80) throw _refusal('invalid_client_name');
    if (!RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(phoneE164)) {
      throw _refusal('invalid_phone');
    }
  }

  static Map<String, Object?> _client(_Record record) => {
    'id': record.id,
    'name': record.name,
    'whatsapp_e164': record.phone,
    'has_app': record.hasApp,
  };

  @override
  Future<Object?> createSalonClient({
    required String establishmentId,
    required String fullName,
    required String phoneE164,
  }) async {
    _seed();
    _checkSalon(establishmentId);
    _checkContact(fullName, phoneE164);
    if (_withPhone(phoneE164) case final _Record existing) {
      return {'client': _client(existing), 'existing': true};
    }
    final id = _id();
    final record = _Record(
      id: id,
      name: fullName.trim(),
      phone: phoneE164,
      hasApp: false,
      since: _now,
    );
    _records[id] = record;
    return {'client': _client(record), 'existing': false};
  }

  @override
  Future<Object?> updateSalonClient({
    required String clientId,
    required String fullName,
    required String phoneE164,
  }) async {
    final record = _alive(clientId);
    if (record.hasApp) throw _refusal('client_has_account');
    _checkContact(fullName, phoneE164);
    if (_withPhone(phoneE164, except: clientId) case final _Record other) {
      throw _refusal('phone_in_use', {
        'client_id': other.id,
        'name': other.name,
      });
    }
    record
      ..name = fullName.trim()
      ..phone = phoneE164;
    return {'client': _client(record)};
  }

  @override
  Future<Object?> saveClientNote({
    required String clientId,
    required String body,
    required String? expectedUpdatedAt,
  }) async {
    final record = _alive(clientId);
    if (body.length > 500) throw _refusal('note_too_long', 500);
    final current = record.note?.updatedAt;
    final expected = expectedUpdatedAt == null
        ? null
        : DateTime.tryParse(expectedUpdatedAt)?.toUtc();
    if (current != expected) {
      throw _refusal('note_changed', record.note?.toJson());
    }
    record.note = body.isEmpty
        ? null
        : _Note(body: body, updatedAt: _now, updatedByName: 'Ana Paula');
    return {'note': record.note?.toJson()};
  }

  @override
  Future<Object?> eraseSalonClient(String clientId) async {
    final record = _alive(clientId);
    if (record.hasApp) throw _refusal('client_has_account');
    record.erased = true;
    return {'cancelled_appointments': 0};
  }

  @override
  Future<Object?> requestClientMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  }) async {
    final unlinked = _alive(unlinkedClientId);
    final linked = _alive(linkedClientId);
    if (_pairOf(unlinked)?.id != linked.id || unlinked.hasApp) {
      throw _refusal('merge_not_suggested');
    }
    final merge = unlinked.merge;
    if (merge != null &&
        merge.state == 'pending' &&
        merge.expiresAt!.isAfter(_now)) {
      throw _refusal('merge_request_open', {
        'expires_at': merge.expiresAt!.toIso8601String(),
      });
    }
    final expiresAt = _now.add(const Duration(days: 7));
    unlinked.merge = _Merge(state: 'pending', expiresAt: expiresAt);
    return {
      'merge': {'state': 'pending', 'expires_at': expiresAt.toIso8601String()},
    };
  }
}

class _Note {
  const _Note({
    required this.body,
    required this.updatedAt,
    required this.updatedByName,
  });

  final String body;
  final DateTime updatedAt;
  final String updatedByName;

  Map<String, Object?> toJson() => {
    'body': body,
    'updated_at': updatedAt.toIso8601String(),
    'updated_by_name': updatedByName,
  };
}

class _Merge {
  const _Merge({required this.state, this.expiresAt});

  final String state;
  final DateTime? expiresAt;
}

class _Record {
  _Record({
    required this.id,
    required this.name,
    required this.phone,
    required this.hasApp,
    required this.since,
    this.lastVisitAt,
    this.completed = 0,
    this.noShow = 0,
    this.note,
  });

  final String id;
  String name;
  String phone;
  final bool hasApp;
  final DateTime since;
  final DateTime? lastVisitAt;
  final int completed;
  final int noShow;
  _Note? note;
  _Merge? merge;
  String? mergedInto;
  bool erased = false;
}
