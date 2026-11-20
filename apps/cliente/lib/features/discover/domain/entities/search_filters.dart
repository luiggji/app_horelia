import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'search_filters.freezed.dart';

/// The order of the results.
enum SearchSort { relevance, nearest, bestRated, lowestPrice }

/// The day the client wants a free time on.
enum SearchWhen { any, today, tomorrow }

/// What narrows a search in Descobrir (CLI-13).
@freezed
abstract class SearchFilters with _$SearchFilters {
  const factory SearchFilters({
    @Default(SearchSort.relevance) SearchSort sort,
    @Default(SearchWhen.any) SearchWhen when,

    /// Only places up to this far; null is any distance.
    int? maxDistanceKm,

    /// Only places with a service from this price; null is no lower limit.
    Money? minPrice,

    /// Only places with a service up to this price; null is no upper limit.
    Money? maxPrice,

    /// Only places that go to the client's home.
    @Default(false) bool homeService,

    /// Only places a wheelchair gets into.
    @Default(false) bool wheelchairAccessible,

    /// Only places open at this moment.
    @Default(false) bool openNow,
  }) = _SearchFilters;

  const SearchFilters._();

  /// The distances offered, in km.
  static const List<int> distances = [1, 3, 5, 10];

  /// The ends of the price slider.
  static const Money lowestPrice = Money.zero;
  static const Money highestPrice = Money.fromCents(30000);

  /// How many filters are on that only the sheet shows: the quick chips of
  /// Descobrir already show the others (today, nearest, best rated, open).
  int get sheetOnlyCount => [
    sort == SearchSort.lowestPrice,
    when == SearchWhen.tomorrow,
    maxDistanceKm != null,
    minPrice != null || maxPrice != null,
    homeService,
    wheelchairAccessible,
  ].where((active) => active).length;

  /// How many filters differ from "everything".
  int get activeCount => [
    sort != SearchSort.relevance,
    when != SearchWhen.any,
    maxDistanceKm != null,
    minPrice != null || maxPrice != null,
    homeService,
    wheelchairAccessible,
    openNow,
  ].where((active) => active).length;
}
