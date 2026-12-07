// The contract between the database and this app for spec 008 (T082): the
// client records, the booking, the fit-in and the rescheduling by the salon
// and the merge request. Each answer in supabase/tests/fixtures/rpc that the
// database generates for those functions (generate.sh) goes through the real
// repository, as Supabase would hand it over: an answer as the value, a
// refusal as the PostgrestException PostgREST raises. The test fails when a
// key the app needs is missing or an answer has a shape it does not know.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/clients/data/repositories/supabase_clients_repository.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/salon_booking/data/repositories/supabase_salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/salon_booking_service.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) {
  final file = File('$_fixtures/$name.json');
  expect(file.existsSync(), isTrue, reason: 'missing fixture $name.json');
  return jsonDecode(file.readAsStringSync());
}

void _expectKeys(Map<String, dynamic> map, List<String> keys, String where) {
  for (final key in keys) {
    expect(map.containsKey(key), isTrue, reason: '$where has no "$key"');
  }
}

/// The answer [name] as the Supabase client hands it over. A refusal is
/// thrown as PostgREST raises it: the message is the code, and the detail
/// is the text of the DETAIL of the database (JSON when it is an object or
/// a list, the bare word otherwise).
Object? _answer(String name) {
  final json = _fixture(name);
  if (!name.contains('.refusal.')) return json;
  final map = JsonReader.map(json);
  final detail = map['detail'];
  throw PostgrestException(
    message: map['message']! as String,
    code: map['code'] as String?,
    details: switch (detail) {
      null => null,
      final String text => text,
      _ => jsonEncode(detail),
    },
  );
}

/// Every function of the two services answers the fixture [name].
class _Answers implements ClientsService, SalonBookingService {
  String name = '';

  @override
  dynamic noSuchMethod(Invocation invocation) async => _answer(name);
}

class _Services extends Mock implements SalonServicesRepository;

class _Establishments extends Mock implements EstablishmentsRepository;

/// The keys of spec 008 in the detail of an appointment.
void _expectDetail(Map<String, dynamic> json, String where) {
  _expectKeys(json, ['appointment', 'items', 'history', 'actions'], where);
  _expectKeys(JsonReader.map(json['appointment']), [
    'id',
    'client_id',
    'source',
    'fit_in',
    'booked_by_name',
    'staff_note',
    'client',
  ], '$where.appointment');
  _expectKeys(JsonReader.map(JsonReader.map(json['appointment'])['client']), [
    'name',
    'whatsapp_e164',
    'has_app',
  ], '$where.appointment.client');
  _expectKeys(JsonReader.map(json['actions']), [
    'can_reschedule',
    'can_open_record',
  ], '$where.actions');
  for (final item in JsonReader.list(json['items'])) {
    _expectKeys(JsonReader.map(item), ['id', 'service_id'], '$where.item');
  }
}

T _value<T>(Result<T> result) {
  expect(result, isA<Success<T>>(), reason: '$result');
  return (result as Success<T>).value;
}

ConflictFailure _refusal<T>(Result<T> result) {
  expect(result, isA<Failure<T>>(), reason: '$result');
  final failure = (result as Failure<T>).failure;
  expect(failure, isA<ConflictFailure>(), reason: '$failure');
  return failure as ConflictFailure;
}

