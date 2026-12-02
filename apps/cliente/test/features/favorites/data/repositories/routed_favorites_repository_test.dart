import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/routed_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../../helpers/catalog_fixtures.dart';
import '../../../../helpers/fake_favorites.dart';
import '../../../../helpers/flow_f_fixtures.dart';

void main() {
  late FakeFavoritesRepository real;
  late FakeFavoritesRepository demo;
  late RoutedFavoritesRepository repository;
  final demoPlace = savedPlaces[0];
  final realPlace = savedPlaces[1].copyWith(id: placeId);
  final otherReal = savedPlaces[2].copyWith(id: homeServiceId);

  setUp(() {
    real = FakeFavoritesRepository();
    demo = FakeFavoritesRepository();
    repository = RoutedFavoritesRepository(real: real, demo: demo);
  });

  tearDown(() async {
    await real.dispose();
    await demo.dispose();
  });

  test('a place of the real catalog is saved in the account', () async {
    expect(
      await repository.choose(placeId, favorite: true),
      const Success(true),
    );
    expect(real.calls, [(placeId: placeId, favorite: true)]);
    expect(demo.calls, isEmpty);
  });

  test('a demonstration place stays in the demonstration (T090)', () async {
    await repository.choose('studio', favorite: true);
    expect(demo.calls, [(placeId: 'studio', favorite: true)]);
    expect(real.calls, isEmpty);
  });

  test('the list shows the demonstration places first, then pages', () async {
    demo.page = (_) => Success(FavoritesPage(places: [demoPlace], total: 1));
    real.page = (offset) => Success(
      FavoritesPage(places: offset == 0 ? [realPlace] : [otherReal], total: 2),
    );

    final first = (await repository.list()).valueOrNull!;
    expect(first.places, [demoPlace, realPlace]);
    expect(first.total, 3);

    final next = (await repository.list(offset: 2)).valueOrNull!;
    expect(next.places, [otherReal]);
    expect(real.offsets, [0, 1]);
  });

  test('a failure of either side fails the list', () async {
    demo.page = (_) => const Failure(UnauthenticatedFailure());
    expect(
      await repository.list(),
      const Failure<FavoritesPage>(UnauthenticatedFailure()),
    );

    demo.page = (_) => const Success(FavoritesPage.none);
    real.page = (_) => const Failure(NetworkFailure());
    expect(
      await repository.list(),
      const Failure<FavoritesPage>(NetworkFailure()),
    );
  });

  test('tells the changes of both, while someone listens', () async {
    final changes = <FavoriteChange>[];
    final subscription = repository.changes().listen(changes.add);
    real.emit(placeId, isFavorite: true);
    demo.emit('studio', isFavorite: false);
    await pumpEventQueue();
    await subscription.cancel();
    real.emit(placeId, isFavorite: false);
    await pumpEventQueue();

    expect(changes, [
      (placeId: placeId, isFavorite: true),
      (placeId: 'studio', isFavorite: false),
    ]);
  });
}
