import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/clients/data/mappers/clients_mapper.dart';
import 'package:horelia_negocios/features/clients/data/models/clients_dto.dart';
import 'package:horelia_negocios/features/clients/data/repositories/supabase_clients_repository.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/rpc_fixture.dart';

/// The sample answer [name], or the refusal it describes thrown as
/// Postgres would.
Object? _answer(String name) {
  final json = rpcFixture(name);
  if (name.contains('.refusal.')) {
    final map = JsonReader.map(json);
    final detail = map['detail'];
    throw PostgrestException(
      message: map['message']! as String,
      code: map['code'] as String?,
      details: detail == null ? null : jsonEncode(detail),
    );
  }
  return json;
}

class _Service implements ClientsService {
  _Service(this.fixture);

  String fixture;
  final List<Map<String, Object?>> calls = [];

  Future<Object?> _call(String name, Map<String, Object?> params) async {
    calls.add({'fn': name, ...params});
    return _answer(fixture);
  }

  @override
  Future<Object?> listSalonClients({
    required String establishmentId,
    String? query,
    Map<String, Object?>? cursor,
    int limit = 30,
  }) => _call('list', {'query': query, 'cursor': cursor, 'limit': limit});

  @override
  Future<Object?> getSalonClient(String clientId, {String? before}) =>
      _call('get', {'id': clientId, 'before': before});

  @override
  Future<Object?> createSalonClient({
    required String establishmentId,
    required String fullName,
    required String phoneE164,
  }) => _call('create', {'name': fullName, 'phone': phoneE164});

  @override
  Future<Object?> updateSalonClient({
    required String clientId,
    required String fullName,
    required String phoneE164,
  }) => _call('update', {'name': fullName, 'phone': phoneE164});

  @override
  Future<Object?> saveClientNote({
    required String clientId,
    required String body,
    required String? expectedUpdatedAt,
  }) => _call('note', {'body': body, 'expected': expectedUpdatedAt});

  @override
  Future<Object?> eraseSalonClient(String clientId) =>
      _call('erase', {'id': clientId});

  @override
  Future<Object?> requestClientMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  }) => _call('merge', {'a': unlinkedClientId, 'b': linkedClientId});
}

