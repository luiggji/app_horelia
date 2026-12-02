import 'dart:async';
import 'dart:math' as math;

import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [FavoritesRepository] with the real catalog on (spec 007, T090): the
/// places of the real catalog are saved in the account, and the three
/// demonstration places stay in the memory of the demonstration, which
/// never calls the database. The tab shows the demonstration ones first.
class RoutedFavoritesRepository implements FavoritesRepository {
  RoutedFavoritesRepository({required this._real, required this._demo});

  final FavoritesRepository _real;
  final FavoritesRepository _demo;

  @override
  Future<Result<bool>> choose(String placeId, {required bool favorite}) =>
      (isCatalogId(placeId) ? _real : _demo).choose(
        placeId,
        favorite: favorite,
      );

  @override
  Future<Result<FavoritesPage>> list({int offset = 0}) async {
    final demo = await _demo.list();
    if (demo case Failure(:final failure)) return Failure(failure);
    final shown = demo.valueOrNull!.places;
    final real = await _real.list(offset: math.max(0, offset - shown.length));
    return switch (real) {
      Success(:final value) => Success(
        FavoritesPage(
          places: [if (offset == 0) ...shown, ...value.places],
          total: shown.length + value.total,
        ),
      ),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Stream<FavoriteChange> changes() {
    // One stream of both, for as long as someone listens.
    late final StreamController<FavoriteChange> merged;
    final subscriptions = <StreamSubscription<FavoriteChange>>[];
    merged = StreamController<FavoriteChange>.broadcast(
      onListen: () => subscriptions.addAll([
        _real.changes().listen(merged.add),
        _demo.changes().listen(merged.add),
      ]),
      onCancel: () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
        subscriptions.clear();
      },
    );
    return merged.stream;
  }
}
