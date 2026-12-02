import 'dart:async';

import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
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
/// with an account. With the real catalog on, it keeps the hearts of the
/// demonstration places (spec 007, T090); nothing here calls the database.
class DemoFavoritesRepository implements FavoritesRepository {
  DemoFavoritesRepository(this._demo);

  final DemoController _demo;

  /// What the client booked, as the agenda of the places sees it: the next
  /// free time on the cards leaves it out.
  List<Appointment> get _booked =>
      _demo.memory(() => DemoAppointments(_demo.clock.nowUtc())).appointments;
  final StreamController<FavoriteChange> _changes =
      StreamController<FavoriteChange>.broadcast();

  // The taps of a place still waiting for the answer, and the state before
  // the first of them.
  final Map<String, ({bool before, int count})> _waiting = {};

  bool get _signedIn => _demo.session.value == DemoSession.signedIn;

  @override
  Future<Result<bool>> choose(String placeId, {required bool favorite}) async {
    // A guest saves nothing: the screen invites her to sign in (FR-007).
    if (!_signedIn) return const Failure(UnauthenticatedFailure());
    final saved = _demo.memory(DemoFavorites.new).placeIds;
    final burst = _waiting[placeId] ??= (
      before: saved.contains(placeId),
      count: 0,
    );
    _waiting[placeId] = (before: burst.before, count: burst.count + 1);
    // The heart changes at once, everywhere (FR-002, FR-003).
    _set(saved, placeId, favorite: favorite);
    final answer = await _demo.respond(() => favorite);
    final left = _waiting[placeId]!;
    if (left.count > 1) {
      // A later tap is still waiting: its answer decides.
      _waiting[placeId] = (before: left.before, count: left.count - 1);
      return answer;
    }
    _waiting.remove(placeId);
    // The last of the taps failed: back to how it was before the first.
    if (answer is Failure) _set(saved, placeId, favorite: left.before);
    return answer;
  }

  void _set(Set<String> saved, String placeId, {required bool favorite}) {
    if (favorite) {
      saved.add(placeId);
    } else {
      saved.remove(placeId);
    }
    _changes.add((placeId: placeId, isFavorite: favorite));
  }

  @override
  Future<Result<FavoritesPage>> list({int offset = 0}) async {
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
    return switch (answer) {
      Success(value: final places) => Success(
        FavoritesPage(
          places: places
              .skip(offset)
              .take(FavoritesRepository.pageSize)
              .toList(),
          total: places.length,
        ),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Stream<FavoriteChange> changes() => _changes.stream;

  /// Ends the stream of changes, with the app.
  Future<void> dispose() => _changes.close();
}
