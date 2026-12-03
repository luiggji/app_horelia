import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/availability_mapper.dart';
import 'package:horelia_cliente/features/booking/data/mappers/booking_lines_mapper.dart';
import 'package:horelia_cliente/features/booking/data/models/availability_dto.dart';
import 'package:horelia_cliente/features/booking/data/models/json_fields.dart';
import 'package:horelia_cliente/features/booking/data/services/request_ids.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/other_appointment.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/flow_c_fixtures.dart';
import '../../../helpers/flow_d_fixtures.dart';

void main() {
  final zone = EstablishmentTimeZone.saoPaulo;

  group('JsonFields', () {
    test('reads instants with Z or an offset, in UTC', () {
      expect(
        JsonFields.parseInstant('2026-11-27T12:00:00Z'),
        DateTime.utc(2026, 11, 27, 12),
      );
      expect(
        JsonFields.parseInstant('2026-11-27T09:00:00-03:00'),
        DateTime.utc(2026, 11, 27, 12),
      );
      expect(
        JsonFields.parseInstant('2026-11-27T12:00:00+00'),
        DateTime.utc(2026, 11, 27, 12),
      );
    });

    test('refuses an instant without offset (it would be the device zone)', () {
      expect(
        () => JsonFields.parseInstant('2026-11-27T12:00:00'),
        throwsFormatException,
      );
    });

    test('reads and writes calendar dates', () {
      expect(JsonFields.parseDate('2026-02-01'), DateTime.utc(2026, 2));
      expect(() => JsonFields.parseDate('2026-02-30'), throwsFormatException);
      expect(() => JsonFields.parseDate('01/02/2026'), throwsFormatException);
      expect(JsonFields.formatDate(2026, 2, 1), '2026-02-01');
    });

    test('a field of another type breaks the contract', () {
      expect(() => JsonFields.text({'a': 1}, 'a'), throwsFormatException);
      expect(() => JsonFields.integer({'a': 'x'}, 'a'), throwsFormatException);
      expect(JsonFields.integer({'a': 2.0}, 'a'), 2);
      expect(() => JsonFields.flag({}, 'a'), throwsFormatException);
      expect(JsonFields.flag({}, 'a', fallback: true), isTrue);
      expect(() => JsonFields.list({'a': 1}, 'a'), throwsFormatException);
      expect(JsonFields.list({}, 'a'), isEmpty);
      expect(() => JsonFields.object('x'), throwsFormatException);
      expect(JsonFields.optionalText({'a': '  '}, 'a'), isNull);
      expect(
        () => JsonFields.optionalText({'a': 1}, 'a'),
        throwsFormatException,
      );
      expect(JsonFields.optionalInteger({}, 'a'), isNull);
      expect(JsonFields.optionalInstant({}, 'a'), isNull);
    });
  });

  group('AvailabilityMapper', () {
    test('reads the month in the zone of the place', () {
      final dto = AvailabilityMonthDto.read({
        'year': 2026,
        'month': 11,
        'today': '2026-11-23',
        'has_previous': false,
        'has_next': true,
        'days': [
          {'date': '2026-11-23', 'level': 'few'},
          {'date': '2026-11-24', 'level': 'available'},
          {'date': '2026-11-25', 'level': 'full'},
          {'date': '2026-11-26', 'level': 'closed'},
          {'date': '2026-11-27', 'level': 'something_new'},
        ],
      });
      final month = AvailabilityMapper.toMonth(dto, zone);

      expect(month.year, 2026);
      expect(month.month, 11);
      expect(month.today, ZonedDateTime.local(zone, 2026, 11, 23));
      expect(month.hasPrevious, isFalse);
      expect(month.hasNext, isTrue);
      expect(
        [for (final day in month.days) day.level],
        [
          AvailabilityLevel.few,
          AvailabilityLevel.available,
          AvailabilityLevel.full,
          AvailabilityLevel.closed,
          // An unknown level never offers a time.
          AvailabilityLevel.closed,
        ],
      );
      expect(month.days.first.day.utc, DateTime.utc(2026, 11, 23, 3));
    });

    test('reads the times in order, in the zone of the place', () {
      final slots = AvailabilityMapper.toSlots(
        SlotsDto.read({
          'date': '2026-11-27',
          'slots': ['2026-11-27T13:00:00Z', '2026-11-27T12:00:00Z'],
        }),
        zone,
      );

      expect(slots.map((slot) => slot.hour), [9, 10]);
      expect(slots.first.zone, zone);
    });

    test('a time that is not a text breaks the contract', () {
      expect(
        () => SlotsDto.read({
          'slots': [1],
        }),
        throwsFormatException,
      );
    });

    test('sends the day as the date of the place', () {
      // 23:30 of the 26th in São Paulo is already the 27th in UTC.
      final late = ZonedDateTime.local(zone, 2026, 11, 26, 23, 30);
      expect(AvailabilityMapper.dateParam(late), '2026-11-26');
    });
  });

  group('BookingLinesMapper', () {
    test('sends each service in order, with "sem preferência" as null', () {
      final draft = bookingDraft(first: ana).copyWith(
        lines: [
          BookingLine(
            choice: const ServiceChoice(
              service: progressiva,
              optionId: 'medio',
              addOnIds: ['hidratacao'],
            ),
            professional: ana,
          ),
          const BookingLine(choice: ServiceChoice(service: manicure)),
        ],
      );

      expect(BookingLinesMapper.toLines(draft), [
        {
          'service_id': progressiva.id,
          'variant_id': 'medio',
          'addon_ids': ['hidratacao'],
          'staff_member_id': ana.id,
        },
        {
          'service_id': manicure.id,
          'variant_id': null,
          'addon_ids': <String>[],
          'staff_member_id': null,
        },
      ]);
    });
  });

  group('agendaFailure', () {
    test('42501 is a guest, invited to sign in', () {
      expect(
        agendaFailure(const PermissionFailure()),
        isA<UnauthenticatedFailure>(),
      );
    });

    test('not_found is not found, whoever owns it', () {
      expect(
        agendaFailure(const ConflictFailure(code: 'not_found')),
        isA<NotFoundFailure>(),
      );
    });

    test('no part of the day is a validation of the step', () {
      expect(
        agendaFailure(const ConflictFailure(code: 'waitlist_periods_required')),
        isA<ValidationFailure>().having((f) => f.field, 'field', 'periods'),
      );
    });

    test('the rest stays as it is', () {
      const conflict = ConflictFailure(code: ConflictCodes.clientOverlap);
      expect(agendaFailure(conflict), same(conflict));
    });

    test('the limit rides with its number, the overlap with the id', () async {
      final limit = await guardAgenda<void>(
        () => throw const PostgrestException(
          message: ConflictCodes.bookingLimitReached,
          code: 'P0001',
          details: '3',
        ),
      );
      expect(
        ((limit.failureOrNull! as ConflictFailure).cause! as BookingLimit)
            .count,
        3,
      );
      final overlap = await guardAgenda<void>(
        () => throw const PostgrestException(
          message: ConflictCodes.clientOverlap,
          code: 'P0001',
          details: 'a-other',
        ),
      );
      expect(
        ((overlap.failureOrNull! as ConflictFailure).cause! as OtherAppointment)
            .appointmentId,
        'a-other',
      );
      final bare = await guardAgenda<void>(
        () => throw const PostgrestException(
          message: ConflictCodes.clientOverlap,
          code: 'P0001',
        ),
      );
      expect(
        (bare.failureOrNull! as ConflictFailure).cause,
        isA<PostgrestException>(),
      );
    });

    test('the overlap of spec 008 comes as an object or its text', () async {
      Future<Object?> causeOf(Object? details) async {
        final result = await guardAgenda<void>(
          () => throw PostgrestException(
            message: ConflictCodes.clientOverlap,
            code: 'P0001',
            details: details,
          ),
        );
        return (result.failureOrNull! as ConflictFailure).cause;
      }

      const object = {
        'appointment_id': 'a-other',
        'starts_at': '2026-12-08T13:00:00+00:00',
      };
      expect(
        (await causeOf(object) as OtherAppointment?)?.appointmentId,
        'a-other',
      );
      expect(
        (await causeOf(
          '{"appointment_id": "a-other", "starts_at": "2026-12-08T13:00:00Z"}',
        ) as OtherAppointment?)?.appointmentId,
        'a-other',
      );
      // An object with no id, or text that is not JSON, links to nothing.
      expect(
        await causeOf(const {'starts_at': '2026-12-08T13:00:00Z'}),
        isA<PostgrestException>(),
      );
      expect(await causeOf('{not json'), isA<PostgrestException>());
    });

    test('not_found with P0002 is not found, missing or not hers', () async {
      final result = await guardAgenda<void>(
        () =>
            throw const PostgrestException(message: 'not_found', code: 'P0002'),
      );
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('the waitlist limit rides with its number', () async {
      final result = await guardAgenda<void>(
        () => throw const PostgrestException(
          message: ConflictCodes.waitlistLimitReached,
          code: 'P0001',
          details: '5',
        ),
      );
      final failure = result.failureOrNull! as ConflictFailure;
      expect(failure.code, ConflictCodes.waitlistLimitReached);
      expect((failure.cause! as BookingLimit).count, 5);
    });

    test('guardAgenda maps what the database throws', () async {
      final result = await guardAgenda<void>(
        () => throw const PostgrestException(message: 'x', code: '42501'),
      );
      expect(result.failureOrNull, isA<UnauthenticatedFailure>());
      final ok = await guardAgenda(() => 1);
      expect(ok.valueOrNull, 1);
    });
  });

  test('request ids are UUIDs of version 4', () {
    final id = randomRequestId();
    expect(
      id,
      matches(
        RegExp(
          '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-'
          r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(randomRequestId(), isNot(id));
  });
}
