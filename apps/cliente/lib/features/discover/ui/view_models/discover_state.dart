import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_core/horelia_core.dart';

part 'discover_state.freezed.dart';

/// How Descobrir shows the places.
enum DiscoverLayout { list, map }

/// What this Descobrir offers. With the real catalog before spec 005 there
/// is no free time to search by (P2), and without the key of the real map
/// the map is not offered (Q11).
@freezed
abstract class DiscoverOptions with _$DiscoverOptions {
  const factory DiscoverOptions({
    /// "Horário hoje" and "Quando".
    @Default(true) bool freeTime,

    /// The switch between the list and the map.
    @Default(true) bool map,

    /// The map is the real one (Google Maps, US-030), not the illustrated
    /// one of the demonstration.
    @Default(false) bool realMap,
  }) = _DiscoverOptions;
}

/// The quick filters above the results (CLI-12).
enum QuickFilter { availableToday, nearest, bestRated, openNow }

/// Descobrir. Every state keeps what was searched ([query], [filters]), how
/// it is shown ([layout]), what is offered ([options]) and whether the
/// location was known ([locationKnown]).
@freezed
sealed class DiscoverState with _$DiscoverState {
  /// Before the first search.
  const factory DiscoverState.initial({
    @Default('') String query,
    @Default(SearchFilters()) SearchFilters filters,
    @Default(DiscoverLayout.list) DiscoverLayout layout,
    @Default(DiscoverOptions()) DiscoverOptions options,

    /// Whether the last search knew where the client is (Q10a).
    @Default(true) bool locationKnown,
  }) = DiscoverInitial;

  /// Searching (CLI-15a).
  const factory DiscoverState.loading({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    @Default(DiscoverOptions()) DiscoverOptions options,

    /// Whether the last search knew where the client is (Q10a).
    @Default(true) bool locationKnown,
  }) = DiscoverLoading;

  /// Places found (CLI-12, CLI-16). [selectedPlaceId] is the pin chosen on
  /// the map.
  const factory DiscoverState.success({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    required SearchResults results,
    String? selectedPlaceId,
    @Default(DiscoverOptions()) DiscoverOptions options,

    /// Whether the last search knew where the client is (Q10a).
    @Default(true) bool locationKnown,
  }) = DiscoverSuccess;

  /// Nothing found (CLI-15b).
  const factory DiscoverState.empty({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    required SearchResults results,
    @Default(DiscoverOptions()) DiscoverOptions options,

    /// Whether the last search knew where the client is (Q10a).
    @Default(true) bool locationKnown,
  }) = DiscoverEmpty;

  /// The search failed (CLI-15c without connection, CLI-15d otherwise).
  const factory DiscoverState.failure({
    required String query,
    required SearchFilters filters,
    required DiscoverLayout layout,
    required AppFailure failure,
    @Default(DiscoverOptions()) DiscoverOptions options,

    /// Whether the last search knew where the client is (Q10a).
    @Default(true) bool locationKnown,
  }) = DiscoverFailure;

  const DiscoverState._();

  /// The quick filters offered: without free times, no "Horário hoje".
  List<QuickFilter> get quickFilters => [
    for (final quick in QuickFilter.values)
      if (quick != QuickFilter.availableToday || options.freeTime) quick,
  ];

  /// Whether [quick] can be tapped: "Mais perto" needs the location.
  bool canUse(QuickFilter quick) =>
      quick != QuickFilter.nearest || locationKnown;

  /// Whether a quick filter is on.
  bool isOn(QuickFilter quick) => switch (quick) {
    QuickFilter.availableToday => filters.when == SearchWhen.today,
    QuickFilter.nearest => filters.sort == SearchSort.nearest,
    QuickFilter.bestRated => filters.sort == SearchSort.bestRated,
    QuickFilter.openNow => filters.openNow,
  };
}
