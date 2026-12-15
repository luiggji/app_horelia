import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/external_link_notice.dart';
import 'package:horelia_cliente/app/widgets/external_links.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/about_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_header.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/reviews_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/services_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/team_tab.dart';
import 'package:horelia_cliente/features/favorites/ui/widgets/favorite_tap_outcome.dart';
import 'package:horelia_cliente/features/reviews/ui/review_images.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Leaves the profile of a place: to the screen below, or to Descobrir when
/// a link opened the place and there is nothing below it.
void _leavePlace(BuildContext context) =>
    context.canPop() ? context.pop() : const DiscoverRoute().go(context);

/// The profile of a place (CLI-20, CLI-22, CLI-24, CLI-25): the cover with
/// the identity of the salon, and the tabs Serviços, Equipe, Avaliações and
/// Sobre.
class PlaceView extends StatelessWidget {
  const PlaceView({
    required this.slug,
    this.tab = PlaceTab.services,
    this.initialChoice,
    super.key,
  });

  /// The place of `/places/<slug>`.
  final String slug;

  /// The tab it opens on (`?tab=`).
  final PlaceTab tab;

  /// A service already chosen on its own screen, when that screen was the
  /// first one (opened by a link) and brought the client here.
  final ServiceChoice? initialChoice;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<PlaceViewModel>(param1: slug),
    child: PlaceContent(
      clock: getIt<Clock>(),
      initialTab: tab,
      initialChoice: initialChoice,
    ),
  );
}

class PlaceContent extends StatefulWidget {
  const PlaceContent({
    required this.clock,
    this.initialTab = PlaceTab.services,
    this.initialChoice,
    this.loadOnOpen = true,
    this.ownsTabViewModels = true,
    this.startCollapsed = false,
    this.initialTabScroll = 0,
    super.key,
  });

  final Clock clock;
  final PlaceTab initialTab;

  /// A service that goes into the booking as soon as the place opens.
  final ServiceChoice? initialChoice;

  /// Asks for the place as the screen opens. The page goldens turn it off
  /// to show a given state.
  final bool loadOnOpen;

  /// Creates the ViewModels of the tabs once the place is known. Tests that
  /// provide their own turn it off.
  final bool ownsTabViewModels;

  /// Opens with the cover already shrunk into the bar, as the screens that
  /// were scrolled (the page goldens).
  final bool startCollapsed;

  /// How far into the tab the screen opens, past the shrunk cover.
  final double initialTabScroll;

  @override
  State<PlaceContent> createState() => _PlaceContentState();
}

