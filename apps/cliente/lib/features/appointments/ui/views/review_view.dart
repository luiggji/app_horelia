import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/content_skeleton.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/reviews/data/services/review_images.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/ui/widgets/my_review_card.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Avaliar (CLI-44; spec 007): five large stars with the word of the rating,
/// what she liked, an optional text, and the states of a visit opened by a
/// link. The rating is of the place, not of the professional.
class ReviewView extends StatelessWidget {
  const ReviewView({
    required this.id,
    this.origin = ReviewOrigin.link,
    super.key,
  });

  /// The appointment.
  final String id;

  /// Where she came from, for the measure.
  final ReviewOrigin origin;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ReviewViewModel>(param1: id, param2: origin);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: ReviewContent(
      images: getIt.isRegistered<ReviewImages>()
          ? getIt<ReviewImages>()
          : ReviewImages.plain,
    ),
  );
}

class ReviewContent extends StatefulWidget {
  const ReviewContent({this.images = ReviewImages.plain, super.key});

  /// Opens the photos of her review.
  final ReviewImages images;

  @override
  State<ReviewContent> createState() => _ReviewContentState();
}

class _ReviewContentState extends State<ReviewContent> {
  final TextEditingController _body = TextEditingController();
  final ScrollController _scroll = ScrollController();

  /// The big title scrolled away: the top bar shows it.
  bool _scrolled = false;

