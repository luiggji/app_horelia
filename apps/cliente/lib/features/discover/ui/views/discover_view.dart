import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
import 'package:horelia_cliente/features/discover/ui/widgets/discover_map.dart';
import 'package:horelia_cliente/features/discover/ui/widgets/google_discover_map.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_summary_card.dart';
import 'package:horelia_cliente/features/favorites/ui/widgets/favorite_tap_outcome.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Descobrir (CLI-12, CLI-15a to CLI-15d, CLI-16): the search with its quick
/// filters and the places found, as a list or on the map.
class DiscoverView extends StatelessWidget {
  const DiscoverView({this.query, this.map = false, this.filters, super.key});

  /// What to search for when the screen opens (`/discover?q=`).
  final String? query;

  /// Opens on the map (`/discover?map=true`).
  final bool map;

  /// The filters to search with, as a sheet a link opened chose them.
  final SearchFilters? filters;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<DiscoverViewModel>(),
    child: DiscoverContent(
      query: query,
      map: map,
      filters: filters,
      clock: getIt<Clock>(),
    ),
  );
}

class DiscoverContent extends StatefulWidget {
  const DiscoverContent({
    required this.clock,
    this.query,
    this.map = false,
    this.filters,
    this.searchOnOpen = true,
    super.key,
  });

  final Clock clock;
  final String? query;
  final bool map;

  /// The filters to search with; null keeps the ones on the screen.
  final SearchFilters? filters;

  /// Searches as the screen opens. The page goldens turn it off to show a
  /// given state.
  final bool searchOnOpen;

  @override
  State<DiscoverContent> createState() => _DiscoverContentState();
}

class _DiscoverContentState extends State<DiscoverContent> {
  // The city of the last results, shown while a new search loads.
  String? _city;

  // The last places found, kept on the real map while a new search loads,
  // so the map stays where the client left it ("Buscar nesta área").
  SearchResults? _shown;

  DiscoverViewModel get _viewModel => context.read<DiscoverViewModel>();

  DiscoverLayout get _askedLayout =>
      widget.map ? DiscoverLayout.map : DiscoverLayout.list;

  @override
  void initState() {
    super.initState();
    _remember(_viewModel.state);
    if (widget.searchOnOpen) unawaited(_searchAsked());
  }

  /// Keeps the city and the places of the last answer.
  void _remember(DiscoverState state) {
    switch (state) {
      case DiscoverSuccess(:final results):
        _city = results.cityName;
        _shown = results;
      case DiscoverEmpty(:final results):
        _city = results.cityName;
        _shown = null;
      case DiscoverFailure():
        _shown = null;
      case DiscoverInitial() || DiscoverLoading():
        break;
    }
  }

  Future<void> _searchAsked() => _viewModel.search(
    query: widget.query ?? '',
    filters: widget.filters,
    layout: _askedLayout,
  );

