import 'package:horelia_cliente/features/discover/data/repositories/supabase_search_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [FavoritesRepository] with the real catalog on (spec 004, P3 of the
/// plan): the hearts stay in memory, as in the demonstration, and the tab
/// shows the real places saved too, read by the search with their ids.
class CatalogFavoritesRepository implements FavoritesRepository {
  CatalogFavoritesRepository({
    required this._demo,
    required this._catalog,
    required this._mapper,
    required this._savedIds,
  });

  final FavoritesRepository _demo;
  final PublicCatalogService _catalog;
  final PublicCatalogMapper _mapper;

  /// Every id saved in memory, of the demonstration and of the real catalog.
  final Iterable<String> Function() _savedIds;

  /// The most places one page of the search brings.
  static const int _page = 50;

  @override
  Future<Result<bool>> toggle(String placeId) => _demo.toggle(placeId);

  @override
  Stream<FavoriteChange> changes() => _demo.changes();

  @override
  Future<Result<List<PlaceSummary>>> list() async {
    final demo = await _demo.list();
    if (demo case Failure(:final failure)) return Failure(failure);
    final ids = [
      for (final id in _savedIds())
        if (isCatalogId(id)) id,
    ];
    if (ids.isEmpty) return demo;
    return await guardSupabase(() async {
      final json = await _catalog.search(
        SupabaseSearchRepository.request(
          '',
          const SearchFilters(),
          null,
          placeIds: ids.take(_page).toList(),
        ).withLimit(_page),
      );
      final answer = SearchAnswerDto.fromJson(json);
      return [
        ...demo.valueOrNull!,
        for (final place in answer.places)
          _mapper.summary(place, isFavorite: true),
      ];
    });
  }
}
