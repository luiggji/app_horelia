import 'dart:async';

import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// How a tap on a heart ended, for the screen that asked.
enum FavoriteTap {
  /// Saved or removed.
  done,

  /// A guest tapped it: the entry flow comes, and the place is saved when
  /// she comes back signed in (FR-007).
  needsSignIn,

  /// The account has the sign-up still to finish: the sign-up comes first
  /// (FR-008), and the place is saved when she comes back.
  needsProfile,

  /// The account already keeps 500 places; the heart went back.
  limitReached,

  /// It could not be saved; the heart went back (FR-003).
  failed,

  /// Nothing to do: no tap waiting.
  ignored,
}

/// Where the heart was tapped, for the `favorite_set` event (FR-042).
enum FavoriteScreen { home, discover, map, place, favorites }

/// A place a guest wanted to save, kept in the memory of the screen while
/// she goes through the entry flow (spec 007, contracts/app.md). Nothing
/// goes to the server before she is back signed in.
typedef PendingFavorite = ({String placeId});

/// The heart of the places on a screen (Início, Descobrir, a place): the
/// account check, the choice and the place a guest wanted to save. The
/// hearts themselves follow [FavoritesRepository.changes], which every
/// choice updates at once and takes back when it fails (FR-002, FR-003).
class FavoriteHearts {
  FavoriteHearts(
    this._favorites,
    this._auth, {
    this._analytics = const DisabledAnalytics(),
  });

  final FavoritesRepository _favorites;
  final AuthRepository _auth;
  final Analytics _analytics;

  PendingFavorite? _pending;

  /// The place waiting for the guest to sign in, if any.
  PendingFavorite? get pending => _pending;

  /// The heart of [placeId], shown [isFavorite], was tapped on [screen].
  Future<FavoriteTap> tap(
    String placeId, {
    required bool isFavorite,
    required FavoriteScreen screen,
  }) async {
    final session = await _auth.currentSession();
    switch (session) {
      case Success(value: AuthSession.signedIn):
        break;
      case Success(value: AuthSession.needsProfile):
        if (!isFavorite) _pending = (placeId: placeId);
        return FavoriteTap.needsProfile;
      case Success() || Failure():
        if (!isFavorite) _pending = (placeId: placeId);
        return FavoriteTap.needsSignIn;
    }
    _pending = null;
    final favorite = !isFavorite;
    unawaited(
      _analytics.track(
        'favorite_set',
        properties: {'favorite': favorite, 'screen': screen.name},
      ),
    );
    return _outcome(
      placeId,
      favorite: favorite,
      result: await _favorites.choose(placeId, favorite: favorite),
    );
  }

  /// Back from the entry flow: saves the place she wanted when she is now
  /// signed in with the sign-up done; otherwise (she closed the invitation)
  /// forgets it, with nothing saved (FR-007).
  Future<FavoriteTap> resume({required FavoriteScreen screen}) async {
    final pending = _pending;
    _pending = null;
    if (pending == null) return FavoriteTap.ignored;
    final session = await _auth.currentSession();
    if (session case Success(value: AuthSession.signedIn)) {
      unawaited(
        _analytics.track(
          'favorite_set',
          properties: {'favorite': true, 'screen': screen.name},
        ),
      );
      return _outcome(
        pending.placeId,
        favorite: true,
        result: await _favorites.choose(pending.placeId, favorite: true),
      );
    }
    return FavoriteTap.ignored;
  }

  /// Forgets the place a guest wanted, without saving it.
  void discard() => _pending = null;

  FavoriteTap _outcome(
    String placeId, {
    required bool favorite,
    required Result<bool> result,
  }) {
    switch (result) {
      case Success():
        return FavoriteTap.done;
      case Failure(failure: UnauthenticatedFailure()):
        // The session ended meanwhile: she signs in again.
        if (favorite) _pending = (placeId: placeId);
        return FavoriteTap.needsSignIn;
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.profileIncomplete),
      ):
        if (favorite) _pending = (placeId: placeId);
        return FavoriteTap.needsProfile;
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.favoritesLimitReached),
      ):
        return FavoriteTap.limitReached;
      case Failure():
        return FavoriteTap.failed;
    }
  }
}
