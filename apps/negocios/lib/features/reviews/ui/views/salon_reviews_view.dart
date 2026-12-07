import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/ui/widgets/agenda_toolbar.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_context.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/ui/review_texts.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_context_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_reviews_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_reviews_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/widgets/reply_panel.dart';
import 'package:horelia_negocios/features/reviews/ui/widgets/review_dialogs.dart';
import 'package:horelia_negocios/features/reviews/ui/widgets/reviews_side_cards.dart';
import 'package:horelia_negocios/features/reviews/ui/widgets/reviews_states.dart';
import 'package:horelia_negocios/features/reviews/ui/widgets/salon_review_card.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-05, the reviews of a salon (`V2-NGW-05-*`). On a wide screen the
/// reply opens in the side panel with the list still visible; on a phone,
/// in a bottom sheet. "Apagar resposta" and "Pedir análise" are dialogs.
class SalonReviewsView extends StatelessWidget {
  const SalonReviewsView({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) {
          final viewModel = getIt<SalonReviewsViewModel>(
            param1: establishmentId,
          );
          unawaited(viewModel.open());
          return viewModel;
        },
      ),
      BlocProvider(
        create: (_) {
          final viewModel = getIt<SalonContextViewModel>(
            param1: establishmentId,
          );
          unawaited(viewModel.load());
          return viewModel;
        },
      ),
    ],
    child: _ReviewsScreen(establishmentId: establishmentId),
  );
}

