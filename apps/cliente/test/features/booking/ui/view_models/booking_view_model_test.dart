import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';

class _Places extends Mock implements PlaceRepository;

class _Availability extends Mock implements AvailabilityRepository;

class _Booking extends Mock implements BookingRepository;

ZonedDateTime december(int day, [int hour = 0]) =>
    ZonedDateTime.local(zone, 2026, 12, day, hour);

void main() {
  late _Places places;
  late _Availability availability;
  late _Booking booking;

  const offline = NetworkFailure();
  const slotTaken = ConflictFailure(code: ConflictCodes.slotUnavailable);
  final outcome = BookingOutcome(appointment: appointmentAt(november(13, 15)));

  void answerMonth(int month, Result<MonthAvailability> result) =>
      when(() => availability.daysWithSlots(any(), year: 2026, month: month))
          .thenAnswer((_) async => result);

  void answerSlots(ZonedDateTime day, Result<List<ZonedDateTime>> result) =>
      when(() => availability.slots(any(), day))
          .thenAnswer((_) async => result);

  void answerNearest(ZonedDateTime around, List<ZonedDateTime> slots) =>
      when(() => availability.nearestSlots(any(), around))
          .thenAnswer((_) async => Success(slots));

  void answerBooking(Result<BookingOutcome> result) =>
      when(() => booking.book(any())).thenAnswer((_) async => result);

  setUp(() {
    registerFallbackValue(bookingDraft());
    registerFallbackValue(november(13));
    places = _Places();
    availability = _Availability();
    booking = _Booking();
    when(() => places.getPlace(belaFlor.slug))
        .thenAnswer((_) async => Success(belaFlor));
    when(() => places.getServices(belaFlor.id))
        .thenAnswer((_) async => const Success(studioServices));
    when(() => places.getTeam(belaFlor.id))
        .thenAnswer((_) async => Success(bookingTeam));
    answerMonth(11, Success(novemberMonth));
    answerMonth(12, Success(decemberMonth));
    answerSlots(november(13), Success(fridaySlots));
    answerSlots(november(14), const Success([]));
    answerSlots(november(16), Success(mondaySlots));
    answerNearest(november(14), [november(13, 15), november(16, 9)]);
    answerNearest(november(13, 15), [november(13, 16, 30), november(16, 15)]);
  });

  BookingViewModel build({
    List<String> codes = const ['escova', 'manicure'],
    String? professionalId,
  }) => BookingViewModel(
    places,
    availability,
    booking,
    FixedClock(bookingNow),
    slug: belaFlor.slug,
    serviceCodes: codes,
    professionalId: professionalId,
  );

  // "Com quem?" for the blow-dry, nobody chosen yet.
  final opened = bookingReady(step: BookingStep.professional);
  // The calendar, with both professionals chosen and nothing picked.
  final calendar = bookingReady(
    step: BookingStep.schedule,
    draft: bookingDraft(first: ana, second: bianca),
    lineIndex: 1,
    month: novemberMonth,
  );
  final onFriday = calendar.copyWith(day: november(13), slots: fridaySlots);

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);

    expect(viewModel.state, const BookingState.initial());
  });

  group('load', () {
    blocTest<BookingViewModel, BookingState>(
      'opens on "Com quem?" for the first service, with who does each one',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [const BookingState.loading(), opened],
    );

    blocTest<BookingViewModel, BookingState>(
      'skips "Com quem?" when the link chose who does every service',
      build: () => build(codes: const ['escova'], professionalId: 'ana'),
      act: (viewModel) => viewModel.load(),
      expect: () {
        final chosen = BookingReady(
          draft: BookingDraft(
            place: belaFlor,
            lines: [
              BookingLine(
                choice: const ServiceChoice(service: escova),
                professional: ana,
              ),
            ],
          ),
          step: BookingStep.schedule,
          candidates: [
            [ana, juliana],
          ],
          nowUtc: bookingNow,
        );
        return [
          const BookingState.loading(),
          chosen,
          chosen.copyWith(monthLoading: true),
          chosen.copyWith(month: novemberMonth),
        ];
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'keeps "Com quem?" when the chosen professional does not do a service',
      build: () => build(professionalId: 'ana'),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const BookingState.loading(),
        bookingReady(
          step: BookingStep.professional,
          draft: bookingDraft(first: ana),
        ),
      ],
    );

    for (final codes in const [
      <String>[],
      ['nothing-like-it'],
      // It has options and none was chosen.
      ['progressiva'],
    ]) {
      blocTest<BookingViewModel, BookingState>(
        'asks for a service when the link brings $codes',
        build: () => build(codes: codes),
        act: (viewModel) => viewModel.load(),
        expect: () => [
          const BookingState.loading(),
          BookingState.noServices(slug: belaFlor.slug),
        ],
      );
    }

    blocTest<BookingViewModel, BookingState>(
      'books a service with its option and extras',
      build: () => build(codes: const ['progressiva~medio~hidratacao']),
      act: (viewModel) => viewModel.load(),
      verify: (viewModel) {
        final state = viewModel.state as BookingReady;
        expect(state.draft.total, const Money.fromReais(260));
        expect(state.draft.totalMinutes, 170);
        expect(state.lineCandidates, [ana]);
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'fails when the place does not load',
      setUp: () =>
          when(() => places.getPlace(belaFlor.slug))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const BookingState.loading(),
        const BookingState.failure(NotFoundFailure()),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'fails when the services do not load',
      setUp: () =>
          when(() => places.getServices(belaFlor.id))
              .thenAnswer((_) async => const Failure(offline)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const BookingState.loading(),
        const BookingState.failure(offline),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'fails when the team does not load',
      setUp: () =>
          when(() => places.getTeam(belaFlor.id))
              .thenAnswer((_) async => const Failure(offline)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const BookingState.loading(),
        const BookingState.failure(offline),
      ],
    );
  });

  group('"Agendar com" with no service', () {
    final picker = BookingPickService(
      place: belaFlor,
      professional: ana,
      services: const [escova, progressiva],
    );
    final onCalendar = BookingReady(
      draft: BookingDraft(
        place: belaFlor,
        lines: [
          BookingLine(
            choice: const ServiceChoice(service: escova),
            professional: ana,
          ),
        ],
      ),
      step: BookingStep.schedule,
      candidates: [
        [ana, juliana],
      ],
      nowUtc: bookingNow,
      servicePickedHere: true,
    );

    for (final codes in const [
      <String>[],
      // A photo of a service that has options, with none chosen.
      ['progressiva'],
    ]) {
      blocTest<BookingViewModel, BookingState>(
        'offers what the professional does when the link brings $codes',
        build: () => build(codes: codes, professionalId: 'ana'),
        act: (viewModel) => viewModel.load(),
        expect: () => [const BookingState.loading(), picker],
      );
    }

    blocTest<BookingViewModel, BookingState>(
      'asks for a service at the place when the professional is unknown',
      build: () => build(codes: const [], professionalId: 'nobody'),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const BookingState.loading(),
        BookingState.noServices(slug: belaFlor.slug),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'goes on to her calendar with the service she picked',
      build: () => build(codes: const [], professionalId: 'ana'),
      act: (viewModel) async {
        await viewModel.load();
        // A service with options needs one first.
        await viewModel.chooseService(
          const ServiceChoice(service: progressiva),
        );
        await viewModel.chooseService(const ServiceChoice(service: escova));
      },
      skip: 2,
      expect: () => [
        onCalendar,
        onCalendar.copyWith(monthLoading: true),
        onCalendar.copyWith(month: novemberMonth),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'walks back to the services of the professional, then closes',
      build: () => build(codes: const [], professionalId: 'ana'),
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.chooseService(const ServiceChoice(service: escova));
        expect(viewModel.back(), BookingBack.stepped);
        expect(viewModel.back(), BookingBack.stepped);
        expect(viewModel.state, picker);
        expect(viewModel.back(), BookingBack.close);
      },
      skip: 5,
      expect: () => [
        onCalendar.copyWith(
          month: novemberMonth,
          step: BookingStep.professional,
          lineIndex: 0,
        ),
        picker,
      ],
    );
  });

  group('"Com quem?"', () {
    blocTest<BookingViewModel, BookingState>(
      'picks a professional and goes back to no preference',
      build: build,
      seed: () => opened,
      act: (viewModel) => viewModel
        ..selectProfessional(ana)
        ..selectProfessional(null),
      expect: () => [opened.copyWith(draft: bookingDraft(first: ana)), opened],
    );

    blocTest<BookingViewModel, BookingState>(
      'drops the day and the time of someone else and loads her calendar',
      build: build,
      // Back from the review of Friday at 15:00 to who does the manicure.
      seed: () =>
          reviewOfFriday.copyWith(step: BookingStep.professional, lineIndex: 1),
      act: (viewModel) async {
        viewModel.selectProfessional(carla);
        await viewModel.next();
      },
      expect: () {
        final chosen = opened.copyWith(
          draft: bookingDraft(first: ana, second: carla),
          lineIndex: 1,
        );
        final schedule = chosen.copyWith(step: BookingStep.schedule);
        return [
          chosen,
          schedule,
          schedule.copyWith(monthLoading: true),
          schedule.copyWith(month: novemberMonth),
        ];
      },
      verify: (_) => verify(
        () => availability.daysWithSlots(
          bookingDraft(first: ana, second: carla),
          year: 2026,
          month: 11,
        ),
      ).called(1),
    );

    blocTest<BookingViewModel, BookingState>(
      'keeps the day and the time when she picks the same professional',
      build: build,
      seed: () =>
          reviewOfFriday.copyWith(step: BookingStep.professional, lineIndex: 1),
      act: (viewModel) => viewModel.selectProfessional(bianca),
      expect: () => const <BookingState>[],
    );

    blocTest<BookingViewModel, BookingState>(
      'goes through each service and then opens the calendar',
      build: build,
      seed: () => opened,
      act: (viewModel) async {
        await viewModel.next();
        await viewModel.next();
      },
      expect: () {
        final second = opened.copyWith(lineIndex: 1);
        final schedule = second.copyWith(step: BookingStep.schedule);
        return [
          second,
          schedule,
          schedule.copyWith(monthLoading: true),
          schedule.copyWith(month: novemberMonth),
        ];
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'shows why the calendar did not open and tries again',
      setUp: () => answerMonth(11, const Failure(offline)),
      build: build,
      seed: () => opened.copyWith(lineIndex: 1),
      act: (viewModel) async {
        await viewModel.next();
        answerMonth(11, Success(novemberMonth));
        await viewModel.retryMonth();
      },
      expect: () {
        final schedule = opened.copyWith(
          lineIndex: 1,
          step: BookingStep.schedule,
        );
        return [
          schedule,
          schedule.copyWith(monthLoading: true),
          schedule.copyWith(failure: offline),
          schedule.copyWith(monthLoading: true),
          schedule.copyWith(month: novemberMonth),
        ];
      },
    );
  });

  group('"Quando fica bom?"', () {
    blocTest<BookingViewModel, BookingState>(
      'changes month within what can be booked',
      build: build,
      seed: () => calendar,
      act: (viewModel) async {
        await viewModel.showPreviousMonth();
        await viewModel.showNextMonth();
        await viewModel.showNextMonth();
        await viewModel.showPreviousMonth();
      },
      expect: () => [
        calendar.copyWith(monthLoading: true),
        calendar.copyWith(month: decemberMonth),
        calendar.copyWith(month: decemberMonth, monthLoading: true),
        calendar,
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'loads the free times of the chosen day',
      build: build,
      seed: () => calendar,
      act: (viewModel) => viewModel.selectDay(november(13)),
      expect: () => [calendar.copyWith(day: november(13)), onFriday],
    );

    blocTest<BookingViewModel, BookingState>(
      'offers the closest times on a full day',
      build: build,
      seed: () => onFriday.copyWith(draft: fridayDraft),
      act: (viewModel) => viewModel.selectDay(november(14)),
      expect: () => [
        calendar.copyWith(day: november(14)),
        calendar.copyWith(
          day: november(14),
          slots: const [],
          alternatives: [november(13, 15), november(16, 9)],
        ),
      ],
      verify: (viewModel) =>
          expect((viewModel.state as BookingReady).dayIsFull, isTrue),
    );

    blocTest<BookingViewModel, BookingState>(
      'shows why the free times did not load and tries again',
      setUp: () => answerSlots(november(13), const Failure(offline)),
      build: build,
      seed: () => calendar,
      act: (viewModel) async {
        await viewModel.selectDay(november(13));
        answerSlots(november(13), Success(fridaySlots));
        await viewModel.retrySlots();
      },
      expect: () => [
        calendar.copyWith(day: november(13)),
        calendar.copyWith(day: november(13), slotsFailure: offline),
        calendar.copyWith(day: november(13)),
        onFriday,
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'goes on to the review only with a time chosen',
      build: build,
      seed: () => onFriday,
      act: (viewModel) async {
        await viewModel.next();
        viewModel.selectSlot(november(13, 15));
        await viewModel.next();
      },
      expect: () => [
        onFriday.copyWith(draft: fridayDraft),
        onFriday.copyWith(draft: fridayDraft, step: BookingStep.review),
      ],
    );
  });

  group('back', () {
    blocTest<BookingViewModel, BookingState>(
      'walks the steps back and says when there is none left',
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) {
        expect(viewModel.back(), BookingBack.stepped);
        expect(viewModel.back(), BookingBack.stepped);
        expect(viewModel.back(), BookingBack.stepped);
        expect(viewModel.back(), BookingBack.close);
      },
      expect: () {
        final schedule = reviewOfFriday.copyWith(step: BookingStep.schedule);
        final second = schedule.copyWith(
          step: BookingStep.professional,
          lineIndex: 1,
        );
        return [schedule, second, second.copyWith(lineIndex: 0)];
      },
    );

    test('does nothing before the booking loads', () {
      final viewModel = build();
      addTearDown(viewModel.close);

      expect(viewModel.back(), BookingBack.close);
    });

    blocTest<BookingViewModel, BookingState>(
      'holds back, "Trocar" and the note while the booking is on its way',
      build: build,
      seed: () => reviewOfFriday.copyWith(submitting: true),
      act: (viewModel) async {
        expect(viewModel.back(), BookingBack.busy);
        await viewModel.changeTime();
        viewModel.setNote('tenho alergia a acetona');
      },
      expect: () => const <BookingState>[],
    );
  });

  group('review', () {
    blocTest<BookingViewModel, BookingState>(
      'keeps the note for the place',
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) => viewModel
        ..setNote('  tenho alergia a acetona ')
        ..setNote(' '),
      expect: () => [
        reviewOfFriday.copyWith(
          draft: fridayDraft.copyWith(note: 'tenho alergia a acetona'),
        ),
        reviewOfFriday,
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'goes back to the calendar to change the time',
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) => viewModel.changeTime(),
      expect: () => [reviewOfFriday.copyWith(step: BookingStep.schedule)],
    );

    blocTest<BookingViewModel, BookingState>(
      'books',
      setUp: () => answerBooking(Success(outcome)),
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.done),
      expect: () => [
        reviewOfFriday.copyWith(submitting: true),
        BookingState.done(outcome: outcome),
      ],
      verify: (_) => verify(() => booking.book(fridayDraft)).called(1),
    );

    blocTest<BookingViewModel, BookingState>(
      'tells the screen to sign a guest in and keeps the review',
      setUp: () => answerBooking(const Failure(UnauthenticatedFailure())),
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.needsSignIn),
      expect: () => [reviewOfFriday.copyWith(submitting: true), reviewOfFriday],
    );

    blocTest<BookingViewModel, BookingState>(
      'shows the closest times when someone took the time first',
      setUp: () => answerBooking(const Failure(slotTaken)),
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.unavailable),
      expect: () => [
        reviewOfFriday.copyWith(submitting: true),
        reviewOfFriday.copyWith(
          step: BookingStep.unavailable,
          draft: bookingDraft(first: ana, second: bianca),
          taken: november(13, 15),
          // The calendar loads again when she goes back to it.
          month: null,
          slots: null,
          alternatives: [november(13, 16, 30), november(16, 15)],
        ),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'shows why booking did not work',
      setUp: () => answerBooking(const Failure(offline)),
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.failed),
      expect: () => [
        reviewOfFriday.copyWith(submitting: true),
        reviewOfFriday.copyWith(failure: offline),
      ],
    );

    blocTest<BookingViewModel, BookingState>(
      'keeps what came while it booked when booking does not work',
      build: build,
      seed: () => fridayTaken,
      act: (viewModel) async {
        final monday = Completer<Result<List<ZonedDateTime>>>();
        final booked = Completer<Result<BookingOutcome>>();
        when(() => availability.slots(any(), november(16)))
            .thenAnswer((_) => monday.future);
        when(() => booking.book(any())).thenAnswer((_) => booked.future);
        // The times of Monday are still on their way when she confirms.
        final chosen = viewModel.chooseAlternative(november(16, 15));
        final confirmed = viewModel.confirm();
        monday.complete(Success(mondaySlots));
        await chosen;
        booked.complete(const Failure(offline));
        expect(await confirmed, BookingConfirm.failed);
      },
      skip: 2,
      expect: () {
        final review = fridayTaken.copyWith(
          draft: bookingDraft(
            first: ana,
            second: bianca,
            start: november(16, 15),
          ),
          step: BookingStep.review,
          day: november(16),
          alternatives: const [],
          taken: null,
          slots: mondaySlots,
        );
        return [
          review.copyWith(submitting: true),
          review.copyWith(failure: offline),
        ];
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'books once when Confirmar is tapped twice',
      setUp: () => answerBooking(Success(outcome)),
      build: build,
      seed: () => reviewOfFriday,
      act: (viewModel) async {
        final first = viewModel.confirm();
        expect(await viewModel.confirm(), BookingConfirm.ignored);
        expect(await first, BookingConfirm.done);
      },
      verify: (_) => verify(() => booking.book(any())).called(1),
    );

    blocTest<BookingViewModel, BookingState>(
      'ignores a confirmation with no time chosen',
      build: build,
      seed: () => calendar,
      act: (viewModel) async =>
          expect(await viewModel.confirm(), BookingConfirm.ignored),
      expect: () => const <BookingState>[],
      verify: (_) => verifyNever(() => booking.book(any())),
    );
  });

  group('a time that was taken', () {
    blocTest<BookingViewModel, BookingState>(
      'takes one of the closest times straight to the review',
      build: build,
      seed: () => fridayTaken,
      act: (viewModel) => viewModel.chooseAlternative(november(16, 15)),
      expect: () {
        final review = fridayTaken.copyWith(
          draft: bookingDraft(
            first: ana,
            second: bianca,
            start: november(16, 15),
          ),
          step: BookingStep.review,
          day: november(16),
          alternatives: const [],
          taken: null,
        );
        return [review, review.copyWith(slots: mondaySlots)];
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'opens the calendar on the month of a close time in another month',
      setUp: () {
        answerSlots(december(1), Success([december(1, 10)]));
      },
      build: build,
      seed: () => fridayTaken,
      act: (viewModel) async {
        await viewModel.chooseAlternative(december(1, 10));
        await viewModel.changeTime();
      },
      expect: () {
        final review = fridayTaken.copyWith(
          draft: bookingDraft(
            first: ana,
            second: bianca,
            start: december(1, 10),
          ),
          step: BookingStep.review,
          month: null,
          day: december(1),
          alternatives: const [],
          taken: null,
        );
        final loaded = review.copyWith(slots: [december(1, 10)]);
        final schedule = loaded.copyWith(step: BookingStep.schedule);
        return [
          review,
          loaded,
          schedule,
          schedule.copyWith(monthLoading: true),
          schedule.copyWith(month: decemberMonth),
        ];
      },
    );

    blocTest<BookingViewModel, BookingState>(
      'goes back to the calendar with the day she wanted',
      build: build,
      seed: () => fridayTaken,
      act: (viewModel) => viewModel.changeTime(),
      expect: () {
        final schedule = fridayTaken.copyWith(
          step: BookingStep.schedule,
          taken: null,
        );
        return [
          schedule,
          // The calendar is on its own again: nothing left to suggest.
          schedule.copyWith(slots: fridaySlots, alternatives: const []),
        ];
      },
    );
  });

  test('does nothing once the screen is gone', () async {
    final viewModel = build();
    await viewModel.close();

    await viewModel.load();
    await viewModel.next();
    await viewModel.selectDay(november(13));
    viewModel
      ..selectSlot(november(13, 15))
      ..selectProfessional(ana)
      ..setNote('oi');

    expect(await viewModel.confirm(), BookingConfirm.ignored);
    expect(viewModel.back(), BookingBack.close);
    verifyNever(() => places.getPlace(any()));
  });
}
