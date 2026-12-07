import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/salon_booking/ui/booking_texts.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/booking_frame.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/time_step.dart';
import 'package:horelia_negocios/features/services/ui/service_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The start of the booking in UTC: the free slot, or the fit-in in the
/// salon's clock; null while unknown or when that hour does not exist.
DateTime? bookingStart(BookingFlow flow) {
  if (flow.mode == BookingTimeMode.free) return flow.slot;
  final date = flow.date;
  final time = flow.fitInTime;
  if (date == null || time == null) return null;
  final start = ZonedDateTime.local(
    flow.catalog.zone,
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  if (start.hour != time.hour || start.minute != time.minute) return null;
  return start.utc;
}

/// NGW-23, the review (US-080): the client ("Sem app"), the services, who
/// does them, start and end in the salon's zone, "Encaixe" and the note for
/// the team (300, "Só a equipe vê"); the refusals of the database with why.
class ReviewStep extends StatefulWidget {
  const ReviewStep({required this.flow, super.key});

  final BookingFlow flow;

  @override
  State<ReviewStep> createState() => _ReviewStepState();
}

class _ReviewStepState extends State<ReviewStep> {
  late final TextEditingController _note = TextEditingController(
    text: widget.flow.staffNote,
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
    final flow = widget.flow;
    final viewModel = context.read<SalonBookingViewModel>();
    final zone = flow.catalog.zone;
    final client = flow.client!;
    final start = bookingStart(flow);
    final date = flow.date!;
    final overline = HoreliaTextStyles.overline.copyWith(color: colors.muted);
    var at = start;
    final services = <Widget>[];
    for (final line in flow.lines) {
      final from = at;
      final to = from?.add(line.duration);
      at = to;
      services.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s8),
          child: Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [line.service.name, ?line.variant?.name].join(' · '),
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      from == null || to == null
                          ? line.staffName ?? l10n.bookNoPreference
                          : l10n.bookServiceWith(
                              line.staffName ?? l10n.bookNoPreference,
                              formatInstant(from, zone),
                              formatInstant(to, zone),
                            ),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (line.price case final Money price)
                Text(
                  price.format(),
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      );
    }
    final end = start?.add(flow.duration);
    return BookingCard(
      title: l10n.bookReviewTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: HoreliaSpacing.s8),
          Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name ?? '',
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.plum,
                      ),
                    ),
                    if (client.whatsappE164 != null)
                      Text(
                        formatPhone(client.whatsappE164),
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (!client.hasApp)
                HTag(label: l10n.clientNoApp, tone: HTagTone.neutral),
            ],
          ),
          Divider(height: HoreliaSpacing.s32, color: colors.line),
          Text(formatLongDay(l10n, date).toUpperCase(), style: overline),
          const SizedBox(height: HoreliaSpacing.s4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: HoreliaSpacing.s12,
            children: [
              Text(
                start == null || end == null
                    ? '—'
                    : l10n.bookTimeRange(
                        formatInstant(start, zone),
                        formatInstant(end, zone),
                      ),
                style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
              ),
              Text(
                l10n.bookTimezone,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
          if (flow.mode == BookingTimeMode.fitIn) ...[
            const SizedBox(height: HoreliaSpacing.s8),
            Wrap(
              spacing: HoreliaSpacing.s8,
              children: [
                HTag(label: l10n.agendaFitIn, icon: HoreliaIcons.time),
              ],
            ),
          ],
          Divider(height: HoreliaSpacing.s32, color: colors.line),
          ...services,
          Divider(height: HoreliaSpacing.s32, color: colors.line),
          HTextField(
            label: l10n.bookStaffNote,
            labelSuffix: l10n.bookStaffNoteOptional,
            controller: _note,
            enabled: !flow.submitting,
            maxLines: 3,
            helperText:
                '${l10n.bookStaffNoteHint} '
                '${l10n.bookStaffNoteCount(flow.staffNote.length)}',
            errorText: flow.staffNote.length > BookingFlow.maxStaffNote
                ? l10n.bookRefusalNoteTooLong
                : null,
            onChanged: viewModel.setStaffNote,
          ),
          _Refusals(flow: flow),
        ],
      ),
    );
  }
}

class _Refusals extends StatelessWidget {
  const _Refusals({required this.flow});

