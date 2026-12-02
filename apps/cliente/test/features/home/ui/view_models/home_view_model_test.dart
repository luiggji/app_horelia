import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/domain/use_cases/get_home_feed.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_favorites.dart';
import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

class _MockAppointmentsRepository extends Mock
    implements AppointmentsRepository;

void main() {
  late _MockHomeRepository home;
  late _MockFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late _MockNotificationsRepository notifications;
  late _MockAppointmentsRepository appointments;
  late StreamController<void> appointmentChanges;
  late StreamController<AuthSession> sessions;
  late StreamController<FavoriteChange> hearts;
  late StreamController<int> unread;

  setUp(() {
    home = _MockHomeRepository();
    favorites = _MockFavoritesRepository();
    auth = _MockAuthRepository();
    notifications = _MockNotificationsRepository();
    appointments = _MockAppointmentsRepository();
    appointmentChanges = StreamController<void>.broadcast();
    when(() => appointments.watchChanges())
        .thenAnswer((_) => appointmentChanges.stream);
    sessions = StreamController<AuthSession>.broadcast();
    hearts = StreamController<FavoriteChange>.broadcast();
    unread = StreamController<int>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => favorites.changes()).thenAnswer((_) => hearts.stream);
    when(() => notifications.watchUnreadCount())
        .thenAnswer((_) => unread.stream);
    when(() => home.getHome()).thenAnswer((_) async => Success(guestFeed));
  });

  tearDown(() async {
    await sessions.close();
    await hearts.close();
    await unread.close();
    await appointmentChanges.close();
  });

  HomeViewModel build() =>
      HomeViewModel(home, favorites, auth, notifications, appointments);

  HomeState marked({required bool studioFavorite}) => HomeState.success(
    guestFeed.copyWith(
      nearby: [
        studio.copyWith(isFavorite: studioFavorite),
        dalia,
      ],
    ),
  );

  group('when an appointment changes in Agendamentos', () {
    final withNext = accountFeed;
    final withoutNext = accountFeed.copyWith(nextAppointment: null);

    blocTest<HomeViewModel, HomeState>(
      'asks for Início again and shows the new next one, with no skeleton',
      setUp: () {
        var calls = 0;
        when(() => home.getHome()).thenAnswer(
          (_) async => Success(calls++ == 0 ? withNext : withoutNext),
        );
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        // She cancelled the appointment on the other tab.
        appointmentChanges.add(null);
        await pumpEventQueue();
      },
      expect: () => [
        const HomeState.loading(),
        HomeState.success(withNext),
        HomeState.success(withoutNext),
      ],
    );

    blocTest<HomeViewModel, HomeState>(
      'keeps what is shown when asking again fails',
      setUp: () {
        var calls = 0;
        when(() => home.getHome()).thenAnswer(
          (_) async => calls++ == 0
              ? Success(withNext)
              : const Failure(NetworkFailure()),
        );
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        appointmentChanges.add(null);
        await pumpEventQueue();
      },
      expect: () => [const HomeState.loading(), HomeState.success(withNext)],
    );

    blocTest<HomeViewModel, HomeState>(
      'does nothing before Início loaded',
      build: build,
      act: (viewModel) async {
        appointmentChanges.add(null);
        await pumpEventQueue();
      },
      expect: () => const <HomeState>[],
      verify: (_) => verifyNever(() => home.getHome()),
    );
  });

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const HomeState.initial());
  });

  blocTest<HomeViewModel, HomeState>(
    'loads Início',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const HomeState.loading(), HomeState.success(guestFeed)],
  );

  blocTest<HomeViewModel, HomeState>(
    'is empty without a place nearby',
    setUp: () => when(() => home.getHome())
        .thenAnswer((_) async => Success(guestFeed.copyWith(nearby: const []))),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const HomeState.loading(),
      HomeState.empty(guestFeed.copyWith(nearby: const [])),
    ],
  );

  blocTest<HomeViewModel, HomeState>(
    'shows the failure',
    setUp: () =>
        when(() => home.getHome())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      HomeState.loading(),
      HomeState.failure(NetworkFailure()),
    ],
  );

  blocTest<HomeViewModel, HomeState>(
    'loads again when the session changes',
    setUp: () {
      final answers = [Success(guestFeed), Success(accountFeed)];
      when(() => home.getHome()).thenAnswer((_) async => answers.removeAt(0));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      sessions.add(AuthSession.signedIn);
      await pumpEventQueue();
    },
    expect: () => [
      const HomeState.loading(),
      HomeState.success(guestFeed),
      const HomeState.loading(),
      HomeState.success(accountFeed),
    ],
  );

  group('the heart', () {
    late FakeFavoritesRepository repository;

    setUp(() {
      repository = FakeFavoritesRepository();
      when(() => auth.currentSession())
          .thenAnswer((_) async => const Success(AuthSession.signedIn));
    });

    tearDown(() async {
      await repository.dispose();
    });

    HomeViewModel withHearts() =>
        HomeViewModel(home, repository, auth, notifications, appointments);

    blocTest<HomeViewModel, HomeState>(
      'saves a place, the heart changing before the answer',
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        repository.gate = Completer<void>();
        final tap = viewModel.tapFavorite('studio');
        await pumpEventQueue();
        expect(viewModel.state, marked(studioFavorite: true));
        repository.gate!.complete();
        expect(await tap, FavoriteTap.done);
      },
      expect: () => [marked(studioFavorite: true)],
      verify: (_) =>
          expect(repository.calls, [(placeId: 'studio', favorite: true)]),
    );

    blocTest<HomeViewModel, HomeState>(
      'goes back when the place could not be saved (FR-003)',
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        repository.answer = (_, _) => const Failure(NetworkFailure());
        expect(await viewModel.tapFavorite('dalia'), FavoriteTap.failed);
        await pumpEventQueue();
      },
      expect: () => [
        HomeState.success(
          guestFeed.copyWith(
            nearby: [studio, dalia.copyWith(isFavorite: false)],
          ),
        ),
        HomeState.success(guestFeed),
      ],
      verify: (_) =>
          expect(repository.calls, [(placeId: 'dalia', favorite: false)]),
    );

    blocTest<HomeViewModel, HomeState>(
      'two taps end on the last one',
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        await viewModel.tapFavorite('studio');
        await pumpEventQueue();
        await viewModel.tapFavorite('studio');
        await pumpEventQueue();
      },
      expect: () => [
        marked(studioFavorite: true),
        marked(studioFavorite: false),
      ],
      verify: (_) => expect(repository.calls, [
        (placeId: 'studio', favorite: true),
        (placeId: 'studio', favorite: false),
      ]),
    );

    blocTest<HomeViewModel, HomeState>(
      'a guest is invited to sign in, with nothing saved yet (FR-007)',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.guest)),
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.needsSignIn);
      },
      expect: () => const <HomeState>[],
      verify: (_) => expect(repository.calls, isEmpty),
    );

    blocTest<HomeViewModel, HomeState>(
      'back signed in, the place she wanted is saved',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.guest)),
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        await viewModel.tapFavorite('studio');
        when(() => auth.currentSession())
            .thenAnswer((_) async => const Success(AuthSession.signedIn));
        expect(await viewModel.resumeFavorite(), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [marked(studioFavorite: true)],
      verify: (_) =>
          expect(repository.calls, [(placeId: 'studio', favorite: true)]),
    );

    blocTest<HomeViewModel, HomeState>(
      'closing the invitation saves nothing',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.guest)),
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        await viewModel.tapFavorite('studio');
        expect(await viewModel.resumeFavorite(), FavoriteTap.ignored);
      },
      expect: () => const <HomeState>[],
      verify: (_) => expect(repository.calls, isEmpty),
    );

    blocTest<HomeViewModel, HomeState>(
      'an account with the sign-up open finishes it first (FR-008)',
      setUp: () =>
          when(() => auth.currentSession())
              .thenAnswer((_) async => const Success(AuthSession.needsProfile)),
      build: withHearts,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.needsProfile);
        when(() => auth.currentSession())
            .thenAnswer((_) async => const Success(AuthSession.signedIn));
        expect(await viewModel.resumeFavorite(), FavoriteTap.done);
        await pumpEventQueue();
      },
      expect: () => [marked(studioFavorite: true)],
    );

    blocTest<HomeViewModel, HomeState>(
      'does nothing before Início loads',
      build: withHearts,
      act: (viewModel) async {
        expect(await viewModel.tapFavorite('studio'), FavoriteTap.ignored);
        expect(await viewModel.tapFavorite('nowhere'), FavoriteTap.ignored);
      },
      expect: () => const <HomeState>[],
      verify: (_) => expect(repository.calls, isEmpty),
    );

    blocTest<HomeViewModel, HomeState>(
      'follows a heart tapped on another screen',
      build: build,
      seed: () => HomeState.success(guestFeed),
      act: (viewModel) async {
        hearts.add((placeId: 'studio', isFavorite: true));
        await pumpEventQueue();
      },
      expect: () => [marked(studioFavorite: true)],
    );

    blocTest<HomeViewModel, HomeState>(
      'ignores hearts while Início is not on screen',
      build: build,
      act: (viewModel) async {
        hearts.add((placeId: 'studio', isFavorite: true));
        await pumpEventQueue();
      },
      expect: () => const <HomeState>[],
    );
  });

  group('the bell', () {
    blocTest<HomeViewModel, HomeState>(
      'follows the notifications as they are read',
      build: build,
      seed: () => HomeState.success(accountFeed),
      act: (viewModel) async {
        unread.add(0);
        await pumpEventQueue();
      },
      expect: () => [
        HomeState.success(accountFeed.copyWith(unreadNotifications: 0)),
      ],
    );

    blocTest<HomeViewModel, HomeState>(
      'stays out of the Início of a guest and of one that did not load',
      build: build,
      act: (viewModel) async {
        unread.add(3);
        await pumpEventQueue();
        await viewModel.load();
        unread.add(3);
        await pumpEventQueue();
      },
      expect: () => [const HomeState.loading(), HomeState.success(guestFeed)],
    );
  });

  group('with the real agenda (spec 005)', () {
    blocTest<HomeViewModel, HomeState>(
      'shows her next appointment from the agenda',
      setUp: () {
        when(() => home.getHome())
            .thenAnswer((_) async => Success(accountFeed));
        when(() => appointments.upcoming())
            .thenAnswer((_) async => Success(upcomingList));
        when(() => appointments.past())
            .thenAnswer((_) async => Success(pastList));
      },
      build: () => HomeViewModel(
        home,
        favorites,
        auth,
        notifications,
        appointments,
        feed: GetHomeFeed(home, appointments: appointments),
      ),
      act: (viewModel) => viewModel.load(),
      verify: (viewModel) {
        final feed = (viewModel.state as HomeSuccess).feed;
        expect(feed.nextAppointment?.id, friday.id);
        expect(feed.bookAgain.single.placeSlug, done.place.slug);
      },
    );
  });
}
