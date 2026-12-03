import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// One photo of a professional's work, large (CLI-23): what was done, who
/// did it and the service it is, with the button that books the same. The
/// other photos of her portfolio are a swipe away.
class PortfolioPhotoView extends StatelessWidget {
  const PortfolioPhotoView({
    required this.slug,
    required this.professionalId,
    required this.itemId,
    super.key,
  });

  /// The place she attends at.
  final String slug;
  final String professionalId;

  /// The photo it opens on.
  final String itemId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        getIt<ProfessionalViewModel>(param1: slug, param2: professionalId),
    child: PortfolioPhotoContent(
      slug: slug,
      professionalId: professionalId,
      itemId: itemId,
    ),
  );
}

class PortfolioPhotoContent extends StatefulWidget {
  const PortfolioPhotoContent({
    required this.slug,
    required this.itemId,
    this.professionalId,
    this.loadOnOpen = true,
    super.key,
  });

  final String slug;
  final String itemId;

  /// Whose photo it is: where closing goes when there is no screen below.
  final String? professionalId;

  /// Asks for her as the screen opens. The page goldens turn it off to show
  /// a given state.
  final bool loadOnOpen;

  @override
  State<PortfolioPhotoContent> createState() => _PortfolioPhotoContentState();
}

class _PortfolioPhotoContentState extends State<PortfolioPhotoContent> {
  static const double _photoHeight = 470;

  PageController? _pages;
  int _index = 0;

  ProfessionalViewModel get _viewModel => context.read<ProfessionalViewModel>();

