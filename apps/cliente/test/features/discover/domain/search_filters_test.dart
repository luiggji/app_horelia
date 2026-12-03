import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  test('counts the filters that are on', () {
    expect(const SearchFilters().activeCount, 0);
    expect(const SearchFilters().sheetOnlyCount, 0);

    const quick = SearchFilters(
      sort: SearchSort.nearest,
      when: SearchWhen.today,
      openNow: true,
    );
    expect(quick.activeCount, 3);
    // The quick chips of Descobrir already show these three.
    expect(quick.sheetOnlyCount, 0);

    const fromSheet = SearchFilters(
      sort: SearchSort.lowestPrice,
      when: SearchWhen.tomorrow,
      maxDistanceKm: 5,
      minPrice: Money.fromReais(40),
      maxPrice: Money.fromReais(150),
      homeService: true,
      wheelchairAccessible: true,
    );
    expect(fromSheet.activeCount, 6);
    expect(fromSheet.sheetOnlyCount, 6);
  });

  test('the rating of the line "Nota" is a filter of the sheet', () {
    expect(SearchFilters.minRatings, [4.0, 4.5]);
    const rated = SearchFilters(minRating: 4.5);
    expect(rated.activeCount, 1);
    expect(rated.sheetOnlyCount, 1);
    expect(rated.copyWith(minRating: null).activeCount, 0);
  });

  test('suggestions are empty only without anything to offer', () {
    expect(const SearchSuggestions().isEmpty, isTrue);
    expect(const SearchSuggestions(recent: ['manicure']).isEmpty, isFalse);
  });

  group('the area of the map (US-030)', () {
    test('covers the part on screen from its center to a corner', () {
      final area = SearchArea.covering(
        south: -23.20,
        west: -50.10,
        north: -23.16,
        east: -50.06,
      );
      expect(area.latitude, -23.18);
      expect(area.longitude, -50.08);
      // About 2.2 km north-south and 2.0 km east-west at this latitude.
      expect(area.radiusMeters, inInclusiveRange(2900, 3100));
      expect(
        area.radiusMeters,
        SearchArea.distanceMeters(-23.18, -50.08, -23.16, -50.10).round(),
      );
    });

    test('rounds the center to three places (FR-046)', () {
      final area = SearchArea.covering(
        south: -23.12341,
        west: -50.04569,
        north: -23.11111,
        east: -50.03333,
      );
      expect(area.latitude, -23.117);
      expect(area.longitude, -50.04);
    });

    test('stays between 500 m and the 50 km the server accepts', () {
      final street = SearchArea.covering(
        south: -23.1801,
        west: -50.0801,
        north: -23.18,
        east: -50.08,
      );
      expect(street.radiusMeters, SearchArea.minRadiusMeters);
      final state = SearchArea.covering(
        south: -26,
        west: -54,
        north: -22,
        east: -48,
      );
      expect(state.radiusMeters, SearchArea.maxRadiusMeters);
      expect(SearchArea.maxRadiusMeters, 50000);
    });

    test('a map over the 180th meridian keeps its center', () {
      final area = SearchArea.covering(
        south: -0.01,
        west: 179.99,
        north: 0.01,
        east: -179.99,
      );
      expect(area.longitude.abs(), closeTo(180, 0.001));
      expect(area.radiusMeters, inInclusiveRange(1500, 1600));
    });

    test('the distance of one degree of latitude is about 111 km', () {
      expect(SearchArea.distanceMeters(0, 0, 1, 0), closeTo(111195, 10));
      expect(SearchArea.distanceMeters(-23.18, -50.08, -23.18, -50.08), 0);
    });
  });
}
