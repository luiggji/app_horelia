import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/domain/repositories/search_repository.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';

/// Descobrir (CLI-12 to CLI-16): the search, its filters, and the list or
/// the map of what was found.
class DiscoverViewModel extends Cubit<DiscoverState> {
  DiscoverViewModel(
    this._search,
    FavoritesRepository favorites,
    AuthRepository auth, {
    DiscoverOptions options = const DiscoverOptions(),
    FavoriteHearts? hearts,
  }) : _hearts = hearts ?? FavoriteHearts(favorites, auth),
       super(DiscoverState.initial(options: options)) {
    // The hearts depend on who is using the app: search again when it
    // changes, once there is something on screen.
    _session = auth.watchSession().listen((_) {
      if (state is! DiscoverInitial) unawaited(retry());
    });
    // A heart tapped on another screen (Favoritos, Início) shows here too.
    _favoriteChanges = favorites.changes().listen(
      (change) => _mark(change.placeId, favorite: change.isFavorite),
    );
  }

  final SearchRepository _search;

  /// The hearts of the results, and the place a guest wanted to save.
  final FavoriteHearts _hearts;
  late final StreamSubscription<AuthSession> _session;
  late final StreamSubscription<FavoriteChange> _favoriteChanges;

  @override
  Future<void> close() async {
    await _session.cancel();
    await _favoriteChanges.cancel();
    await super.close();
  }

  // Only the answer of the latest search is shown.
  int _request = 0;

  /// Searches. What is not given stays as it was.
  Future<void> search({
    String? query,
    SearchFilters? filters,
    DiscoverLayout? layout,
  }) async {
    final request = ++_request;
    final options = state.options;
    // New words search the whole city again: the part of the map chosen
    // for the old ones does not carry over (rule 14).
    final newWords = query != null && query != state.query;
    final asked =
        filters ??
        (newWords ? state.filters.copyWith(area: null) : state.filters);
    final searched = (
      query: query ?? state.query,
      // Without free times, no day is asked for (P2).
      filters: options.freeTime ? asked : asked.copyWith(when: SearchWhen.any),
      layout: layout ?? state.layout,
    );
    emit(
      DiscoverState.loading(
        query: searched.query,
        filters: searched.filters,
        layout: searched.layout,
        options: options,
        locationKnown: state.locationKnown,
      ),
    );
    final result = await _search.search(searched.query, searched.filters);
    if (isClosed || request != _request) return;
    // "Mais perto" or a distance without the location: the same search
    // without them, and the chips off (Q10a).
    if (result
        case Failure(
          failure: ConflictFailure(code: ConflictCodes.locationRequired),
        )
        when _needsLocation(searched.filters)) {
      emit(state.copyWith(locationKnown: false));
      await search(filters: _withoutLocation(searched.filters));
      return;
    }
    emit(switch (result) {
      Success(:final value) when value.places.isEmpty => DiscoverState.empty(
        query: searched.query,
        filters: searched.filters,
        layout: state.layout,
        results: value,
        options: options,
        locationKnown: value.locationKnown,
      ),
      Success(:final value) => DiscoverState.success(
        query: searched.query,
        filters: searched.filters,
        layout: state.layout,
        results: value,
        selectedPlaceId: value.places.first.id,
        options: options,
        locationKnown: value.locationKnown,
      ),
      Failure(:final failure) => DiscoverState.failure(
        query: searched.query,
        filters: searched.filters,
        layout: state.layout,
        failure: failure,
        options: options,
        locationKnown: state.locationKnown,
      ),
    });
  }

  static bool _needsLocation(SearchFilters filters) =>
      filters.sort == SearchSort.nearest || filters.maxDistanceKm != null;

  static SearchFilters _withoutLocation(SearchFilters filters) =>
      filters.copyWith(
        sort: filters.sort == SearchSort.nearest
            ? SearchSort.relevance
            : filters.sort,
        maxDistanceKm: null,
      );

  /// Searches again with the same words and filters.
  Future<void> retry() => search();

  /// Shows the list or the map of the same results. Without the map, the
  /// list stays.
  void setLayout(DiscoverLayout layout) {
    if (layout == DiscoverLayout.map && !state.options.map) return;
    emit(state.copyWith(layout: layout));
  }

  /// Turns a quick filter on or off and searches again.
  Future<void> toggleQuick(QuickFilter quick) {
    final on = !state.isOn(quick);
    final filters = state.filters;
    return search(
      filters: switch (quick) {
        QuickFilter.availableToday => filters.copyWith(
          when: on ? SearchWhen.today : SearchWhen.any,
        ),
        QuickFilter.nearest => filters.copyWith(
          sort: on ? SearchSort.nearest : SearchSort.relevance,
        ),
        QuickFilter.bestRated => filters.copyWith(
          sort: on ? SearchSort.bestRated : SearchSort.relevance,
        ),
        QuickFilter.openNow => filters.copyWith(openNow: on),
      },
    );
  }

  /// Back to no filter, keeping the words.
  Future<void> clearFilters() => search(filters: const SearchFilters());

  /// Any day instead of only today ("Ver os próximos dias", CLI-15b).
  Future<void> showNextDays() =>
      search(filters: state.filters.copyWith(when: SearchWhen.any));

  /// Searches again only in the part of the map the client is looking at
  /// ("Buscar nesta área", US-030), with the same words and filters.
  Future<void> searchArea(SearchArea area) =>
      search(filters: state.filters.copyWith(area: area));

  /// Chooses a pin on the map.
  void selectPlace(String placeId) {
    if (state case final DiscoverSuccess current) {
      emit(current.copyWith(selectedPlaceId: placeId));
    }
  }

  /// The heart of a place was tapped, on the list or on the map. It changes
  /// at once, here and on every screen, and goes back if the place could
  /// not be saved (FR-002, FR-003). A guest is invited to sign in, and the
  /// place is saved when she comes back ([resumeFavorite]).
  Future<FavoriteTap> tapFavorite(String placeId) async {
    final current = state;
    if (current is! DiscoverSuccess) return FavoriteTap.ignored;
    final shown = current.results.places.where((place) => place.id == placeId);
    if (shown.isEmpty) return FavoriteTap.ignored;
    return await _hearts.tap(
      placeId,
      isFavorite: shown.first.isFavorite,
      screen: _screen,
    );
  }

  /// Back from the entry flow opened by a heart: saves the place when she
  /// signed in, forgets it when she closed the invitation (FR-007).
  Future<FavoriteTap> resumeFavorite() => _hearts.resume(screen: _screen);

  FavoriteScreen get _screen => state.layout == DiscoverLayout.map
      ? FavoriteScreen.map
      : FavoriteScreen.discover;

  void _mark(String placeId, {required bool favorite}) {
    if (state case final DiscoverSuccess current) {
      emit(
        current.copyWith(
          results: _marked(current.results, placeId, favorite: favorite),
        ),
      );
    }
  }

  SearchResults _marked(
    SearchResults results,
    String placeId, {
    required bool favorite,
  }) => results.copyWith(
    places: [
      for (final place in results.places)
        if (place.id == placeId)
          place.copyWith(isFavorite: favorite)
        else
          place,
    ],
  );
}
