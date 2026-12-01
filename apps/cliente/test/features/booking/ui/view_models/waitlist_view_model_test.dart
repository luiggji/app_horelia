import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/availability_repository.dart';
import 'package:horelia_cliente/features/booking/domain/repositories/booking_repository.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';

class _Places extends Mock implements PlaceRepository;

class _Availability extends Mock implements AvailabilityRepository;

class _Booking extends Mock implements BookingRepository;

class _Notifications extends Mock implements NotificationsRepository;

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
    ZonedDateTime? day,
    String? professionalId,
    NotificationsRepository? notifications,
  }) => WaitlistViewModel(
    places,
    availability,
    booking,
    activeChannels: notifications?.activeChannels,
    slug: belaFlor.slug,
    serviceCodes: codes,
    // Any instant of Saturday, the 14th.
    dayUtc: (day ?? november(14, 15)).utc,
    professionalId: professionalId,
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

  group('a link that does not fit', () {
    for (final codes in const [
      <String>[],
      ['nothing-like-it'],
      // It has options and none was chosen.
      ['progressiva'],
    ]) {
      blocTest<WaitlistViewModel, WaitlistState>(
        'asks for a service when the link brings $codes',
        build: () => build(codes: codes),
        act: (viewModel) => viewModel.load(),
        expect: () => [
          const WaitlistState.loading(),
          WaitlistState.noServices(slug: belaFlor.slug),
        ],
      );
    }

    for (final (name, day) in [
      ('gone', november(9, 12)),
      ('a day the place is closed', november(15, 12)),
    ]) {
      blocTest<WaitlistViewModel, WaitlistState>(
        'says the day is not on the agenda when it is $name',
        build: () => build(day: day, professionalId: 'bianca'),
        setUp: () =>
            when(() => places.getTeam(belaFlor.id))
                .thenAnswer((_) async => Success(bookingTeam)),
        act: (viewModel) => viewModel.load(),
        expect: () => [
          const WaitlistState.loading(),
          WaitlistState.dayUnavailable(
            slug: belaFlor.slug,
            services: const ['escova', 'manicure'],
            professionalId: 'bianca',
          ),
        ],
      );
    }

    blocTest<WaitlistViewModel, WaitlistState>(
      'says the day is not on the agenda when it is beyond the horizon',
      setUp: () =>
          when(() => availability.daysWithSlots(any(), year: 2027, month: 3))
              .thenAnswer(
                (_) async => Success(
                  novemberMonth.copyWith(
                    year: 2027,
                    month: 3,
                    days: [
                      DayAvailability(
                        day: ZonedDateTime.local(zone, 2027, 3, 10),
                        level: AvailabilityLevel.closed,
                      ),
                    ],
                  ),
                ),
              ),
      build: () => build(day: ZonedDateTime.local(zone, 2027, 3, 10, 12)),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const WaitlistState.loading(),
        WaitlistState.dayUnavailable(
          slug: belaFlor.slug,
          services: const ['escova', 'manicure'],
        ),
      ],
    );
  });

  group('a professional chosen in the booking', () {
    setUp(
      () =>
          when(() => places.getTeam(belaFlor.id))
              .thenAnswer((_) async => Success(bookingTeam)),
    );

    blocTest<WaitlistViewModel, WaitlistState>(
      'waits for her on the services she does, and joins with her',
      setUp: () => answerJoin(const Success(null)),
      build: () => build(professionalId: 'bianca'),
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.join();
      },
      expect: () => [
        const WaitlistState.loading(),
        waitlistOfSaturday.copyWith(draft: bookingDraft(second: bianca)),
        waitlistOfSaturday.copyWith(
          draft: bookingDraft(second: bianca),
          submitting: true,
        ),
        const WaitlistState.done(),
      ],
      verify: (_) => verify(
        () => booking.joinWaitlist(
          WaitlistRequest(
            draft: bookingDraft(second: bianca),
            days: [november(14)],
            periods: const [DayPart.morning, DayPart.afternoon],
          ),
        ),
      ).called(1),
    );

    blocTest<WaitlistViewModel, WaitlistState>(
      'fails when the team does not load',
      setUp: () =>
          when(() => places.getTeam(belaFlor.id))
              .thenAnswer((_) async => const Failure(offline)),
      build: () => build(professionalId: 'bianca'),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const WaitlistState.loading(),
        const WaitlistState.failure(offline),
      ],
    );
  });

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

  blocTest<WaitlistViewModel, WaitlistState>(
    'tells the screen to finish the sign-up and keeps the choices',
    setUp: () => answerJoin(
      const Failure(ConflictFailure(code: ConflictCodes.profileIncomplete)),
    ),
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) async =>
        expect(await viewModel.join(), WaitlistJoin.needsProfile),
    expect: () => [
      waitlistOfSaturday.copyWith(submitting: true),
      waitlistOfSaturday,
    ],
  );

  blocTest<WaitlistViewModel, WaitlistState>(
    'a day the place no longer opens stays on screen with the choices',
    setUp: () => answerJoin(
      const Failure(ConflictFailure(code: ConflictCodes.waitlistDateInvalid)),
    ),
    build: build,
    seed: () => waitlistOfSaturday,
    act: (viewModel) async =>
        expect(await viewModel.join(), WaitlistJoin.failed),
    verify: (viewModel) {
      final state = viewModel.state as WaitlistReady;
      expect(state.days, waitlistOfSaturday.days);
      expect(
        (state.failure! as ConflictFailure).code,
        ConflictCodes.waitlistDateInvalid,
      );
    },
  );

  group('the channels of the notice (spec 005)', () {
    late _Notifications notifications;

    setUp(() => notifications = _Notifications());

    for (final (name, answer, channels) in [
      (
        'come with the days',
        const Success<NotificationChannels>(NotificationChannels(email: true)),
        const NotificationChannels(email: true),
      ),
      (
        'that do not load are only the list of the app',
        const Failure<NotificationChannels>(NetworkFailure()),
        const NotificationChannels(),
      ),
    ]) {
      blocTest<WaitlistViewModel, WaitlistState>(
        name,
        setUp: () =>
            when(() => notifications.activeChannels())
                .thenAnswer((_) async => answer),
        build: () => build(notifications: notifications),
        act: (viewModel) => viewModel.load(),
        verify: (viewModel) =>
            expect((viewModel.state as WaitlistReady).channels, channels),
      );
    }
  });
}
