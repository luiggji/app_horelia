import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Favoritos (CLI-50): the places the client saved in her account, the
/// most recently saved first (spec 007, FR-004 and FR-005).
class FavoritesViewModel extends Cubit<FavoritesState> {
  FavoritesViewModel(
    this._favorites,
    AuthRepository auth, {
    this._analytics = const DisabledAnalytics(),
  }) : super(const FavoritesState.initial()) {
    // A guest has no list, and each account has its own: it reloads when
    // she comes back signed in (flow rule 16).
    _session = auth.watchSession().listen((_) => unawaited(load()));
    // A heart tapped on Início, Descobrir or a place changes this list too,
    // and so does a removal here that failed and came back.
    _changes = _favorites.changes().listen(_onChanged);
  }

  final FavoritesRepository _favorites;
  final Analytics _analytics;
  late final StreamSubscription<AuthSession> _session;
  late final StreamSubscription<FavoriteChange> _changes;

  // The place taken out last and where it was, for "Desfazer".
  ({PlaceSummary place, int index})? _lastRemoved;

  // Only the answer of the latest load is shown.
  int _request = 0;

  @override
  Future<void> close() async {
    await _session.cancel();
    await _changes.cancel();
    await super.close();
  }

  /// Loads the first page, also to try again.
  Future<void> load() async {
    emit(const FavoritesState.loading());
    await _refresh();
  }

  /// Brings the next page, when there is one and none is on its way. It
  /// fails quietly: the list stays, and scrolling again asks again.
  Future<void> loadMore() async {
    final current = state;
    if (current is! FavoritesSuccess ||
        current.loadingMore ||
        !current.hasMore) {
      return;
    }
    final request = _request;
    emit(current.copyWith(loadingMore: true));
    final result = await _favorites.list(offset: current.places.length);
    if (isClosed || request != _request) return;
    final now = state;
    if (now is! FavoritesSuccess) return;
    switch (result) {
      case Success(:final value):
        final known = {for (final place in now.places) place.id};
        emit(
          FavoritesState.success(
            places: [
              ...now.places,
              for (final place in value.places)
                if (!known.contains(place.id)) place,
            ],
            total: value.total,
          ),
        );
      case Failure():
        emit(now.copyWith(loadingMore: false));
    }
  }

  /// Takes a place out, without asking (FR-005). The card leaves at once,
  /// and comes back if it could not be removed. Answers whether it is out.
  Future<bool> remove(String placeId) async {
    final places = _places;
    final index = places?.indexWhere((place) => place.id == placeId) ?? -1;
    if (places == null || index < 0) return false;
    _lastRemoved = (place: places[index], index: index);
    _track(favorite: false);
    final result = await _favorites.choose(placeId, favorite: false);
    if (isClosed) return false;
    if (result case Success(value: false)) return true;
    return false;
  }

  /// Saves again the place taken out last, where it was ("Desfazer", for
  /// the 4 seconds of the notice).
  Future<void> undoRemove() async {
    // The notice with "Desfazer" outlives the screen for a few seconds.
    if (isClosed) return;
    final removed = _lastRemoved;
    if (removed == null || _isListed(removed.place.id)) return;
    _track(favorite: true);
    // The card comes back through the change, where it was.
    await _favorites.choose(removed.place.id, favorite: true);
  }

  void _track({required bool favorite}) => unawaited(
    _analytics.track(
      'favorite_set',
      properties: {
        'favorite': favorite,
        'screen': FavoriteScreen.favorites.name,
      },
    ),
  );

  Future<void> _refresh() async {
    final request = ++_request;
    final result = await _favorites.list();
    if (isClosed || request != _request) return;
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
    final listed = _isListed(change.placeId);
    final total = _total;
    if (!change.isFavorite && listed) {
      if (places.length == 1 && total > 1) {
        // The last card loaded left, and more are saved: bring them.
        unawaited(_refresh());
      }
      emit(
        _showing(
          FavoritesPage(
            places: [
              for (final place in places)
                if (place.id != change.placeId) place,
            ],
            total: math.max(0, total - 1),
          ),
        ),
      );
    } else if (change.isFavorite && !listed) {
      final removed = _lastRemoved;
      if (removed != null && removed.place.id == change.placeId) {
        // "Desfazer", or a removal that failed: back where it was.
        _lastRemoved = null;
        final at = math.min(removed.index, places.length);
        emit(
          _showing(
            FavoritesPage(
              places: [...places.take(at), removed.place, ...places.skip(at)],
              total: total + 1,
            ),
          ),
        );
      } else {
        // Saved somewhere else: the list has to bring its card.
        unawaited(_refresh());
      }
    }
  }

  bool _isListed(String placeId) =>
      _places?.any((place) => place.id == placeId) ?? false;

  /// The list on screen; null while there is none (loading, guest, failure).
  List<PlaceSummary>? get _places => switch (state) {
    FavoritesSuccess(:final places) => places,
    FavoritesEmpty() => const [],
    _ => null,
  };

  int get _total => switch (state) {
    FavoritesSuccess(:final total) => total,
    _ => 0,
  };

  FavoritesState _showing(FavoritesPage page) => page.places.isEmpty
      ? const FavoritesState.empty()
      : FavoritesState.success(
          places: page.places,
          total: math.max(page.total, page.places.length),
        );
}
