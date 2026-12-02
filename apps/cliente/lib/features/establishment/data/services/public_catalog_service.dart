/// Calls one Postgres function of the Data API and returns its decoded JSON.
/// The Supabase client always calls functions by `POST`, so the client's
/// position never goes in an address (FR-046).
typedef CatalogRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// The public address of a file of the `catalog-media` bucket, from its
/// path (`storage.from('catalog-media').getPublicUrl`).
typedef MediaUrl = String Function(String path);

/// Where the real catalog is read: the eight functions and the bucket of
/// the photos. The app builds it from its Supabase client; tests give
/// fakes.
class CatalogSource {
  const CatalogSource({required this.rpc, required this.mediaUrl});

  final CatalogRpc rpc;
  final MediaUrl mediaUrl;
}

/// A point on the map, in degrees.
typedef GeoPoint = ({double latitude, double longitude});

/// What the Descobrir asks the search for (contracts/public-read.md,
/// `search_public_places`). A null field leaves the default of the function.
class CatalogSearchRequest {
  const CatalogSearchRequest({
    this.text,
    this.near,
    this.maxDistanceKm,
    this.minPriceCents,
    this.maxPriceCents,
    this.goesToClient = false,
    this.wheelchairAccessible = false,
    this.openNow = false,
    this.when = 'any',
    this.sort = 'relevance',
    this.areaCenter,
    this.areaRadiusMeters,
    this.placeIds,
    this.minRating,
    this.limit = 20,
    this.offset = 0,
  });

  final String? text;

  /// Where the client is; rounded before it leaves the app.
  final GeoPoint? near;
  final int? maxDistanceKm;
  final int? minPriceCents;

  /// Null is "or more", the end of the price ruler.
  final int? maxPriceCents;
  final bool goesToClient;
  final bool wheelchairAccessible;
  final bool openNow;

  /// "Quando": `any`, `today` or `tomorrow`; the search answers by the free
  /// times of the agenda (spec 005, research R19).
  final String when;

  /// `relevance`, `nearest`, `best_rated` or `lowest_price`.
  final String sort;

  /// "Buscar nesta área" of the map.
  final GeoPoint? areaCenter;
  final int? areaRadiusMeters;

  /// Only these places (the favorites, P3 of the plan).
  final List<String>? placeIds;

  /// Only places rated at least this (4.0 or 4.5; spec 007, answer P1).
  final double? minRating;
  final int limit;
  final int offset;

  /// The same search, with [count] places per page.
  CatalogSearchRequest withLimit(int count) => CatalogSearchRequest(
    text: text,
    near: near,
    maxDistanceKm: maxDistanceKm,
    minPriceCents: minPriceCents,
    maxPriceCents: maxPriceCents,
    goesToClient: goesToClient,
    wheelchairAccessible: wheelchairAccessible,
    openNow: openNow,
    when: when,
    sort: sort,
    areaCenter: areaCenter,
    areaRadiusMeters: areaRadiusMeters,
    placeIds: placeIds,
    minRating: minRating,
    limit: count,
    offset: offset,
  );
}

/// The public reads of the catalog (spec 004, contracts/public-read.md): the
/// only way the app of the client reads salons, services, team and photos.
/// It only wraps the functions; the repositories turn the answers into
/// entities and the errors into failures (`guardSupabase`, ADR-0019).
class PublicCatalogService {
  const PublicCatalogService(this._rpc);

  final CatalogRpc _rpc;

  /// Three decimal places, about 110 m: the precision the lists need and no
  /// more (FR-046, ADR-0028).
  static double roundCoordinate(double degrees) =>
      (degrees * 1000).roundToDouble() / 1000;

  /// The niches and the types of service of Horélia.
  Future<List<Map<String, Object?>>> listTaxonomy() async =>
      _list(await _rpc('list_public_taxonomy', const {}));

  /// The search of the Descobrir.
  Future<Map<String, Object?>> search(CatalogSearchRequest request) async {
    final params = <String, Object?>{
      'p_query': ?_text(request.text),
      ..._point('p_latitude', 'p_longitude', request.near),
      'p_max_distance_km': ?request.maxDistanceKm,
      'p_min_price_cents': ?request.minPriceCents,
      'p_max_price_cents': ?request.maxPriceCents,
      'p_goes_to_client': request.goesToClient,
      'p_wheelchair_accessible': request.wheelchairAccessible,
      'p_open_now': request.openNow,
      if (request.when != 'any') 'p_when': request.when,
      'p_sort': request.sort,
      if (request.areaCenter case final center?) ...{
        'p_area_latitude': center.latitude,
        'p_area_longitude': center.longitude,
        'p_area_radius_m': ?request.areaRadiusMeters,
      },
      'p_place_ids': ?request.placeIds,
      'p_min_rating': ?request.minRating,
      'p_limit': request.limit,
      'p_offset': request.offset,
    };
    return _map(await _rpc('search_public_places', params)) ?? const {};
  }

  /// Suggestions while typing, from two letters.
  Future<Map<String, Object?>> suggest(String text, {GeoPoint? near}) async =>
      _map(
        await _rpc('suggest_public_search', {
          'p_query': text,
          ..._point('p_latitude', 'p_longitude', near),
        }),
      ) ??
      const {};

  /// The profile of an approved place, or null.
  Future<Map<String, Object?>?> getPlace(String slug, {GeoPoint? near}) async =>
      _map(
        await _rpc('get_public_place', {
          'p_slug': slug,
          ..._point('p_latitude', 'p_longitude', near),
        }),
      );

  /// The visible services of a place, in its order.
  Future<List<Map<String, Object?>>> listServices(String placeId) async =>
      _list(
        await _rpc('list_public_services', {'p_establishment_id': placeId}),
      );

  /// One visible service, or null.
  Future<Map<String, Object?>?> getService(String serviceId) async =>
      _map(await _rpc('get_public_service', {'p_service_id': serviceId}));

  /// The visible professionals of a place, in its order.
  Future<List<Map<String, Object?>>> listTeam(String placeId) async =>
      _list(await _rpc('list_public_team', {'p_establishment_id': placeId}));

  /// One visible professional, or null.
  Future<Map<String, Object?>?> getStaffMember(String staffMemberId) async =>
      _map(
        await _rpc('get_public_staff_member', {
          'p_staff_member_id': staffMemberId,
        }),
      );

  static String? _text(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  static Map<String, Object?> _point(
    String latitudeKey,
    String longitudeKey,
    GeoPoint? point,
  ) => point == null
      ? const {}
      : {
          latitudeKey: roundCoordinate(point.latitude),
          longitudeKey: roundCoordinate(point.longitude),
        };

  static Map<String, Object?>? _map(Object? value) =>
      value is Map ? Map<String, Object?>.from(value) : null;

  static List<Map<String, Object?>> _list(Object? value) => value is List
      ? [
          for (final item in value)
            if (item is Map) Map<String, Object?>.from(item),
        ]
      : const [];
}
