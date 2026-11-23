import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_core/horelia_core.dart';

/// The places a client saved (spec 002, contracts/repositories.md).
abstract interface class FavoritesRepository {
  /// Saves the place, or removes it when it was saved. Answers the new
  /// state. A guest gets `UnauthenticatedFailure`: saving needs an account.
  Future<Result<bool>> toggle(String placeId);

  /// The saved places, nearest first, each with its next free time. A guest
  /// gets `UnauthenticatedFailure`.
  Future<Result<List<PlaceSummary>>> list();

  /// Every place saved or removed from now on, whichever screen did it, so
  /// the hearts and the list of Favoritos never disagree.
  Stream<FavoriteChange> changes();
}