  final BookingFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final zone = flow.catalog.zone;
    final children = <Widget>[];
    if (flow.refusal case final AppFailure failure) {
      final lost =
          failure is ConflictFailure &&
          failure.code == ConflictCodes.slotUnavailable;
      children.add(
        HAlert(
          tone: HAlertTone.error,
          message: lost && flow.nearest.isNotEmpty
              ? l10n.bookNearest
              : bookingRefusalLine(
                  l10n,
                  failure,
                  zone: zone,
                  clientName: flow.client?.name,
                ),
          announce: true,
        ),
      );
      if (lost && flow.nearest.isNotEmpty) {
        children.add(
          BookingSlots(
            slots: flow.nearest,
            zone: zone,
            selected: flow.slot,
            onSelected: viewModel.chooseSlot,
          ),
        );
      }
    }
    if (flow.conflict.isNotEmpty) {
      children
        ..add(
          HAlert(
            tone: HAlertTone.error,
            message: l10n.bookConflict,
            announce: true,
          ),
        )
        ..addAll([
          for (final item in flow.conflict)
            Container(
              padding: const EdgeInsets.all(HoreliaSpacing.s12),
              decoration: BoxDecoration(
                borderRadius: HoreliaRadii.fieldRadius,
                border: Border.all(color: colors.line),
              ),
              child: Text(
                l10n.bookConflictLine(
                  formatInstant(item.startsAt, zone),
                  formatInstant(item.endsAt, zone),
                  conflictWhat(l10n, item),
                ),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ),
          Text(
            l10n.bookConflictFoot,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ]);
    }
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: HoreliaSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: children,
      ),
    );
  }
}

/// The side of "Marcar": the summary of the steps with "Continuar", or on
/// the review the length, the price, the notice for a client without the
/// app, "Marcar" and "Voltar e mudar".
class BookingSide extends StatelessWidget {
  const BookingSide({required this.flow, super.key});

  final BookingFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final review = flow.step == BookingStep.review;
    final index = BookingStep.values.indexOf(flow.step);
    final next = review ? null : BookingStep.values[index + 1];
    final zone = flow.catalog.zone;
    final client = flow.client;
    final start = bookingStart(flow);
    final rows = <(IconData, String, String, String?)>[];
    if (review) {
      rows
        ..add((
          HoreliaIcons.time,
          l10n.bookReviewDuration,
          formatServiceDuration(flow.duration),
          null,
        ))
        ..add((
          HoreliaIcons.price,
          l10n.bookReviewPrice,
          flow.price?.format() ?? l10n.bookReviewPriceUnknown,
          l10n.bookReviewPricePaid,
        ));
    } else {
      final staff = {
        for (final line in flow.lines) line.staffName ?? l10n.bookNoPreference,
      };
      rows
        ..add((
          HoreliaIcons.profile,
          l10n.bookSummaryClient,
          client?.name ?? l10n.bookSummaryNone,
          client == null
              ? null
              : [
                  if (client.whatsappE164 != null)
                    formatPhone(client.whatsappE164),
                  if (client.hasApp) l10n.clientHasApp else l10n.clientNoApp,
                ].join(' · '),
        ))
        ..add((
          HoreliaIcons.list,
          l10n.bookSummaryServices,
          flow.lines.isEmpty
              ? l10n.bookSummaryNone
              : flow.lines.map((line) => line.service.name).join(', '),
          flow.lines.isEmpty
              ? null
              : [
                  formatServiceDuration(flow.duration),
                  ?flow.price?.format(),
                ].join(' · '),
        ))
        ..add((
          HoreliaIcons.team,
          l10n.bookSummaryStaff,
          staff.isEmpty ? l10n.bookSummaryNone : staff.join(', '),
          null,
        ))
        ..add((
          HoreliaIcons.calendar,
          l10n.bookSummaryTime,
          flow.date == null || !flow.timeReady
              ? l10n.bookSummaryNone
              : formatLongDay(l10n, flow.date!),
          start == null || !flow.timeReady
              ? null
              : [
                  l10n.bookTimeRange(
                    formatInstant(start, zone),
                    formatInstant(start.add(flow.duration), zone),
                  ),
                  l10n.bookTimezone,
                ].join(' · '),
        ));
    }
    return BookingCard(
      title: review ? l10n.bookReviewSide : l10n.bookSummaryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, label, value, detail)) in rows.indexed) ...[
            if (i > 0) Divider(height: HoreliaSpacing.s24, color: colors.line),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s12,
              children: [
                Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      Text(
                        value,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (review && client != null && !client.hasApp) ...[
            const SizedBox(height: HoreliaSpacing.s16),
            HAlert(icon: HoreliaIcons.chat, message: l10n.bookReviewNoApp),
          ],
          const SizedBox(height: HoreliaSpacing.s20),
          if (review) ...[
            HButton.primary(
              label: flow.submitting ? l10n.bookSubmitting : l10n.bookAction,
              leadingIcon: HoreliaIcons.selected,
              loading: flow.submitting,
              expand: true,
              onPressed: flow.canSubmit ? viewModel.submit : null,
            ),
            const SizedBox(height: HoreliaSpacing.s8),
            HButton.text(
              label: l10n.bookChange,
              expand: true,
              onPressed: flow.submitting
                  ? null
                  : () => viewModel.goTo(BookingStep.time),
            ),
          ] else
            HButton.primary(
              label: l10n.bookContinue,
              expand: true,
              onPressed: next != null && flow.canOpen(next)
                  ? viewModel.next
                  : null,
            ),
        ],
      ),
    );
  }
}
