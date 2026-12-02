import 'dart:async';

import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/favorites/data/mappers/favorites_mapper.dart';
import 'package:horelia_cliente/features/favorites/data/models/favorites_models.dart';
import 'package:horelia_cliente/features/favorites/data/services/favorites_service.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';

/// [FavoritesRepository] of the account, on the database (spec 007,
/// contracts/app.md, research R1).
///
/// Taps on the same place within [window] of each other go as one call,
/// with the last choice. The change goes out on [changes] at once; when the
/// call fails, the last state the database confirmed (before the first of
/// those taps, or the answer of an earlier call of them) goes out too and
/// every one of them gets the failure (FR-003). Calls of one place never
/// overlap: a tap that comes while one is on its way waits for it, so the
/// last tap always wins, whatever the order the answers come in.
class SupabaseFavoritesRepository implements FavoritesRepository {
  SupabaseFavoritesRepository({
    required this._service,
    required this._mapper,
    this._location = const UnknownLocationRepository(),
    this.window = const Duration(milliseconds: 300),
  });

  final FavoritesService _service;
  final FavoritesMapper _mapper;
  final LocationRepository _location;

  /// How long taps on the same place are joined for.
  final Duration window;

  final StreamController<FavoriteChange> _changes =
      StreamController<FavoriteChange>.broadcast();

  final Map<String, _Pending> _pending = {};

  /// What the client last chose for [placeId] while it is still on its way
  /// to the database; null when nothing is. The reads of the catalog show
  /// it instead of what the database had a moment before.
  bool? localChoice(String placeId) => _pending[placeId]?.choice;

  @override
  Future<Result<bool>> choose(String placeId, {required bool favorite}) {
    if (_service.accountId == null) {
      // A guest saves nothing: the screen invites her to sign in (FR-007).
      return Future.value(const Failure(UnauthenticatedFailure()));
    }
    final pending = _pending.putIfAbsent(
      placeId,
      () => _Pending(before: !favorite),
    )..choice = favorite;
    final answer = Completer<Result<bool>>();
    pending.waiting.add(answer);
    _changes.add((placeId: placeId, isFavorite: favorite));
    pending.timer?.cancel();
    pending.timer = Timer(window, () {
      pending.timer = null;
      unawaited(_send(placeId, pending));
    });
    return answer.future;
  }

  Future<void> _send(String placeId, _Pending pending) async {
    if (pending.sending) return;
    pending.sending = true;
    final sent = pending.choice;
    final result = await guardSupabase(() async {
      final json = await _service.setFavorite(placeId, favorite: sent);
      return _mapper.chosen(
        FavoriteSetDto.fromJson(json! as Map<String, dynamic>),
      );
    });
    pending.sending = false;
    // What the database confirmed is what a later failure goes back to.
    if (result case Success(:final value)) pending.before = value;
    // A tap came meanwhile: its own timer sends it, or this sends it now.
    if (pending.timer != null) return;
    if (result is Success<bool> && pending.choice != sent) {
      return await _send(placeId, pending);
    }
    _pending.remove(placeId);
    switch (result) {
      case Success(:final value):
        if (value != sent) _changes.add((placeId: placeId, isFavorite: value));
      case Failure():
        _changes.add((placeId: placeId, isFavorite: pending.before));
    }
    for (final answer in pending.waiting) {
      answer.complete(result);
    }
  }

  @override
  Future<Result<FavoritesPage>> list({int offset = 0}) async {
    if (_service.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    final position = await _location.currentPosition();
    return await guardSupabase(() async {
      final json = await _service.listMine(
        limit: FavoritesRepository.pageSize,
        offset: offset,
        near: position == null
            ? null
            // Rounded here too, whatever the source (spec 004, FR-046).
            : (
                latitude: PublicCatalogService.roundCoordinate(
                  position.latitude,
                ),
                longitude: PublicCatalogService.roundCoordinate(
                  position.longitude,
                ),
              ),
      );
      final page = _mapper.page(
        FavoritesAnswerDto.fromJson(json! as Map<String, dynamic>),
      );
      return page.copyWith(
        places: [
          // A heart taken off a moment ago, still on its way, stays off.
          for (final place in page.places)
            if (localChoice(place.id) ?? true) place,
        ],
      );
    });
  }

  @override
  Stream<FavoriteChange> changes() => _changes.stream;

  /// Ends the stream of changes and the waiting taps, with the app.
  Future<void> dispose() async {
    for (final pending in _pending.values) {
      pending.timer?.cancel();
    }
    _pending.clear();
    await _changes.close();
  }
}

/// The taps of one place not yet answered.
class _Pending {
  _Pending({required this.before}) : choice = !before;

  /// What a failure goes back to: the state before the first of them, then
  /// each answer the database gives while more of them are sent.
  bool before;

  /// The last choice.
  bool choice;

  /// Runs out [SupabaseFavoritesRepository.window] after the last tap.
  Timer? timer;

  /// Whether a call is on its way.
  bool sending = false;

  /// Every tap waiting for the answer.
  final List<Completer<Result<bool>>> waiting = [];
}