class _ReviewsScreen extends StatefulWidget {
  const _ReviewsScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<_ReviewsScreen> {
  /// The review the side panel answers (wide screen).
  SalonReview? _replying;
  ReplyViewModel? _reply;
  StreamSubscription<ReplyState>? _replyChanges;
  bool _sheetOpen = false;

  /// The counts of the filter stay while another filter loads.
  SalonReviewsSummary? _summary;

  @override
  void dispose() {
    unawaited(_replyChanges?.cancel());
    unawaited(_reply?.close());
    super.dispose();
  }

  SalonReviewsViewModel get _list => context.read<SalonReviewsViewModel>();

  /// The salon's zone, or São Paulo time until it is known.
  EstablishmentTimeZone get _zone =>
      context.read<SalonContextViewModel>().state?.zone ?? fallbackSalonZone;

  /// Publishing a reply: the list, its filter and its buttons wait (rule
  /// 13).
  bool get _locked => _reply?.busy ?? false;

  ReplyViewModel _replyViewModel(SalonReview review) => getIt<ReplyViewModel>(
    param1: (reviewId: review.id, current: review.reply?.body),
  );

  void _openReply(SalonReview review) {
    if (_locked) return;
    if (HAgendaScale.isWide(context)) {
      unawaited(_replyChanges?.cancel());
      unawaited(_reply?.close());
      final viewModel = _replyViewModel(review);
      setState(() {
        _replying = review;
        _reply = viewModel;
        _replyChanges = viewModel.stream.listen((_) {
          if (mounted) setState(() {});
        });
      });
    } else {
      unawaited(_openSheet(review));
    }
  }

  Future<void> _openSheet(SalonReview review) async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    final viewModel = _replyViewModel(review);
    final saved = await showModalBottomSheet<ReplySaved>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (sheetContext) => BlocProvider.value(
        value: viewModel,
        child: ReplyPanel(
          review: review,
          zone: _zone,
          wide: false,
          onClose: () => Navigator.of(sheetContext).pop(),
          onDone: (saved) => Navigator.of(sheetContext).pop(saved),
        ),
      ),
    );
    _sheetOpen = false;
    final stale = switch (viewModel.state) {
      ReplyEditing(:final failure) => reviewIsStale(failure),
      _ => false,
    };
    await viewModel.close();
    if (!mounted) return;
    if (saved != null) _replied(saved);
    if (stale) unawaited(_list.retry());
  }

  void _closePanel() {
    final stale = switch (_reply?.state) {
      ReplyEditing(:final failure) => reviewIsStale(failure),
      _ => false,
    };
    unawaited(_replyChanges?.cancel());
    unawaited(_reply?.close());
    setState(() {
      _replying = null;
      _reply = null;
      _replyChanges = null;
    });
    if (stale) unawaited(_list.retry());
  }

  void _replied(ReplySaved saved) {
    final l10n = AppLocalizations.of(context);
    _list.replaced(saved.review);
    if (_replying != null) _closePanel();
    final reply = saved.review.reply;
    HToast.show(
      context,
      message: reply != null && !reply.public
          ? l10n.reviewsReplySavedNotPublic
          : saved.edited
          ? l10n.reviewsReplyUpdated
          : l10n.reviewsReplyPublished(firstNameOf(saved.review.authorName)),
    );
  }

  Future<void> _delete(SalonReview review) async {
    if (_locked) return;
    final viewModel = _replyViewModel(review);
    final result = await showDialog<Object>(
      context: context,
      // The navigator of the app: its texts and theme are above it.
      useRootNavigator: false,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (_) => BlocProvider.value(
        value: viewModel,
        child: DeleteReplyDialog(review: review, zone: _zone),
      ),
    );
    await viewModel.close();
    if (!mounted) return;
    switch (result) {
      case final SalonReview updated:
        _list.replaced(updated);
        HToast.show(
          context,
          message: AppLocalizations.of(context).reviewsReplyRemoved,
        );
      case ReviewsStale():
        unawaited(_list.retry());
    }
  }

  Future<void> _report(SalonReview review) async {
    if (_locked) return;
    final viewModel = getIt<ReportViewModel>(param1: review.id);
    final result = await showDialog<ReportOutcome>(
      context: context,
      // The navigator of the app: its texts and theme are above it.
      useRootNavigator: false,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (_) => BlocProvider.value(
        value: viewModel,
        child: ReportDialog(review: review, zone: _zone),
      ),
    );
    await viewModel.close();
    if (!mounted) return;
    switch (result) {
      case ReportRegistered(:final report):
        _list.reportOpened(review.id, report);
        HToast.show(
          context,
          message: AppLocalizations.of(context).reviewsReportSent,
        );
      case ReviewsStale():
        unawaited(_list.retry());
      case null:
    }
  }

  ReviewCardActions _actionsFor(SalonReview review, SalonReviewsPage page) {
    if (!page.canReply || !review.isPublished) {
      return const ReviewCardActions();
    }
    final hasReply = review.reply != null;
    return ReviewCardActions(
      onReply: hasReply ? null : () => _openReply(review),
      onEdit: hasReply ? () => _openReply(review) : null,
      onDelete: hasReply ? () => unawaited(_delete(review)) : null,
      onReport: review.canRequestAnalysis
          ? () => unawaited(_report(review))
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = HAgendaScale.isWide(context);
    final colors = HoreliaColors.of(context);
    final l10n = AppLocalizations.of(context);
    final salonContext = context.watch<SalonContextViewModel>().state;
    final salon = salonContext?.salon;
    final zone = salonContext?.zone ?? fallbackSalonZone;
    return BlocConsumer<SalonReviewsViewModel, SalonReviewsState>(
      listener: (context, state) {
        if (state
            case SalonReviewsSuccess(:final page) ||
                SalonReviewsEmpty(:final page)) {
          setState(() => _summary = page.summary);
        }
      },
      builder: (context, state) {
        final page = switch (state) {
          SalonReviewsSuccess(:final page) ||
          SalonReviewsEmpty(:final page) => page,
          _ => null,
        };
        final summary = page?.summary ?? _summary;
        final topBar = NegociosTopBar(
          compact: !wide,
          center: salon == null
              ? null
              : SalonSwitcher(name: salon.name, enabled: !_locked),
          nav: NegociosNav(
            establishmentId: widget.establishmentId,
            current: NegociosSection.reviews,
            unanswered: summary?.unanswered,
            role: page?.role,
            enabled: !_locked,
          ),
          roleLabel: page == null ? null : roleLabel(l10n, page.role),
        );
        final replying = _replying;
        final reply = _reply;
        final showPanel = wide && replying != null && reply != null;
        final content = wide
            ? _WideReviews(
                state: state,
                summary: summary,
                salon: salon,
                zone: zone,
                stats: salonContext?.stats,
                showSide: !showPanel,
                selectedId: showPanel ? replying.id : null,
                locked: _locked,
                actionsFor: _actionsFor,
              )
            : _PhoneReviews(
                state: state,
                summary: summary,
                salon: salon,
                zone: zone,
                locked: _locked,
                actionsFor: _actionsFor,
              );
        return Scaffold(
          backgroundColor: colors.offWhite,
          body: SafeArea(
            child: Column(
              children: [
                topBar,
                if (!wide)
                  NegociosTabs(
                    establishmentId: widget.establishmentId,
                    current: NegociosSection.reviews,
                    role: page?.role,
                    enabled: !_locked,
                  ),
                // Spec 010 (NGW-38): the banners and no connection.
                PanelBanners(establishmentId: widget.establishmentId),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: OfflineGate(child: content)),
                      if (showPanel)
                        BlocProvider.value(
                          value: reply,
                          child: ReplyPanel(
                            key: ValueKey('reply-${replying.id}'),
                            review: replying,
                            zone: zone,
                            wide: true,
                            onClose: _closePanel,
                            onDone: _replied,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

typedef _ActionsFor = ReviewCardActions Function(
  SalonReview review,
  SalonReviewsPage page,
);

/// The filter "Todas" and "Sem resposta", with the numbers when known.
class _Filter extends StatelessWidget {
  const _Filter({
    required this.filter,
    required this.summary,
    required this.locked,
    required this.phone,
  });

  final ReviewFilter filter;
  final SalonReviewsSummary? summary;
  final bool locked;
  final bool phone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<SalonReviewsViewModel>();
    String label(String text, int? count) => count == null
        ? text
        : phone
        ? l10n.reviewsFilterCountPhone(text, count)
        : l10n.reviewsFilterCount(text, count);
    final all = label(l10n.reviewsFilterAll, summary?.count);
    final unanswered = label(l10n.reviewsFilterUnanswered, summary?.unanswered);
    void choose(ReviewFilter value) {
      if (!locked) unawaited(viewModel.setFilter(value));
    }

    if (phone) {
      return Semantics(
        container: true,
        label: l10n.reviewsFilterLabel,
        explicitChildNodes: true,
        child: Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: [
            HChip(
              label: all,
              selected: filter == ReviewFilter.all,
              onPressed: () => choose(ReviewFilter.all),
            ),
            HChip(
              label: unanswered,
              selected: filter == ReviewFilter.unanswered,
              onPressed: () => choose(ReviewFilter.unanswered),
            ),
          ],
        ),
      );
    }
    HSegment<ReviewFilter> segment(ReviewFilter value, String text, int? n) =>
        HSegment(
          value: value,
          label: text,
          count: n,
          countLabel: n == null ? null : l10n.reviewsFilterCountLabel(text, n),
        );
    return HSegmentedControl<ReviewFilter>(
      semanticLabel: l10n.reviewsFilterLabel,
      value: filter,
      onChanged: choose,
      segments: [
        segment(ReviewFilter.all, l10n.reviewsFilterAll, summary?.count),
        segment(
          ReviewFilter.unanswered,
          l10n.reviewsFilterUnanswered,
          summary?.unanswered,
        ),
      ],
    );
  }
}

/// The list of the state: the skeleton, the empty or failure card, or the
/// cards with the next page at the end.
class _ReviewsList extends StatelessWidget {
  const _ReviewsList({
    required this.state,
    required this.salon,
    required this.zone,
    required this.selectedId,
    required this.actionsFor,
    required this.locked,
    required this.header,
    required this.padding,
  });

  final SalonReviewsState state;
  final MyEstablishment? salon;
  final EstablishmentTimeZone zone;
  final String? selectedId;
  final _ActionsFor actionsFor;
  final bool locked;
  final List<Widget> header;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<SalonReviewsViewModel>();
    final accent = salon?.accentColor;
    final items = <Widget>[
      ...header,
      ...switch (state) {
        SalonReviewsInitial() ||
        SalonReviewsLoading() => const [ReviewsLoadingView()],
        SalonReviewsFailure(:final failure) => [
          ReviewsFailureView(failure: failure, onRetry: viewModel.retry),
        ],
        SalonReviewsEmpty(:final filter) => [
          ReviewsEmptyView(
            allAnswered: filter == ReviewFilter.unanswered,
            onSeeAll: () => unawaited(viewModel.setFilter(ReviewFilter.all)),
          ),
        ],
        SalonReviewsSuccess(
          :final page,
          :final loadingMore,
          :final moreFailure,
        ) =>
          [
            for (final review in page.reviews)
              SalonReviewCard(
                key: ValueKey(review.id),
                review: review,
                zone: zone,
                photo: viewModel.photo,
                salonName: salon?.name,
                accent: accent == null ? null : Color(accent),
                selected: review.id == selectedId,
                actions: locked
                    ? const ReviewCardActions()
                    : actionsFor(review, page),
              ),
            if (loadingMore)
              Semantics(
                label: l10n.reviewsLoadingMore,
                liveRegion: true,
                excludeSemantics: true,
                child: const ReviewSkeleton(),
              ),
            if (moreFailure != null)
              HAlert(tone: HAlertTone.error, message: l10n.reviewsMoreFailed),
            if (moreFailure != null)
              Center(
                child: HButton.text(
                  label: l10n.retry,
                  expand: false,
                  onPressed: () => unawaited(viewModel.loadMore()),
                ),
              ),
          ],
      },
    ];
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 480) {
          unawaited(viewModel.loadMore());
        }
        return false;
      },
      child: ListView.separated(
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: HoreliaSpacing.s16),
        itemBuilder: (_, index) => items[index],
      ),
    );
  }
}

class _WideReviews extends StatelessWidget {
  const _WideReviews({
    required this.state,
    required this.summary,
    required this.salon,
    required this.zone,
    required this.stats,
    required this.showSide,
    required this.selectedId,
    required this.locked,
    required this.actionsFor,
  });

  final SalonReviewsState state;
  final SalonReviewsSummary? summary;
  final MyEstablishment? salon;
  final EstablishmentTimeZone zone;
  final PlaceReviewStats? stats;
  final bool showSide;
  final String? selectedId;
  final bool locked;
  final _ActionsFor actionsFor;

  static const double sideWidth = 384;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonReviewsViewModel>();
    final page = viewModel.page;
    final noAccess = state is SalonReviewsFailure;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.s24,
        HoreliaSpacing.s16,
        HoreliaSpacing.s24,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: HoreliaSpacing.s16,
                  runSpacing: HoreliaSpacing.s8,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.reviewsTitle,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                    if (!noAccess)
                      _Filter(
                        filter: viewModel.filter,
                        summary: summary,
                        locked: locked,
                        phone: false,
                      ),
                  ],
                ),
                const SizedBox(height: HoreliaSpacing.s16),
                Expanded(
                  child: _ReviewsList(
                    state: state,
                    salon: salon,
                    zone: zone,
                    selectedId: selectedId,
                    actionsFor: actionsFor,
                    locked: locked,
                    header: [
                      if (page != null && !page.canReply)
                        HAlert(message: l10n.reviewsProfessionalNotice),
                    ],
                    padding: const EdgeInsets.only(bottom: HoreliaSpacing.s24),
                  ),
                ),
              ],
            ),
          ),
          if (showSide && summary != null) ...[
            const SizedBox(width: HoreliaSpacing.s24),
            SizedBox(
              width: sideWidth,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: HoreliaSizes.touchTarget + HoreliaSpacing.s16,
                  bottom: HoreliaSpacing.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s16,
                  children: [
                    SalonRatingCard(summary: summary!, stats: stats),
                    const ReviewsHowItWorksCard(),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhoneReviews extends StatelessWidget {
  const _PhoneReviews({
    required this.state,
    required this.summary,
    required this.salon,
    required this.zone,
    required this.locked,
    required this.actionsFor,
  });

  final SalonReviewsState state;
  final SalonReviewsSummary? summary;
  final MyEstablishment? salon;
  final EstablishmentTimeZone zone;
  final bool locked;
  final _ActionsFor actionsFor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonReviewsViewModel>();
    final page = viewModel.page;
    final noAccess = state is SalonReviewsFailure;
    return _ReviewsList(
      state: state,
      salon: salon,
      zone: zone,
      selectedId: null,
      actionsFor: actionsFor,
      locked: locked,
      padding: EdgeInsets.fromLTRB(
        HoreliaSpacing.s20,
        HoreliaSpacing.s20,
        HoreliaSpacing.s20,
        HoreliaSpacing.bottomAction(context),
      ),
      header: [
        Semantics(
          header: true,
          child: Text(
            l10n.reviewsTitle,
            style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
          ),
        ),
        if (page != null && !page.canReply)
          HAlert(message: l10n.reviewsProfessionalNotice),
        if (summary != null && !noAccess) SalonRatingLine(summary: summary!),
        if (!noAccess)
          _Filter(
            filter: viewModel.filter,
            summary: summary,
            locked: locked,
            phone: true,
          ),
      ],
    );
  }
}
