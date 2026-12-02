import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'search_filters.freezed.dart';

/// The order of the results.
enum SearchSort { relevance, nearest, bestRated, lowestPrice }

/// The day the client wants a free time on.
enum SearchWhen { any, today, tomorrow }

/// The part of the map the client is looking at ("Buscar nesta área",
/// US-030): its center and how far it reaches, up to 50 km.
@freezed
abstract class SearchArea with _$SearchArea {
  const factory SearchArea({
    required double latitude,
    required double longitude,
    required int radiusMeters,
  }) = _SearchArea;
}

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

    /// Only places in this part of the map (the real map, US-030).
    SearchArea? area,

    /// Only places with at least this rating: null, 4.0 or 4.5 (spec 007,
    /// answer P1). A place without a rating never passes.
    double? minRating,
  }) = _SearchFilters;

  const SearchFilters._();

  /// The distances offered, in km.
  static const List<int> distances = [1, 3, 5, 10];

  /// The ratings offered on the line "Nota", one at a time (answer P1).
  static const List<double> minRatings = [4, 4.5];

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
    minRating != null,
    homeService,
    wheelchairAccessible,
  ].where((active) => active).length;

  /// How many filters differ from "everything".
  int get activeCount => [
    sort != SearchSort.relevance,
    when != SearchWhen.any,
    maxDistanceKm != null,
    minPrice != null || maxPrice != null,
    minRating != null,
    homeService,
    wheelchairAccessible,
    openNow,
  ].where((active) => active).length;
}
