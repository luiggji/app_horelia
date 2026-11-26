import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/home/data/repositories/catalog_home_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/catalog_fixtures.dart';
import '../../../../helpers/flow_b_fixtures.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

class _Here implements LocationRepository {
  @override
  Future<GeoPosition?> currentPosition() async =>
      const GeoPosition(latitude: -23.2951, longitude: -50.0769);
}

void main() {
  late _MockHomeRepository demo;
  late FakeCatalogRpc rpc;
  const greeting = HomeFeed(
    niches: [],
    nearby: [],
    firstName: 'Marina',
    unreadNotifications: 2,
  );

  CatalogHomeRepository build({LocationRepository? location}) =>
      CatalogHomeRepository(
        demo: demo,
        catalog: PublicCatalogService(rpc.call),
        mapper: testCatalogMapper(),
        location: location ?? const UnknownLocationRepository(),
        isSaved: (id) => id == placeId,
      );

  setUp(() {
    demo = _MockHomeRepository();
    rpc = FakeCatalogRpc()
      ..answers['list_public_taxonomy'] = taxonomyJson()
      ..answers['search_public_places'] = searchJson();
    when(() => demo.getHome())
        .thenAnswer((_) async => Success(greeting.copyWith(niches: niches)));
  });

  test('the niches with a listed place and the real places nearby', () async {
    final result = await build().getHome();

    final feed = result.valueOrNull!;
    expect(feed.niches.map((niche) => niche.id), ['cabelo', 'unhas']);
    expect(feed.nearby.single.slug, 'teste-studio-flor');
    expect(feed.nearby.single.isFavorite, isTrue);
    // The rest stays in the demonstration.
    expect(feed.firstName, 'Marina');
    expect(feed.unreadNotifications, 2);
    expect(rpc.lastParams('search_public_places'), {
      'p_goes_to_client': false,
      'p_wheelchair_accessible': false,
      'p_open_now': false,
      'p_sort': 'relevance',
      'p_limit': CatalogHomeRepository.nearbyCount,
      'p_offset': 0,
    });
  });

  test('with the location, the nearest first, rounded', () async {
    await build(location: _Here()).getHome();

    final params = rpc.lastParams('search_public_places')!;
    expect(params['p_sort'], 'nearest');
    expect(params['p_latitude'], -23.295);
    expect(params['p_longitude'], -50.077);
  });

  test('no listed place yet: no niche and nobody nearby', () async {
    rpc
      ..answers['list_public_taxonomy'] = [taxonomyJson().last]
      ..answers['search_public_places'] = searchJson(places: const []);

    final feed = (await build().getHome()).valueOrNull!;

    expect(feed.niches, isEmpty);
    expect(feed.nearby, isEmpty);
  });

  test('a failure of the catalog is the failure of Início', () async {
    rpc.errors['list_public_taxonomy'] = const SocketException('off');

    final result = await build().getHome();

    expect(result.failureOrNull, isA<NetworkFailure>());
  });

  test('a failure of the demonstration comes first', () async {
    when(() => demo.getHome())
        .thenAnswer((_) async => const Failure(ServerFailure()));

    final result = await build().getHome();

    expect(result.failureOrNull, isA<ServerFailure>());
    expect(rpc.calls, isEmpty);
  });
}
