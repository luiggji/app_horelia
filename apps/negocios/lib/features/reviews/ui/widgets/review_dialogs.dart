import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/ui/review_texts.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/widgets/reply_panel.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The frame of the dialogs of NGW-05: a card of 376 with the title in
/// Playfair and the close button; [onClose] is null while the action is
/// sent (rule 13).
class ReviewDialogFrame extends StatelessWidget {
  const ReviewDialogFrame({
    required this.title,
    required this.child,
    required this.onClose,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback? onClose;

  static const double width = 376;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.all(HoreliaSpacing.s16),
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: width),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.s24,
            HoreliaSpacing.s16,
            HoreliaSpacing.s16,
            HoreliaSpacing.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  ),
                  HIconButton(
                    icon: HoreliaIcons.close,
                    label: l10n.reviewsClose,
                    onPressed: onClose,
                  ),
                ],
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: HoreliaSpacing.s8,
                ),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Apagar a resposta?" (`V2-NGW-05-Folhas`). Pops with the review as the
/// server has it after the reply left, or [ReviewsStale] when it closes
/// after a refusal that means the list is no longer true.
class DeleteReplyDialog extends StatelessWidget {
  const DeleteReplyDialog({
    required this.review,
    required this.zone,
    super.key,
  });

  final SalonReview review;
  final EstablishmentTimeZone zone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<ReplyViewModel, ReplyState>(
      listener: (context, state) {
        if (state is ReplyDeleted) Navigator.of(context).pop(state.review);
      },
      builder: (context, state) {
        final viewModel = context.read<ReplyViewModel>();
        final deleting = state is ReplyDeleting;
        final failure = switch (state) {
          ReplyEditing(:final failure) => failure,
          _ => null,
        };
        void close() =>
            Navigator.of(context)
                .pop(reviewIsStale(failure) ? const ReviewsStale() : null);
        return HoldWhileBusy(
          busy: deleting,
          child: ReviewDialogFrame(
            title: l10n.reviewsDeleteTitle,
            onClose: deleting ? null : close,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReviewSummaryBox(review: review, zone: zone),
                const SizedBox(height: HoreliaSpacing.s16),
                Text(
                  l10n.reviewsDeleteMessage,
                  style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                ),
                if (failure != null) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    tone: HAlertTone.error,
                    announce: true,
                    message: reviewIsStale(failure)
                        ? reviewFailureLine(l10n, failure)
                        : l10n.reviewsDeleteFailed,
                  ),
                ],
                const SizedBox(height: HoreliaSpacing.s20),
                HButton.primary(
                  label: deleting
                      ? l10n.reviewsDeleting
                      : l10n.reviewsDeleteConfirm,
                  danger: true,
                  loading: deleting,
                  onPressed: deleting ? null : viewModel.delete,
                ),
                HButton.text(
                  label: l10n.reviewsDeleteKeep,
                  onPressed: deleting ? null : close,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// What the "Pedir análise" dialog ends with.
sealed class ReportOutcome {
  const ReportOutcome();
}

/// The request registered, or the one already open.
final class ReportRegistered extends ReportOutcome {
  const ReportRegistered(this.report);

  final ReviewReport report;
}

/// Closed after a refusal that means the list behind is stale (rule 17):
/// the screen reads it again.
final class ReviewsStale extends ReportOutcome {
  const ReviewsStale();
}

/// "Pedir análise" (`V2-NGW-05-Pedir-analise`): the six reasons, the note
/// required for "Outro motivo", "Enviar pedido" with rule 13.
class ReportDialog extends StatefulWidget {
  const ReportDialog({required this.review, required this.zone, super.key});

  final SalonReview review;
  final EstablishmentTimeZone zone;

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final TextEditingController _note = TextEditingController();
  AppFailure? _lastFailure;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<ReportViewModel, ReportState>(
      listener: (context, state) {
        switch (state) {
          case ReportSent(:final report):
            Navigator.of(context).pop(ReportRegistered(report));
          case ReportEditing(:final failure):
            _lastFailure = failure;
          case ReportSending():
        }
      },
      builder: (context, state) {
        final viewModel = context.read<ReportViewModel>();
        final sending = state is ReportSending;
        final (noteError, failure) = switch (state) {
          ReportEditing(:final noteError, :final failure) => (
            noteError,
            failure,
          ),
          _ => (null, null),
        };
        final reason = viewModel.reason;
        void close() =>
            Navigator.of(context)
                .pop(reviewIsStale(_lastFailure) ? const ReviewsStale() : null);
        final noteText = switch (noteError) {
          ReportNoteError.missing => l10n.reviewsReportNoteMissing,
          ReportNoteError.tooShort => l10n.reviewsReportNoteTooShort(
            ReportViewModel.minNote,
          ),
          null => null,
        };
        return HoldWhileBusy(
          busy: sending,
          child: ReviewDialogFrame(
            title: l10n.reviewsReportTitle,
            onClose: sending ? null : close,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReviewSummaryBox(review: widget.review, zone: widget.zone),
                const SizedBox(height: HoreliaSpacing.s20),
                Text(
                  l10n.reviewsReportReasonLabel,
                  style: HoreliaTextStyles.body.copyWith(
                    color: sending ? colors.muted : colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                HOptionGroup<ReviewReportReason?>(
                  semanticLabel: l10n.reviewsReportReasonLabel,
                  value: reason,
                  onChanged: sending
                      ? null
                      : (value) {
                          if (value == null) return;
                          if (!value.needsNote) _note.clear();
                          viewModel.choose(value);
                        },
                  options: [
                    for (final value in ReviewReportReason.values)
                      HOption(value: value, label: reasonLabel(l10n, value)),
                  ],
                ),
                if (reason == ReviewReportReason.other) ...[
                  const SizedBox(height: HoreliaSpacing.s12),
                  HTextField(
                    label: l10n.reviewsReportNoteLabel,
                    controller: _note,
                    enabled: !sending,
                    autofocus: true,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    errorText: noteText,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(ReportViewModel.maxNote),
                    ],
                    onChanged: viewModel.editNote,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      l10n.textCounter(
                        viewModel.note.length,
                        ReportViewModel.maxNote,
                      ),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                ] else if (!sending) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(message: l10n.reviewsReportNotice),
                ],
                if (failure != null) ...[
                  const SizedBox(height: HoreliaSpacing.s16),
                  HAlert(
                    tone: HAlertTone.error,
                    announce: true,
                    message: reviewIsStale(failure)
                        ? reviewFailureLine(l10n, failure)
                        : l10n.reviewsReportFailed,
                  ),
                ],
                const SizedBox(height: HoreliaSpacing.s20),
                HButton.primary(
                  label: sending
                      ? l10n.reviewsReportSending
                      : l10n.reviewsReportSend,
                  loading: sending,
                  onPressed: sending || reason == null || reviewIsStale(failure)
                      ? null
                      : viewModel.submit,
                ),
                HButton.text(
                  label: l10n.reviewsCancel,
                  onPressed: sending ? null : close,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
