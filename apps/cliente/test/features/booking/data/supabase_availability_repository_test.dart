import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_availability_repository.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/fake_agenda.dart';
import '../../../helpers/flow_d_fixtures.dart';
import '../../../helpers/flow_e_fixtures.dart';

void main() {
  late FakeAgenda agenda;
  late SupabaseAvailabilityRepository repository;

  setUp(() {
    agenda = FakeAgenda();
    repository = SupabaseAvailabilityRepository(agenda.service);
  });

  group('daysWithSlots', () {
    test('asks the month for the lines of the draft', () async {
      agenda.answer('get_availability_month', {
        'year': 2026,
        'month': 11,
        'today': '2026-11-11',
        'has_previous': false,
        'has_next': true,
        'days': [
          {'date': '2026-11-13', 'level': 'few'},
        ],
      });

      final result = await repository.daysWithSlots(
        fridayDraft,
        year: 2026,
        month: 11,
      );

      final month = result.valueOrNull!;
      expect(month.levelOf(november(13)), AvailabilityLevel.few);
      expect(month.today, november(11));
      final params = agenda.paramsOf('get_availability_month').single;
      expect(params['p_establishment_id'], fridayDraft.place.id);
      expect(params['p_year'], 2026);
      expect(params['p_month'], 11);
      expect((params['p_lines']! as List).length, 2);
    });

    test('a guest can ask too: nothing is checked in the app', () async {
      agenda
        ..accountId = null
        ..answer('get_availability_month', {
          'year': 2026,
          'month': 11,
          'today': '2026-11-11',
          'has_previous': false,
          'has_next': false,
          'days': <Object>[],
        });

      final result = await repository.daysWithSlots(
        fridayDraft,
        year: 2026,
        month: 11,
      );

      expect(result, isA<Success<MonthAvailability>>());
    });

    test('a place that does not take bookings is a conflict', () async {
      agenda.refuse('get_availability_month', 'establishment_unavailable');

      final result = await repository.daysWithSlots(
        fridayDraft,
        year: 2026,
        month: 11,
      );

      expect(
        result.failureOrNull,
        isA<ConflictFailure>().having(
          (f) => f.code,
          'code',
          ConflictCodes.establishmentUnavailable,
        ),
      );
    });

    test('an answer out of the contract is unexpected', () async {
      agenda.answer('get_availability_month', {'year': 'x'});

      final result = await repository.daysWithSlots(
        fridayDraft,
        year: 2026,
        month: 11,
      );

      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });

  group('slots', () {
    test('asks the date of the place and answers in its zone', () async {
      agenda.answer('get_available_slots', {
        'date': '2026-11-13',
        'slots': ['2026-11-13T12:00:00Z', '2026-11-13T12:30:00Z'],
      });

      final result = await repository.slots(fridayDraft, november(13));

      expect(result.valueOrNull, [november(13, 9), november(13, 9, 30)]);
      expect(
        agenda.paramsOf('get_available_slots').single['p_date'],
        '2026-11-13',
      );
    });

    test('the zone the answer brings wins over the place', () async {
      agenda.answer('get_available_slots', {
        'date': '2026-11-13',
        'timezone': 'America/Manaus',
        'slots': ['2026-11-13T13:00:00+00:00'],
      });

      final result = await repository.slots(fridayDraft, november(13));

      expect(result.valueOrNull!.single.zone.name, 'America/Manaus');
      expect(result.valueOrNull!.single.hour, 9);
    });

    test('a full day is empty', () async {
      agenda.answer('get_available_slots', {
        'date': '2026-11-13',
        'slots': <String>[],
      });

      final result = await repository.slots(fridayDraft, november(13));

      expect(result.valueOrNull, isEmpty);
    });

    test('without connection it is a network failure', () async {
      agenda.answer('get_available_slots', const SocketException('offline'));

      final result = await repository.slots(fridayDraft, november(13));

      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('a service that left is a conflict of its code', () async {
      agenda.refuse('get_available_slots', ConflictCodes.serviceUnavailable);

      final result = await repository.slots(fridayDraft, november(13));

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        ConflictCodes.serviceUnavailable,
      );
    });
  });

  group('nearestSlots', () {
    test('asks around the time in UTC and never answers the time', () async {
      agenda.answer('get_nearest_slots', {
        'slots': [
          '2026-11-13T18:00:00Z',
          '2026-11-13T18:30:00Z',
          '2026-11-13T19:00:00Z',
        ],
      });

      final result = await repository.nearestSlots(
        fridayDraft,
        november(13, 15),
      );

      expect(result.valueOrNull, [november(13, 15, 30), november(13, 16)]);
      final params = agenda.paramsOf('get_nearest_slots').single;
      expect(params['p_around'], '2026-11-13T18:00:00.000Z');
      expect(params['p_limit'], 3);
    });

    test('asks at most three', () async {
      agenda.answer('get_nearest_slots', {'slots': <String>[]});

      await repository.nearestSlots(fridayDraft, november(13, 15), limit: 9);

      expect(agenda.paramsOf('get_nearest_slots').single['p_limit'], 3);
    });

    test('a limit of nothing asks nothing', () async {
      final result = await repository.nearestSlots(
        fridayDraft,
        november(13, 15),
        limit: 0,
      );

      expect(result.valueOrNull, isEmpty);
      expect(agenda.calls, isEmpty);
    });
  });
}
