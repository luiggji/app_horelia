// The contract between the database and the app of the client for spec 008
// (T098): the label "Marcado pelo salão" on her appointments, the request to
// join her history and its answer, and the three new notices. Each answer
// in supabase/tests/fixtures/rpc that the database generates goes through
// the real services, repositories and mappers, as Supabase hands it over:
// an answer as the value, a refusal as the PostgrestException PostgREST
// raises (the detail as the text of the DETAIL).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/salon_merge/data/repositories/supabase_merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/data/services/merge_request_service.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _fixtures = '../../supabase/tests/fixtures/rpc';

Object? _fixture(String name) {
  final file = File('$_fixtures/$name.json');
  expect(file.existsSync(), isTrue, reason: 'missing fixture $name.json');
  return jsonDecode(file.readAsStringSync());
}

Map<String, dynamic> _map(Object? value) =>
    Map<String, dynamic>.from(value! as Map);

void _expectKeys(Map<String, dynamic> map, List<String> keys, String where) {
  for (final key in keys) {
    expect(map.containsKey(key), isTrue, reason: '$where has no "$key"');
  }
}

/// The answer [name] as the Supabase client hands it over.
Object? _answer(String name) {
  final json = _fixture(name);
  if (!name.contains('.refusal.')) return json;
  final map = _map(json);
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

void main() {
  group('Marcado pelo salão', () {
    test('list_my_appointments.booked_by_establishment', () {
      final json = _map(
        _fixture('list_my_appointments.booked_by_establishment'),
      );
      final raw = (json['appointments']! as List).map(_map).toList();
      final upcoming = AppointmentMapper.toUpcoming(
        MyAppointmentsDto.read(json),
        mediaUrl: (path) => 'https://media.test/$path',
      );
      expect(raw, isNotEmpty);
      expect(upcoming.appointments, hasLength(raw.length));
      for (final item in raw) {
        _expectKeys(item, ['id', 'booked_by_establishment'], 'appointment');
        final appointment = upcoming.appointments.singleWhere(
          (a) => a.id == item['id'],
        );
        expect(
          appointment.bookedByEstablishment,
          item['booked_by_establishment'],
          reason: '${item['id']}',
        );
      }
      expect(
        upcoming.appointments.map((a) => a.bookedByEstablishment),
        containsAll([true, false]),
      );
    });
  });

  group('the request to join her history', () {
    late String name;
    late SupabaseMergeRequestRepository repository;
    const id = '856c1a12-d457-4d20-aabb-8de10e788049';

    setUp(() {
      repository = SupabaseMergeRequestRepository(
        MergeRequestService(
          (function, params) async => _answer(name),
          accountId: () => 'account',
        ),
      );
    });

    test('get_merge_request reads in the zone of the salon', () async {
      name = 'get_merge_request';
      final json = _map(_fixture(name));
      _expectKeys(json, [
        'id',
        'state',
        'timezone',
        'expires_at',
        'answered_at',
        'completed_count',
        'upcoming_count',
        'establishment',
      ], name);
      final establishment = _map(json['establishment']);
      _expectKeys(establishment, [
        'id',
        'name',
        'logo_path',
        'city',
        'district',
        'address_line',
        'initials',
        'accent_color',
      ], '$name.establishment');
      final result = await repository.get(id);
      final request = (result as Success<MergeRequest>).value;
      expect(request.id, json['id']);
      expect(request.status, MergeRequestStatus.pending);
      expect(request.establishmentId, establishment['id']);
      expect(request.establishmentName, establishment['name']);
      expect(request.completedCount, json['completed_count']);
      expect(request.upcomingCount, json['upcoming_count']);
      expect(request.addressLine, establishment['address_line']);
      expect(request.initials, establishment['initials']);
      final hex = (establishment['accent_color']! as String).substring(1);
      expect(request.accentColor, 0xFF000000 | int.parse(hex, radix: 16));
      expect(request.expiresAt.zone.name, json['timezone']);
      expect(
        request.expiresAt.utc,
        DateTime.parse(json['expires_at']! as String),
      );
    });

    test('answer_merge_request: accepted, with the times moved', () async {
      name = 'answer_merge_request';
      final json = _map(_fixture(name));
      final result = await repository.answer(id, accept: true);
      final answer = (result as Success<MergeAnswer>).value;
      expect(answer.status, MergeRequestStatus.accepted);
      expect(answer.movedAppointments, json['moved_appointments']);
    });

    test('answered on another phone: the state it was given', () async {
      name = 'answer_merge_request.refusal.merge_request_answered';
      final detail = _map(_fixture(name))['detail'];
      final result = await repository.answer(id, accept: true);
      final failure = (result as Failure<MergeAnswer>).failure;
      expect(failure, isA<ConflictFailure>());
      failure as ConflictFailure;
      expect(failure.code, ConflictCodes.mergeRequestAnswered);
      expect((failure.cause! as AnsweredMergeRequest).status.name, detail);
    });

    test('expired: the refusal with its code', () async {
      name = 'answer_merge_request.refusal.merge_request_expired';
      final result = await repository.answer(id, accept: true);
      expect(
        (result as Failure<MergeAnswer>).failure,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          ConflictCodes.mergeRequestExpired,
        ),
      );
    });
  });

  group('the notices of spec 008 in her list', () {
    // The seed has none of the three in the generated list: each is the
    // generated item with the kind and the ids of contracts/rpc-cliente.md.
    test('the three kinds read, each with its way to open', () {
      final generated = _map(
        (_fixture('list_my_notifications')! as List).first,
      );
      final items = NotificationMapper.toItems(
        NotificationDto.readList([
          {
            ...generated,
            'kind': 'appointment_booked_by_establishment',
            'appointment_id': 'a1',
          },
          {
            ...generated,
            'kind': 'appointment_rescheduled_by_establishment',
            'appointment_id': 'a1',
          },
          {
            ...generated,
            'kind': 'client_merge_request',
            'appointment_id': null,
            'payload': {'merge_request_id': 'm1'},
          },
        ]),
      );
      expect(items.map((item) => item.kind), [
        NotificationKind.appointmentBookedByEstablishment,
        NotificationKind.appointmentRescheduledByEstablishment,
        NotificationKind.clientMergeRequest,
      ]);
      expect(items[0].appointmentId, 'a1');
      expect(items[1].appointmentId, 'a1');
      expect(items[2].mergeRequestId, 'm1');
    });
  });
}
