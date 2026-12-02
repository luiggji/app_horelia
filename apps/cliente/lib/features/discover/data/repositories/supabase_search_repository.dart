import 'package:horelia_cliente/app/text/search_text.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [SearchRepository] of the real catalog (spec 004, US-026): only real
/// places, from `search_public_places` and `suggest_public_search`, with the
/// recent searches on the phone. The position of the client, when known,
/// goes rounded and by POST (FR-046).
class SupabaseSearchRepository implements SearchRepository {
  SupabaseSearchRepository({
    required this._catalog,
    required this._mapper,
    required this._recent,
    this._location = const UnknownLocationRepository(),
    this._isSaved = _nothingSaved,
  });

  final PublicCatalogService _catalog;
  final PublicCatalogMapper _mapper;
  final RecentSearchesStore _recent;
  final LocationRepository _location;
  final IsSavedPlace _isSaved;

  static bool? _nothingSaved(String _) => null;

  /// Suggestions start at two letters (CLI-14).
  static const int _minSuggestLength = 2;

  Future<GeoPoint?> _near() async {
    final position = await _location.currentPosition();
    return position == null
        ? null
        // Rounded here too, whatever the source (FR-046).
        : (
            latitude: PublicCatalogService.roundCoordinate(position.latitude),
            longitude: PublicCatalogService.roundCoordinate(position.longitude),
          );
  }

  @override
  Future<Result<SearchSuggestions>> suggestions(String query) =>
      guardSupabase(() async {
        final recent = await _recent.read();
        final text = query.trim();
        if (foldForSearch(text).length < _minSuggestLength) {
          return SearchSuggestions(recent: recent);
        }
        final json = await _catalog.suggest(text, near: await _near());
        final answer = SuggestAnswerDto.fromJson(json);
        return SearchSuggestions(
          services: [
            for (final type in answer.serviceTypes) _mapper.suggestion(type),
          ],
          places: [
            for (final place in answer.places)
              _mapper.summary(
                place,
                isFavorite: _isSaved(place.id) ?? place.isFavorite,
              ),
          ],
          recent: recent,
        );
      });

  @override
  Future<Result<SearchResults>> search(String query, SearchFilters filters) =>
      guardSupabase(() async {
        await _recent.remember(query);
        final near = await _near();
        final json = await _catalog.search(request(query, filters, near));
        final answer = SearchAnswerDto.fromJson(json);
        return SearchResults(
          places: [
            for (final place in answer.places)
              _mapper.summary(
                place,
                isFavorite: _isSaved(place.id) ?? place.isFavorite,
              ),
          ],
          total: answer.total,
          cityName: answer.city.name,
          latitude: near?.latitude ?? answer.city.latitude,
          longitude: near?.longitude ?? answer.city.longitude,
          alternatives: answer.alternatives,
          locationKnown: answer.locationKnown,
        );
      });

  /// What [filters] ask of `search_public_places`, "Quando" included: the
  /// search answers it by the free times of the agenda (spec 005, R19).
  static CatalogSearchRequest request(
    String query,
    SearchFilters filters,
    GeoPoint? near, {
    List<String>? placeIds,
  }) {
    final maxPrice = filters.maxPrice;
    return CatalogSearchRequest(
      text: query,
      near: near,
      maxDistanceKm: filters.maxDistanceKm,
      minPriceCents: filters.minPrice?.cents,
      // The end of the ruler is "or more".
      maxPriceCents: maxPrice == null || maxPrice == SearchFilters.highestPrice
          ? null
          : maxPrice.cents,
      goesToClient: filters.homeService,
      wheelchairAccessible: filters.wheelchairAccessible,
      openNow: filters.openNow,
      when: switch (filters.when) {
        SearchWhen.any => 'any',
        SearchWhen.today => 'today',
        SearchWhen.tomorrow => 'tomorrow',
      },
      sort: switch (filters.sort) {
        SearchSort.relevance => 'relevance',
        SearchSort.nearest => 'nearest',
        SearchSort.bestRated => 'best_rated',
        SearchSort.lowestPrice => 'lowest_price',
      },
      areaCenter: switch (filters.area) {
        final area? => (latitude: area.latitude, longitude: area.longitude),
        null => null,
      },
      areaRadiusMeters: filters.area?.radiusMeters,
      placeIds: placeIds,
      minRating: filters.minRating,
    );
  }

  @override
  Future<Result<void>> clearRecent() => guardSupabase(_recent.clear);
}
