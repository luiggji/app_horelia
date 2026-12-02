import 'package:horelia_cliente/features/discover/data/repositories/supabase_search_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [HomeRepository] with the real catalog on (spec 004, contracts/app.md):
/// the niches with a listed place (Q2a) and "Perto de você" come from the
/// public reads; the greeting, the next appointment, "Agendar de novo", the
/// reminder and the notifications stay in the demonstration (R17).
class CatalogHomeRepository implements HomeRepository {
  CatalogHomeRepository({
    required this._demo,
    required this._catalog,
    required this._mapper,
    this._location = const UnknownLocationRepository(),
    this._isSaved = _nothingSaved,
  });

  final HomeRepository _demo;
  final PublicCatalogService _catalog;
  final PublicCatalogMapper _mapper;
  final LocationRepository _location;
  final IsSavedPlace _isSaved;

  static bool? _nothingSaved(String _) => null;

  /// How many places "Perto de você" shows.
  static const int nearbyCount = 10;

  @override
  Future<Result<HomeFeed>> getHome() async {
    final demo = await _demo.getHome();
    if (demo case Failure(:final failure)) return Failure(failure);
    final feed = demo.valueOrNull!;
    final real = await guardSupabase(() async {
      final position = await _location.currentPosition();
      final near = position == null
          ? null
          : (
              latitude: PublicCatalogService.roundCoordinate(position.latitude),
              longitude: PublicCatalogService.roundCoordinate(
                position.longitude,
              ),
            );
      // Both at once; the first error is the one told (not a
      // `ParallelWaitError`, which `guardSupabase` would not know).
      final answers = await Future.wait<Object>([
        _catalog.listTaxonomy(),
        _catalog.search(
          SupabaseSearchRepository.request(
            '',
            SearchFilters(
              sort: near == null ? SearchSort.relevance : SearchSort.nearest,
            ),
            near,
          ).withLimit(nearbyCount),
        ),
      ]);
      final taxonomy = answers[0] as List<Map<String, Object?>>;
      final search = answers[1] as Map<String, Object?>;
      final answer = SearchAnswerDto.fromJson(search);
      return feed.copyWith(
        niches: [
          for (final json in taxonomy)
            if (NicheDto.fromJson(json) case final niche
                when niche.listedPlaceCount > 0)
              _mapper.niche(niche),
        ],
        nearby: [
          for (final place in answer.places)
            _mapper.summary(
              place,
              isFavorite: _isSaved(place.id) ?? place.isFavorite,
            ),
        ],
      );
    });
    return real;
  }
}