class _PlaceContentState extends State<PlaceContent> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _infoKey = GlobalKey();
  late PlaceTab _tab = widget.initialTab;
  bool _placed = false;

  PlaceViewModel get _viewModel => context.read<PlaceViewModel>();

  @override
  void initState() {
    super.initState();
    if (widget.loadOnOpen) unawaited(_open());
  }

  Future<void> _open() async {
    await _viewModel.load();
    final choice = widget.initialChoice;
    if (choice != null && mounted) _viewModel.choose(choice);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The bar the cover shrinks into, taller when the name of the place
  /// wraps.
  double get _collapsedHeight {
    final state = _viewModel.state;
    return MediaQuery.paddingOf(context).top +
        PlaceHeaderDelegate.barHeightFor(
          name: state is PlaceSuccess ? state.place.name : '',
          width: MediaQuery.sizeOf(context).width,
          textScaler: MediaQuery.textScalerOf(context),
          inherited: _inheritedText,
        );
  }

  /// What the texts of the header inherit: the `Material` of the page sets
  /// the `bodyMedium` of the theme as the default text style.
  TextStyle? get _inheritedText => Theme.of(context).textTheme.bodyMedium;

  /// The cover, taller when the name or the phrase need more lines: both
  /// show whole (design-system 5f).
  double get _expandedHeight {
    final state = _viewModel.state;
    final place = state is PlaceSuccess ? state.place : null;
    return math.max(
      _collapsedHeight,
      PlaceHeaderDelegate.coverHeightFor(
        name: place?.name ?? '',
        tagline: place?.identity.tagline,
        width: MediaQuery.sizeOf(context).width,
        statusBar: MediaQuery.paddingOf(context).top,
        textScaler: MediaQuery.textScalerOf(context),
        inherited: _inheritedText,
      ),
    );
  }

  /// How far the screen scrolls until only the bar and the tabs are left.
  double? get _collapseOffset {
    final info = _infoKey.currentContext?.size?.height;
    if (info == null) return null;
    return _expandedHeight - _collapsedHeight + info;
  }

  // The page goldens show screens that were already scrolled.
  void _placeOnce() {
    if (_placed || !widget.startCollapsed) return;
    _placed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final offset = _collapseOffset;
      if (!mounted || offset == null || !_scroll.hasClients) return;
      _scroll.jumpTo(
        math.min(
          offset + widget.initialTabScroll,
          _scroll.position.maxScrollExtent,
        ),
      );
    });
  }

  void _selectTab(PlaceTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    // The other tab starts from its top, under the bar if it was there.
    final offset = _collapseOffset;
    if (offset != null && _scroll.hasClients && _scroll.offset > offset) {
      _scroll.jumpTo(offset);
    }
  }

  Future<void> _toggleFavorite() async {
    final outcome = await _viewModel.tapFavorite();
    if (!mounted) return;
    await showFavoriteTapOutcome(
      context,
      outcome,
      resume: _viewModel.resumeFavorite,
    );
  }

  Future<void> _openService(Place place, Service service) async {
    final current = _viewModel.state;
    final chosen = current is PlaceSuccess
        ? current.selection.where((item) => item.service.id == service.id)
        : const <ServiceChoice>[];
    final choice = await ServiceRoute(
      slug: place.slug,
      serviceId: service.id,
      $extra: ServiceDetailArgs(
        placeName: place.name,
        chosen: chosen.isEmpty ? null : chosen.first,
      ),
    ).push<ServiceChoice>(context);
    if (choice != null && mounted) _viewModel.choose(choice);
  }

  void _toggleService(Place place, Service service) {
    if (_viewModel.toggleService(service) == ServiceToggle.needsOptions) {
      unawaited(_openService(place, service));
    }
  }

  void _book(Place place, {Professional? professional}) {
    final current = _viewModel.state;
    final selection = current is PlaceSuccess
        ? current.selection
        : const <ServiceChoice>[];
    if (selection.isEmpty && professional == null) {
      // Nothing to book yet: the services come first.
      _selectTab(PlaceTab.services);
      return;
    }
    unawaited(
      BookingRoute(
        slug: place.slug,
        services: [for (final choice in selection) choice.code],
        professional: professional?.id,
      ).push<void>(context),
    );
  }

  void _openProfessional(Place place, Professional professional) => unawaited(
    ProfessionalRoute(
      slug: place.slug,
      professionalId: professional.id,
    ).push<void>(context),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PlaceViewModel, PlaceState>(
      builder: (context, state) => switch (state) {
        PlaceInitial() || PlaceLoading() => const _PlaceLoadingView(),
        PlaceFailure(:final failure) => _PlaceFailureView(
          failure: failure,
          onRetry: () => unawaited(_viewModel.load()),
        ),
        final PlaceSuccess loaded =>
          widget.ownsTabViewModels
              ? MultiBlocProvider(
                  key: ValueKey(loaded.place.id),
                  providers: [
                    BlocProvider<ServicesViewModel>(
                      create: (_) {
                        final viewModel = getIt<ServicesViewModel>(
                          param1: loaded.place.id,
                        );
                        unawaited(viewModel.load());
                        return viewModel;
                      },
                    ),
                    BlocProvider<TeamViewModel>(
                      create: (_) {
                        final viewModel = getIt<TeamViewModel>(
                          param1: loaded.place.id,
                        );
                        unawaited(viewModel.load());
                        return viewModel;
                      },
                    ),
                    BlocProvider<ReviewsViewModel>(
                      create: (_) {
                        final viewModel = getIt<ReviewsViewModel>(
                          param1: loaded.place.id,
                        );
                        unawaited(viewModel.load());
                        return viewModel;
                      },
                    ),
                  ],
                  child: Builder(
                    builder: (context) => _page(context, l10n, loaded),
                  ),
                )
              : _page(context, l10n, loaded),
      },
    );
  }

  Widget _page(
    BuildContext context,
    AppLocalizations l10n,
    PlaceSuccess state,
  ) {
    final colors = HoreliaColors.of(context);
    final place = state.place;
    final now = widget.clock.nowUtc();
    final tabsHeight = HTabs.heightFor(MediaQuery.textScalerOf(context));
    final collapsedHeight = _collapsedHeight;
    _placeOnce();
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: PlaceHeaderDelegate(
              place: place,
              expandedHeight: _expandedHeight,
              collapsedHeight: collapsedHeight,
              onBack: () => _leavePlace(context),
              onShare: () => showExternalLinkNotice(context),
              onToggleFavorite: () => unawaited(_toggleFavorite()),
            ),
          ),
          SliverToBoxAdapter(
            child: KeyedSubtree(
              key: _infoKey,
              child: PlaceInfo(
                place: place,
                nowUtc: now,
                onDirections: _directions(context, place),
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: PlaceTabsDelegate(
              height: tabsHeight,
              labels: [for (final tab in PlaceTab.values) tab.label(l10n)],
              currentIndex: _tab.index,
              onSelected: (index) => _selectTab(PlaceTab.values[index]),
              semanticLabel: l10n.placeTabsLabel,
            ),
          ),
          SliverLayoutBuilder(
            builder: (context, constraints) {
              // At least what is left of the screen under the bar and the
              // tabs, so a short tab still lets the cover shrink.
              final minHeight = math.max<double>(
                0,
                constraints.viewportMainAxisExtent -
                    collapsedHeight -
                    tabsHeight,
              );
              return SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      // Without a bar below, the end of the tab stays clear
                      // of the gesture area of the phone.
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                      child: _tabBody(context, state, now),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: _bottomBar(l10n, colors, state),
    );
  }

  Widget _tabBody(BuildContext context, PlaceSuccess state, DateTime now) {
    final place = state.place;
    return switch (_tab) {
      PlaceTab.services => ServicesTab(
        place: place,
        selection: state.selection,
        onOpen: (service) => unawaited(_openService(place, service)),
        onToggle: (service) => _toggleService(place, service),
      ),
      PlaceTab.team => TeamTab(
        place: place,
        nowUtc: now,
        onOpen: (professional) => _openProfessional(place, professional),
        onBook: (professional) => _book(place, professional: professional),
      ),
      PlaceTab.reviews => ReviewsTab(
        place: place,
        images: getIt.isRegistered<ReviewImages>()
            ? getIt<ReviewImages>()
            : ReviewImages.plain,
      ),
      PlaceTab.about => AboutTab(
        place: place,
        nowUtc: now,
        onDirections: _directions(context, place),
        onWhatsapp: () =>
            _openLink(context, place, place.whatsapp, ExternalLinks.whatsapp),
        onInstagram: () =>
            _openLink(context, place, place.instagram, ExternalLinks.instagram),
      ),
    };
  }

  /// Opens [value] of the place outside the app, as [url] makes it. The
  /// tab only shows the links the place told.
  void _openLink(
    BuildContext context,
    Place place,
    String? value,
    Uri Function(String value) url,
  ) {
    if (value == null) return;
    unawaited(openPlaceLink(context, slug: place.slug, url: url(value)));
  }

  /// "Como chegar", or null without a street (a professional who only goes
  /// to the client has no place to get to, FR-047) or without a point on
  /// the map.
  VoidCallback? _directions(BuildContext context, Place place) {
    final PlaceAddress(:street, :latitude, :longitude) = place.address;
    if (street == null || latitude == null || longitude == null) return null;
    return () => unawaited(
      openPlaceLink(
        context,
        slug: place.slug,
        url: ExternalLinks.directions(latitude: latitude, longitude: longitude),
      ),
    );
  }

  /// With services chosen, their summary and "Continuar" (CLI-20 seleção).
  /// Without, "Agendar" under Avaliações and Sobre; Serviços and Equipe
  /// have the way to book on each card.
  Widget? _bottomBar(
    AppLocalizations l10n,
    HoreliaColors colors,
    PlaceSuccess state,
  ) {
    final selection = state.selection;
    if (selection.isNotEmpty) {
      final summary = Text(
        l10n.selectionSummary(
          selection.length,
          formatDuration(l10n, selection.totalMinutes),
        ),
        style: HoreliaTextStyles.body.copyWith(color: colors.muted),
      );
      final total = Text(
        selection.totalPrice.format(),
        style: HoreliaTextStyles.headline.copyWith(color: colors.plum),
      );
      // With large text the summary goes over the button, each with the
      // whole width.
      if (HoreliaTextScale.isLarge(context)) {
        return HActionBar(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: HoreliaSpacing.s8,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: HoreliaSpacing.s12,
                    children: [summary, total],
                  ),
                  HButton.primary(
                    label: l10n.placeContinue,
                    onPressed: () => _book(state.place),
                  ),
                ],
              ),
            ),
          ],
        );
      }
      return HActionBar(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [summary, total],
            ),
          ),
          HButton.primary(
            label: l10n.placeContinue,
            expand: false,
            onPressed: () => _book(state.place),
          ),
        ],
      );
    }
    if (_tab == PlaceTab.services || _tab == PlaceTab.team) return null;
    return HActionBar(
      children: [
        Expanded(
          child: HButton.primary(
            label: l10n.placeBook,
            onPressed: () => _book(state.place),
          ),
        ),
      ],
    );
  }
}