  @override
  void didUpdateWidget(DiscoverContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another screen sent a new search here (a type of service on Início, a
    // suggestion of the search screen, "ver no mapa").
    if (oldWidget.query != widget.query ||
        oldWidget.map != widget.map ||
        oldWidget.filters != widget.filters) {
      unawaited(_searchAsked());
    }
  }

  Future<void> _openSearch(String query) async {
    await SearchRoute(q: query.isEmpty ? null : query).push<void>(context);
  }

  Future<void> _openFilters(DiscoverState state) async {
    final chosen = await FiltersRoute(
      $extra: FiltersArgs(query: state.query, filters: state.filters),
    ).push<SearchFilters>(context);
    if (chosen != null && mounted) {
      unawaited(_viewModel.search(filters: chosen));
    }
  }

  Future<void> _toggleFavorite(PlaceSummary place) async {
    final outcome = await _viewModel.tapFavorite(place.id);
    if (!mounted) return;
    await showFavoriteTapOutcome(
      context,
      outcome,
      resume: _viewModel.resumeFavorite,
    );
  }

  void _openPlace(PlaceSummary place) =>
      unawaited(PlaceRoute(slug: place.slug).push<void>(context));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<DiscoverViewModel, DiscoverState>(
      listener: (context, state) => _remember(state),
      builder: (context, state) {
        final activeFilters = state.filters.sheetOnlyCount;
        final onMap = state.layout == DiscoverLayout.map;
        final mapShown =
            onMap && (state is DiscoverSuccess || _keepsMap(state));
        return ColoredBox(
          color: colors.offWhite,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HTopBar.tab(
                title: l10n.tabDiscover,
                // Without the real map, only the list (Q11).
                trailing: !state.options.map
                    ? null
                    : HSegmentedControl<DiscoverLayout>(
                        semanticLabel: l10n.discoverViewToggle,
                        value: state.layout,
                        onChanged: _viewModel.setLayout,
                        segments: [
                          HSegment(
                            value: DiscoverLayout.list,
                            label: l10n.viewList,
                            icon: HoreliaIcons.list,
                          ),
                          HSegment(
                            value: DiscoverLayout.map,
                            label: l10n.viewMap,
                            icon: HoreliaIcons.map,
                          ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.listMargin,
                  HoreliaSpacing.s4,
                  HoreliaSpacing.listMargin,
                  0,
                ),
                child: Row(
                  spacing: HoreliaSpacing.s10,
                  children: [
                    Expanded(
                      child: HSearchField.button(
                        hintText: l10n.searchHint,
                        value: state.query,
                        clearLabel: l10n.searchClear,
                        onPressed: () => unawaited(_openSearch(state.query)),
                        onClear: () => unawaited(_viewModel.search(query: '')),
                      ),
                    ),
                    HRoundButton(
                      icon: HoreliaIcons.filters,
                      label: activeFilters > 0
                          ? l10n.filtersActive(activeFilters)
                          : l10n.filtersLabel,
                      badge: activeFilters > 0,
                      onPressed: () => unawaited(_openFilters(state)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              Semantics(
                container: true,
                label: l10n.quickFiltersLabel,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: HoreliaSpacing.listMargin,
                  ),
                  child: Row(
                    spacing: HoreliaSpacing.s8,
                    children: [
                      for (final quick in state.quickFilters)
                        HChip(
                          label: switch (quick) {
                            QuickFilter.availableToday => l10n.quickToday,
                            QuickFilter.nearest => l10n.quickNearest,
                            QuickFilter.bestRated => l10n.quickBestRated,
                            QuickFilter.openNow => l10n.quickOpenNow,
                          },
                          selected: state.isOn(quick),
                          // "Mais perto" is off without the location.
                          onPressed: state.canUse(quick)
                              ? () => unawaited(_viewModel.toggleQuick(quick))
                              : null,
                        ),
                    ],
                  ),
                ),
              ),
              if (!mapShown)
                _resultsLine(l10n, colors, state)
              else
                const SizedBox(height: HoreliaSpacing.s8),
              Expanded(child: _body(context, l10n, state)),
            ],
          ),
        );
      },
    );
  }

  /// The city and how many places were found (a block while it loads).
  Widget _resultsLine(
    AppLocalizations l10n,
    HoreliaColors colors,
    DiscoverState state,
  ) {
    final city = switch (state) {
      DiscoverSuccess(:final results) ||
      DiscoverEmpty(:final results) => results.cityName,
      _ => _city,
    };
    final count = switch (state) {
      DiscoverSuccess(:final results) => Text(
        l10n.placesCount(results.total),
        style: HoreliaTextStyles.body.copyWith(color: colors.muted),
      ),
      DiscoverLoading() => const HDelayedLoading(
        child: HSkeleton(width: 72, height: 12),
      ),
      _ => null,
    };
    if (city == null && count == null || state is DiscoverFailure) {
      return const SizedBox(height: HoreliaSpacing.s8);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s10,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s10,
      ),
      child: Row(
        spacing: HoreliaSpacing.s6,
        children: [
          if (city != null) ...[
            Icon(
              HoreliaIcons.place,
              size: HoreliaSizes.iconSm,
              color: colors.raspberry,
            ),
            Expanded(
              child: Text(
                city,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ] else
            const Spacer(),
          ?count,
        ],
      ),
    );
  }

  /// A new search on the real map: the map stays, with the last places,
  /// until the answer comes.
  bool _keepsMap(DiscoverState state) =>
      state is DiscoverLoading &&
      state.options.realMap &&
      state.layout == DiscoverLayout.map &&
      _shown != null;

  Widget _realMap(
    DiscoverState state,
    SearchResults results,
    String? selectedPlaceId,
    DateTime nowUtc,
  ) => GoogleDiscoverMap(
    results: results,
    selectedPlaceId: selectedPlaceId,
    nowUtc: nowUtc,
    searching: state is DiscoverLoading,
    followResults: state.filters.area == null,
    onSelect: _viewModel.selectPlace,
    onOpen: _openPlace,
    onToggleFavorite: (place) => unawaited(_toggleFavorite(place)),
    onSearchArea: (area) => unawaited(_viewModel.searchArea(area)),
  );

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    DiscoverState state,
  ) {
    final nowUtc = widget.clock.nowUtc();
    if (_keepsMap(state)) return _realMap(state, _shown!, null, nowUtc);
    const listPadding = EdgeInsets.fromLTRB(
      HoreliaSpacing.listMargin,
      0,
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
    );
    switch (state) {
      case DiscoverInitial() || DiscoverLoading():
        return HDelayedLoading(
          child: Semantics(
            label: l10n.discoverSearching,
            liveRegion: true,
            child: ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              padding: listPadding,
              itemCount: 3,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: HoreliaSpacing.s16),
              itemBuilder: (_, _) => const HPlaceCardSkeleton(),
            ),
          ),
        );
      case DiscoverSuccess(:final results, :final selectedPlaceId):
        // Opened on the map by a link, without the real map (Q11).
        if (state.layout == DiscoverLayout.map && !state.options.map) {
          return _centered(
            HStateView(
              icon: HoreliaIcons.map,
              title: l10n.discoverMapUnavailableTitle,
              message: l10n.discoverMapUnavailableMessage,
              actionLabel: l10n.discoverMapUnavailableAction,
              onAction: () => _viewModel.setLayout(DiscoverLayout.list),
            ),
          );
        }
        if (state.layout == DiscoverLayout.map && state.options.realMap) {
          return _realMap(state, results, selectedPlaceId, nowUtc);
        }
        if (state.layout == DiscoverLayout.map) {
          return DiscoverMap(
            results: results,
            selectedPlaceId: selectedPlaceId,
            nowUtc: nowUtc,
            onSelect: _viewModel.selectPlace,
            onOpen: _openPlace,
            onToggleFavorite: (place) => unawaited(_toggleFavorite(place)),
            onSearchArea: () => unawaited(_viewModel.retry()),
          );
        }
        return ListView.separated(
          padding: listPadding,
          itemCount: results.places.length,
          separatorBuilder: (_, _) =>
              const SizedBox(height: HoreliaSpacing.s16),
          itemBuilder: (context, index) {
            final place = results.places[index];
            return PlaceSummaryCard(
              place: place,
              nowUtc: nowUtc,
              onOpen: () => _openPlace(place),
              onToggleFavorite: () => unawaited(_toggleFavorite(place)),
            );
          },
        );
      case DiscoverEmpty(:final results):
        return _centered(_empty(l10n, state, results));
      case DiscoverFailure(:final failure):
        return FailureView(
          failure: failure,
          onRetry: _viewModel.retry,
          secondaryLabel: failure is NetworkFailure ? null : l10n.backToHome,
          onSecondary: () => const HomeRoute().go(context),
        );
    }
  }

  Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));

  /// CLI-15b when only today was asked for; a general "nothing found"
  /// otherwise.
  Widget _empty(
    AppLocalizations l10n,
    DiscoverState state,
    SearchResults results,
  ) {
    final query = state.query.trim();
    final city = results.cityName;
    final today = state.filters.when == SearchWhen.today;
    final alternatives = results.alternatives;
    return HStateView(
      icon: today ? HoreliaIcons.noSlots : HoreliaIcons.search,
      title: today ? l10n.emptyTodayTitle : l10n.emptySearchTitle,
      message: switch ((today, query.isEmpty)) {
        (true, false) => l10n.emptyTodayMessage(query, city),
        (true, true) => l10n.emptyTodayMessageNoQuery(city),
        (false, false) => l10n.emptySearchMessage(query, city),
        (false, true) => l10n.emptySearchMessageNoQuery(city),
      },
      actionLabel: today ? l10n.emptyTodayAction : null,
      onAction: _viewModel.showNextDays,
      secondaryLabel: state.filters.activeCount > 0 ? l10n.clearFilters : null,
      onSecondary: _viewModel.clearFilters,
      footer: alternatives.isEmpty
          ? null
          : Column(
              spacing: HoreliaSpacing.s4,
              children: [
                Text(
                  l10n.emptyAlternatives,
                  style: HoreliaTextStyles.body.copyWith(
                    color: HoreliaColors.of(context).muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: HoreliaSpacing.s8,
                  children: [
                    for (final other in alternatives)
                      HChip(
                        label: other,
                        selected: false,
                        onPressed: () => unawaited(
                          _viewModel.search(
                            query: other,
                            filters: const SearchFilters(),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
