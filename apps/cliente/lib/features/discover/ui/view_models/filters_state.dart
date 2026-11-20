import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_core/horelia_core.dart';

part 'filters_state.freezed.dart';

/// The filters sheet (CLI-13). Every state keeps the [filters] being
/// chosen; they only reach the search when the client confirms.
@freezed
sealed class FiltersState with _$FiltersState {
  /// Just opened; how many places match is not known yet.
  const factory FiltersState.initial({required SearchFilters filters}) =
      FiltersInitial;

  /// Counting the places for the new choice.
  const factory FiltersState.loading({required SearchFilters filters}) =
      FiltersLoading;

  /// [total] places match ("Ver 8 lugares").
  const factory FiltersState.success({
    required SearchFilters filters,
    required int total,
  }) = FiltersSuccess;

  /// No place matches this choice.
  const factory FiltersState.empty({required SearchFilters filters}) =
      FiltersEmpty;

  /// The places could not be counted; the filters can still be applied.
  const factory FiltersState.failure({
    required SearchFilters filters,
    required AppFailure failure,
  }) = FiltersFailure;
}
