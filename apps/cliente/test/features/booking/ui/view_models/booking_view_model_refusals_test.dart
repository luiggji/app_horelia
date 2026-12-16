import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/entities/price_change.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';

class _Places extends Mock implements PlaceRepository;

class _Availability extends Mock implements AvailabilityRepository;

class _Booking extends Mock implements BookingRepository;

/// The refusals of the agenda on "Confirmar agendamento" (spec 005, T103,
/// FR-068): each code leaves the screen where it can go on, with nothing
/// she chose or wrote lost, and a choice that no longer holds clears what
/// depends on it (flow rule 14).
void main() {
  late _Places places;
  late _Availability availability;
  late _Booking booking;

  setUp(() {
    registerFallbackValue(bookingDraft());
    places = _Places();
    availability = _Availability();
    booking = _Booking();
  });

  BookingViewModel build() => BookingViewModel(
    places,
    availability,
    booking,
    FixedClock(bookingNow),
    slug: belaFlor.slug,
    serviceCodes: const ['escova', 'manicure'],
  );

  void refuse(String code, {Object? cause}) => when(
    () => booking.book(any()),
  ).thenAnswer((_) async => Failure(ConflictFailure(code: code, cause: cause)));

  final review = reviewOfFriday.copyWith(
    draft: fridayDraft.copyWith(note: 'tenho alergia a acetona'),
  );

  ConflictFailure? failureOf(BookingState state) =>
      (state as BookingReady).failure as ConflictFailure?;

  blocTest<BookingViewModel, BookingState>(
    'a sign-up still to finish goes to it and keeps the review',
    setUp: () => refuse(ConflictCodes.profileIncomplete),
    build: build,
    seed: () => review,
    act: (viewModel) async =>
        expect(await viewModel.confirm(), BookingConfirm.needsProfile),
    expect: () => [review.copyWith(submitting: true), review],
  );

  blocTest<BookingViewModel, BookingState>(
    'the limit of the place stays on the review with its number',
    setUp: () =>
        refuse(ConflictCodes.bookingLimitReached, cause: const BookingLimit(3)),
    build: build,
    seed: () => review,
    act: (viewModel) async =>
        expect(await viewModel.confirm(), BookingConfirm.failed),
    expect: () => [
      review.copyWith(submitting: true),
      isA<BookingReady>()
          .having((s) => s.step, 'step', BookingStep.review)
          .having((s) => s.draft, 'draft', review.draft)
          .having(
            (s) => (s.failure! as ConflictFailure).cause,
            'cause',
            isA<BookingLimit>().having((l) => l.count, 'count', 3),
          ),
    ],
  );

  blocTest<BookingViewModel, BookingState>(
    'a time of hers at the same hour stays on the review',
    setUp: () => refuse(ConflictCodes.clientOverlap),
    build: build,
    seed: () => review,
    act: (viewModel) async =>
        expect(await viewModel.confirm(), BookingConfirm.failed),
    verify: (viewModel) {
      expect(failureOf(viewModel.state)!.code, ConflictCodes.clientOverlap);
      expect((viewModel.state as BookingReady).draft, review.draft);
    },
  );

  blocTest<BookingViewModel, BookingState>(
    'a note too long keeps the text and clears when she writes again',
    setUp: () => refuse(ConflictCodes.noteTooLong),
    build: build,
    seed: () => review,
    act: (viewModel) async {
      await viewModel.confirm();
      expect(failureOf(viewModel.state)!.code, ConflictCodes.noteTooLong);
      expect(
        (viewModel.state as BookingReady).draft.note,
        'tenho alergia a acetona',
      );
      viewModel.setNote('alergia');
    },
    verify: (viewModel) {
      final state = viewModel.state as BookingReady;
      expect(state.failure, isNull);
      expect(state.draft.note, 'alergia');
    },
  );

  blocTest<BookingViewModel, BookingState>(
    'another failure stays after she writes',
    setUp: () =>
        when(() => booking.book(any()))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    seed: () => review,
    act: (viewModel) async {
      await viewModel.confirm();
      viewModel.setNote('alergia');
    },
    verify: (viewModel) => expect(
      (viewModel.state as BookingReady).failure,
      isA<NetworkFailure>(),
    ),
  );

  blocTest<BookingViewModel, BookingState>(
    'a place that stopped taking bookings ends the booking',
    setUp: () => refuse(ConflictCodes.establishmentUnavailable),
    build: build,
    seed: () => review,
    act: (viewModel) async =>
        expect(await viewModel.confirm(), BookingConfirm.failed),
    expect: () => [
      review.copyWith(submitting: true),
      isA<BookingFailure>().having(
        (s) => (s.failure as ConflictFailure).code,
        'code',
        ConflictCodes.establishmentUnavailable,
      ),
    ],
  );

  blocTest<BookingViewModel, BookingState>(
    'a service that left goes back to the services of the place',
    setUp: () => refuse(ConflictCodes.serviceUnavailable),
    build: build,
    seed: () => review,
    act: (viewModel) async =>
        expect(await viewModel.confirm(), BookingConfirm.choiceGone),
    expect: () => [
      review.copyWith(submitting: true),
      BookingState.noServices(slug: belaFlor.slug, serviceLeft: true),
    ],
  );

  blocTest<BookingViewModel, BookingState>(
    'a professional who left goes back to "Com quem?" with nothing after it',
    setUp: () => refuse(ConflictCodes.professionalUnavailable),
    build: build,
    seed: () => review,
    act: (viewModel) async =>
        expect(await viewModel.confirm(), BookingConfirm.choiceGone),
    expect: () => [
      review.copyWith(submitting: true),
      review.copyWith(
        step: BookingStep.professional,
        lineIndex: 0,
        draft: review.draft.copyWith(start: null),
        month: null,
        day: null,
        slots: null,
        notice: BookingNotice.professionalLeft,
      ),
    ],
  );

  group('the price changed after the review (spec 009, US-097)', () {
    final choices = review.draft.choices;
    final repriced = [
      choices.first.service.copyWith(
        price: choices.first.service.price + const Money.fromCents(500),
      ),
      for (final choice in choices.skip(1)) choice.service,
    ];

    blocTest<BookingViewModel, BookingState>(
      'nothing is booked; the review shows the prices of now with the '
      'total, and keeps every choice and the note',
      setUp: () {
        refuse(
          ConflictCodes.priceChanged,
          cause: PriceChange(review.draft.total + const Money.fromCents(500)),
        );
        when(() => places.getServices(review.draft.place.id)).thenAnswer(
          (_) async => Success([
            ...repriced,
            ...studioServices.where((s) => repriced.every((r) => r.id != s.id)),
          ]),
        );
      },
      build: build,
      seed: () => review,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.priceChanged),
      expect: () => [
        review.copyWith(submitting: true),
        isA<BookingReady>()
            .having((s) => s.submitting, 'submitting', isFalse)
            .having((s) => s.step, 'step', BookingStep.review)
            .having((s) => s.draft.start, 'start', review.draft.start)
            .having((s) => s.draft.note, 'note', review.draft.note)
            .having(
              (s) => [for (final line in s.draft.lines) line.professional],
              'professionals',
              [for (final line in review.draft.lines) line.professional],
            )
            .having(
              (s) => s.draft.total,
              'total',
              review.draft.total + const Money.fromCents(500),
            )
            .having(
              (s) => failureOf(s)?.code,
              'code',
              ConflictCodes.priceChanged,
            ),
      ],
      verify: (_) => verify(() => booking.book(any())).called(1),
    );

    blocTest<BookingViewModel, BookingState>(
      'confirming again sends the prices of now',
      setUp: () {
        var calls = 0;
        when(() => booking.book(any())).thenAnswer((_) async {
          calls++;
          return calls == 1
              ? const Failure(ConflictFailure(code: ConflictCodes.priceChanged))
              : const Failure(
                  ConflictFailure(code: ConflictCodes.bookingLimitReached),
                );
        });
        when(() => places.getServices(review.draft.place.id)).thenAnswer(
          (_) async => Success([
            ...repriced,
            ...studioServices.where((s) => repriced.every((r) => r.id != s.id)),
          ]),
        );
      },
      build: build,
      seed: () => review,
      act: (viewModel) async {
        await viewModel.confirm();
        await viewModel.confirm();
      },
      skip: 2,
      verify: (_) {
        final sent = verify(() => booking.book(captureAny())).captured;
        expect(
          (sent.last as BookingDraft).total,
          review.draft.total + const Money.fromCents(500),
        );
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'a service that left the place meanwhile is chosen again (rule 14)',
      setUp: () {
        refuse(ConflictCodes.priceChanged);
        when(() => places.getServices(review.draft.place.id))
            .thenAnswer((_) async => const Success([]));
      },
      build: build,
      seed: () => review,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.choiceGone),
      expect: () => [
        review.copyWith(submitting: true),
        isA<BookingNoServices>(),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'the services cannot be read: the review stays with the notice',
      setUp: () {
        refuse(ConflictCodes.priceChanged);
        when(() => places.getServices(review.draft.place.id))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
      },
      build: build,
      seed: () => review,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.priceChanged),
      expect: () => [
        review.copyWith(submitting: true),
        isA<BookingReady>()
            .having((s) => s.draft, 'draft', review.draft)
            .having(
              (s) => failureOf(s)?.code,
              'code',
              ConflictCodes.priceChanged,
            ),
      ],
    );
  });

  group('"sem preferência" turned off by the place', () {
    final noPreference = review.copyWith(
      draft: bookingDraft(
        first: ana,
        start: november(13, 15),
        note: 'tenho alergia a acetona',
      ),
    );

    blocTest<BookingViewModel, BookingState>(
      'goes back to the service with no one chosen, without the option',
      setUp: () => refuse(ConflictCodes.noPreferenceDisabled),
      build: build,
      seed: () => noPreference,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.choiceGone),
      expect: () => [
        noPreference.copyWith(submitting: true),
        noPreference.copyWith(
          step: BookingStep.professional,
          lineIndex: 1,
          draft: noPreference.draft.copyWith(start: null),
          month: null,
          day: null,
          slots: null,
          noPreferenceAllowed: false,
          notice: BookingNotice.noPreferenceOff,
        ),
      ],
    );

    final asking = noPreference.copyWith(
      step: BookingStep.professional,
      lineIndex: 1,
      draft: noPreference.draft.copyWith(start: null),
      noPreferenceAllowed: false,
      notice: BookingNotice.noPreferenceOff,
    );

    blocTest<BookingViewModel, BookingState>(
      'does not go on until she chooses someone',
      build: build,
      seed: () => asking,
      act: (viewModel) async {
        viewModel.selectProfessional(null);
        await viewModel.next();
      },
      expect: () => <BookingState>[],
    );

    blocTest<BookingViewModel, BookingState>(
      'choosing someone clears the notice',
      build: build,
      seed: () => asking,
      act: (viewModel) => viewModel.selectProfessional(bianca),
      expect: () => [
        asking.copyWith(
          draft: asking.draft.copyWith(
            lines: [
              asking.draft.lines.first,
              asking.draft.lines.last.copyWith(professional: bianca),
            ],
          ),
          month: null,
          day: null,
          slots: null,
          notice: null,
        ),
      ],
    );
  });

  test('a booking that went through is not a refusal', () async {
    when(() => booking.book(any())).thenAnswer(
      (_) async =>
          Success(BookingOutcome(appointment: appointmentAt(november(13, 15)))),
    );
    final viewModel = build()..emit(review);
    addTearDown(viewModel.close);

    expect(await viewModel.confirm(), BookingConfirm.done);
  });

  group('opened on a day ("Quero a vaga")', () {
    BookingViewModel open(DateTime dayUtc) => BookingViewModel(
      places,
      availability,
      booking,
      FixedClock(bookingNow),
      slug: belaFlor.slug,
      serviceCodes: const ['escova', 'manicure'],
      professionalId: 'ana',
      dayUtc: dayUtc,
    );

    setUp(() {
      when(() => places.getPlace(belaFlor.slug))
          .thenAnswer((_) async => Success(belaFlor));
      when(() => places.getServices(belaFlor.id))
          .thenAnswer((_) async => const Success(studioServices));
      when(() => places.getTeam(belaFlor.id))
          .thenAnswer((_) async => Success(bookingTeam));
      when(() => availability.daysWithSlots(any(), year: 2026, month: 11))
          .thenAnswer((_) async => Success(novemberMonth));
      when(() => availability.slots(any(), november(13)))
          .thenAnswer((_) async => Success(fridaySlots));
    });

    test('the calendar opens on the day, with its times', () async {
      final viewModel = open(november(13).utc);
      addTearDown(viewModel.close);
      // Ana does the blow-dry; the manicure still asks "Com quem?".
      await viewModel.load();
      viewModel.selectProfessional(bianca);
      await viewModel.next();
      await viewModel.next();

      final state = viewModel.state as BookingReady;
      expect(state.step, BookingStep.schedule);
      expect(state.day, november(13));
      expect(state.slots, fridaySlots);
    });

    test('a day the agenda says is closed opens with no day', () async {
      // The 15th is a Sunday, closed in the month of the fixtures.
      final viewModel = open(november(15).utc);
      addTearDown(viewModel.close);
      await viewModel.load();
      viewModel.selectProfessional(bianca);
      await viewModel.next();
      await viewModel.next();

      final state = viewModel.state as BookingReady;
      expect(state.step, BookingStep.schedule);
      expect(state.day, isNull);
    });
  });

  group('free times again on resume (FR-031)', () {
    final picked = scheduleOnFriday;

    blocTest<BookingViewModel, BookingState>(
      'a time someone took meanwhile is dropped',
      setUp: () {
        when(() => availability.daysWithSlots(any(), year: 2026, month: 11))
            .thenAnswer((_) async => Success(novemberMonth));
        when(() => availability.slots(any(), november(13))).thenAnswer(
          (_) async => Success([
            for (final slot in fridaySlots)
              if (slot != november(13, 15)) slot,
          ]),
        );
      },
      build: build,
      seed: () => picked,
      act: (viewModel) => viewModel.refreshTimes(),
      verify: (viewModel) {
        final state = viewModel.state as BookingReady;
        expect(state.draft.start, isNull);
        expect(state.day, november(13));
        expect(state.slots, isNot(contains(november(13, 15))));
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'a time still free stays',
      setUp: () {
        when(() => availability.daysWithSlots(any(), year: 2026, month: 11))
            .thenAnswer((_) async => Success(novemberMonth));
        when(() => availability.slots(any(), november(13)))
            .thenAnswer((_) async => Success(fridaySlots));
      },
      build: build,
      seed: () => picked,
      act: (viewModel) => viewModel.refreshTimes(),
      verify: (viewModel) => expect(
        (viewModel.state as BookingReady).draft.start,
        november(13, 15),
      ),
    );

    blocTest<BookingViewModel, BookingState>(
      'nothing is asked on the review or while it books',
      build: build,
      seed: () => reviewOfFriday.copyWith(submitting: true),
      act: (viewModel) => viewModel.refreshTimes(),
      expect: () => <BookingState>[],
      verify: (_) => verifyNever(
        () => availability.daysWithSlots(
          any(),
          year: any(named: 'year'),
          month: any(named: 'month'),
        ),
      ),
    );
  });

  test('a salon without "sem preferência" asks who from the start', () async {
    when(() => places.getPlace(belaFlor.slug)).thenAnswer(
      (_) async => Success(belaFlor.copyWith(acceptsNoPreference: false)),
    );
    when(() => places.getServices(belaFlor.id))
        .thenAnswer((_) async => const Success(studioServices));
    when(() => places.getTeam(belaFlor.id))
        .thenAnswer((_) async => Success(bookingTeam));
    final viewModel = build();
    addTearDown(viewModel.close);

    await viewModel.load();
    await viewModel.next();

    final state = viewModel.state as BookingReady;
    expect(state.noPreferenceAllowed, isFalse);
    expect(state.step, BookingStep.professional);
    expect(state.lineIndex, 0);
  });
}
