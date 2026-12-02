import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The favorites functions of the database for the client (spec 007,
/// contracts/rpc-cliente.md): it only wraps them; the repository reads the
/// answers and turns the errors into failures (`guardSupabase`, ADR-0019).
class FavoritesService {
  /// The service over [_rpc]; tests pass a fake server.
  FavoritesService(this._rpc, {required this._accountId});

  /// The service over the Supabase client.
  factory FavoritesService.supabase(SupabaseClient client) => FavoritesService(
    (function, params) => client.rpc<Object?>(function, params: params),
    accountId: () => client.auth.currentUser?.id,
  );

  final CatalogRpc _rpc;
  final String? Function() _accountId;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// `set_favorite`: saves or removes the place, and answers the state it
  /// ended in.
  Future<Object?> setFavorite(String placeId, {required bool favorite}) => _rpc(
    'set_favorite',
    {'p_establishment_id': placeId, 'p_favorite': favorite},
  );

  /// `list_my_favorites`: one page of the saved places that are public.
  /// The position, when known, is only for the distance, already rounded
  /// (spec 004, FR-046).
  Future<Object?> listMine({
    required int limit,
    required int offset,
    GeoPoint? near,
  }) => _rpc('list_my_favorites', {
    'p_latitude': near?.latitude,
    'p_longitude': near?.longitude,
    'p_limit': limit,
    'p_offset': offset,
  });
}
