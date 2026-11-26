import 'dart:async';

import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// The saved places of the demonstration, kept in memory.
class DemoFavorites {
  final Set<String> placeIds = {
    for (final place in DemoPlaces.all)
      if (place.favorite) place.id,
  };
}

/// Whether the client, signed in, saved [placeId] in the memory of the
/// demonstration: the hearts of the real places too, until the favorites
/// spec (P3 of the plan of spec 004).
bool isDemoSaved(DemoController demo, String placeId) =>
    demo.session.value == DemoSession.signedIn &&
    demo.memory(DemoFavorites.new).placeIds.contains(placeId);

/// [FavoritesRepository] of the demonstration: saves in memory, and only
/// with an account.
class DemoFavoritesRepository implements FavoritesRepository {
  DemoFavoritesRepository(this._demo);

  final DemoController _demo;

  /// What the client booked, as the agenda of the places sees it: the next
  /// free time on the cards leaves it out.
  List<Appointment> get _booked =>
      _demo.memory(() => DemoAppointments(_demo.clock.nowUtc())).appointments;
  final StreamController<FavoriteChange> _changes =
      StreamController<FavoriteChange>.broadcast();

  bool get _signedIn => _demo.session.value == DemoSession.signedIn;

  @override
  Future<Result<bool>> toggle(String placeId) async {
    final answer = await _demo.respond(() {});
    if (answer case Failure(:final failure)) return Failure(failure);
    if (!_signedIn) return const Failure(UnauthenticatedFailure());
    final saved = _demo.memory(DemoFavorites.new).placeIds;
    if (!saved.remove(placeId)) saved.add(placeId);
    final isFavorite = saved.contains(placeId);
    _changes.add((placeId: placeId, isFavorite: isFavorite));
    return Success(isFavorite);
  }

  @override
  Future<Result<List<PlaceSummary>>> list() async {
    final answer = await _demo.respondList(() {
      final now = _demo.clock.nowUtc();
      final saved = _demo.memory(DemoFavorites.new).placeIds;
      return [
        for (final place in DemoPlaces.all)
          if (saved.contains(place.id))
            place.summary(now, isFavorite: true, booked: _booked),
      ];
    });
    if (answer is Success && !_signedIn) {
      return const Failure(UnauthenticatedFailure());
    }
    return answer;
  }

  @override
  Stream<FavoriteChange> changes() => _changes.stream;

  /// Ends the stream of changes, with the app.
  Future<void> dispose() => _changes.close();
}