void main() {
  late _Answers answers;
  late SupabaseClientsRepository clients;
  late SupabaseSalonBookingRepository booking;

  setUp(() {
    answers = _Answers();
    clients = SupabaseClientsRepository(answers);
    booking = SupabaseSalonBookingRepository(
      service: answers,
      services: _Services(),
      establishments: _Establishments(),
    );
  });

  group('the client records', () {
    test('list_salon_clients reads every client and the cursor', () async {
      final json = JsonReader.map(_fixture('list_salon_clients'));
      answers.name = 'list_salon_clients';
      final page = _value(await clients.list('e1'));
      final raw = JsonReader.list(json['items']);
      expect(raw, isNotEmpty);
      expect(page.items, hasLength(raw.length));
      for (final item in raw) {
        _expectKeys(JsonReader.map(item), [
          'client_id',
          'name',
          'whatsapp_e164',
          'has_app',
          'last_visit_at',
          'possible_duplicate',
        ], 'item');
      }
      final next = JsonReader.map(json['next_cursor']);
      _expectKeys(next, ['client_id', 'last_visit_at', 'name'], 'cursor');
      expect(page.next?.clientId, next['client_id']);
      expect(page.next?.name, next['name']);
    });

    for (final name in [
      'get_salon_client',
      'get_salon_client.professional',
      'get_salon_client.account_deleted',
    ]) {
      test('$name reads the record, its visits and its actions', () async {
        final json = JsonReader.map(_fixture(name));
        _expectKeys(json, [
          'client',
          'stats',
          'note',
          'merge',
          'actions',
          'appointments',
          'next_before',
        ], name);
        _expectKeys(JsonReader.map(json['client']), [
          'id',
          'establishment_id',
          'timezone',
          'name',
          'whatsapp_e164',
          'has_app',
          'account_deleted',
          'since',
        ], '$name.client');
        _expectKeys(JsonReader.map(json['stats']), [
          'completed',
          'no_show',
          'cancelled_by_client',
          'cancelled_by_establishment',
          'last_visit_at',
        ], '$name.stats');
        _expectKeys(JsonReader.map(json['actions']), [
          'can_book',
          'can_edit_contact',
          'can_edit_note',
          'can_erase',
          'can_request_merge',
          'upcoming_count',
        ], '$name.actions');
        answers.name = name;
        final read = _value(await clients.record('c1'));
        final record = (read as ClientRecordFound).record;
        final visits = JsonReader.list(json['appointments']);
        expect(record.appointments, hasLength(visits.length));
        for (final visit in visits) {
          _expectKeys(JsonReader.map(visit), [
            'appointment_id',
            'starts_at',
            'status',
            'display_status',
            'source',
            'fit_in',
            'services',
            'staff_display_names',
          ], '$name.appointment');
        }
        expect(
          record.accountDeleted,
          JsonReader.map(json['client'])['account_deleted'],
        );
        if (json['merge'] case final Map<String, dynamic> merge) {
          _expectKeys(merge, [
            'state',
            'other_client_id',
            'other_name',
            'expires_at',
            'next_request_at',
          ], '$name.merge');
        } else {
          expect(record.merge, isNull);
        }
      });
    }

    test('get_salon_client.merged says where the record went', () async {
      answers.name = 'get_salon_client.merged';
      final read = _value(await clients.record('c1'));
      expect(
        (read as ClientRecordMerged).clientId,
        JsonReader.map(
          _fixture('get_salon_client.merged'),
        )['merged_into_client_id'],
      );
    });

    for (final name in [
      'create_salon_client',
      'create_salon_client.existing',
    ]) {
      test('$name gives the record chosen', () async {
        final json = JsonReader.map(_fixture(name));
        _expectKeys(json, ['client', 'existing'], name);
        answers.name = name;
        final choice = _value(
          await clients.create('e1', fullName: 'x', phoneE164: '+1'),
        );
        expect(choice.contact.id, JsonReader.map(json['client'])['id']);
        expect(choice.existing, json['existing']);
      });
    }

    test('update_salon_client gives the corrected contact', () async {
      answers.name = 'update_salon_client';
      final outcome = _value(
        await clients.updateContact('c1', fullName: 'x', phoneE164: '+1'),
      );
      expect(
        (outcome as ContactUpdated).contact.id,
        JsonReader.map(
          JsonReader.map(_fixture('update_salon_client'))['client'],
        )['id'],
      );
    });

    test('update_salon_client.refusal.phone_in_use names the record', () async {
      answers.name = 'update_salon_client.refusal.phone_in_use';
      final outcome = _value(
        await clients.updateContact('c1', fullName: 'x', phoneE164: '+1'),
      );
      expect((outcome as ContactPhoneInUse).clientId, isNotEmpty);
    });

    test('save_client_note and the note changed meanwhile', () async {
      answers.name = 'save_client_note';
      final saved = _value(
        await clients.saveNote('c1', body: 'x', expected: null),
      );
      expect((saved as NoteSaved).note, isNotNull);
      answers.name = 'save_client_note.refusal.note_changed';
      final changed = _value(
        await clients.saveNote('c1', body: 'x', expected: null),
      );
      expect((changed as NoteChanged).current, isNotNull);
    });

    test('erase_salon_client counts the times cancelled', () async {
      answers.name = 'erase_salon_client';
      expect(
        _value(await clients.erase('c1')),
        JsonReader.map(
          _fixture('erase_salon_client'),
        )['cancelled_appointments'],
      );
    });

    test('request_client_merge is pending until a date', () async {
      answers.name = 'request_client_merge';
      final merge = _value(
        await clients.requestMerge(
          unlinkedClientId: 'c1',
          linkedClientId: 'c2',
        ),
      );
      expect(merge.status, ClientMergeStatus.pending);
      expect(merge.expiresAt, isNotNull);
      answers.name = 'request_client_merge.refusal.merge_request_open';
      final open = _refusal(
        await clients.requestMerge(
          unlinkedClientId: 'c1',
          linkedClientId: 'c2',
        ),
      );
      expect(open.code, ConflictCodes.mergeRequestOpen);
    });

    for (final (name, code) in [
      (
        'get_salon_client.refusal.client_unavailable',
        ConflictCodes.clientUnavailable,
      ),
      (
        'create_salon_client.refusal.invalid_client_name',
        ConflictCodes.invalidClientName,
      ),
      ('create_salon_client.refusal.invalid_phone', ConflictCodes.invalidPhone),
      (
        'update_salon_client.refusal.client_has_account',
        ConflictCodes.clientHasAccount,
      ),
      ('save_client_note.refusal.note_too_long', ConflictCodes.noteTooLong),
      (
        'request_client_merge.refusal.merge_not_suggested',
        ConflictCodes.mergeNotSuggested,
      ),
      (
        'request_client_merge.refusal.merge_request_too_soon',
        ConflictCodes.mergeRequestTooSoon,
      ),
    ]) {
      test('$name refuses with the code the app knows', () async {
        expect(JsonReader.map(_fixture(name))['message'], code);
        answers.name = name;
        final Result<Object?> result = switch (name.split('.').first) {
          'get_salon_client' => await clients.record('c1'),
          'create_salon_client' => await clients.create(
            'e1',
            fullName: 'x',
            phoneE164: '+1',
          ),
          'update_salon_client' => await clients.updateContact(
            'c1',
            fullName: 'x',
            phoneE164: '+1',
          ),
          'save_client_note' => await clients.saveNote(
            'c1',
            body: 'x',
            expected: null,
          ),
          _ => await clients.requestMerge(
            unlinkedClientId: 'c1',
            linkedClientId: 'c2',
          ),
        };
        expect(_refusal(result).code, code);
      });
    }
  });

  group('booking, fit-in and rescheduling by the salon', () {
    const line = BookingLine(
      service: BookableService(
        id: 's1',
        name: 'Corte feminino',
        category: 'Cabelo',
      ),
      staffMemberId: 'p1',
    );
    final free = BookingSubmission(
      establishmentId: 'e1',
      clientId: 'c1',
      lines: const [line],
      requestId: 'r1',
      startsAt: DateTime.utc(2026, 12, 8, 13),
    );
    const fitIn = BookingSubmission(
      establishmentId: 'e1',
      clientId: 'c1',
      lines: [line],
      requestId: 'r2',
      fitIn: FitInRequest(date: SalonDate(2026, 12, 5), time: FitInTime(8, 30)),
    );
    const moves = [RescheduleMove(itemId: 'i1', staffMemberId: 'p1')];
    final reschedule = RescheduleSubmission(
      appointmentId: 'a1',
      moves: moves,
      startsAt: DateTime.utc(2026, 12, 9, 17),
    );

    for (final name in [
      'get_salon_appointment',
      'get_salon_appointment.booked_by_establishment',
      'book_appointment_by_establishment',
      'fit_in_appointment',
      'reschedule_appointment_by_establishment',
      'cancel_appointment_by_establishment',
    ]) {
      test('$name has the keys of spec 008', () {
        final json = JsonReader.map(_fixture(name));
        _expectDetail(json, name);
        final detail = SalonAppointmentMapper.fromJson(json)!;
        final raw = JsonReader.map(json['appointment']);
        expect(detail.id, raw['id']);
        expect(detail.clientId, raw['client_id']);
        expect(detail.source, SalonAgendaMapper.sourceOf(raw['source']));
        expect(detail.fitIn, raw['fit_in']);
        expect(detail.bookedByName, raw['booked_by_name']);
        expect(detail.staffNote, raw['staff_note']);
        expect(detail.client.hasApp, JsonReader.map(raw['client'])['has_app']);
        // Every action of the history is one the app maps, but the change of
        // the reminder (shown as "other").
        for (final item in JsonReader.list(json['history'])) {
          final action = JsonReader.map(item)['action'];
          if (action == 'appointment.reminder_changed') continue;
          expect(
            SalonAppointmentMapper.fromJson({
              ...json,
              'history': [item],
            })!.history.single.action,
            isNot(HistoryAction.other),
            reason: 'unknown action $action',
          );
        }
      });
    }

    test('book_appointment_by_establishment answers the detail', () async {
      answers.name = 'book_appointment_by_establishment';
      final outcome = _value(await booking.submit(free));
      final appointment = (outcome as BookingDone).appointment;
      expect(appointment.source, BookingSource.establishment);
      expect(appointment.history.map((h) => h.action), [
        HistoryAction.bookedByEstablishment,
      ]);
    });

    test('fit_in_appointment answers a fit-in', () async {
      answers.name = 'fit_in_appointment';
      final outcome = _value(await booking.submit(fitIn));
      final appointment = (outcome as BookingDone).appointment;
      expect(appointment.fitIn, isTrue);
      expect(
        appointment.history.map((h) => h.action),
        contains(HistoryAction.fitIn),
      );
    });

    test('outside_hours asks for the confirmation, by name', () async {
      final detail = JsonReader.list(
        JsonReader.map(
          _fixture('fit_in_appointment.refusal.outside_hours'),
        )['detail'],
      );
      answers.name = 'fit_in_appointment.refusal.outside_hours';
      final outcome = _value(await booking.submit(fitIn));
      final staff = (outcome as BookingNeedsConfirmation).staff;
      expect(staff, hasLength(detail.length));
      expect(staff, isNotEmpty);
      for (final (index, item) in detail.indexed) {
        final map = JsonReader.map(item);
        _expectKeys(map, [
          'staff_member_id',
          'display_name',
          'reason',
        ], 'outside_hours');
        expect(staff[index].staffMemberId, map['staff_member_id']);
        expect(staff[index].name, map['display_name']);
      }
    });

    test('agenda_conflict brings what is in the way', () async {
      final detail = JsonReader.list(
        JsonReader.map(
          _fixture('fit_in_appointment.refusal.agenda_conflict'),
        )['detail'],
      );
      answers.name = 'fit_in_appointment.refusal.agenda_conflict';
      final outcome = _value(await booking.submit(fitIn));
      final items = (outcome as BookingConflict).items;
      expect(items, hasLength(detail.length));
      expect(items.first.clientName, isNotNull);
    });

    test('client_overlap keeps the start of her other time', () async {
      final detail = JsonReader.map(
        JsonReader.map(
          _fixture('fit_in_appointment.refusal.client_overlap'),
        )['detail'],
      );
      _expectKeys(detail, ['appointment_id', 'starts_at'], 'client_overlap');
      answers.name = 'fit_in_appointment.refusal.client_overlap';
      final failure = _refusal(await booking.submit(fitIn));
      expect(failure.code, ConflictCodes.clientOverlap);
      expect(
        failure.detail,
        DateTime.parse(detail['starts_at']! as String).toIso8601String(),
      );
    });

    for (final code in [
      'start_in_past',
      'invalid_local_time',
      'professional_required',
    ]) {
      test('fit_in_appointment.refusal.$code refuses with its code', () async {
        answers.name = 'fit_in_appointment.refusal.$code';
        expect(_refusal(await booking.submit(fitIn)).code, code);
      });
    }

    test('the free days and times of the booking and the reschedule', () async {
      for (final name in [
        'get_availability_month',
        'get_salon_reschedule_month',
      ]) {
        final json = JsonReader.map(_fixture(name));
        final days = JsonReader.list(json['days']).map(JsonReader.map);
        final first = SalonDate.tryParse(days.first['date']! as String)!;
        answers.name = name;
        final month = _value(
          name == 'get_availability_month'
              ? await booking.month(
                  'e1',
                  const [line],
                  year: first.year,
                  month: first.month,
                )
              : await booking.rescheduleMonth(
                  'a1',
                  moves,
                  year: first.year,
                  month: first.month,
                ),
        );
        for (final day in days) {
          expect(
            ['available', 'few', 'full', 'closed'],
            contains(day['level']),
            reason: '$name: unknown level of ${day['date']}',
          );
          final date = SalonDate.tryParse(day['date']! as String)!;
          if (date.month == first.month) {
            expect(month.levelOf(date.day).name, day['level'], reason: name);
          }
        }
      }
      for (final name in [
        'get_available_slots',
        'get_nearest_slots',
        'get_salon_reschedule_slots',
      ]) {
        final slots = JsonReader.list(JsonReader.map(_fixture(name))['slots']);
        answers.name = name;
        final read = _value(switch (name) {
          'get_available_slots' => await booking.slots('e1', const [
            line,
          ], const SalonDate(2026, 12, 8)),
          'get_nearest_slots' => await booking.nearest('e1', const [
            line,
          ], DateTime.utc(2026, 12, 8)),
          _ => await booking.rescheduleSlots(
            'a1',
            moves,
            const SalonDate(2026, 12, 8),
          ),
        });
        expect(read, hasLength(slots.length), reason: name);
      }
    });

    test('reschedule_appointment_by_establishment and its refusal', () async {
      answers.name = 'reschedule_appointment_by_establishment';
      final outcome = _value(await booking.reschedule(reschedule));
      expect(
        (outcome as BookingDone).appointment.history.map((h) => h.action),
        contains(HistoryAction.rescheduledByEstablishment),
      );
      const refusal =
          'reschedule_appointment_by_establishment.refusal.'
          'invalid_appointment_status';
      answers.name = refusal;
      final failure = _refusal(await booking.reschedule(reschedule));
      expect(failure.code, ConflictCodes.invalidAppointmentStatus);
      expect(failure.detail, JsonReader.map(_fixture(refusal))['detail']);
    });
  });

  test('the agenda of a time the salon booked has the keys of spec 008', () {
    final json = JsonReader.map(
      _fixture('get_salon_agenda.booked_by_establishment'),
    );
    final agenda = SalonAgendaMapper.fromJson(json);
    final raw = [
      for (final entry in JsonReader.list(json['entries']))
        if (JsonReader.map(entry)['type'] == 'appointment')
          JsonReader.map(entry),
    ];
    expect(raw, isNotEmpty);
    for (final entry in raw) {
      _expectKeys(entry, ['client_id', 'source', 'fit_in', 'item_id'], 'entry');
      _expectKeys(JsonReader.map(entry['client']), ['has_app'], 'client');
    }
    expect(
      agenda.appointments.map((a) => a.source),
      contains(BookingSource.establishment),
    );
  });
}
