import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:horelia_cliente/features/favorites/ui/widgets/favorite_place_card.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Favoritos (CLI-50): the places the client saved, each one tap away from
/// booking again.
class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<FavoritesViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: FavoritesContent(clock: getIt<Clock>()),
  );
}

class FavoritesContent extends StatelessWidget {
  const FavoritesContent({required this.clock, super.key});

  /// "Now", for the relative days (hoje, amanhã).
  final Clock clock;

  Future<void> _remove(BuildContext context, PlaceSummary place) async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<FavoritesViewModel>();
    final removed = await viewModel.remove(place.id);
    if (!context.mounted) return;
    if (removed) {
      HToast.show(
        context,
        message: l10n.favoriteRemoved,
        actionLabel: l10n.undo,
        onAction: () => unawaited(viewModel.undoRemove()),
      );
    } else {
      HToast.show(context, message: l10n.favoriteRemoveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<FavoritesViewModel, FavoritesState>(
      builder: (context, state) => Scaffold(
        appBar: HTopBar.tab(
          title: l10n.tabFavorites,
          trailing: switch (state) {
            FavoritesSuccess(:final total) => Text(
              l10n.favoritesCount(total),
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
            _ => null,
          },
        ),
        body: switch (state) {
          FavoritesInitial() ||
          FavoritesLoading() => _FavoritesSkeleton(label: l10n.loading),
          final FavoritesSuccess success => _list(context, success),
          FavoritesEmpty() => _state(
            HStateView(
              icon: HoreliaIcons.favorite,
              title: l10n.favoritesEmptyTitle,
              message: l10n.favoritesEmptyMessage,
              actionLabel: l10n.favoritesEmptyAction,
              onAction: () => const DiscoverRoute().go(context),
            ),
          ),
          FavoritesGuest() => _state(
            AccountOnlyView(
              icon: HoreliaIcons.favorite,
              title: l10n.favoritesGuestTitle,
              message: l10n.favoritesGuestMessage,
            ),
          ),
          FavoritesFailure(:final failure) => _failure(context, l10n, failure),
        },
      ),
    );
  }

  Widget _state(Widget view) =>
      Center(child: SingleChildScrollView(child: view));

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    return FailureView(
      failure: failure,
      onRetry: context.read<FavoritesViewModel>().load,
    );
  }

  Widget _list(BuildContext context, FavoritesSuccess state) {
    final nowUtc = clock.nowUtc();
    final viewModel = context.read<FavoritesViewModel>();
    return NotificationListener<ScrollEndNotification>(
      // Scrolling to the end again asks again, after a page that failed.
      onNotification: (notification) {
        if (notification.metrics.extentAfter == 0) {
          unawaited(viewModel.loadMore());
        }
        return false;
      },
      child: _cards(context, state, nowUtc),
    );
  }

  Widget _cards(BuildContext context, FavoritesSuccess state, DateTime nowUtc) {
    final places = state.places;
    return ListView.separated(
      padding: _listPadding,
      // One more row while more places are saved: reaching it brings them.
      itemCount: places.length + (state.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: HoreliaSpacing.s12),
      itemBuilder: (context, index) {
        if (index == places.length) {
          return _MoreRow(
            onShown: context.read<FavoritesViewModel>().loadMore,
            label: AppLocalizations.of(context).loading,
          );
        }
        final place = places[index];
        return FavoritePlaceCard(
          key: ValueKey(place.id),
          place: place,
          nowUtc: nowUtc,
          onOpen: () =>
              unawaited(PlaceRoute(slug: place.slug).push<void>(context)),
          onRemove: () => unawaited(_remove(context, place)),
        );
      },
    );
  }
}

const EdgeInsets _listPadding = EdgeInsets.fromLTRB(
  HoreliaSpacing.listMargin,
  HoreliaSpacing.s8,
  HoreliaSpacing.listMargin,
  HoreliaSpacing.s24,
);

/// Favoritos while the list loads: the shape of the first cards, in
/// shimmering blocks.
class _FavoritesSkeleton extends StatelessWidget {
  const _FavoritesSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HDelayedLoading(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: ExcludeSemantics(
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: _listPadding,
            itemCount: 3,
            separatorBuilder: (_, _) =>
                const SizedBox(height: HoreliaSpacing.s12),
            itemBuilder: (_, _) => Container(
              padding: const EdgeInsets.all(HoreliaSpacing.s12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: HoreliaRadii.cardRadius,
                boxShadow: HoreliaShadows.card,
              ),
              child: const Row(
                spacing: HoreliaSpacing.s14,
                children: [
                  HSkeleton(
                    width: 96,
                    height: 96,
                    borderRadius: HoreliaRadii.thumbRadius,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s10,
                      children: [
                        FractionallySizedBox(
                          widthFactor: 0.7,
                          child: HSkeleton(),
                        ),
                        FractionallySizedBox(
                          widthFactor: 0.9,
                          child: HSkeleton(height: HoreliaSkeletonSizes.line),
                        ),
                        FractionallySizedBox(
                          widthFactor: 0.5,
                          child: HSkeleton(height: HoreliaSkeletonSizes.line),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The row under the last card while more places are saved: it asks for
/// the next page as it comes into view, and shows the ring meanwhile.
class _MoreRow extends StatefulWidget {
  const _MoreRow({required this.onShown, required this.label});

  final Future<void> Function() onShown;
  final String label;

  @override
  State<_MoreRow> createState() => _MoreRowState();
}

class _MoreRowState extends State<_MoreRow> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.onShown());
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    child: const Center(
      child: Padding(
        padding: EdgeInsets.all(HoreliaSpacing.s12),
        child: HRing(),
      ),
    ),
  );
}
