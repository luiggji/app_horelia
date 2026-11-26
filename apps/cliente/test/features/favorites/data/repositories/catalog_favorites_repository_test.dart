import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/catalog_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/catalog_fixtures.dart';
import '../../../../helpers/flow_b_fixtures.dart';

class _MockFavoritesRepository extends Mock implements FavoritesRepository;

void main() {
  late _MockFavoritesRepository demo;
  late FakeCatalogRpc rpc;
  late Set<String> saved;
  late CatalogFavoritesRepository repository;

  setUp(() {
    demo = _MockFavoritesRepository();
    rpc = FakeCatalogRpc()..answers['search_public_places'] = searchJson();
    saved = {'place-studio-bela-flor'};
    repository = CatalogFavoritesRepository(
      demo: demo,
      catalog: PublicCatalogService(rpc.call),
      mapper: testCatalogMapper(),
      savedIds: () => saved,
    );
    when(() => demo.list()).thenAnswer(
      (_) async => Success<List<PlaceSummary>>([twoPlaces.places.first]),
    );
  });

  test('only demonstration places saved: no call to the catalog', () async {
    final result = await repository.list();

    expect(result.valueOrNull, [twoPlaces.places.first]);
    expect(rpc.calls, isEmpty);
  });

  test('real places saved come by the search with their ids (P3)', () async {
    saved.add(placeId);

    final result = await repository.list();

    final places = result.valueOrNull!;
    expect(places.map((place) => place.id), [
      twoPlaces.places.first.id,
      placeId,
    ]);
    expect(places.last.isFavorite, isTrue);
    expect(rpc.lastParams('search_public_places')!['p_place_ids'], [placeId]);
  });

  test('a guest keeps the failure of the demonstration', () async {
    saved.add(placeId);
    when(() => demo.list())
        .thenAnswer((_) async => const Failure(UnauthenticatedFailure()));

    final result = await repository.list();

    expect(result.failureOrNull, isA<UnauthenticatedFailure>());
    expect(rpc.calls, isEmpty);
  });

  test('without internet, the tab says so', () async {
    saved.add(placeId);
    rpc.errors['search_public_places'] = const SocketException('off');

    final result = await repository.list();

    expect(result.failureOrNull, isA<NetworkFailure>());
  });

  test('the hearts are the ones in memory', () async {
    final changes = StreamController<FavoriteChange>.broadcast();
    addTearDown(changes.close);
    when(() => demo.toggle(placeId))
        .thenAnswer((_) async => const Success(true));
    when(() => demo.changes()).thenAnswer((_) => changes.stream);

    expect((await repository.toggle(placeId)).valueOrNull, isTrue);
    repository.changes();
    verify(() => demo.changes()).called(1);
  });
}
