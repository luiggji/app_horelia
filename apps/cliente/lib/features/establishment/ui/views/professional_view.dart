import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The page of a professional (CLI-23): who she is, her next free time and
/// the photos of her work, each a way to book the same. No stars: the
/// rating belongs to the place.
class ProfessionalView extends StatelessWidget {
  const ProfessionalView({
    required this.slug,
    required this.professionalId,
    super.key,
  });

  /// The place she attends at.
  final String slug;
  final String professionalId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        getIt<ProfessionalViewModel>(param1: slug, param2: professionalId),
    child: ProfessionalContent(slug: slug, clock: getIt<Clock>()),
  );
}

class ProfessionalContent extends StatefulWidget {
  const ProfessionalContent({
    required this.slug,
    required this.clock,
    this.loadOnOpen = true,
    super.key,
  });

  final String slug;
  final Clock clock;

  /// Asks for her as the screen opens. The page goldens turn it off to show
  /// a given state.
  final bool loadOnOpen;

  @override
  State<ProfessionalContent> createState() => _ProfessionalContentState();
}

class _ProfessionalContentState extends State<ProfessionalContent> {
  ProfessionalViewModel get _viewModel => context.read<ProfessionalViewModel>();

  @override
  void initState() {
    super.initState();
    if (widget.loadOnOpen) unawaited(_viewModel.load());
  }

  /// The screen below, or the team of her place when a link brought the
  /// client here and there is nothing below.
  void _back() => context.canPop()
      ? context.pop()
      : PlaceRoute(slug: widget.slug, tab: PlaceTab.team).go(context);

  /// Back to the place she attends at: the screen below when she was opened
  /// from there, or its profile when a link brought the client here.
  void _goToPlace() {
    if (context.canPop()) {
      context.pop();
    } else {
      PlaceRoute(slug: widget.slug).go(context);
    }
  }

  void _book(Professional professional) => unawaited(
    BookingRoute(
      slug: widget.slug,
      professional: professional.id,
    ).push<void>(context),
  );