T _value<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late _Service service;
  late SupabaseClientsRepository repository;

  setUp(() {
    service = _Service('list_salon_clients');
    repository = SupabaseClientsRepository(service);
  });

  group('list', () {
    test('reads the page and the cursor', () async {
      final json = JsonReader.map(rpcFixture('list_salon_clients'));
      final raw = JsonReader.list(json['items']).map(JsonReader.map).toList();
      final next = JsonReader.map(json['next_cursor']);
      final page = _value(await repository.list('e1', query: 'ci'));
      expect(raw, isNotEmpty);
      expect(page.items, hasLength(raw.length));
      for (final (index, client) in page.items.indexed) {
        final map = raw[index];
        expect(client.id, map['client_id']);
        expect(client.name, map['name']);
        expect(client.whatsappE164, map['whatsapp_e164']);
        expect(client.hasApp, map['has_app']);
        expect(client.possibleDuplicate, map['possible_duplicate']);
        expect(
          client.lastVisitAt,
          map['last_visit_at'] == null
              ? isNull
              : DateTime.parse(map['last_visit_at']! as String),
        );
      }
      expect(page.next?.clientId, next['client_id']);
      expect(page.next?.name, next['name']);
      expect(page.isLast, isFalse);
      expect(service.calls.single['query'], 'ci');
    });

    test('a client who never came and the last page', () async {
      final json = JsonReader.map(rpcFixture('list_salon_clients'));
      final first = JsonReader.map(JsonReader.list(json['items']).first);
      final page = ClientsMapper.page(
        ClientsPageDto.fromJson({
          'items': [
            {...first, 'last_visit_at': null, 'possible_duplicate': true},
          ],
          'next_cursor': null,
        }),
      );
      expect(page.items.single.lastVisitAt, isNull);
      expect(page.items.single.possibleDuplicate, isTrue);
      expect(page.isLast, isTrue);
    });

    test('sends the cursor back as the function takes it', () async {
      await repository.list(
        'e1',
        cursor: ClientsCursor(
          clientId: 'c9',
          lastVisitAt: DateTime.utc(2026, 11, 20, 17),
          name: 'livia souza',
        ),
      );
      expect(service.calls.single['cursor'], {
        'last_visit_at': '2026-11-20T17:00:00.000Z',
        'client_id': 'c9',
        'name': 'livia souza',
      });
    });
  });

  group('record', () {
    test('reads the whole record of the owner', () async {
      service.fixture = 'get_salon_client';
      final json = JsonReader.map(rpcFixture('get_salon_client'));
      final client = JsonReader.map(json['client']);
      final stats = JsonReader.map(json['stats']);
      final note = JsonReader.map(json['note']);
      final merge = JsonReader.map(json['merge']);
      final actions = JsonReader.map(json['actions']);
      final appointments = JsonReader.list(json['appointments'])
          .map(JsonReader.map)
          .toList();
      final read = _value(await repository.record('c1'));
      final record = (read as ClientRecordFound).record;
      expect(record.name, client['name']);
      expect(record.hasApp, client['has_app']);
      expect(record.whatsappE164, client['whatsapp_e164']);
      expect(record.since, DateTime.parse(client['since']! as String));
      expect(record.stats.completed, stats['completed']);
      expect(record.stats.noShow, stats['no_show']);
      expect(record.note?.body, note['body']);
      expect(record.note?.updatedByName, note['updated_by_name']);
      expect(appointments, isNotEmpty);
      expect(record.appointments, hasLength(appointments.length));
      for (final (index, appointment) in record.appointments.indexed) {
        final map = appointments[index];
        expect(appointment.fitIn, map['fit_in']);
        expect(appointment.services, map['services']);
        expect(appointment.source, SalonAgendaMapper.sourceOf(map['source']));
        expect(appointment.status, SalonAgendaMapper.statusOf(map['status']));
      }
      expect(record.appointments.map((a) => a.fitIn), contains(isTrue));
      expect(record.merge?.status, ClientMergeStatus.none);
      expect(merge['state'], 'none');
      expect(record.actions.canErase, actions['can_erase']);
      expect(record.actions.upcomingCount, actions['upcoming_count']);
      expect(record.nextBefore, json['next_before']);
    });

    test('a suggested pair, as the merge reads it', () {
      final merge = ClientsMapper.merge(
        MergeDto.fromJson({
          'state': 'suggested',
          'other_client_id': 'c3',
          'other_name': 'Aparecida Lima',
          'expires_at': null,
          'next_request_at': null,
        }),
      );
      expect(merge.status, ClientMergeStatus.suggested);
      expect(merge.otherName, 'Aparecida Lima');
    });

    test('the professional has no merge and no owner actions', () async {
      service.fixture = 'get_salon_client.professional';
      final record =
          (_value(await repository.record('c1')) as ClientRecordFound).record;
      expect(record.merge, isNull);
      expect(record.actions.canEditContact, isFalse);
      expect(record.actions.canErase, isFalse);
      expect(record.actions.canEditNote, isTrue);
    });

    test('a deleted account has no name and no contact', () async {
      service.fixture = 'get_salon_client.account_deleted';
      final record =
          (_value(await repository.record('c4')) as ClientRecordFound).record;
      expect(record.accountDeleted, isTrue);
      expect(record.name, isNull);
      expect(record.whatsappE164, isNull);
      expect(record.note, isNull);
      expect(record.merge?.status, ClientMergeStatus.none);
    });

    test('a merged record says where it went', () async {
      service.fixture = 'get_salon_client.merged';
      final read = _value(await repository.record('c2'));
      expect(
        (read as ClientRecordMerged).clientId,
        JsonReader.map(
          rpcFixture('get_salon_client.merged'),
        )['merged_into_client_id'],
      );
    });

    test('an erased record is refused', () async {
      service.fixture = 'get_salon_client.refusal.client_unavailable';
      expect(
        await repository.record('c2'),
        const Failure<ClientRecordRead>(
          ConflictFailure(code: ConflictCodes.clientUnavailable),
        ),
      );
    });

    test('an answer without the record reads as not found', () async {
      service.fixture = 'erase_salon_client';
      expect(
        await repository.record('c2'),
        const Failure<ClientRecordRead>(NotFoundFailure()),
      );
    });

    test('the next page is asked from the date given', () async {
      service.fixture = 'get_salon_client';
      await repository.record('c1', before: DateTime.utc(2026, 8));
      expect(service.calls.single['before'], '2026-08-01T00:00:00.000Z');
    });
  });

  group('create', () {
    test('a new record', () async {
      service.fixture = 'create_salon_client';
      final choice = _value(
        await repository.create(
          'e1',
          fullName: 'Ana Paula Rocha',
          phoneE164: '+351912345678',
        ),
      );
      expect(choice.existing, isFalse);
      expect(choice.contact.whatsappE164, '+351912345678');
    });

    test('the record that had the phone', () async {
      service.fixture = 'create_salon_client.existing';
      final choice = _value(
        await repository.create(
          'e1',
          fullName: 'Cida',
          phoneE164: '+5543988887777',
        ),
      );
      expect(choice.existing, isTrue);
      expect(choice.contact.name, 'Dona Cida');
    });

    test('a bad name is refused with its code', () async {
      service.fixture = 'create_salon_client.refusal.invalid_client_name';
      expect(
        await repository.create('e1', fullName: '', phoneE164: '+1'),
        const Failure<ClientChoice>(
          ConflictFailure(code: ConflictCodes.invalidClientName),
        ),
      );
    });
  });

  group('update the contact', () {
    test('corrected', () async {
      service.fixture = 'update_salon_client';
      final outcome = _value(
        await repository.updateContact(
          'c2',
          fullName: 'Dona Cida',
          phoneE164: '+5543988887777',
        ),
      );
      expect((outcome as ContactUpdated).contact.id, isNotEmpty);
    });

    test('the phone is in another record: which one', () async {
      service.fixture = 'update_salon_client.refusal.phone_in_use';
      final outcome = _value(
        await repository.updateContact(
          'c2',
          fullName: 'Dona Cida',
          phoneE164: '+5543999990000',
        ),
      );
      expect(outcome, isA<ContactPhoneInUse>());
      expect((outcome as ContactPhoneInUse).clientId, isNotEmpty);
    });

    test('a record with an account is refused', () async {
      service.fixture = 'update_salon_client.refusal.client_has_account';
      final result = await repository.updateContact(
        'c1',
        fullName: 'Lívia',
        phoneE164: '+5543999990000',
      );
      expect(
        result,
        const Failure<ContactUpdateOutcome>(
          ConflictFailure(code: ConflictCodes.clientHasAccount),
        ),
      );
    });
  });

  group('save the note', () {
    test('saved, with who and when', () async {
      service.fixture = 'save_client_note';
      final outcome = _value(
        await repository.saveNote(
          'c2',
          body: 'Prefere esmalte claro. Chega 10 minutos antes.',
          expected: DateTime.utc(2026, 11, 12, 14, 5),
        ),
      );
      final raw = JsonReader.map(
        JsonReader.map(rpcFixture('save_client_note'))['note'],
      );
      final note = (outcome as NoteSaved).note!;
      expect(note.body, raw['body']);
      expect(note.updatedByName, raw['updated_by_name']);
      expect(note.updatedAt, DateTime.parse(raw['updated_at']! as String));
      expect(service.calls.single['expected'], '2026-11-12T14:05:00.000Z');
    });

    test('changed meanwhile: the current note, not a failure', () async {
      service.fixture = 'save_client_note.refusal.note_changed';
      final outcome = _value(
        await repository.saveNote('c2', body: 'meu', expected: null),
      );
      final raw = JsonReader.map(
        JsonReader.map(
          rpcFixture('save_client_note.refusal.note_changed'),
        )['detail'],
      );
      final current = (outcome as NoteChanged).current!;
      expect(current.updatedByName, raw['updated_by_name']);
      expect(current.body, raw['body']);
    });

    test('too long is refused', () async {
      service.fixture = 'save_client_note.refusal.note_too_long';
      final result = await repository.saveNote('c2', body: 'x', expected: null);
      expect(
        result,
        const Failure<NoteSaveOutcome>(
          ConflictFailure(code: ConflictCodes.noteTooLong),
        ),
      );
    });
  });

  test('erase gives the number of appointments cancelled', () async {
    service.fixture = 'erase_salon_client';
    expect(
      await repository.erase('c2'),
      Success(
        JsonReader.map(
              rpcFixture('erase_salon_client'),
            )['cancelled_appointments']!
            as int,
      ),
    );
  });

  group('request the merge', () {
    test('pending until a date', () async {
      service.fixture = 'request_client_merge';
      final merge = _value(
        await repository.requestMerge(
          unlinkedClientId: 'c2',
          linkedClientId: 'c3',
        ),
      );
      expect(merge.status, ClientMergeStatus.pending);
      expect(merge.expiresAt, isNotNull);
    });

    test('already open: the failure keeps until when', () async {
      service.fixture = 'request_client_merge.refusal.merge_request_open';
      final failure =
          (await repository.requestMerge(
                unlinkedClientId: 'c2',
                linkedClientId: 'c3',
              ) as Failure).failure
              as ConflictFailure;
      expect(failure.code, ConflictCodes.mergeRequestOpen);
      expect(DateTime.tryParse(failure.detail ?? ''), isNotNull);
    });

    test('too soon: the failure keeps from when', () async {
      service.fixture = 'request_client_merge.refusal.merge_request_too_soon';
      final failure =
          (await repository.requestMerge(
                unlinkedClientId: 'c2',
                linkedClientId: 'c3',
              ) as Failure).failure
              as ConflictFailure;
      expect(failure.code, ConflictCodes.mergeRequestTooSoon);
      expect(DateTime.tryParse(failure.detail ?? ''), isNotNull);
    });

    test('not the suggested pair', () async {
      service.fixture = 'request_client_merge.refusal.merge_not_suggested';
      final failure =
          (await repository.requestMerge(
                unlinkedClientId: 'c2',
                linkedClientId: 'c9',
              ) as Failure).failure
              as ConflictFailure;
      expect(failure.code, ConflictCodes.mergeNotSuggested);
      expect(failure.detail, isNull);
    });
  });

  test('refusalDetail reads text, objects and nothing', () {
    expect(refusalDetail('x'), isNull);
    expect(
      refusalDetail(const PostgrestException(message: 'm', details: '{"a":1}')),
      {'a': 1},
    );
    expect(
      refusalDetail(const PostgrestException(message: 'm', details: 'nope')),
      isNull,
    );
    expect(
      refusalDetail(const PostgrestException(message: 'm', details: {'a': 2})),
      {'a': 2},
    );
  });
}
