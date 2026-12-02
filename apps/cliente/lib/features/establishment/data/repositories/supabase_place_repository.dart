import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// What the client just chose for the heart of a place, while it is still on
/// its way to her account (spec 007, research R1); null to show what the
/// database answered (`is_favorite`).
typedef IsSavedPlace = bool? Function(String placeId);

/// Whether [value] is a UUID, the shape of every id of the real catalog. A
/// link with anything else is not found here, without asking the database.
bool isCatalogId(String value) => _uuid.hasMatch(value);

final RegExp _uuid = RegExp(
  '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
  r'[0-9a-fA-F]{12}$',
);

/// [PlaceRepository] of the real catalog (spec 004, contracts/app.md): the
/// public reads, through `guardSupabase` (ADR-0019). What the database does
/// not show (not approved, paused, taken down, gone) answers
/// `NotFoundFailure`, the same for all of them (FR-011, FR-062).
class SupabasePlaceRepository implements PlaceRepository {
  SupabasePlaceRepository({
    required this._catalog,
    required this._mapper,
    this._location = const UnknownLocationRepository(),
    this._isSaved = _nothingSaved,
  });

  final PublicCatalogService _catalog;
  final PublicCatalogMapper _mapper;
  final LocationRepository _location;
  final IsSavedPlace _isSaved;

  static bool? _nothingSaved(String _) => null;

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

  /// [read] of the database turned into the entity by [map]; a null answer
  /// is `NotFoundFailure`.
  Future<Result<T>> _one<D, T>(
    Future<Map<String, Object?>?> Function() read,
    D Function(Map<String, dynamic> json) parse,
    T Function(D dto) map,
  ) async {
    final answer = await guardSupabase(() async {
      final json = await read();
      return json == null ? null : parse(json);
    });
    switch (answer) {
      case Failure(:final failure):
        return Failure(failure);
      case Success(value: null):
        return const Failure(NotFoundFailure());
      case Success(:final value?):
        // An answer out of the contract (a profile without its zone) is a
        // failure, never an exception out of the repository.
        try {
          return Success(map(value));
        } on FormatException catch (error, stackTrace) {
          return Failure(
            UnexpectedFailure(cause: error, stackTrace: stackTrace),
          );
        }
    }
  }

  @override
  Future<Result<Place>> getPlace(String slug) async {
    final near = await _near();
    final answer = await _one(
      () => _catalog.getPlace(slug, near: near),
      PublicPlaceDto.fromJson,
      (dto) =>
          _mapper.place(dto, isFavorite: _isSaved(dto.id) ?? dto.isFavorite),
    );
    // A link with an address too long to be one is not found, like any
    // other address that is not there (rule 15).
    if (answer case Failure(
      failure: ConflictFailure(code: ConflictCodes.invalidFilter),
    )) {
      return const Failure(NotFoundFailure());
    }
    return answer;
  }

  @override
  Future<Result<List<Service>>> getServices(String placeId) async {
    if (!isCatalogId(placeId)) return const Success([]);
    return await guardSupabase(() async {
      final items = await _catalog.listServices(placeId);
      return [
        for (final json in items)
          _mapper.service(PublicServiceDto.fromJson(json)),
      ];
    });
  }

  @override
  Future<Result<Service>> getService(String id) async {
    if (!isCatalogId(id)) return const Failure(NotFoundFailure());
    return await _one(
      () => _catalog.getService(id),
      PublicServiceDto.fromJson,
      _mapper.service,
    );
  }

  @override
  Future<Result<List<Professional>>> getTeam(String placeId) async {
    if (!isCatalogId(placeId)) return const Success([]);
    return await guardSupabase(() async {
      final items = await _catalog.listTeam(placeId);
      return [
        for (final json in items)
          _mapper.professional(PublicStaffDto.fromJson(json)),
      ];
    });
  }

  @override
  Future<Result<Professional>> getProfessional(String id) async {
    if (!isCatalogId(id)) return const Failure(NotFoundFailure());
    return await _one(
      () => _catalog.getStaffMember(id),
      PublicStaffDto.fromJson,
      _mapper.professional,
    );
  }

  /// Reviews come with their own spec: a real place has none yet.
  @override
  Future<Result<PlaceReviews>> getReviews(String placeId) async =>
      const Success(PlaceReviews.none);
}
