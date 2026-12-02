import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_core/horelia_core.dart';

part 'favorites_state.freezed.dart';

@freezed
sealed class FavoritesState with _$FavoritesState {
  /// Before the first load.
  const factory FavoritesState.initial() = FavoritesInitial;

  /// Loading the saved places.
  const factory FavoritesState.loading() = FavoritesLoading;

  /// The saved places loaded so far, the most recently saved first, and how
  /// many there are in all ([total], for the title). [loadingMore] while the
  /// next page comes.
  const factory FavoritesState.success({
    required List<PlaceSummary> places,
    required int total,
    @Default(false) bool loadingMore,
  }) = FavoritesSuccess;

  /// Nothing saved yet.
  const factory FavoritesState.empty() = FavoritesEmpty;

  /// A guest: saving a place needs an account.
  const factory FavoritesState.guest() = FavoritesGuest;

  /// The list could not load.
  const factory FavoritesState.failure(AppFailure failure) = FavoritesFailure;
}

/// Whether more saved places come after the ones loaded.
extension FavoritesSuccessMore on FavoritesSuccess {
  bool get hasMore => places.length < total;
}
