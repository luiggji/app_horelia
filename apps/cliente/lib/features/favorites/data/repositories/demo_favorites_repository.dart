import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The saved places of the demonstration, kept in memory.
class DemoFavorites {
  final Set<String> placeIds = {
    for (final place in DemoPlaces.all)
      if (place.favorite) place.id,
  };
}

/// [FavoritesRepository] of the demonstration: saves in memory, and only
/// with an account.
class DemoFavoritesRepository implements FavoritesRepository {
  DemoFavoritesRepository(this._demo);

  final DemoController _demo;

  @override
  Future<Result<bool>> toggle(String placeId) async {
    final answer = await _demo.respond(() {});
    if (answer case Failure(:final failure)) return Failure(failure);
    if (_demo.session.value != DemoSession.signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    final saved = _demo.memory(DemoFavorites.new).placeIds;
    if (!saved.remove(placeId)) saved.add(placeId);
    return Success(saved.contains(placeId));
  }
}
