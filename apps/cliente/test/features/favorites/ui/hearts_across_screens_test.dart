// The same heart on Início, Descobrir, a place and Favoritos (spec 007,
// FR-002 and FR-003): a tap on one screen shows on the others without
// loading them again, and a failure takes it back on all of them.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_favorites.dart';
import '../../../helpers/flow_b_fixtures.dart';
import '../../../helpers/flow_c_fixtures.dart' show belaFlor;

class _MockAuth extends Mock implements AuthRepository;

class _MockHome extends Mock implements HomeRepository;

class _MockSearch extends Mock implements SearchRepository;

class _MockPlaces extends Mock implements PlaceRepository;

class _MockNotifications extends Mock implements NotificationsRepository;

class _MockAppointments extends Mock implements AppointmentsRepository;

void main() {
  late FakeFavoritesRepository favorites;
  late _MockAuth auth;
  late HomeViewModel home;
  late DiscoverViewModel discover;
  late PlaceViewModel place;
  late FavoritesViewModel tab;

  setUpAll(() => registerFallbackValue(const SearchFilters()));

  setUp(() async {
    favorites = FakeFavoritesRepository()
      ..page = (_) => Success(FavoritesPage(places: [dalia], total: 1));
    auth = _MockAuth();
    when(() => auth.watchSession()).thenAnswer((_) => const Stream.empty());
    when(() => auth.currentSession())
        .thenAnswer((_) async => const Success(AuthSession.signedIn));
    final homeRepository = _MockHome();
    when(homeRepository.getHome).thenAnswer((_) async => Success(guestFeed));
    final search = _MockSearch();
    when(() => search.search(any(), any()))
        .thenAnswer((_) async => Success(twoPlaces));
    final places = _MockPlaces();
    when(() => places.getPlace(any()))
        .thenAnswer((_) async => Success(belaFlor));
    final notifications = _MockNotifications();
    when(notifications.watchUnreadCount)
        .thenAnswer((_) => const Stream.empty());
    final appointments = _MockAppointments();
    when(appointments.watchChanges).thenAnswer((_) => const Stream.empty());

    home = HomeViewModel(
      homeRepository,
      favorites,
      auth,
      notifications,
      appointments,
    );
    discover = DiscoverViewModel(search, favorites, auth);
    place = PlaceViewModel(places, favorites, auth, slug: studio.slug);
    tab = FavoritesViewModel(favorites, auth);
    await Future.wait([
      home.load(),
      discover.search(),
      place.load(),
      tab.load(),
    ]);
  });

  tearDown(() async {
    await Future.wait([home.close(), discover.close(), place.close()]);
    await tab.close();
    await favorites.dispose();
  });

  bool homeHeart() => (home.state as HomeSuccess).feed.nearby.first.isFavorite;
  bool discoverHeart() =>
      (discover.state as DiscoverSuccess).results.places.first.isFavorite;
  bool placeHeart() => (place.state as PlaceSuccess).place.isFavorite;
  List<String> tabIds() => [
    for (final saved in (tab.state as FavoritesSuccess).places) saved.id,
  ];

  test('a heart tapped on a place shows on the other screens', () async {
    expect([homeHeart(), discoverHeart(), placeHeart()], [false, false, false]);
    favorites.page = (_) =>
        Success(FavoritesPage(places: [studio, dalia], total: 2));

    expect(await place.tapFavorite(), FavoriteTap.done);
    await pumpEventQueue();

    expect([homeHeart(), discoverHeart(), placeHeart()], [true, true, true]);
    expect(tabIds(), [studio.id, dalia.id]);
    // One call, and nothing loaded again but the tab that needed the card.
    expect(favorites.calls, [(placeId: studio.id, favorite: true)]);
  });

  test('a failure takes the heart back everywhere (FR-003)', () async {
    favorites.answer = (_, _) => const Failure(NetworkFailure());
    expect(await discover.tapFavorite(studio.id), FavoriteTap.failed);
    await pumpEventQueue();
    expect([homeHeart(), discoverHeart(), placeHeart()], [false, false, false]);
  });

  test('removed on Favoritos, the heart empties on the others', () async {
    expect(await home.tapFavorite(studio.id), FavoriteTap.done);
    await pumpEventQueue();
    favorites.page = (_) =>
        Success(FavoritesPage(places: [studio, dalia], total: 2));
    await tab.load();

    expect(await tab.remove(studio.id), isTrue);
    await pumpEventQueue();

    expect([homeHeart(), discoverHeart(), placeHeart()], [false, false, false]);
    expect(tabIds(), [dalia.id]);
  });
}
