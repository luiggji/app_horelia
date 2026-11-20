import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_core/horelia_core.dart';

part 'discover_state.freezed.dart';

/// How Descobrir shows the places.
enum DiscoverLayout { list, map }

/// The quick filters above the results (CLI-12).
enum QuickFilter { availableToday, nearest, bestRated, openNow }

/// Descobrir. Every state keeps what was searched ([query], [filters]) and
/// how it is shown ([layout]).
@freezed
sealed class DiscoverState with _$DiscoverState {
  /// Before the first search.
  const factory DiscoverState.initial({
    @Default('') String query,
    @Default(SearchFilters()) SearchFilters filters,
    @Default(DiscoverLayout.list) DiscoverLayout layout,
  }) = DiscoverInitial;

  /// Searching (CLI-15a).
  const factory DiscoverState.loading({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
  }) = DiscoverLoading;

  /// Places found (CLI-12, CLI-16). [selectedPlaceId] is the pin chosen on
  /// the map.
  const factory DiscoverState.success({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    required SearchResults results,
    String? selectedPlaceId,
  }) = DiscoverSuccess;

  /// Nothing found (CLI-15b).
  const factory DiscoverState.empty({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    required SearchResults results,
  }) = DiscoverEmpty;

  /// The search failed (CLI-15c without connection, CLI-15d otherwise).
  const factory DiscoverState.failure({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    required AppFailure failure,
  }) = DiscoverFailure;

  const DiscoverState._();

  /// Whether a quick filter is on.
  bool isOn(QuickFilter quick) => switch (quick) {
    QuickFilter.availableToday => filters.when == SearchWhen.today,
    QuickFilter.nearest => filters.sort == SearchSort.nearest,
    QuickFilter.bestRated => filters.sort == SearchSort.bestRated,
    QuickFilter.openNow => filters.openNow,
  };
}
