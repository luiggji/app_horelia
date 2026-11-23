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

  /// The saved places, nearest first.
  const factory FavoritesState.success(List<PlaceSummary> places) =
      FavoritesSuccess;

  /// Nothing saved yet.
  const factory FavoritesState.empty() = FavoritesEmpty;

  /// A guest: saving a place needs an account.
  const factory FavoritesState.guest() = FavoritesGuest;

  /// The list could not load.
  const factory FavoritesState.failure(AppFailure failure) = FavoritesFailure;
}
