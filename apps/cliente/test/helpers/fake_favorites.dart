import 'dart:async';

import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// A [FavoritesRepository] that behaves as the real one for the screens: a
/// choice goes out on [changes] at once and, when [answer] fails, the way
/// back goes out too (spec 007, contracts/app.md). [gate], when set, holds
/// every answer until it completes.
class FakeFavoritesRepository implements FavoritesRepository {
  final StreamController<FavoriteChange> _changes =
      StreamController<FavoriteChange>.broadcast();

  /// Every choice asked, in order.
  final List<({String placeId, bool favorite})> calls = [];

  /// Every offset [list] was asked for, in order.
  final List<int> offsets = [];

  /// The answer of each choice; saved as chosen by default.
  // ignore: avoid_positional_boolean_parameters
  Result<bool> Function(String placeId, bool favorite) answer = (_, favorite) =>
      Success(favorite);

  /// The answer of each page; nothing saved by default.
  Result<FavoritesPage> Function(int offset) page = (_) =>
      const Success(FavoritesPage.none);

  /// Holds the answers of [choose] and [list] until it completes.
  Completer<void>? gate;

  @override
  Future<Result<bool>> choose(String placeId, {required bool favorite}) async {
    calls.add((placeId: placeId, favorite: favorite));
    _changes.add((placeId: placeId, isFavorite: favorite));
    await gate?.future;
    final result = answer(placeId, favorite);
    if (result is Failure) {
      _changes.add((placeId: placeId, isFavorite: !favorite));
    }
    return result;
  }

  @override
  Future<Result<FavoritesPage>> list({int offset = 0}) async {
    offsets.add(offset);
    await gate?.future;
    return page(offset);
  }

  @override
  Stream<FavoriteChange> changes() => _changes.stream;

  /// A heart changed on another screen.
  void emit(String placeId, {required bool isFavorite}) =>
      _changes.add((placeId: placeId, isFavorite: isFavorite));

  Future<void> dispose() => _changes.close();
}
