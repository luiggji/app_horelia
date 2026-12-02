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
}
