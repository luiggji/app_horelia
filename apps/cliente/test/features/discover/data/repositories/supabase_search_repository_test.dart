import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/data/repositories/supabase_search_repository.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/catalog_fixtures.dart';

class _Here implements LocationRepository {
  @override
  Future<GeoPosition?> currentPosition() async =>
      const GeoPosition(latitude: -23.29512, longitude: -50.07688);
}

void main() {
  late FakeCatalogRpc rpc;
  late RecentSearchesStore recent;

  SupabaseSearchRepository build({LocationRepository? location}) =>
      SupabaseSearchRepository(
        catalog: PublicCatalogService(rpc.call),
        mapper: testCatalogMapper(),
        recent: recent,
        location: location ?? const UnknownLocationRepository(),
        isSaved: (id) => id == placeId,
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    rpc = FakeCatalogRpc();
    recent = RecentSearchesStore();
  });

  group('search', () {
    test('without the location: the default city, no distance', () async {
      rpc.answers['search_public_places'] = searchJson(
        places: [summaryJson(distanceMeters: null)],
      );

      final result = await build().search('escova', const SearchFilters());

      final found = result.valueOrNull!;
      expect(found.locationKnown, isFalse);
      expect(found.cityName, 'Santo Antônio da Platina');
      expect(found.latitude, -23.2958);
      expect(found.places.single.distanceMeters, isNull);
      expect(found.places.single.isFavorite, isTrue);
      expect(rpc.lastParams('search_public_places'), {
        'p_query': 'escova',
        'p_goes_to_client': false,
        'p_wheelchair_accessible': false,
        'p_open_now': false,
        'p_sort': 'relevance',
        'p_limit': 20,
        'p_offset': 0,
      });
    });

    test('with the location: rounded, and the map centered on her', () async {
      rpc.answers['search_public_places'] = searchJson(locationKnown: true);

      final result = await build(location: _Here()).search(
        '',
        const SearchFilters(sort: SearchSort.nearest, maxDistanceKm: 3),
      );

      expect(result.valueOrNull!.locationKnown, isTrue);
      expect(result.valueOrNull!.latitude, -23.295);
      final params = rpc.lastParams('search_public_places')!;
      expect(params['p_latitude'], -23.295);
      expect(params['p_longitude'], -50.077);
      expect(params['p_max_distance_km'], 3);
      expect(params['p_sort'], 'nearest');
      expect(params.containsKey('p_query'), isFalse);
    });

    test('sends each filter by its name; the end of the ruler is open', () {
      final request = SupabaseSearchRepository.request(
        'unhas',
        const SearchFilters(
          sort: SearchSort.lowestPrice,
          when: SearchWhen.today,
          minPrice: Money.fromCents(5000),
          maxPrice: SearchFilters.highestPrice,
          homeService: true,
          wheelchairAccessible: true,
          openNow: true,
          area: SearchArea(
            latitude: -23.3,
            longitude: -50.1,
            radiusMeters: 2000,
          ),
        ),
        null,
        placeIds: const [placeId],
      );

      expect(request.minPriceCents, 5000);
      expect(request.maxPriceCents, isNull);
      expect(request.goesToClient, isTrue);
      expect(request.wheelchairAccessible, isTrue);
      expect(request.openNow, isTrue);
      // "Quando" goes to the search, answered by the agenda (spec 005).
      expect(request.when, 'today');
      expect(request.sort, 'lowest_price');
      expect(request.areaCenter, (latitude: -23.3, longitude: -50.1));
      expect(request.areaRadiusMeters, 2000);
      expect(request.placeIds, [placeId]);
      expect(
        SupabaseSearchRepository.request(
          '',
          const SearchFilters(
            sort: SearchSort.bestRated,
            maxPrice: Money.fromCents(8000),
          ),
          null,
        ),
        isA<CatalogSearchRequest>()
            .having((it) => it.sort, 'sort', 'best_rated')
            .having((it) => it.when, 'when', 'any')
            .having((it) => it.maxPriceCents, 'max', 8000),
      );
    });

    test('the rating goes as p_min_rating, and only when chosen', () async {
      rpc.answers['search_public_places'] = searchJson();

      await build().search(
        '',
        const SearchFilters(sort: SearchSort.bestRated, minRating: 4.5),
      );
      final params = rpc.lastParams('search_public_places')!;
      expect(params['p_min_rating'], 4.5);
      expect(params['p_sort'], 'best_rated');

      await build().search('', const SearchFilters());
      expect(
        rpc.lastParams('search_public_places')!.containsKey('p_min_rating'),
        isFalse,
      );
      // The pages of the same search keep it.
      final request = SupabaseSearchRepository.request(
        '',
        const SearchFilters(minRating: 4),
        null,
      );
      expect(request.minRating, 4.0);
      expect(request.withLimit(40).minRating, 4.0);
    });

    test('remembers what was searched, on the phone', () async {
      rpc.answers['search_public_places'] = searchJson();

      await build().search('Escova', const SearchFilters());

      expect(await recent.read(), ['Escova']);
    });

    test('a refusal of the database is a conflict with its code', () async {
      rpc.errors['search_public_places'] = refusal(
        ConflictCodes.locationRequired,
      );

      final result = await build().search(
        '',
        const SearchFilters(sort: SearchSort.nearest),
      );

      expect(
        result.failureOrNull,
        const ConflictFailure(code: ConflictCodes.locationRequired),
      );
    });

    test('without internet it is a network failure', () async {
      rpc.errors['search_public_places'] = const SocketException('off');

      final result = await build().search('escova', const SearchFilters());

      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('nothing found brings the alternatives', () async {
      rpc.answers['search_public_places'] = searchJson(
        places: const [],
        alternatives: ['Escova'],
      );

      final result = await build().search('escovaa', const SearchFilters());

      expect(result.valueOrNull!.places, isEmpty);
      expect(result.valueOrNull!.alternatives, ['Escova']);
    });
  });

  group('suggestions', () {
    test('under two letters, only the recent searches', () async {
      await recent.remember('unhas');

      final result = await build().suggestions('e');

      expect(result.valueOrNull!.recent, ['unhas']);
      expect(result.valueOrNull!.services, isEmpty);
      expect(rpc.calls, isEmpty);
    });

    test('types of service and places, with the recent ones', () async {
      await recent.remember('unhas');
      rpc.answers['suggest_public_search'] = {
        'service_types': [
          {
            'name': 'Escova',
            'niche_code': 'cabelo',
            'niche_name': 'Cabelo',
            'place_count': 2,
          },
        ],
        'places': [summaryJson()],
      };

      final result = await build(location: _Here()).suggestions('es');

      final suggestions = result.valueOrNull!;
      expect(suggestions.services.single.name, 'Escova');
      expect(suggestions.services.single.placeCount, 2);
      expect(suggestions.places.single.slug, 'teste-studio-flor');
      expect(suggestions.recent, ['unhas']);
      expect(rpc.lastParams('suggest_public_search'), {
        'p_query': 'es',
        'p_latitude': -23.295,
        'p_longitude': -50.077,
      });
    });

    test('a failure is a failure, not an empty list', () async {
      rpc.errors['suggest_public_search'] = const SocketException('off');

      final result = await build().suggestions('escova');

      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  test('"Limpar" forgets the recent searches', () async {
    await recent.remember('escova');

    await build().clearRecent();

    expect(await recent.read(), isEmpty);
  });
}
