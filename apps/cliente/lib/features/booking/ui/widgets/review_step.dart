import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/other_appointment.dart';
import 'package:horelia_cliente/features/booking/domain/entities/price_change.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Confira e confirme" (CLI-33): the place, the day and time with "Trocar",
/// each service with who does it and its price, the total, and a note for
/// the place.
class ReviewStep extends StatefulWidget {
  const ReviewStep({required this.state, super.key});

  final BookingReady state;

  @override
  State<ReviewStep> createState() => _ReviewStepState();
}

class _ReviewStepState extends State<ReviewStep> {
  late final TextEditingController _note = TextEditingController(
    text: widget.state.draft.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<BookingViewModel>();
    final state = widget.state;
    final failure = state.failure;
    final hours = state.draft.place.freeCancelHours;

    return ListView(
      // The note has a keyboard: dragging the screen puts it away.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s20,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        BookingTitle(l10n.bookingReviewTitle),
        const SizedBox(height: HoreliaSpacing.s12),
        _ReviewCard(
          draft: state.draft,
          // Nothing that changes the booking while it is on its way.
          onChangeTime: state.submitting ? null : viewModel.changeTime,
        ),
        if (failure != null && !_isNoteTooLong(failure)) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          _failureNotice(context, l10n, failure),
        ],
        const SizedBox(height: HoreliaSpacing.s20),
        HTextField(
          errorText: failure != null && _isNoteTooLong(failure)
              ? l10n.bookingNoteTooLong
              : null,
          label: l10n.bookingNoteLabel,
          labelSuffix: l10n.bookingNoteOptional,
          hintText: l10n.bookingNoteHint,
          controller: _note,
          enabled: !state.submitting,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          onChanged: viewModel.setNote,
        ),
        if (hours != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s8,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  top: HoreliaSpacing.onFirstLine(
                    HoreliaSizes.iconSm,
                    HoreliaTextStyles.body,
                  ),
                ),
                child: Icon(
                  HoreliaIcons.info,
                  size: HoreliaSizes.iconSm,
                  color: colors.muted,
                ),
              ),
              Expanded(
                child: Text(
                  l10n.bookingCancelPolicy(hours),
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

bool _isNoteTooLong(AppFailure failure) =>
    failure is ConflictFailure && failure.code == ConflictCodes.noteTooLong;

/// Why the booking did not go through, as the agenda said it (FR-068): the
/// limit of the place with its number, a time of hers at the same hour
/// with the way to it, and the rest as a failure to try again.
Widget _failureNotice(
  BuildContext context,
  AppLocalizations l10n,
  AppFailure failure,
) => switch (failure) {
  ConflictFailure(code: ConflictCodes.bookingLimitReached, :final cause) =>
    HAlert(
      tone: HAlertTone.warning,
      lead: l10n.bookingLimitLead,
      message: cause is BookingLimit
          ? l10n.bookingLimitReachedMessage(cause.count)
          : l10n.bookingLimitReachedNoCount,
      announce: true,
    ),
  ConflictFailure(code: ConflictCodes.clientOverlap, :final cause) =>
    overlapNotice(context, l10n, cause),
  // The salon changed a price after the review (spec 009, US-097): the
  // card above already shows the prices of now.
  ConflictFailure(code: ConflictCodes.priceChanged, :final cause) => HAlert(
    tone: HAlertTone.warning,
    message: cause is PriceChange
        ? l10n.bookingPriceChanged(cause.total.format())
        : l10n.bookingPriceChangedNoTotal,
    announce: true,
  ),
  _ => actionFailureNotice(
    l10n,
    failure,
    lead: l10n.bookingFailedLead,
    message: l10n.appointmentTryAgainSoon,
  ),
};

/// Her other appointment at the same hour (`client_overlap`), with the way
/// to it: that appointment when the agenda named it, Agendamentos when not.
Widget overlapNotice(
  BuildContext context,
  AppLocalizations l10n,
  Object? cause,
) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: HoreliaSpacing.s8,
  children: [
    HAlert(
      tone: HAlertTone.warning,
      lead: l10n.bookingOverlapLead,
      message: l10n.bookingOverlapMessage,
      announce: true,
    ),
    if (cause is OtherAppointment)
      HLink(
        label: l10n.bookingSeeOtherAppointment,
        onPressed: () => unawaited(
          AppointmentRoute(id: cause.appointmentId).push<void>(context),
        ),
      )
    else
      HLink(
        label: l10n.bookingSeeAppointments,
        onPressed: () => const AppointmentsRoute().go(context),
      ),
  ],
);

/// The booking as a card: a strip in the color of the place, its logo and
/// address, when, each service and the total.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.draft, required this.onChangeTime});

  final BookingDraft draft;

  /// Null while the booking is on its way.
  final VoidCallback? onChangeTime;

  static const double _strip = 5;
  static const double _timeWidth = 52;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final place = draft.place;
    final start = draft.start;
    final end = draft.end;
    final starts = draft.lineStarts;
    final scale = MediaQuery.textScalerOf(context);
    final divider = Divider(height: 1, thickness: 1, color: colors.line);
    const inner = EdgeInsets.symmetric(
      horizontal: HoreliaSpacing.s16,
      vertical: HoreliaSpacing.s14,
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardLgRadius,
        boxShadow: HoreliaShadows.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Container(
              height: _strip,
              color: Color(place.identity.accentColor),
            ),
          ),
          Padding(
            padding: inner,
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                ExcludeSemantics(child: placeLogoOf(place, size: 44)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.name,
                        style: HoreliaTextStyles.titleSm.copyWith(
                          color: colors.plum,
                        ),
                      ),
                      Text(
                        [
                          ?place.address.street,
                          place.address.neighborhood,
                        ].join(' · '),
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          divider,
          if (start != null && end != null) ...[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                HoreliaSpacing.s16,
                HoreliaSpacing.s4,
                HoreliaSpacing.s16,
                HoreliaSpacing.s4,
              ),
              child: _WhenRow(
                start: start,
                end: end,
                onChangeTime: onChangeTime,
              ),
            ),
            divider,
          ],
          Padding(
            padding: inner,
            child: Column(
              spacing: HoreliaSpacing.s12,
              children: [
                for (final (index, line) in draft.lines.indexed)
                  MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: HoreliaSpacing.s8,
                      children: [
                        if (starts.isNotEmpty)
                          SizedBox(
                            width: scale.scale(_timeWidth),
                            child: Text(
                              formatTime(starts[index]),
                              style: HoreliaTextStyles.body.copyWith(
                                color: colors.plum,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ExcludeSemantics(
                          child: Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: colors.raspberry,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.choice.service.name,
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.plum,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                l10n.bookingLineDetail(
                                  line.professional?.name ??
                                      l10n.bookingNoPreference,
                                  formatDuration(
                                    l10n,
                                    line.choice.durationMinutes,
                                  ),
                                ),
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          line.choice.price.format(),
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.plum,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          divider,
          Padding(
            padding: inner,
            child: MergeSemantics(
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.bookingTotal,
                          style: HoreliaTextStyles.bodyLg.copyWith(
                            color: colors.plum,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          l10n.bookingPayAtPlace,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    draft.total.format(),
                    style: HoreliaTextStyles.headline.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The day and the time of the booking with "Trocar" beside them; under
/// them with large text.
class _WhenRow extends StatelessWidget {
  const _WhenRow({
    required this.start,
    required this.end,
    required this.onChangeTime,
  });

  final ZonedDateTime start;
  final ZonedDateTime end;
  final VoidCallback? onChangeTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final large = HoreliaTextScale.isLarge(context);
    final when = Row(
      spacing: HoreliaSpacing.s12,
      children: [
        ExcludeSemantics(
          child: Icon(
            HoreliaIcons.calendar,
            size: HoreliaSizes.iconMd,
            color: colors.plum,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capitalize(formatLongWeekdayDate(l10n, start)),
                  style: HoreliaTextStyles.bodyLg.copyWith(
                    color: colors.plum,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l10n.bookingTimeRange(formatTime(start), formatTime(end)),
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    final change = Semantics(
      label: l10n.bookingChangeTimeLabel,
      button: true,
      enabled: onChangeTime != null,
      excludeSemantics: true,
      onTap: onChangeTime,
      child: HLink(label: l10n.bookingChangeTime, onPressed: onChangeTime),
    );
    return large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [when, change],
          )
        : Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Expanded(child: when),
              change,
            ],
          );
  }
}

/// The footer of the review: "Confirmar agendamento".
class ReviewFooter extends StatelessWidget {
  const ReviewFooter({required this.state, required this.onConfirm, super.key});

  final BookingReady state;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return HActionBar(
      children: [
        Expanded(
          child: HButton.primary(
            label: state.submitting
                ? l10n.bookingConfirming
                : l10n.bookingConfirm,
            expand: true,
            loading: state.submitting,
            onPressed: state.draft.start == null ? null : onConfirm,
          ),
        ),
      ],
    );
  }
}
