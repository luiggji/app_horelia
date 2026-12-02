import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_state.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';

/// What a tap on the round button of a service did.
enum ServiceToggle {
  /// It went into the booking.
  added,

  /// It left the booking.
  removed,

  /// It has options to choose first: its own screen comes (CLI-21).
  needsOptions,

  /// There is no place on screen to add it to.
  ignored,
}

/// The profile of a place (CLI-20 to CLI-25): the place itself, the heart
/// and the services the client is choosing to book.
class PlaceViewModel extends Cubit<PlaceState> {
  PlaceViewModel(
    this._places,
    FavoritesRepository favorites,
    AuthRepository auth, {
    required this._slug,
    FavoriteHearts? hearts,
  }) : _hearts = hearts ?? FavoriteHearts(favorites, auth),
       super(const PlaceState.initial()) {
    // The heart depends on who is using the app: ask again when it changes,
    // keeping what was chosen.
    _session = auth.watchSession().listen((_) {
      if (state is PlaceSuccess) unawaited(_refresh());
    });
    // A heart tapped on another screen (Favoritos, Início, Descobrir) shows
    // here too.
    _favoriteChanges = favorites.changes().listen((change) {
      final current = state;
      if (current is PlaceSuccess && current.place.id == change.placeId) {
        _mark(favorite: change.isFavorite);
      }
    });
  }

  final PlaceRepository _places;

  /// The heart of the place, and the place a guest wanted to save.
  final FavoriteHearts _hearts;
  final String _slug;
  late final StreamSubscription<AuthSession> _session;
  late final StreamSubscription<FavoriteChange> _favoriteChanges;

  @override
  Future<void> close() async {
    await _session.cancel();
    await _favoriteChanges.cancel();
    await super.close();
  }

  /// Opens the place.
  Future<void> load() async {
    emit(const PlaceState.loading());
    final result = await _places.getPlace(_slug);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => PlaceState.success(place: value),
      Failure(:final failure) => PlaceState.failure(failure),
    });
  }

  Future<void> _refresh() async {
    final result = await _places.getPlace(_slug);
    if (isClosed) return;
    if (state case final PlaceSuccess current) {
      if (result case Success(:final value)) {
        emit(current.copyWith(place: value));
      }
    }
  }

  /// The heart of the place was tapped. It changes at once, here and on
  /// every screen, and goes back if the place could not be saved (FR-002,
  /// FR-003). A guest is invited to sign in, and the place is saved when
  /// she comes back ([resumeFavorite]).
  Future<FavoriteTap> tapFavorite() async {
    final current = state;
    if (current is! PlaceSuccess) return FavoriteTap.ignored;
    return await _hearts.tap(
      current.place.id,
      isFavorite: current.place.isFavorite,
      screen: FavoriteScreen.place,
    );
  }

  /// Back from the entry flow opened by the heart: saves the place when she
  /// signed in, forgets it when she closed the invitation (FR-007).
  Future<FavoriteTap> resumeFavorite() =>
      _hearts.resume(screen: FavoriteScreen.place);

  void _mark({required bool favorite}) {
    if (state case final PlaceSuccess current
        when current.place.isFavorite != favorite) {
      emit(
        current.copyWith(place: current.place.copyWith(isFavorite: favorite)),
      );
    }
  }

  /// Adds [service] to the booking, or removes it when it is there. A
  /// service with options is not added from here: the client chooses them
  /// on its own screen, which answers with [choose].
  ServiceToggle toggleService(Service service) {
    final current = state;
    if (current is! PlaceSuccess) return ServiceToggle.ignored;
    if (current.selection.hasService(service.id)) {
      remove(service.id);
      return ServiceToggle.removed;
    }
    if (service.hasOptions) return ServiceToggle.needsOptions;
    choose(ServiceChoice(service: service));
    return ServiceToggle.added;
  }

  /// Puts [choice] in the booking, in the place of an earlier choice of the
  /// same service.
  void choose(ServiceChoice choice) {
    if (state case final PlaceSuccess current) {
      final replaces = current.selection.hasService(choice.service.id);
      emit(
        current.copyWith(
          selection: [
            for (final item in current.selection)
              if (item.service.id == choice.service.id) choice else item,
            if (!replaces) choice,
          ],
        ),
      );
    }
  }

  /// Takes a service out of the booking.
  void remove(String serviceId) {
    if (state case final PlaceSuccess current) {
      emit(
        current.copyWith(
          selection: [
            for (final item in current.selection)
              if (item.service.id != serviceId) item,
          ],
        ),
      );
    }
  }
}
