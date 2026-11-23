import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/favorite_toggle.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/domain/repositories/home_repository.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// Início (CLI-10 with an account, CLI-11 for a guest).
class HomeViewModel extends Cubit<HomeState> {
  HomeViewModel(
    this._home,
    this._favorites,
    AuthRepository auth,
    NotificationsRepository notifications,
  ) : super(const HomeState.initial()) {
    // Início differs for a guest and for an account: reload when it changes.
    _session = auth.watchSession().listen((_) => unawaited(load()));
    // A heart tapped on another screen (Favoritos, Descobrir) shows here too.
    _favoriteChanges = _favorites.changes().listen((change) {
      final feed = _feed;
      if (feed == null) return;
      emit(
        _showing(_marked(feed, change.placeId, favorite: change.isFavorite)),
      );
    });
    // The dot on the bell leaves as the notifications are read.
    _unread = notifications.watchUnreadCount().listen((count) {
      final feed = _feed;
      if (feed == null || feed.isGuest) return;
      emit(_showing(feed.copyWith(unreadNotifications: count)));
    });
  }

  final HomeRepository _home;
  final FavoritesRepository _favorites;
  late final StreamSubscription<AuthSession> _session;
  late final StreamSubscription<FavoriteChange> _favoriteChanges;
  late final StreamSubscription<int> _unread;

  @override
  Future<void> close() async {
    await _session.cancel();
    await _favoriteChanges.cancel();
    await _unread.cancel();
    await super.close();
  }

  /// Loads Início, also to try again or to refresh.
  Future<void> load() async {
    emit(const HomeState.loading());
    final result = await _home.getHome();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _showing(value),
      Failure(:final failure) => HomeState.failure(failure),
    });
  }

  /// Saves or removes a place. The heart changes at once and goes back if
  /// the place could not be saved.
  Future<FavoriteToggle> toggleFavorite(String placeId) async {
    final before = _feed;
    if (before == null) return FavoriteToggle.failed;
    final wasFavorite = before.nearby
        .firstWhere((place) => place.id == placeId)
        .isFavorite;
    emit(_showing(_marked(before, placeId, favorite: !wasFavorite)));
    final result = await _favorites.toggle(placeId);
    if (isClosed) return FavoriteToggle.failed;
    final current = _feed ?? before;
    switch (result) {
      case Success(:final value):
        emit(_showing(_marked(current, placeId, favorite: value)));
        return FavoriteToggle.done;
      case Failure(:final failure):
        emit(_showing(_marked(current, placeId, favorite: wasFavorite)));
        return failure is UnauthenticatedFailure
            ? FavoriteToggle.needsSignIn
            : FavoriteToggle.failed;
    }
  }

  HomeFeed? get _feed => switch (state) {
    HomeSuccess(:final feed) || HomeEmpty(:final feed) => feed,
    _ => null,
  };

  HomeState _showing(HomeFeed feed) =>
      feed.nearby.isEmpty ? HomeState.empty(feed) : HomeState.success(feed);

  HomeFeed _marked(HomeFeed feed, String placeId, {required bool favorite}) =>
      feed.copyWith(
        nearby: [
          for (final place in feed.nearby)
            if (place.id == placeId)
              place.copyWith(isFavorite: favorite)
            else
              place,
        ],
      );
}
