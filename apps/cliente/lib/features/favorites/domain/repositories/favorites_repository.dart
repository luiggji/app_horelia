import 'package:horelia_core/horelia_core.dart';

/// The places a client saved (spec 002, contracts/repositories.md). The list
/// itself comes with the favorites flow.
abstract interface class FavoritesRepository {
  /// Saves the place, or removes it when it was saved. Answers the new
  /// state. A guest gets `UnauthenticatedFailure`: saving needs an account.
  Future<Result<bool>> toggle(String placeId);
}