  /// The form is on screen: from then on the field is where the text comes
  /// from.
  bool _showingForm = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _syncBody(context.read<ReviewViewModel>().state);
  }

  /// The field shows what the draft has each time the form opens, empty
  /// or not, as after "already reviewed" → delete → the form again; while
  /// the form stays, the field is where the text comes from.
  void _syncBody(ReviewState state) {
    final form = state is ReviewSuccess;
    if (form && !_showingForm && _body.text != state.draft.body) {
      _body.text = state.draft.body;
    }
    _showingForm = form;
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _body.dispose();
    super.dispose();
  }

  void _onScroll() {
    final scrolled = _scroll.hasClients && _scroll.offset > _titleHeight;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  /// About where the big title ends.
  static const double _titleHeight = 48;

  /// Back to where she came from or, opened by a link, to "Anteriores".
  void _close() => context.canPop()
      ? context.pop()
      : const AppointmentsRoute(past: true).go(context);

  void _onState(BuildContext context, ReviewState state) {
    _syncBody(state);
    switch (state) {
      // Sent: back to the list, which now shows the rating.
      case ReviewDone():
        _close();
      // The notice of a failure is at the top: bring it into view.
      case ReviewSuccess(failure: _?) when _scroll.hasClients:
        _scroll.animateTo(
          0,
          duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
          curve: Curves.easeOut,
        );
      default:
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ReviewViewModel>();
    final delete = await HBottomSheet.show<bool>(
      context,
      useRootNavigator: true,
      title: l10n.reviewDeleteTitle,
      message: l10n.reviewDeleteMessage,
      children: [
        const SizedBox(height: HoreliaSpacing.s24),
        Builder(
          builder: (context) => HButton.primary(
            label: l10n.reviewDelete,
            danger: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Builder(
          builder: (context) => HButton.text(
            label: l10n.reviewDeleteKeep,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
      ],
    );
    if (delete ?? false) await viewModel.deleteReview();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<ReviewViewModel, ReviewState>(
      listener: _onState,
      builder: (context, state) {
        final locked =
            (state is ReviewSuccess && state.submitting) ||
            (state is ReviewReviewed && state.deleting);
        final showBarTitle = _scrolled && state is ReviewSuccess;
        return PopScope(
          // Sending or deleting: neither back nor the gesture leaves.
          canPop: !locked,
          child: Scaffold(
            body: Stack(
              children: [
                if (!showBarTitle)
                  const Positioned(top: -90, left: 0, right: 0, child: HGlow()),
                SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TopBar(
                        title: showBarTitle ? l10n.reviewTitle : null,
                        closeLabel: locked
                            ? l10n.reviewCloseLocked
                            : l10n.portfolioClose,
                        onClose: _close,
                        locked: locked,
                      ),
                      if (showBarTitle) Divider(height: 1, color: colors.line),
                      Expanded(child: _content(l10n, state)),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: switch (state) {
              ReviewSuccess() => _sendBar(l10n, state),
              ReviewReviewed() => _deleteBar(l10n, state),
              _ => null,
            },
          ),
        );
      },
    );
  }

  Widget _content(AppLocalizations l10n, ReviewState state) => switch (state) {
    ReviewInitial() ||
    ReviewLoading() ||
    ReviewDone() => _ReviewSkeleton(label: l10n.loading),
    ReviewGuest() => _centered(
      AccountOnlyView(
        icon: HoreliaIcons.review,
        onReturn: context.read<ReviewViewModel>().load,
      ),
    ),
    ReviewFailure(:final failure) => FailureView(
      failure: failure,
      onRetry: context.read<ReviewViewModel>().load,
    ),
    ReviewUnavailable(:final reason) => _unavailable(l10n, reason),
    ReviewSuccess() => _form(l10n, state),
    ReviewReviewed() => _reviewed(l10n, state),
  };

  Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));

  /// Nothing to review here: says why, with its way out (rule 15).
  Widget _unavailable(AppLocalizations l10n, ReviewUnavailableReason reason) {
    final (title, message) = switch (reason) {
      ReviewUnavailableReason.notYet => (
        l10n.reviewNotYetTitle,
        l10n.reviewNotYet,
      ),
      ReviewUnavailableReason.windowClosed => (
        l10n.reviewWindowClosedTitle,
        l10n.reviewWindowClosedMessage,
      ),
      ReviewUnavailableReason.notFound => (
        l10n.reviewNotFoundTitle,
        l10n.reviewNotFoundMessage,
      ),
      ReviewUnavailableReason.notAllowed ||
      ReviewUnavailableReason.noLongerAllowed => (
        l10n.reviewNotPossibleTitle,
        l10n.reviewNoLongerAllowed,
      ),
    };
    final toPast = reason != ReviewUnavailableReason.notFound;
    return _centered(
      HStateView(
        icon: HoreliaIcons.review,
        title: title,
        message: message,
        actionLabel: toPast ? l10n.reviewSeePast : l10n.reviewSeeAppointments,
        onAction: () => AppointmentsRoute(past: toPast).go(context),
      ),
    );
  }

  /// The place and the services, under the title.
  Widget _place(ReviewContext context) {
    final colors = HoreliaColors.of(this.context);
    final place = context.place;
    final logo = place.logoUrl;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: HoreliaSpacing.s10,
      children: [
        HSalonLogo(
          initials: place.initials,
          accent: Color(place.accentColor),
          size: 32,
          image: logo == null ? null : imageFromRef(logo),
        ),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: place.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
              children: [
                if (context.services.isNotEmpty)
                  TextSpan(
                    text: ' · ${context.services.join(' · ')}',
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        ),
      ],
    );
  }

  Widget _title(String text) => Semantics(
    header: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: HoreliaTextStyles.titleLg.copyWith(
        color: HoreliaColors.of(context).plum,
      ),
    ),
  );

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(
    HoreliaSpacing.listMargin,
    0,
    HoreliaSpacing.listMargin,
    HoreliaSpacing.s24,
  );

  Widget _form(AppLocalizations l10n, ReviewSuccess state) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ReviewViewModel>();
    final draft = state.draft;
    final locked = state.submitting;
    final failure = state.failure;
    final question = HoreliaTextStyles.body.copyWith(
      color: colors.plum,
      fontWeight: FontWeight.w600,
    );
    final length = _body.text.trim().length;
    return ListView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: _padding,
      children: [
        if (failure != null) ...[
          _failureNotice(l10n, failure, withPhotos: draft.photos.isNotEmpty),
          const SizedBox(height: HoreliaSpacing.s16),
        ],
        _title(l10n.reviewTitle),
        const SizedBox(height: HoreliaSpacing.s12),
        _place(state.context),
        const SizedBox(height: HoreliaSpacing.s20),
        Center(
          child: HRatingInput(
            semanticLabel: l10n.reviewStarsLabel,
            value: draft.rating,
            onChanged: viewModel.setRating,
            disabled: locked,
            starLabel: l10n.reviewStarSemantics,
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Semantics(
          liveRegion: true,
          child: Text(
            // The line keeps its height while no star is chosen.
            draft.rating == 0 ? ' ' : ratingWord(l10n, draft.rating),
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.bodyLg.copyWith(
              color: colors.plum,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Text(l10n.reviewPraiseQuestion, style: question),
        // Each chip brings 4 of touch margin above and below.
        const SizedBox(height: HoreliaSpacing.s6),
        Wrap(
          spacing: HoreliaSpacing.s8,
          children: [
            for (final highlight in ReviewHighlight.values)
              HChip(
                label: highlightLabel(l10n, highlight),
                selected: draft.highlights.contains(highlight),
                disabled: locked,
                onPressed: () => viewModel.toggleHighlight(highlight),
              ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        HTextField(
          label: l10n.reviewCommentLabel,
          labelSuffix: l10n.optionalSuffix,
          hintText: l10n.reviewCommentHint,
          controller: _body,
          maxLines: 3,
          enabled: !locked,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [
            LengthLimitingTextInputFormatter(ReviewDraft.maxBodyLength),
          ],
          onChanged: (text) {
            viewModel.setBody(text);
            setState(() {});
          },
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Semantics(
          label: l10n.reviewBodyCounterSemantics(
            length,
            ReviewDraft.maxBodyLength,
          ),
          excludeSemantics: true,
          child: Text(
            l10n.reviewBodyCounter(length, ReviewDraft.maxBodyLength),
            textAlign: TextAlign.end,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ),
        // The photos (T079) come here, between the text and the statement,
        // once the app can pick them.
        if (draft.photos.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          _statement(l10n, draft, locked: locked),
        ],
        const SizedBox(height: HoreliaSpacing.s16),
        _nameNotice(l10n),
      ],
    );
  }

  Widget _statement(
    AppLocalizations l10n,
    ReviewDraft draft, {
    required bool locked,
  }) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ReviewViewModel>();
    return MergeSemantics(
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          HCheckbox(
            value: draft.photosAuthorized,
            semanticLabel: l10n.reviewPhotoStatement,
            onChanged: locked
                ? null
                : (value) => viewModel.setPhotosAuthorized(authorized: value),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: Text(
                l10n.reviewPhotoStatement,
                style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nameNotice(AppLocalizations l10n) {
    final colors = HoreliaColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s8,
      children: [
        ExcludeSemantics(
          child: Icon(
            HoreliaIcons.profile,
            size: HoreliaSizes.iconSm,
            color: colors.muted,
          ),
        ),
        Expanded(
          child: Text(
            l10n.reviewNameNotice,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ),
      ],
    );
  }

  /// The notice of DS-06 when sending did not work; what she did stays.
  Widget _failureNotice(
    AppLocalizations l10n,
    AppFailure failure, {
    required bool withPhotos,
  }) => HAlert(
    tone: HAlertTone.error,
    lead: failure is NetworkFailure
        ? '${l10n.errorOfflineTitle}.'
        : l10n.reviewSendFailedLead,
    message: switch (failure) {
      NetworkFailure() => l10n.errorOfflineMessage,
      ConflictFailure(code: ConflictCodes.reviewPhotoInvalid) =>
        l10n.reviewPhotoInvalid,
      ConflictFailure(code: ConflictCodes.photoAuthorizationRequired) =>
        l10n.reviewPhotoStatementNeeded,
      _ when withPhotos => l10n.reviewSendFailedMessageWithPhotos,
      _ => l10n.reviewSendFailedMessage,
    },
    announce: true,
  );

  /// "Enviar avaliação", with the reason it is off above it.
  Widget _sendBar(AppLocalizations l10n, ReviewSuccess state) {
    final colors = HoreliaColors.of(context);
    final blocker = state.draft.blocker;
    final reason = state.submitting
        ? null
        : switch (blocker) {
            ReviewDraftBlocker.noRating => l10n.reviewRatingNeeded,
            ReviewDraftBlocker.bodyTooLong => l10n.reviewBodyTooLong,
            ReviewDraftBlocker.photoStatementMissing =>
              l10n.reviewPhotoStatementNeeded,
            null => null,
          };
    return HActionBar(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (reason != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: HoreliaSpacing.s6,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        HoreliaIcons.info,
                        size: HoreliaSizes.iconSm,
                        color: colors.ink,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        reason,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HoreliaSpacing.s10),
              ],
              HButton.primary(
                label: state.submitting ? l10n.reviewSending : l10n.reviewSend,
                loading: state.submitting,
                onPressed: blocker != null || state.submitting
                    ? null
                    : () => unawaited(context.read<ReviewViewModel>().submit()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reviewed(AppLocalizations l10n, ReviewReviewed state) {
    final colors = HoreliaColors.of(context);
    final review = state.review;
    final failure = state.failure;
    final status = switch (review.status) {
      MyReviewStatus.published => l10n.reviewReviewedOnProfile,
      MyReviewStatus.replaced => l10n.reviewReplaced(
        switch (review.replacedByPublishedAt) {
          final at? => formatShortDate(l10n, at),
          null => '',
        },
      ),
      MyReviewStatus.takenDown => l10n.reviewTakenDown(
        review.takenDownReason ?? '',
      ),
      MyReviewStatus.cancelledNoShow => l10n.reviewReviewedOffProfile,
    };
    return ListView(
      padding: _padding,
      children: [
        if (failure != null) ...[
          actionFailureNotice(l10n, failure),
          const SizedBox(height: HoreliaSpacing.s16),
        ],
        _title(l10n.reviewReviewedTitle),
        const SizedBox(height: HoreliaSpacing.s12),
        _place(state.context),
        const SizedBox(height: HoreliaSpacing.s16),
        Text(
          status,
          textAlign: TextAlign.center,
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        MyReviewCard(review: review, image: widget.images.of),
        const SizedBox(height: HoreliaSpacing.s16),
        HAlert(message: l10n.reviewCannotEdit),
      ],
    );
  }

  Widget actionFailureNotice(AppLocalizations l10n, AppFailure failure) =>
      HAlert(
        tone: HAlertTone.error,
        lead: failure is NetworkFailure
            ? '${l10n.errorOfflineTitle}.'
            : l10n.reviewDeleteFailedLead,
        message: failure is NetworkFailure
            ? l10n.errorOfflineMessage
            : l10n.appointmentTryAgainSoon,
        announce: true,
      );

  Widget _deleteBar(AppLocalizations l10n, ReviewReviewed state) => HActionBar(
    children: [
      Expanded(
        child: HButton.outline(
          label: state.deleting ? l10n.reviewDeleting : l10n.reviewDelete,
          danger: true,
          loading: state.deleting,
          onPressed: state.deleting ? null : () => unawaited(_confirmDelete()),
        ),
      ),
    ],
  );
}

/// The close button and, once the big title scrolled away, the title.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.closeLabel,
    required this.onClose,
    required this.locked,
    this.title,
  });

  final String? title;
  final String closeLabel;
  final VoidCallback onClose;

  /// Sending or deleting: the close button fades and does not leave.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final title = this.title;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s8,
        vertical: HoreliaSpacing.s4,
      ),
      child: Row(
        children: [
          HIconButton(
            icon: HoreliaIcons.close,
            label: closeLabel,
            onPressed: onClose,
            disabled: locked,
          ),
          Expanded(
            child: title == null
                ? const SizedBox.shrink()
                : ExcludeSemantics(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: HoreliaTextStyles.bodyLg.copyWith(
                        color: colors.plum,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
          // Balances the close button, so the title stays centered.
          const SizedBox.square(dimension: HoreliaSizes.touchTarget),
        ],
      ),
    );
  }
}

/// Avaliar while the visit loads: the title, the place, the stars and the
/// text, where they will be.
class _ReviewSkeleton extends StatelessWidget {
  const _ReviewSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ContentSkeleton(
    label: label,
    padding: const EdgeInsets.fromLTRB(
      HoreliaSpacing.listMargin,
      0,
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
    ),
    blocks: const [
      SkeletonLine(
        widthFactor: 0.6,
        height: HoreliaSkeletonSizes.title,
        centered: true,
      ),
      SizedBox(height: HoreliaSpacing.s12),
      SkeletonLine(
        widthFactor: 0.5,
        height: HoreliaSkeletonSizes.label,
        centered: true,
      ),
      SizedBox(height: HoreliaSpacing.s24),
      SkeletonLine(
        widthFactor: 0.7,
        height: HoreliaSizes.touchTarget,
        centered: true,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      SizedBox(height: HoreliaSpacing.s24),
      SkeletonLine(widthFactor: 0.55, height: HoreliaSkeletonSizes.label),
      SizedBox(height: HoreliaSpacing.s12),
      HSkeleton(
        height: HoreliaSkeletonSizes.reviewCard,
        borderRadius: HoreliaRadii.cardRadius,
      ),
    ],
  );
}
