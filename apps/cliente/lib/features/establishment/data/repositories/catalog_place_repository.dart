import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [PlaceRepository] with the real catalog on (spec 004, contracts/app.md,
/// "Como a demonstração e o real convivem"): the three demonstration places
/// stay in the demonstration, so its appointments still open them, and the
/// rest goes to the real catalog. Real ids are UUIDs and the demonstration
/// ones never are; a slug of one of the three goes to the demonstration
/// (the test salons of the cloud are named "Teste ·", Q12b).
class CatalogPlaceRepository implements PlaceRepository {
  CatalogPlaceRepository({
    required this._demo,
    required this._real,
    required this._demoSlugs,
  });

  final PlaceRepository _demo;
  final PlaceRepository _real;
  final Set<String> _demoSlugs;

  PlaceRepository _byId(String id) => isCatalogId(id) ? _real : _demo;

  @override
  Future<Result<Place>> getPlace(String slug) =>
      (_demoSlugs.contains(slug) ? _demo : _real).getPlace(slug);

  @override
  Future<Result<List<Service>>> getServices(String placeId) =>
      _byId(placeId).getServices(placeId);

  @override
  Future<Result<Service>> getService(String id) => _byId(id).getService(id);

  @override
  Future<Result<List<Professional>>> getTeam(String placeId) =>
      _byId(placeId).getTeam(placeId);

  @override
  Future<Result<Professional>> getProfessional(String id) =>
      _byId(id).getProfessional(id);

  @override
  Future<Result<PlaceReviews>> getReviews(String placeId) =>
      _byId(placeId).getReviews(placeId);
}
