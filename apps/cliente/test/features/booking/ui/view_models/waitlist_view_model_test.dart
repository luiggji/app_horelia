import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';

class _Places extends Mock implements PlaceRepository;

class _Availability extends Mock implements AvailabilityRepository;

class _Booking extends Mock implements BookingRepository;

void main() {
  late _Places places;
  late _Availability availability;
  late _Booking booking;

  const offline = NetworkFailure();

  void answerJoin(Result<void> result) =>
      when(() => booking.joinWaitlist(any())).thenAnswer((_) async => result);

  setUp(() {
    registerFallbackValue(bookingDraft());
    registerFallbackValue(
      WaitlistRequest(draft: bookingDraft(), days: const [], periods: const []),
    );
    places = _Places();
    availability = _Availability();
    booking = _Booking();
    when(() => places.getPlace(belaFlor.slug))
        .thenAnswer((_) async => Success(belaFlor));
    when(() => places.getServices(belaFlor.id))
        .thenAnswer((_) async => const Success(studioServices));
    when(() => availability.daysWithSlots(any(), year: 2026, month: 11))
        .thenAnswer((_) async => Success(novemberMonth));
  });

  WaitlistViewModel build({
    List<String> codes = const ['escova', 'manicure'],
  }) => WaitlistViewModel(
    places,
    availability,
    booking,
    slug: belaFlor.slug,
    serviceCodes: codes,
    // Any instant of Saturday, the 14th.
    dayUtc: november(14, 15).utc,
  );

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);

    expect(viewModel.state, const WaitlistState.initial());
  });

  blocTest<WaitlistViewModel, WaitlistState>(
    'offers the day she wanted and the open days around it',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const WaitlistState.loading(), waitlistOfSaturday],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'fails when the place does not load',
    setUp: () =>
        when(() => places.getPlace(belaFlor.slug))
            .thenAnswer((_) async => const Failure(offline)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const WaitlistState.loading(),
      const WaitlistState.failure(offline),
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'fails when the services do not load',
    setUp: () =>
        when(() => places.getServices(belaFlor.id))
            .thenAnswer((_) async => const Failure(offline)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const WaitlistState.loading(),
      const WaitlistState.failure(offline),
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'fails when the link brings no service of the place',
    build: () => build(codes: const ['nothing-like-it']),
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const WaitlistState.loading(),
      const WaitlistState.failure(NotFoundFailure()),
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'fails when the days do not load',
    setUp: () =>
        when(() => availability.daysWithSlots(any(), year: 2026, month: 11))
            .thenAnswer((_) async => const Failure(offline)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const WaitlistState.loading(),
      const WaitlistState.failure(offline),
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'marks and unmarks days and parts of the day',
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) => viewModel
      ..toggleDay(november(16))
      ..toggleDay(november(14))
      ..togglePeriod(DayPart.evening)
      ..togglePeriod(DayPart.morning),
    expect: () => [
      waitlistOfSaturday.copyWith(days: [november(14), november(16)]),
      waitlistOfSaturday.copyWith(days: [november(16)]),
      waitlistOfSaturday.copyWith(
        days: [november(16)],
        periods: const [DayPart.morning, DayPart.afternoon, DayPart.evening],
      ),
      waitlistOfSaturday.copyWith(
        days: [november(16)],
        periods: const [DayPart.afternoon, DayPart.evening],
      ),
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'joins the list with what is marked',
    setUp: () => answerJoin(const Success(null)),
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) async => expect(await viewModel.join(), WaitlistJoin.done),
    expect: () => [
      waitlistOfSaturday.copyWith(submitting: true),
      const WaitlistState.done(),
    ],
    verify: (_) => verify(
      () => booking.joinWaitlist(
        WaitlistRequest(
          draft: bookingDraft(),
          days: [november(14)],
          periods: const [DayPart.morning, DayPart.afternoon],
        ),
      ),
    ).called(1),
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'tells the screen to sign a guest in and keeps the choices',
    setUp: () => answerJoin(const Failure(UnauthenticatedFailure())),
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) async =>
        expect(await viewModel.join(), WaitlistJoin.needsSignIn),
    expect: () => [
      waitlistOfSaturday.copyWith(submitting: true),
      waitlistOfSaturday,
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'shows why joining did not work',
    setUp: () => answerJoin(const Failure(offline)),
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) async =>
        expect(await viewModel.join(), WaitlistJoin.failed),
    expect: () => [
      waitlistOfSaturday.copyWith(submitting: true),
      waitlistOfSaturday.copyWith(failure: offline),
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'keeps the choices as they were while it joins and after a failure',
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) async {
      final answer = Completer<Result<void>>();
      when(() => booking.joinWaitlist(any())).thenAnswer((_) => answer.future);
      final joined = viewModel.join();
      viewModel
        ..toggleDay(november(16))
        ..togglePeriod(DayPart.evening);
      expect(await viewModel.join(), WaitlistJoin.ignored);
      answer.complete(const Failure(offline));
      expect(await joined, WaitlistJoin.failed);
    },
    expect: () => [
      waitlistOfSaturday.copyWith(submitting: true),
      waitlistOfSaturday.copyWith(failure: offline),
    ],
    verify: (_) => verify(() => booking.joinWaitlist(any())).called(1),
  );

  test('does nothing once the screen is gone', () async {
    final viewModel = build();
    await viewModel.close();

    await viewModel.load();
    viewModel
      ..toggleDay(november(16))
      ..togglePeriod(DayPart.evening);

    expect(await viewModel.join(), WaitlistJoin.ignored);
    verifyNever(() => places.getPlace(any()));
  });

  blocTest<WaitlistViewModel, WaitlistState>(
    'does not join with no day or no part of the day marked',
    build: build,
    seed: () => waitlistOfSaturday.copyWith(days: const []),
    act: (viewModel) async {
      expect((viewModel.state as WaitlistReady).canJoin, isFalse);
      expect(await viewModel.join(), WaitlistJoin.ignored);
    },
    expect: () => const <WaitlistState>[],
    verify: (_) => verifyNever(() => booking.joinWaitlist(any())),
  );
}