  @override
  void initState() {
    super.initState();
    if (widget.loadOnOpen) unawaited(_viewModel.load());
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  /// The screen below, or her profile (the team of the place, when she is
  /// not known) when a link opened the photo and there is nothing below.
  void _close() {
    if (context.canPop()) return context.pop();
    final professionalId = widget.professionalId;
    if (professionalId == null) {
      PlaceRoute(slug: widget.slug, tab: PlaceTab.team).go(context);
    } else {
      ProfessionalRoute(
        slug: widget.slug,
        professionalId: professionalId,
      ).go(context);
    }
  }

  /// Her page, where the link of a photo that is gone leads.
  void _toHerPage(Professional professional) => ProfessionalRoute(
    slug: widget.slug,
    professionalId: professional.id,
  ).go(context);

  /// Whether the photo of the address is not among hers (taken down,
  /// deleted or someone else's) before the pages open: once they are open,
  /// she is swiping her own photos.
  bool _isGone(Professional professional) =>
      _pages == null &&
      professional.portfolio.every((item) => item.id != widget.itemId);

  /// The pages start on the photo of the address.
  PageController _controllerFor(List<PortfolioItem> items) {
    final existing = _pages;
    if (existing != null) return existing;
    _index = items.indexWhere((item) => item.id == widget.itemId);
    return _pages = PageController(initialPage: _index);
  }

  void _book(Professional professional, {Service? service}) => unawaited(
    BookingRoute(
      slug: widget.slug,
      professional: professional.id,
      services: [if (service != null) service.id],
    ).push<void>(context),
  );

  /// The service of the photo, on its own screen. When the client chooses
  /// it there, the booking goes on with it and with who did the photo.
  Future<void> _openService(ProfessionalSuccess state, Service service) async {
    final choice = await ServiceRoute(
      slug: widget.slug,
      serviceId: service.id,
      $extra: ServiceDetailArgs(placeName: state.place.name),
    ).push<ServiceChoice>(context);
    if (choice != null && mounted) {
      unawaited(
        BookingRoute(
          slug: widget.slug,
          professional: state.professional.id,
          services: [choice.code],
        ).push<void>(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<ProfessionalViewModel, ProfessionalState>(
      builder: (context, state) => switch (state) {
        ProfessionalInitial() || ProfessionalLoading() => Scaffold(
          backgroundColor: colors.offWhite,
          appBar: HTopBar.inner(title: '', onBack: _close),
          body: const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: TabSkeleton(
              cardHeight: HoreliaSkeletonSizes.photo,
              cards: 1,
            ),
          ),
        ),
        ProfessionalFailure(:final failure) => Scaffold(
          backgroundColor: colors.offWhite,
          appBar: HTopBar.inner(title: '', onBack: _close),
          body: Center(
            child: SingleChildScrollView(
              child: ProfessionalFailureMessage(
                failure: failure,
                onRetry: () => unawaited(_viewModel.load()),
              ),
            ),
          ),
        ),
        // She has no photo to show: her page says the rest.
        ProfessionalSuccess(:final professional)
            when professional.portfolio.isEmpty =>
          Scaffold(
            backgroundColor: colors.offWhite,
            appBar: HTopBar.inner(title: professional.name, onBack: _close),
            body: Center(
              child: SingleChildScrollView(
                child: HStateView(
                  icon: HoreliaIcons.photo,
                  title: l10n.professionalPortfolio,
                  message: professional.bio.isEmpty
                      ? l10n.portfolioEmpty(professional.name)
                      : professional.bio,
                ),
              ),
            ),
          ),
        // The photo of the link is not hers any more: never another one in
        // its place (FR-062).
        ProfessionalSuccess(:final professional)
            when _isGone(professional) =>
          Scaffold(
            backgroundColor: colors.offWhite,
            appBar: HTopBar.inner(title: professional.name, onBack: _close),
            body: Center(
              child: SingleChildScrollView(
                child: HStateView(
                  icon: HoreliaIcons.photo,
                  title: l10n.portfolioPhotoGoneTitle,
                  message: l10n.portfolioPhotoGoneMessage(professional.name),
                  actionLabel: l10n.portfolioPhotoGoneAction(
                    professional.name,
                  ),
                  onAction: () => _toHerPage(professional),
                ),
              ),
            ),
          ),
        final ProfessionalSuccess loaded => _page(l10n, colors, loaded),
      },
    );
  }

  Widget _page(
    AppLocalizations l10n,
    HoreliaColors colors,
    ProfessionalSuccess state,
  ) {
    final professional = state.professional;
    final items = professional.portfolio;
    final pages = _controllerFor(items);
    final item = items[_index.clamp(0, items.length - 1)];
    final service = state.serviceOf(item);
    final accent = Color(state.place.identity.accentColor);
    final photo = professional.photoRef;
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              // The photo takes most of what is over the button (470 of 746
              // on the V2 screen), and less on a short screen.
              height: math.min(_photoHeight, box.maxHeight * 0.63),
              child: _Photos(
                items: items,
                controller: pages,
                index: _index,
                closeLabel: l10n.portfolioClose,
                counter: l10n.placePhotoCounter(_index + 1, items.length),
                counterLabel: l10n.placePhotoLabel(_index + 1, items.length),
                onChanged: (index) => setState(() => _index = index),
                onClose: _close,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.s20,
                  0,
                  HoreliaSpacing.s20,
                  HoreliaSpacing.s16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        item.title,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                    const SizedBox(height: HoreliaSpacing.s8),
                    Row(
                      spacing: HoreliaSpacing.s10,
                      children: [
                        if (photo != null)
                          HPersonPhoto(
                            image: imageFromRef(photo),
                            ringColor: accent,
                            size: 32,
                          )
                        else
                          HInitials(initials: professional.initials, size: 32),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: '${l10n.portfolioMadeBy} '),
                                TextSpan(
                                  text: professional.name,
                                  style: TextStyle(
                                    color: colors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(text: ' · ${state.place.name}'),
                              ],
                            ),
                            style: HoreliaTextStyles.body.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (service != null) ...[
                      const SizedBox(height: HoreliaSpacing.s16),
                      Text(
                        l10n.portfolioService,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: HoreliaSpacing.s8),
                      _ServiceLink(
                        name: service.name,
                        duration: formatDuration(l10n, service.durationMinutes),
                        price: formatServicePrice(l10n, service),
                        pricePrefix: servicePricePrefix(l10n, service),
                        onPressed: () =>
                            unawaited(_openService(state, service)),
                      ),
                    ],
                    const SizedBox(height: HoreliaSpacing.s12),
                    Text(
                      l10n.portfolioDisclaimer(professional.name),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: HActionBar(
        children: [
          Expanded(
            child: HButton.primary(
              label: service == null
                  ? l10n.teamBookWith(professional.name)
                  : l10n.portfolioBookService,
              onPressed: () => _book(professional, service: service),
            ),
          ),
        ],
      ),
    );
  }
}

/// The photos to swipe, with the button to close, which photo it is and the
/// rounded start of the sheet below.
class _Photos extends StatelessWidget {
  const _Photos({
    required this.items,
    required this.controller,
    required this.index,
    required this.closeLabel,
    required this.counter,
    required this.counterLabel,
    required this.onChanged,
    required this.onClose,
  });

  final List<PortfolioItem> items;
  final PageController controller;
  final int index;
  final String closeLabel;
  final String counter;
  final String counterLabel;
  final ValueChanged<int> onChanged;
  final VoidCallback onClose;

  static const double _sheetOverlap = 24;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: colors.ink),
        PageView.builder(
          controller: controller,
          itemCount: items.length,
          onPageChanged: onChanged,
          itemBuilder: (context, page) => Image(
            image: imageFromRef(
              items[page].largeImageRef ?? items[page].imageRef,
            ),
            fit: BoxFit.cover,
            semanticLabel: items[page].description ?? items[page].title,
          ),
        ),
        const HPhotoScrim(height: 120),
        Positioned(
          left: 0,
          right: 0,
          bottom: _sheetOverlap + HoreliaSpacing.s14,
          child: Center(
            child: HPhotoDots(count: items.length, current: index),
          ),
        ),
        const HSheetEdge(overlap: _sheetOverlap),
        PositionedDirectional(
          start: HoreliaSpacing.s8,
          top: top + (HoreliaSizes.topBar - HoreliaSizes.touchTarget) / 2,
          child: HPhotoButton(
            icon: HoreliaIcons.close,
            label: closeLabel,
            onPressed: onClose,
          ),
        ),
        if (items.length > 1)
          PositionedDirectional(
            end: HoreliaSpacing.s20,
            top: top + (HoreliaSizes.topBar - HoreliaSizes.tag) / 2,
            child: HPhotoCounter(label: counter, semanticLabel: counterLabel),
          ),
      ],
    );
  }
}

/// The service a photo shows, as a card that opens it: name, time and
/// price.
class _ServiceLink extends StatelessWidget {
  const _ServiceLink({
    required this.name,
    required this.duration,
    required this.price,
    required this.onPressed,
    this.pricePrefix,
  });

  final String name;
  final String duration;
  final String price;
  final String? pricePrefix;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HCard(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: HoreliaSpacing.s14,
      ),
      onPressed: onPressed,
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$duration · '),
                      if (pricePrefix != null) TextSpan(text: '$pricePrefix '),
                      TextSpan(
                        text: price,
                        style: TextStyle(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          ExcludeSemantics(
            child: Icon(
              HoreliaIcons.open,
              size: HoreliaSizes.iconMd,
              color: colors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