/// The profile while the place is asked for: the bar to go back and gray
/// blocks in the shape of the cover and of the list.
class _PlaceLoadingView extends StatelessWidget {
  const _PlaceLoadingView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: HoreliaColors.of(context).offWhite,
      appBar: HTopBar.inner(title: '', onBack: () => _leavePlace(context)),
      body: HDelayedLoading(
        child: Semantics(
          label: l10n.placeLoading,
          child: const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              HoreliaSpacing.s20,
              HoreliaSpacing.s8,
              HoreliaSpacing.s20,
              HoreliaSpacing.s24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s12,
              children: [
                HSkeleton(
                  height: HoreliaSkeletonSizes.cover,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
                HSkeleton(width: 200, height: 20),
                HSkeleton(width: 240),
                SizedBox(height: HoreliaSpacing.s8),
                HSkeleton(
                  height: HoreliaSkeletonSizes.serviceCard,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
                HSkeleton(
                  height: HoreliaSkeletonSizes.serviceCard,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
                HSkeleton(
                  height: HoreliaSkeletonSizes.serviceCard,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The profile that could not be opened: a place that is not there anymore
/// says so; anything else offers to try again.
class _PlaceFailureView extends StatelessWidget {
  const _PlaceFailureView({required this.failure, required this.onRetry});

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: HoreliaColors.of(context).offWhite,
      appBar: HTopBar.inner(title: '', onBack: () => _leavePlace(context)),
      body: FailureView(
        failure: failure,
        onRetry: onRetry,
        notFound: NotFoundContent(
          icon: HoreliaIcons.place,
          title: l10n.placeNotFoundTitle,
          message: l10n.placeNotFoundMessage,
        ),
      ),
    );
  }
}
