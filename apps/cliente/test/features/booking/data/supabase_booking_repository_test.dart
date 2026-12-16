import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/data/repositories/supabase_booking_repository.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/entities/price_change.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_agenda.dart';
import '../../../helpers/flow_d_fixtures.dart';
import '../../../helpers/flow_e_fixtures.dart';

void main() {
  late FakeAgenda agenda;
  late SupabaseBookingRepository repository;
  late int made;

  setUp(() {
    agenda = FakeAgenda();
    made = 0;
    repository = SupabaseBookingRepository(
      agenda.service,
      requestIds: () => 'request-${++made}',
    );
  });

  List<Object?> sentIds() => [
    for (final params in agenda.paramsOf('book_appointment'))
      params['p_request_id'],
  ];

  group('book', () {
    test('books the draft and answers the appointment', () async {
      agenda.answer(
        'book_appointment',
        appointmentJson(professionalName: 'Juliana'),
      );

      final result = await repository.book(
        fridayDraft.copyWith(note: 'Alergia a acetona'),
      );

      final appointment = result.valueOrNull!.appointment;
      expect(appointment.status, AppointmentStatus.confirmed);
      // With no preference too, the name comes from the server (CLI-35).
      expect(appointment.professionalNames, ['Juliana']);
      final params = agenda.paramsOf('book_appointment').single;
      expect(params['p_establishment_id'], fridayDraft.place.id);
      expect(params['p_starts_at'], '2026-11-13T18:00:00.000Z');
      expect(params['p_request_id'], 'request-1');
      expect(params['p_note'], 'Alergia a acetona');
      expect(params['p_waitlist_entry_id'], isNull);
      // The total the review showed (spec 009, US-097).
      expect(params['p_expected_total_cents'], fridayDraft.total.cents);
    });

    test('a service under evaluation adds nothing to the total sent', () async {
      agenda.answer('book_appointment', appointmentJson());
      final line = fridayDraft.lines.first;
      final draft = fridayDraft.copyWith(
        lines: [
          ...fridayDraft.lines,
          line.copyWith(
            choice: line.choice.copyWith(
              service: line.choice.service.copyWith(
                id: 'avaliacao',
                priceMode: PriceMode.onRequest,
                price: const Money.fromCents(5000),
              ),
            ),
          ),
        ],
      );

      await repository.book(draft);

      expect(
        agenda.paramsOf('book_appointment').single['p_expected_total_cents'],
        fridayDraft.total.cents,
      );
    });

    test('a draft with no time is refused before asking', () async {
      final result = await repository.book(bookingDraft(first: ana));

      expect(result.failureOrNull, isA<ValidationFailure>());
      expect(agenda.calls, isEmpty);
    });

    test('a guest is invited to sign in, nothing is sent', () async {
      agenda.accountId = null;

      final result = await repository.book(fridayDraft);

      expect(result.failureOrNull, isA<UnauthenticatedFailure>());
      expect(agenda.calls, isEmpty);
    });

    test('the same request goes again after the connection failed', () async {
      agenda.answer('book_appointment', const SocketException('offline'));
      final first = await repository.book(fridayDraft);
      expect(first.failureOrNull, isA<NetworkFailure>());

      agenda.answer('book_appointment', appointmentJson());
      final second = await repository.book(fridayDraft);

      expect(second, isA<Success<BookingOutcome>>());
      expect(sentIds(), ['request-1', 'request-1']);
    });

    test('a new request after the database answered', () async {
      agenda.answer('book_appointment', appointmentJson());
      await repository.book(fridayDraft);
      await repository.book(fridayDraft);

      expect(sentIds(), ['request-1', 'request-2']);
    });

    test('a refusal of a rule drops the request', () async {
      agenda.refuse('book_appointment', ConflictCodes.clientOverlap);
      final refused = await repository.book(fridayDraft);
      expect(
        (refused.failureOrNull! as ConflictFailure).code,
        ConflictCodes.clientOverlap,
      );
      await repository.book(fridayDraft);

      expect(sentIds(), ['request-1', 'request-2']);
    });

    test('another draft is another request', () async {
      agenda.answer('book_appointment', const SocketException('offline'));
      await repository.book(fridayDraft);
      await repository.book(fridayDraft.copyWith(start: november(13, 16)));

      expect(sentIds(), ['request-1', 'request-2']);
    });

    test('the exclusion of the agenda is the time taken', () async {
      agenda.refuse('book_appointment', 'conflict', sqlState: '23P01');

      final result = await repository.book(fridayDraft);

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        ConflictCodes.slotUnavailable,
      );
    });

    test('without the login check of the database it is a guest', () async {
      agenda.answer(
        'book_appointment',
        const PostgrestException(message: 'not signed in', code: '42501'),
      );

      final result = await repository.book(fridayDraft);

      expect(result.failureOrNull, isA<UnauthenticatedFailure>());
    });
  });

  group('the limit of the place', () {
    test('rides with the number of the detail', () async {
      agenda.answer(
        'book_appointment',
        const PostgrestException(
          message: ConflictCodes.bookingLimitReached,
          code: 'P0001',
          details: '3',
        ),
      );

      final result = await repository.book(fridayDraft);

      final failure = result.failureOrNull! as ConflictFailure;
      expect(failure.code, ConflictCodes.bookingLimitReached);
      expect(failure.cause, isA<BookingLimit>());
      expect((failure.cause! as BookingLimit).count, 3);
    });

    test('without a number it stays as it came', () async {
      agenda.refuse('book_appointment', ConflictCodes.bookingLimitReached);

      final result = await repository.book(fridayDraft);

      final failure = result.failureOrNull! as ConflictFailure;
      expect(failure.code, ConflictCodes.bookingLimitReached);
      expect(failure.cause, isA<PostgrestException>());
    });
  });

  group('the price changed after the review', () {
    test('rides with the total of now from the detail', () async {
      agenda.answer(
        'book_appointment',
        const PostgrestException(
          message: ConflictCodes.priceChanged,
          code: 'P0001',
          details: '7500',
        ),
      );

      final result = await repository.book(fridayDraft);

      final failure = result.failureOrNull! as ConflictFailure;
      expect(failure.code, ConflictCodes.priceChanged);
      expect(failure.cause, isA<PriceChange>());
      expect(
        (failure.cause! as PriceChange).total,
        const Money.fromCents(7500),
      );
    });

    test('without a number it stays as it came', () async {
      agenda.refuse('book_appointment', ConflictCodes.priceChanged);

      final result = await repository.book(fridayDraft);

      final failure = result.failureOrNull! as ConflictFailure;
      expect(failure.code, ConflictCodes.priceChanged);
      expect(failure.cause, isA<PostgrestException>());
    });
  });

  group('joinWaitlist', () {
    test(
      'sends each day once as a date of the place, and the periods',
      () async {
        agenda.answer('join_waitlist', {'entries': <Object>[]});

        final result = await repository.joinWaitlist(
          WaitlistRequest(
            draft: fridayDraft,
            days: [november(14), november(13), november(14)],
            periods: const [DayPart.morning, DayPart.evening],
          ),
        );

        expect(result, isA<Success<void>>());
        final params = agenda.paramsOf('join_waitlist').single;
        expect(params['p_dates'], ['2026-11-13', '2026-11-14']);
        expect(params['p_periods'], ['morning', 'evening']);
        expect(params['p_establishment_id'], fridayDraft.place.id);
      },
    );

    test('no day or no period is refused before asking', () async {
      final result = await repository.joinWaitlist(
        WaitlistRequest(draft: fridayDraft, days: const [], periods: const []),
      );

      expect(result.failureOrNull, isA<ValidationFailure>());
      expect(agenda.calls, isEmpty);
    });

    test('a guest is invited to sign in', () async {
      agenda.accountId = null;

      final result = await repository.joinWaitlist(
        WaitlistRequest(
          draft: fridayDraft,
          days: [november(14)],
          periods: const [DayPart.morning],
        ),
      );

      expect(result.failureOrNull, isA<UnauthenticatedFailure>());
    });

    test('a day the place does not open is its code', () async {
      agenda.refuse('join_waitlist', ConflictCodes.waitlistDateInvalid);

      final result = await repository.joinWaitlist(
        WaitlistRequest(
          draft: fridayDraft,
          days: [november(15)],
          periods: const [DayPart.morning],
        ),
      );

      expect(
        (result.failureOrNull! as ConflictFailure).code,
        ConflictCodes.waitlistDateInvalid,
      );
    });
  });
}
