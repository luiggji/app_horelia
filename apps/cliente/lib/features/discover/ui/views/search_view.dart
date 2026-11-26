import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/text/search_text.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Buscar (CLI-14): suggestions of services and places while the client
/// types, and her recent searches before that.
class SearchView extends StatelessWidget {
  const SearchView({this.query, super.key});

  /// What is already in the search (`/discover/search?q=`).
  final String? query;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SearchViewModel>();
      unawaited(viewModel.queryChanged(query ?? ''));
      return viewModel;
    },
    child: SearchContent(query: query ?? ''),
  );
}

class SearchContent extends StatefulWidget {
  const SearchContent({this.query = '', this.autofocus = true, super.key});

  final String query;

  /// Opens the keyboard at once. The page goldens turn it off.
  final bool autofocus;

  @override
  State<SearchContent> createState() => _SearchContentState();
}

class _SearchContentState extends State<SearchContent> {
  late final TextEditingController _text = TextEditingController(
    text: widget.query,
  );

  // What the list shows while newer suggestions load, so it does not blink.
  SearchState? _shown;

  void _remember(SearchState state) {
    if (state is! SearchLoading) _shown = state;
  }

  @override
  void initState() {
    super.initState();
    _remember(context.read<SearchViewModel>().state);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _search(String query) {
    final text = query.trim();
    if (text.isNotEmpty) DiscoverRoute(q: text).go(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<SearchViewModel>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                HoreliaSpacing.s6,
                HoreliaSpacing.s8,
                HoreliaSpacing.listMargin,
                0,
              ),
              child: Row(
                spacing: HoreliaSpacing.s4,
                children: [
                  HIconButton(
                    icon: HoreliaIcons.back,
                    label: l10n.back,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : const HomeRoute().go(context),
                  ),
                  Expanded(
                    child: HSearchField(
                      hintText: l10n.searchHint,
                      clearLabel: l10n.searchClear,
                      controller: _text,
                      autofocus: widget.autofocus,
                      // The public search takes up to 100 characters
                      // (contracts/public-read.md); nothing is cut later.
                      maxLength: searchMaxLength,
                      onChanged: viewModel.queryChanged,
                      onSubmitted: _search,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<SearchViewModel, SearchState>(
                // Every state passes here, even when two arrive between
                // frames, so the list never goes back to the placeholder.
                listener: (context, state) => _remember(state),
                builder: (context, state) =>
                    _body(context, l10n, _shown ?? state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n, SearchState state) {
    final colors = HoreliaColors.of(context);
    const padding = EdgeInsets.fromLTRB(
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s20,
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: HoreliaSpacing.s8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: HoreliaTextStyles.body.copyWith(
            color: colors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
    switch (state) {
      case SearchInitial() || SearchLoading():
        return HDelayedLoading(
          child: Semantics(
            label: l10n.loading,
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              padding: padding,
              children: const [
                HSkeleton(width: 96, height: 14),
                SizedBox(height: HoreliaSpacing.s12),
                HSkeleton(
                  height: HoreliaSizes.listRowTwoLines * 2,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
              ],
            ),
          ),
        );
      case SearchFailure(:final failure):
        return FailureView(
          failure: failure,
          onRetry: () => unawaited(
            context.read<SearchViewModel>().queryChanged(_text.text),
          ),
        );
      case SearchEmpty(:final query):
        return ListView(
          padding: padding,
          children: [
            Text(
              l10n.searchNothing(query.trim()),
              style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
            ),
            const SizedBox(height: HoreliaSpacing.s16),
            HListGroup(
              children: [
                HListRow(
                  icon: HoreliaIcons.search,
                  title: l10n.searchFor(query.trim()),
                  chevron: true,
                  onPressed: () => _search(query),
                ),
              ],
            ),
          ],
        );
      case SearchSuccess(:final query, :final suggestions):
        return ListView(
          padding: padding,
          children: [
            if (suggestions.services.isNotEmpty) ...[
              heading(l10n.searchServices),
              HListGroup(
                children: [
                  for (final service in suggestions.services)
                    HListRow(
                      icon: HoreliaIcons.search,
                      title: service.name,
                      highlight: matchedPrefixLength(service.name, query),
                      trailingText: l10n.serviceSuggestionInfo(
                        service.nicheName,
                        service.placeCount,
                      ),
                      onPressed: () => _search(service.name),
                    ),
                ],
              ),
              const SizedBox(height: HoreliaSpacing.s20),
            ],
            if (suggestions.places.isNotEmpty) ...[
              heading(l10n.searchPlaces),
              HListGroup(
                children: [
                  for (final place in suggestions.places)
                    HListRow(
                      image: imageFromRef(place.coverRef),
                      title: place.name,
                      highlight: matchedPrefixLength(place.name, query),
                      subtitle: joinDetails([
                        ...place.nicheNames,
                        formatDistanceOrNull(l10n, place.distanceMeters),
                      ]),
                      chevron: true,
                      onPressed: () => unawaited(
                        PlaceRoute(slug: place.slug).push<void>(context),
                      ),
                    ),
                ],
              ),
              // The heading below has a link, 48 high.
              const SizedBox(height: HoreliaSpacing.s8),
            ],
            if (suggestions.recent.isNotEmpty) ...[
              _RecentHeading(suggestions: suggestions, heading: heading),
              Wrap(
                spacing: HoreliaSpacing.s8,
                children: [
                  for (final recent in suggestions.recent)
                    HChip(
                      label: recent,
                      icon: HoreliaIcons.time,
                      selected: false,
                      onPressed: () => _search(recent),
                    ),
                ],
              ),
            ],
          ],
        );
    }
  }
}

/// "Buscas recentes" with the link that forgets them.
class _RecentHeading extends StatelessWidget {
  const _RecentHeading({required this.suggestions, required this.heading});

  final SearchSuggestions suggestions;
  final Widget Function(String text) heading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: heading(l10n.searchRecent)),
        HLink(
          label: l10n.searchClearRecent,
          onPressed: context.read<SearchViewModel>().clearRecent,
        ),
      ],
    );
  }
}
