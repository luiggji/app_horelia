import 'package:flutter/material.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/review_photo_request.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/ui/review_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the card can do, given by the screen from `can_reply`; null hides
/// the button.
class ReviewCardActions {
  const ReviewCardActions({
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onReport,
  });

  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;

  bool get isEmpty =>
      onReply == null && onEdit == null && onDelete == null && onReport == null;
}

/// A review in NGW-05 (`V2-NGW-05-Avaliacoes`, `V2-NGW-05-Cartoes`): who
/// wrote it, when, the service and the stars; the marks ("Sem resposta",
/// "Análise pedida", "Análise: mantida", "Tirada do ar"); the highlights,
/// the text and the photos; the salon's reply with the border in the
/// salon's color; the request or the decision; and the actions.
class SalonReviewCard extends StatelessWidget {
  const SalonReviewCard({
    required this.review,
    required this.photo,
    required this.zone,
    this.salonName,
    this.accent,
    this.actions = const ReviewCardActions(),
    this.selected = false,
    super.key,
  });

  final SalonReview review;

  /// The salon's time zone, for the days.
  final EstablishmentTimeZone zone;

  /// How to load a photo file; null shows the neutral image.
  final ReviewPhotoRequest? Function(String path) photo;

  final String? salonName;

  /// The salon's color: only on the border of the reply (DS-02).
  final Color? accent;

  final ReviewCardActions actions;