  void _openPhoto(Professional professional, PortfolioItem item) => unawaited(
    PortfolioRoute(
      slug: widget.slug,
      professionalId: professional.id,
      itemId: item.id,
    ).push<void>(context),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<ProfessionalViewModel, ProfessionalState>(
      builder: (context, state) => switch (state) {
        ProfessionalInitial() || ProfessionalLoading() => Scaffold(
          backgroundColor: colors.offWhite,
          appBar: HTopBar.inner(title: '', onBack: _back),
          body: const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: TabSkeleton(cardHeight: 120),
          ),
        ),
        ProfessionalFailure(:final failure) => Scaffold(
          backgroundColor: colors.offWhite,
          appBar: HTopBar.inner(title: '', onBack: _back),
          body: Center(
            child: SingleChildScrollView(
              child: ProfessionalFailureMessage(
                failure: failure,
                onRetry: () => unawaited(_viewModel.load()),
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
    final place = state.place;
    final professional = state.professional;
    final accent = Color(place.identity.accentColor);
    final slot = professional.nextFreeSlot;
    final photo = professional.photoRef;
    final now = widget.clock.nowUtc();
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: Stack(
        children: [
          // The soft pink light behind her photo.
          Positioned(
            left: 0,
            right: 0,
            top: -60,
            height: 400,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      colors.babyPink.withValues(alpha: 0.7),
                      colors.babyPink.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              _TopBar(
                place: place,
                accent: accent,
                backLabel: l10n.back,
                placeLabel: l10n.professionalGoToPlace(place.name),
                onBack: _back,
                onPlace: _goToPlace,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    HoreliaSpacing.s20,
                    0,
                    HoreliaSpacing.s20,
                    HoreliaSpacing.s24,
                  ),
                  child: Column(
                    children: [
                      if (photo != null)
                        HPersonPhoto(
                          image: imageFromRef(photo),
                          ringColor: accent,
                          size: 96,
                          raised: true,
                        )
                      else
                        HInitials(initials: professional.initials, size: 96),
                      const SizedBox(height: HoreliaSpacing.s12),
                      Semantics(
                        header: true,
                        child: Text(
                          professional.name,
                          textAlign: TextAlign.center,
                          style: HoreliaTextStyles.titleLg.copyWith(
                            color: colors.plum,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        professional.fullRole ?? professional.role,
                        textAlign: TextAlign.center,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      const SizedBox(height: HoreliaSpacing.s10),
                      Text(
                        professional.bio,
                        textAlign: TextAlign.center,
                        style: HoreliaTextStyles.bodyLg.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      if (slot != null) ...[
                        const SizedBox(height: HoreliaSpacing.s12),
                        HTag(
                          tone: HTagTone.success,
                          icon: HoreliaIcons.time,
                          label: l10n.professionalNextSlot(
                            formatFreeSlot(l10n, slot, now),
                          ),
                        ),
                      ],
                      if (professional.portfolio.isNotEmpty) ...[
                        const SizedBox(height: HoreliaSpacing.s20),
                        BlockTitle(
                          title: l10n.professionalPortfolio,
                          note: l10n.professionalPortfolioHint,
                        ),
                        const SizedBox(height: HoreliaSpacing.s8),
                        Semantics(
                          container: true,
                          label: l10n.professionalPortfolioList(
                            professional.name,
                          ),
                          child: _PortfolioGrid(
                            items: professional.portfolio,
                            label: (item) =>
                                l10n.portfolioItemLabel(item.title),
                            onOpen: (item) => _openPhoto(professional, item),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: HActionBar(
        children: [
          Expanded(
            child: HButton.primary(
              label: l10n.teamBookWith(professional.name),
              onPressed: () => _book(professional),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the page of a professional and of a photo of hers say when she
/// could not be read: gone from the place, or a failure to try again.
class ProfessionalFailureMessage extends StatelessWidget {
  const ProfessionalFailureMessage({
    required this.failure,
    required this.onRetry,
    super.key,
  });

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missing = failure is NotFoundFailure;
    final text = failureMessage(l10n, failure);
    return HStateView(
      icon: missing ? HoreliaIcons.profile : text.icon,
      title: missing ? l10n.professionalNotFoundTitle : text.title,
      message: missing ? l10n.professionalNotFoundMessage : text.message,
      actionLabel: missing ? null : l10n.tryAgain,
      onAction: missing ? null : onRetry,
    );
  }
}

/// The bar of the page: back on the left and, on the right, the logo and
/// the name of the place she attends at, which lead to it.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.place,
    required this.accent,
    required this.backLabel,
    required this.placeLabel,
    required this.onBack,
    required this.onPlace,
  });

  final Place place;
  final Color accent;
  final String backLabel;
  final String placeLabel;
  final VoidCallback onBack;
  final VoidCallback onPlace;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return SafeArea(
      bottom: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.topBar),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: HoreliaSpacing.s8,
            end: HoreliaSpacing.s20,
          ),
          child: Row(
            spacing: HoreliaSpacing.s8,
            children: [
              HIconButton(
                icon: HoreliaIcons.back,
                label: backLabel,
                onPressed: onBack,
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: HPressable(
                    onPressed: onPlace,
                    semanticLabel: placeLabel,
                    builder: (context, states) => ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: HoreliaSizes.touchTarget,
                      ),
                      child: Opacity(
                        opacity: states.contains(WidgetState.pressed) ? 0.7 : 1,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: HoreliaSpacing.s8,
                          children: [
                            HSalonLogo(
                              initials: place.identity.initials,
                              accent: accent,
                              image: place.identity.logoRef == null
                                  ? null
                                  : imageFromRef(place.identity.logoRef!),
                            ),
                            Flexible(
                              child: Text(
                                place.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.plum,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The photos of her work, three by row.
class _PortfolioGrid extends StatelessWidget {
  const _PortfolioGrid({
    required this.items,
    required this.label,
    required this.onOpen,
  });

  final List<PortfolioItem> items;
  final String Function(PortfolioItem item) label;
  final ValueChanged<PortfolioItem> onOpen;

  static const int _columns = 3;

  @override
  Widget build(BuildContext context) => Column(
    spacing: HoreliaSpacing.s8,
    children: [
      for (var start = 0; start < items.length; start += _columns)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s8,
          children: [
            for (var index = start; index < start + _columns; index++)
              Expanded(
                child: index < items.length
                    ? HPortfolioThumb(
                        image: imageFromRef(items[index].imageRef),
                        tag: items[index].tag,
                        semanticLabel: label(items[index]),
                        onPressed: () => onOpen(items[index]),
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
    ],
  );
}
