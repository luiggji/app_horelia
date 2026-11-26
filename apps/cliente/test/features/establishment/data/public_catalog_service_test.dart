import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';

/// Records each call and answers with what the test set.
/// A recorded call, compared by value.
Matcher isCall(String function, Map<String, Object?> params) =>
    isA<(String, Map<String, Object?>)>()
        .having((call) => call.$1, 'function', function)
        .having((call) => call.$2, 'params', params);

class _FakeRpc {
  final calls = <(String, Map<String, Object?>)>[];
  Object? answer;

  Future<Object?> call(String function, Map<String, Object?> params) async {
    calls.add((function, params));
    return answer;
  }
}

void main() {
  late _FakeRpc rpc;
  late PublicCatalogService service;

  setUp(() {
    rpc = _FakeRpc();
    service = PublicCatalogService(rpc.call);
  });

  test('rounds coordinates to three decimal places', () {
    expect(PublicCatalogService.roundCoordinate(-23.295123), -23.295);
    expect(PublicCatalogService.roundCoordinate(-50.07689), -50.077);
  });

  test(
    'searches with the names of the function and only what was set',
    () async {
      rpc.answer = {'places': <Object?>[], 'total': 0};
      final result = await service.search(
        const CatalogSearchRequest(
          text: '  escova ',
          near: (latitude: -23.295123, longitude: -50.076789),
          maxDistanceKm: 3,
          sort: 'nearest',
        ),
      );

      expect(result['total'], 0);
      final (function, params) = rpc.calls.single;
      expect(function, 'search_public_places');
      expect(params, {
        'p_query': 'escova',
        'p_latitude': -23.295,
        'p_longitude': -50.077,
        'p_max_distance_km': 3,
        'p_goes_to_client': false,
        'p_wheelchair_accessible': false,
        'p_open_now': false,
        'p_sort': 'nearest',
        'p_limit': 20,
        'p_offset': 0,
      });
    },
  );

  test('sends "Quando" only when a day was chosen (spec 005)', () async {
    await service.search(const CatalogSearchRequest(when: 'tomorrow'));
    await service.search(const CatalogSearchRequest().withLimit(10));

    expect(rpc.calls.first.$2['p_when'], 'tomorrow');
    expect(rpc.calls.last.$2.containsKey('p_when'), isFalse);
    expect(
      const CatalogSearchRequest(when: 'today').withLimit(5).when,
      'today',
    );
  });

  test('sends no position and no text when there is none', () async {
    await service.search(const CatalogSearchRequest(text: '   '));

    final params = rpc.calls.single.$2;
    expect(params.containsKey('p_query'), isFalse);
    expect(params.containsKey('p_latitude'), isFalse);
    expect(params.containsKey('p_longitude'), isFalse);
  });

  test('sends the area of the map and the ids asked for', () async {
    await service.search(
      const CatalogSearchRequest(
        areaCenter: (latitude: -23.3, longitude: -50.07),
        areaRadiusMeters: 1500,
        placeIds: ['a', 'b'],
      ),
    );

    final params = rpc.calls.single.$2;
    expect(params['p_area_latitude'], -23.3);
    expect(params['p_area_longitude'], -50.07);
    expect(params['p_area_radius_m'], 1500);
    expect(params['p_place_ids'], ['a', 'b']);
  });

  test('opens a place by its address, with the rounded position', () async {
    rpc.answer = {'id': 'p1', 'slug': 'studio-bela-flor'};
    final place = await service.getPlace(
      'studio-bela-flor',
      near: (latitude: -23.2951, longitude: -50.0769),
    );

    expect(place?['id'], 'p1');
    expect(
      rpc.calls.single,
      isCall('get_public_place', {
        'p_slug': 'studio-bela-flor',
        'p_latitude': -23.295,
        'p_longitude': -50.077,
      }),
    );
  });

  test('a place, service or professional that is not public is null', () async {
    rpc.answer = null;

    expect(await service.getPlace('nao-existe'), isNull);
    expect(await service.getService('s1'), isNull);
    expect(await service.getStaffMember('m1'), isNull);
    expect(rpc.calls.map((call) => call.$1), [
      'get_public_place',
      'get_public_service',
      'get_public_staff_member',
    ]);
  });

  test('lists services, team and taxonomy, empty when nothing comes', () async {
    rpc.answer = [
      {'id': 's1'},
      'not a map',
    ];
    expect(await service.listServices('p1'), [
      {'id': 's1'},
    ]);
    expect(
      rpc.calls.last,
      isCall('list_public_services', {'p_establishment_id': 'p1'}),
    );

    rpc.answer = null;
    expect(await service.listTeam('p1'), isEmpty);
    expect(
      rpc.calls.last,
      isCall('list_public_team', {'p_establishment_id': 'p1'}),
    );
    expect(await service.listTaxonomy(), isEmpty);
    expect(rpc.calls.last.$1, 'list_public_taxonomy');
  });

  test('suggests from the text, with the rounded position', () async {
    rpc.answer = {'service_types': <Object?>[], 'places': <Object?>[]};
    final result = await service.suggest(
      'es',
      near: (latitude: -23.29, longitude: -50.07),
    );

    expect(result.keys, containsAll(['service_types', 'places']));
    expect(
      rpc.calls.single,
      isCall('suggest_public_search', {
        'p_query': 'es',
        'p_latitude': -23.29,
        'p_longitude': -50.07,
      }),
    );
  });
}