  /// The review the side panel is answering.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final takenDown = !review.isPublished;
    final report = review.report;
    final content = <Widget>[
      _Header(review: review, faded: takenDown, zone: zone),
      if (review.highlights.isNotEmpty && !takenDown) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        Wrap(
          spacing: HoreliaSpacing.s6,
          runSpacing: HoreliaSpacing.s6,
          children: [
            for (final highlight in review.highlights)
              HTag(label: highlightLabel(l10n, highlight)),
          ],
        ),
      ],
      if (review.body != null) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        Text(
          review.body!,
          style: HoreliaTextStyles.body.copyWith(
            color: takenDown ? colors.muted : colors.ink,
          ),
        ),
      ],
      if (review.photos.isNotEmpty && !takenDown) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: [
            for (final (index, item) in review.photos.indexed)
              ReviewPhotoThumb(
                request: item.takenDown ? null : photo(item.smallPath),
                takenDown: item.takenDown,
                label: item.takenDown
                    ? l10n.reviewsPhotoTakenDownLabel
                    : l10n.reviewsPhotoLabel(index + 1, review.authorName),
              ),
          ],
        ),
      ],
      if (review.reply case final ReviewReply reply) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        _Reply(reply: reply, salonName: salonName, accent: accent, zone: zone),
      ],
      if (takenDown) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        _TakenDownNotice(review: review, zone: zone),
      ] else if (review.hasPhotoTakenDown) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        _PhotoTakenDownNotice(review: review),
      ],
      if (report != null && review.isPublished)
        switch (report.status) {
          ReviewReportStatus.open => _Notice(
            child: HAlert(
              icon: HoreliaIcons.time,
              message: report.createdAt == null
                  ? l10n.reviewsReportOpenNotice(
                      reasonShort(l10n, report.reason),
                    )
                  : l10n.reviewsReportOpenNoticeDated(
                      reviewDate(l10n, report.createdAt!, zone),
                      reasonShort(l10n, report.reason),
                    ),
            ),
          ),
          ReviewReportStatus.dismissed => _Notice(
            child: _KeptNotice(decidedAt: report.decidedAt, zone: zone),
          ),
          // Upheld: the review or a photo left the air; said above.
          ReviewReportStatus.upheld => const SizedBox.shrink(),
        },
      if (!actions.isEmpty) ...[
        const SizedBox(height: HoreliaSpacing.s12),
        Divider(height: HoreliaSizes.strokeHairline, color: colors.babyPink),
        const SizedBox(height: HoreliaSpacing.s8),
        _Actions(actions: actions, author: review.authorName),
      ],
    ];
    return Semantics(
      container: true,
      child: AnimatedContainer(
        duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.cardLgRadius,
          boxShadow: HoreliaShadows.card,
          border: Border.all(
            color: selected ? colors.raspberry : Colors.transparent,
            width: HoreliaSizes.strokeEmphasis,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: content,
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HoreliaSpacing.s12),
    child: child,
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.review,
    required this.faded,
    required this.zone,
  });

  final SalonReview review;
  final bool faded;
  final EstablishmentTimeZone zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final report = review.report;
    final tags = <Widget>[
      if (!review.isPublished)
        HTag(label: l10n.reviewsTakenDownTag, tone: HTagTone.neutral)
      else ...[
        if (review.unanswered)
          HTag(label: l10n.reviewsUnansweredTag, tone: HTagTone.warning),
        if (report?.status == ReviewReportStatus.open)
          HTag(label: l10n.reviewsReportOpenTag, icon: HoreliaIcons.report),
        if (report?.status == ReviewReportStatus.dismissed)
          HTag(label: l10n.reviewsReportDismissedTag, tone: HTagTone.neutral),
      ],
    ];
    final name = Text(
      review.authorName,
      style: HoreliaTextStyles.body.copyWith(
        color: faded ? colors.muted : colors.ink,
        fontWeight: FontWeight.w600,
      ),
    );
    return Opacity(
      opacity: faded ? 0.72 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          ExcludeSemantics(child: HInitials(initials: review.initials)),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s2,
              children: [
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  runSpacing: HoreliaSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [name, ...tags],
                ),
                Text(
                  reviewMeta(l10n, review, zone),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s2),
            child: HStars(
              rating: review.rating,
              semanticLabel: l10n.reviewsStarsLabel(review.rating),
            ),
          ),
        ],
      ),
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply({
    required this.reply,
    required this.zone,
    this.salonName,
    this.accent,
  });

  final ReviewReply reply;
  final EstablishmentTimeZone zone;
  final String? salonName;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final title = salonName == null
        ? l10n.reviewsReplyFromSalon
        : l10n.reviewsReplyFrom(salonName!);
    final date = reviewDate(l10n, reply.updatedAt, zone);
    final when = reply.edited ? '$date · ${l10n.reviewsReplyEdited}' : date;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: HoreliaRadii.thumbRadius,
          child: Container(
            decoration: BoxDecoration(
              color: colors.offWhite,
              border: BorderDirectional(
                start: BorderSide(
                  color: accent ?? colors.taupe,
                  width: HoreliaSizes.strokeProgress,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: HoreliaSpacing.s14,
              vertical: HoreliaSpacing.s10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s2,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: title,
                        style: TextStyle(
                          color: colors.plum,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: '  ·  $when'),
                    ],
                  ),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
                Text(
                  reply.body,
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              ],
            ),
          ),
        ),
        if (!reply.public) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s6,
            children: [
              ExcludeSemantics(
                child: Icon(
                  HoreliaIcons.userRemoved,
                  size: HoreliaSizes.iconSm,
                  color: colors.muted,
                ),
              ),
              Expanded(
                child: Text(
                  reply.notPublicReason ==
                          ReplyNotPublicReason.authorAccountDeleted
                      ? l10n.reviewsReplyNotPublicDeleted
                      : l10n.reviewsReplyNotPublic,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TakenDownNotice extends StatelessWidget {
  const _TakenDownNotice({required this.review, required this.zone});

  final SalonReview review;
  final EstablishmentTimeZone zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final decidedAt = review.report?.status == ReviewReportStatus.upheld
        ? review.report?.decidedAt
        : null;
    final reason = review.takenDownReason;
    return HAlert(
      tone: HAlertTone.error,
      lead: decidedAt == null
          ? l10n.reviewsTakenDownLead
          : l10n.reviewsTakenDownLeadDated(reviewDate(l10n, decidedAt, zone)),
      message: reason == null
          ? l10n.reviewsTakenDownMessagePlain
          : l10n.reviewsTakenDownMessage(_lower(reason)),
    );
  }
}

class _PhotoTakenDownNotice extends StatelessWidget {
  const _PhotoTakenDownNotice({required this.review});

  final SalonReview review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = review.report;
    final reason = report?.status == ReviewReportStatus.upheld
        ? report?.decisionReason
        : null;
    return HAlert(
      tone: HAlertTone.warning,
      icon: HoreliaIcons.imageRemoved,
      lead: reason == null
          ? l10n.reviewsPhotoTakenDownLeadPlain
          : l10n.reviewsPhotoTakenDownLead,
      message: reason == null
          ? l10n.reviewsPhotoTakenDownMessagePlain
          : l10n.reviewsPhotoTakenDownMessage(_lower(reason)),
    );
  }
}

/// The reason written by Horélia, after a colon: "dado pessoal".
String _lower(String text) => text.isEmpty
    ? text
    : text[0].toLowerCase() + text.substring(1).replaceAll(RegExp(r'\.$'), '');

class _KeptNotice extends StatelessWidget {
  const _KeptNotice({required this.decidedAt, required this.zone});

  final DateTime? decidedAt;
  final EstablishmentTimeZone zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s14,
          vertical: HoreliaSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: colors.offWhite,
          borderRadius: HoreliaRadii.cardRadius,
          border: Border.all(color: colors.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s10,
          children: [
            ExcludeSemantics(
              child: Icon(
                HoreliaIcons.kept,
                size: HoreliaSizes.iconMd,
                color: colors.plum,
              ),
            ),
            Expanded(
              child: Text(
                decidedAt == null
                    ? l10n.reviewsReportDismissedNotice
                    : l10n.reviewsReportDismissedNoticeDated(
                        reviewDate(l10n, decidedAt!, zone),
                      ),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.actions, required this.author});

  final ReviewCardActions actions;
  final String author;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The label says whose review; the tap stays, so a screen reader can
    // press it (its own label hides the action of the child).
    Widget named(String label, VoidCallback? onTap, Widget child) => Semantics(
      label: l10n.reviewsActionFor(label, author),
      excludeSemantics: true,
      button: true,
      onTap: onTap,
      child: child,
    );
    final start = <Widget>[
      if (actions.onReply != null)
        named(
          l10n.reviewsReply,
          actions.onReply,
          HButton.primary(
            label: l10n.reviewsReply,
            leadingIcon: HoreliaIcons.reply,
            size: HButtonSize.compact,
            expand: false,
            onPressed: actions.onReply,
          ),
        ),
      if (actions.onEdit != null)
        named(
          l10n.reviewsEditReply,
          actions.onEdit,
          HLink(
            label: l10n.reviewsEditReply,
            icon: HoreliaIcons.edit,
            onPressed: actions.onEdit,
          ),
        ),
      if (actions.onDelete != null)
        named(
          l10n.reviewsDeleteReply,
          actions.onDelete,
          HLink(
            label: l10n.reviewsDeleteReply,
            icon: HoreliaIcons.delete,
            danger: true,
            onPressed: actions.onDelete,
          ),
        ),
    ];
    final report = actions.onReport == null
        ? null
        : named(
            l10n.reviewsRequestAnalysis,
            actions.onReport,
            HLink(
              label: l10n.reviewsRequestAnalysis,
              icon: HoreliaIcons.report,
              onPressed: actions.onReport,
            ),
          );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s8,
      runSpacing: HoreliaSpacing.s4,
      children: [
        if (start.isNotEmpty)
          Wrap(
            spacing: HoreliaSpacing.s16,
            runSpacing: HoreliaSpacing.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: start,
          ),
        ?report,
      ],
    );
  }
}

/// A photo of a review, read from the private bucket with the session; a
/// photo Horélia took down, or one that does not load, shows the neutral
/// image.
class ReviewPhotoThumb extends StatelessWidget {
  const ReviewPhotoThumb({
    required this.request,
    required this.label,
    this.takenDown = false,
    this.size = 56,
    super.key,
  });

  final ReviewPhotoRequest? request;
  final String label;
  final bool takenDown;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final placeholder = Container(
      width: size,
      height: size,
      color: takenDown ? colors.line : colors.babyPink,
      alignment: Alignment.center,
      child: Icon(
        takenDown ? HoreliaIcons.imageRemoved : HoreliaIcons.image,
        size: HoreliaSizes.iconMd,
        color: takenDown ? colors.muted : colors.plum,
      ),
    );
    final request = this.request;
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: HoreliaRadii.thumbRadius,
          child: request == null
              ? placeholder
              : Image(
                  image: NetworkImage(
                    request.url.toString(),
                    headers: request.headers,
                  ),
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}
