import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the filters sheet starts from: the words of the search and the
/// filters in use.
@immutable
class FiltersArgs {
  const FiltersArgs({this.query = '', this.filters = const SearchFilters()});

  final String query;
  final SearchFilters filters;
}

/// Filtros (CLI-13), a sheet over Descobrir. It closes with the chosen
/// `SearchFilters`, or with nothing when dismissed.
class FiltersView extends StatelessWidget {
  const FiltersView({this.args = const FiltersArgs(), super.key});

  final FiltersArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<FiltersViewModel>(
        param1: args.query,
        param2: args.filters,
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: FiltersContent(query: args.query),
  );
}

class FiltersContent extends StatelessWidget {
  const FiltersContent({this.query = '', super.key});

  /// The words of the search, for Descobrir when a link opened the sheet
  /// and there is no screen below it.
  final String query;

  /// Closes with [filters]; a sheet a link opened goes to Descobrir, which
  /// searches with them.
  void _close(BuildContext context, [SearchFilters? filters]) {
    if (context.canPop()) {
      context.pop(filters);
    } else {
      DiscoverRoute(
        q: query.isEmpty ? null : query,
        $extra: filters,
      ).go(context);
    }
  }

  // The price slider moves in steps of R$ 10.
  static const Money _priceStep = Money.fromReais(10);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<FiltersViewModel>();
    return BlocBuilder<FiltersViewModel, FiltersState>(
      builder: (context, state) {
        final filters = state.filters;
        void change(SearchFilters next) => unawaited(viewModel.change(next));
        const lowest = SearchFilters.lowestPrice;
        const highest = SearchFilters.highestPrice;
        final min = filters.minPrice ?? lowest;
        final max = filters.maxPrice ?? highest;
        final divider = Container(
          height: HoreliaSizes.strokeHairline,
          color: colors.line,
        );
        return HPanelSheet(
          title: l10n.filtersLabel,
          closeLabel: l10n.filtersClose,
          onClose: () => _close(context),
          footer: Row(
            spacing: HoreliaSpacing.s8,
            children: [
              HButton.text(
                label: l10n.filtersClear,
                onPressed: () => unawaited(viewModel.clear()),
              ),
              Expanded(
                child: HButton.primary(
                  label: switch (state) {
                    FiltersSuccess(:final total) => l10n.filtersApplyCount(
                      total,
                    ),
                    FiltersEmpty() => l10n.filtersApplyNone,
                    _ => l10n.filtersApply,
                  },
                  loading: state is FiltersLoading,
                  onPressed: state is FiltersLoading || state is FiltersEmpty
                      ? null
                      : () => _close(context, filters),
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HGroupLabel(icon: HoreliaIcons.sort, label: l10n.filterSort),
              const SizedBox(height: HoreliaSpacing.s6),
              Wrap(
                spacing: HoreliaSpacing.s8,
                children: [
                  for (final (sort, label) in [
                    (SearchSort.relevance, l10n.sortRelevance),
                    (SearchSort.nearest, l10n.quickNearest),
                    (SearchSort.bestRated, l10n.quickBestRated),
                    (SearchSort.lowestPrice, l10n.sortLowestPrice),
                  ])
                    HChip(
                      label: label,
                      selected: filters.sort == sort,
                      // "Mais perto" needs the location (Q10a).
                      onPressed:
                          sort == SearchSort.nearest && !state.locationKnown
                          ? null
                          : () => change(filters.copyWith(sort: sort)),
                    ),
                ],
              ),
              // "Nota": at least 4 or 4.5, one at a time (spec 007, P1).
              const SizedBox(height: HoreliaSpacing.s16),
              HGroupLabel(
                icon: HoreliaIcons.rating,
                label: l10n.filtersRatingTitle,
              ),
              const SizedBox(height: HoreliaSpacing.s6),
              Wrap(
                spacing: HoreliaSpacing.s8,
                children: [
                  for (final (rating, label) in [
                    (SearchFilters.minRatings[0], l10n.filtersRating4),
                    (SearchFilters.minRatings[1], l10n.filtersRating45),
                  ])
                    HChip(
                      label: label,
                      selected: filters.minRating == rating,
                      onPressed: () =>
                          unawaited(viewModel.chooseMinRating(rating)),
                    ),
                ],
              ),
              // No free times to search by before spec 005 (P2).
              if (state.freeTime) ...[
                const SizedBox(height: HoreliaSpacing.s16),
                HGroupLabel(
                  icon: HoreliaIcons.calendar,
                  label: l10n.filterWhen,
                ),
                const SizedBox(height: HoreliaSpacing.s6),
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  children: [
                    for (final (day, label) in [
                      (SearchWhen.today, l10n.whenToday),
                      (SearchWhen.tomorrow, l10n.whenTomorrow),
                    ])
                      HChip(
                        label: label,
                        selected: filters.when == day,
                        // A second tap goes back to any day.
                        onPressed: () => change(
                          filters.copyWith(
                            when: filters.when == day ? SearchWhen.any : day,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: HoreliaSpacing.s16),
              HGroupLabel(icon: HoreliaIcons.place, label: l10n.filterDistance),
              const SizedBox(height: HoreliaSpacing.s6),
              Wrap(
                spacing: HoreliaSpacing.s8,
                children: [
                  for (final km in SearchFilters.distances)
                    HChip(
                      label: l10n.distanceInKm('$km'),
                      selected: filters.maxDistanceKm == km,
                      onPressed: !state.locationKnown
                          ? null
                          : () => change(
                              filters.copyWith(
                                maxDistanceKm: filters.maxDistanceKm == km
                                    ? null
                                    : km,
                              ),
                            ),
                    ),
                ],
              ),
              if (!state.locationKnown) ...[
                const SizedBox(height: HoreliaSpacing.s6),
                Text(
                  l10n.filtersLocationOff,
                  style: HoreliaTextStyles.body.copyWith(
                    color: HoreliaColors.of(context).muted,
                  ),
                ),
              ],
              const SizedBox(height: HoreliaSpacing.s16),
              HGroupLabel(
                icon: HoreliaIcons.price,
                label: l10n.filterPrice,
                trailing: l10n.priceRange(min.format(), max.format()),
              ),
              HRangeSlider(
                values: RangeValues(min.cents.toDouble(), max.cents.toDouble()),
                min: lowest.cents.toDouble(),
                max: highest.cents.toDouble(),
                divisions: (highest.cents - lowest.cents) ~/ _priceStep.cents,
                semanticFormatter: (value) =>
                    Money.fromCents(value.round()).format(),
                onChanged: (range) {
                  final from = Money.fromCents(range.start.round());
                  final to = Money.fromCents(range.end.round());
                  change(
                    filters.copyWith(
                      // The ends of the slider mean "no limit".
                      minPrice: from == lowest ? null : from,
                      maxPrice: to == highest ? null : to,
                    ),
                  );
                },
              ),
              divider,
              HSwitchRow(
                label: l10n.filterHomeService,
                value: filters.homeService,
                onChanged: (on) => change(filters.copyWith(homeService: on)),
              ),
              divider,
              HSwitchRow(
                label: l10n.filterWheelchair,
                value: filters.wheelchairAccessible,
                onChanged: (on) =>
                    change(filters.copyWith(wheelchairAccessible: on)),
              ),
            ],
          ),
        );
      },
    );
  }
}
