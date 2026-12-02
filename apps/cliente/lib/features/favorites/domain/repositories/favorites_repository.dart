import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_core/horelia_core.dart';

/// The places a client saved, kept in her account (spec 007,
/// contracts/app.md, research R1).
abstract interface class FavoritesRepository {
  /// How many places one page of [list] brings.
  static const int pageSize = 20;

  /// Saves the place ([favorite] true) or removes it (false), and answers
  /// the state it ended in. It is a choice, not a toggle: taps on the same
  /// place close together end in the last one (FR-003).
  ///
  /// The change goes out on [changes] at once, before the answer; when it
  /// fails, the way back goes out too and the failure is returned. A guest
  /// gets `UnauthenticatedFailure`; an account at the limit gets
  /// `ConflictFailure(favorites_limit_reached)`.
  Future<Result<bool>> choose(String placeId, {required bool favorite});

  /// The saved places from [offset], the most recently saved first, with
  /// the total. A guest gets `UnauthenticatedFailure`.
  Future<Result<FavoritesPage>> list({int offset = 0});

  /// Every place saved or removed from now on, whichever screen did it, so
  /// the hearts and the list of Favoritos never disagree (FR-002).
  Stream<FavoriteChange> changes();
}
