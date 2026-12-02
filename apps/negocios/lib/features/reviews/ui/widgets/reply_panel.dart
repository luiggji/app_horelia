import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/ui/review_texts.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// While an action is on its way, back, the scrim and dragging the sheet
/// down do not close it until it answers (rule 13).
class HoldWhileBusy extends StatelessWidget {
  const HoldWhileBusy({required this.busy, required this.child, super.key});

  final bool busy;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: busy ? (_) {} : null,
      child: child,
    ),
  );
}

/// The review on top of a sheet: initials, name, the day, the service and
/// the stars, and the text when [withBody].
class ReviewSummaryBox extends StatelessWidget {
  const ReviewSummaryBox({
    required this.review,
    required this.zone,
    this.withBody = false,
    super.key,
  });

  final SalonReview review;
  final EstablishmentTimeZone zone;
  final bool withBody;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s14),
      decoration: BoxDecoration(
        color: colors.offWhite,
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          Row(
            spacing: HoreliaSpacing.s12,
            children: [
              ExcludeSemantics(child: HInitials(initials: review.initials)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      withBody
                          ? reviewMeta(l10n, review, zone)
                          : reviewMetaWithStars(l10n, review, zone),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (withBody)
                HStars(
                  rating: review.rating,
                  semanticLabel: l10n.reviewsStarsLabel(review.rating),
                  size: 12,
                ),
            ],
          ),
          if (withBody && review.body != null)
            Text(
              review.body!,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
        ],
      ),
    );
  }
}

/// "Responder avaliação" (`V2-NGW-05-Responder`, `V2-NGW-05-Folhas`): the
/// side panel on a wide screen, the sheet on a phone. The field holds up to
/// 500 characters with the counter; "Publicar resposta" follows rule 13.
class ReplyPanel extends StatefulWidget {
  const ReplyPanel({
    required this.review,
    required this.zone,
    required this.wide,
    required this.onClose,
    required this.onDone,
    super.key,
  });

  final SalonReview review;
  final EstablishmentTimeZone zone;
  final bool wide;
  final VoidCallback onClose;

  /// Published or edited: the review as the server has it now.
  final void Function(ReplySaved saved) onDone;

  @override
  State<ReplyPanel> createState() => _ReplyPanelState();
}

class _ReplyPanelState extends State<ReplyPanel> {
  late final TextEditingController _text = TextEditingController(
    text: context.read<ReplyViewModel>().text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final editing = widget.review.reply != null;
    return BlocConsumer<ReplyViewModel, ReplyState>(
      listener: (context, state) {
        if (state is ReplySaved) widget.onDone(state);
      },
      builder: (context, state) {
        final viewModel = context.read<ReplyViewModel>();
        final sending = state is ReplySending;
        final failure = switch (state) {
          ReplyEditing(:final failure) => failure,
          _ => null,
        };
        final length = viewModel.text.length;
        final tooLong = length > ReplyViewModel.maxLength;
        final title = editing
            ? l10n.reviewsEditPanelTitle
            : widget.wide
            ? l10n.reviewsReplyPanelTitle
            : l10n.reviewsReplySheetTitle;
        return HoldWhileBusy(
          busy: sending,
          child: HSidePanel(
            title: title,
            closeLabel: l10n.reviewsClose,
            wide: widget.wide,
            onClose: sending ? null : widget.onClose,
            footer: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HButton.primary(
                  label: sending
                      ? l10n.reviewsPublishing
                      : l10n.reviewsPublishReply,
                  loading: sending,
                  // After a refusal that makes the list stale, publishing
                  // again cannot work: only closing is left.
                  onPressed: viewModel.canSend && !reviewIsStale(failure)
                      ? viewModel.publish
                      : null,
                ),
                HButton.text(
                  label: l10n.reviewsCancel,
                  onPressed: sending ? null : widget.onClose,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReviewSummaryBox(
                  review: widget.review,
                  zone: widget.zone,
                  withBody: widget.wide,
                ),
                if (failure != null) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    tone: HAlertTone.error,
                    announce: true,
                    lead: reviewIsStale(failure)
                        ? null
                        : l10n.reviewsReplyFailedLead,
                    message: reviewIsStale(failure)
                        ? reviewFailureLine(l10n, failure)
                        : l10n.reviewsReplyFailedMessage,
                  ),
                ],
                const SizedBox(height: HoreliaSpacing.s20),
                HTextField(
                  label: l10n.reviewsReplyField,
                  controller: _text,
                  maxLines: 5,
                  enabled: !sending,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(ReplyViewModel.maxLength),
                  ],
                  onChanged: viewModel.edit,
                ),
                const SizedBox(height: HoreliaSpacing.s6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.reviewsReplyHelper,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ),
                    Text(
                      l10n.textCounter(length, ReplyViewModel.maxLength),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: tooLong ? colors.error : colors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HoreliaSpacing.s20),
                // No promise of a notice to an author who deleted her
                // account: the reply stays here and never goes public.
                if (widget.review.authorAccountDeleted)
                  HAlert(
                    tone: HAlertTone.warning,
                    icon: HoreliaIcons.userRemoved,
                    message: l10n.reviewsReplyNotPublicDeleted,
                  )
                else
                  HAlert(
                    message: editing
                        ? l10n.reviewsEditNotice
                        : l10n.reviewsReplyNotice(
                            firstNameOf(widget.review.authorName),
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
