import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Favoritos (CLI-50): the places the client saved.
class FavoritesViewModel extends Cubit<FavoritesState> {
  FavoritesViewModel(this._favorites, AuthRepository auth)
    : super(const FavoritesState.initial()) {
    // A guest has no list, and each account has its own.
    _session = auth.watchSession().listen((_) => unawaited(load()));
    // A heart tapped on Início, Descobrir or a place changes this list too.
    _changes = _favorites.changes().listen(_onChanged);
  }

  final FavoritesRepository _favorites;
  late final StreamSubscription<AuthSession> _session;
  late final StreamSubscription<FavoriteChange> _changes;

  // The place taken out last and where it was, for "Desfazer".
  ({PlaceSummary place, int index})? _lastRemoved;

  @override
  Future<void> close() async {
    await _session.cancel();
    await _changes.cancel();
    await super.close();
  }

  /// Loads the list, also to try again.
  Future<void> load() async {
    emit(const FavoritesState.loading());
    await _refresh();
  }

  /// Takes a place out of the list at once; it comes back if it could not
  /// be removed. Answers whether it is out.
  Future<bool> remove(String placeId) async {
    final before = _places;
    final index = before?.indexWhere((place) => place.id == placeId) ?? -1;
    if (before == null || index < 0) return false;
    _lastRemoved = (place: before[index], index: index);
    emit(_showing(_without(before, placeId)));
    final removed = before[index];
    final result = await _favorites.toggle(placeId);
    if (isClosed) return false;
    if (result case Success(value: false)) return true;
    if (_lastRemoved?.place.id == placeId) _lastRemoved = null;
    // Only this place comes back, into the list as it is now: another one
    // may have left it meanwhile.
    final current = _places;
    if (current != null && !current.any((place) => place.id == placeId)) {
      final at = math.min(index, current.length);
      emit(_showing([...current.take(at), removed, ...current.skip(at)]));
    }
    return false;
  }

  /// Saves again the place taken out last, where it was ("Desfazer").
  Future<void> undoRemove() async {
    // The notice with "Desfazer" outlives the screen for a few seconds.
    if (isClosed) return;
    final removed = _lastRemoved;
    final current = _places ?? const <PlaceSummary>[];
    if (removed == null || current.any((p) => p.id == removed.place.id)) {
      return;
    }
    _lastRemoved = null;
    emit(
      _showing([
        ...current.take(removed.index),
        removed.place,
        ...current.skip(removed.index),
      ]),
    );
    final result = await _favorites.toggle(removed.place.id);
    if (isClosed) return;
    if (result case Success(value: true)) return;
    emit(_showing(_without(_places ?? current, removed.place.id)));
  }

  Future<void> _refresh() async {
    final result = await _favorites.list();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _showing(value),
      Failure(failure: UnauthenticatedFailure()) =>
        const FavoritesState.guest(),
      Failure(:final failure) => FavoritesState.failure(failure),
    });
  }

  void _onChanged(FavoriteChange change) {
    final places = _places;
    if (places == null) return;
    final listed = places.any((place) => place.id == change.placeId);
    if (!change.isFavorite && listed) {
      emit(_showing(_without(places, change.placeId)));
    } else if (change.isFavorite && !listed) {
      // Saved somewhere else: the list has to bring its card.
      unawaited(_refresh());
    }
  }

  /// The list on screen; null while there is none (loading, guest, failure).
  List<PlaceSummary>? get _places => switch (state) {
    FavoritesSuccess(:final places) => places,
    FavoritesEmpty() => const [],
    _ => null,
  };

  FavoritesState _showing(List<PlaceSummary> places) => places.isEmpty
      ? const FavoritesState.empty()
      : FavoritesState.success(places);

  List<PlaceSummary> _without(List<PlaceSummary> places, String placeId) => [
    for (final place in places)
      if (place.id != placeId) place,
  ];
}
