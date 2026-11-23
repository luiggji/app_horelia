import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/schedule_pieces.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/professional_step.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Quando fica bom?" (CLI-31): the month with how free each day is and the
/// free times of the chosen day. A full day shows the closest times instead
/// (CLI-32).
class ScheduleStep extends StatelessWidget {
  const ScheduleStep({required this.state, super.key});

  final BookingReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<BookingViewModel>();
    final month = state.month;
    final failure = state.failure;

    // Only the calendar takes room from the margin on a narrow phone.
    return ListView(
      padding: const EdgeInsets.only(
        top: HoreliaSpacing.s20,
        bottom: HoreliaSpacing.s24,
      ),
      children: [
        ...[
          BookingTitle(l10n.bookingWhenTitle),
          const SizedBox(height: HoreliaSpacing.s12),
        ].map(_inMargin),
        if (month == null && failure != null)
          ...[
            actionFailureNotice(
              l10n,
              failure,
              lead: l10n.bookingCalendarFailedLead,
              message: l10n.appointmentTryAgainSoon,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: HLink(
                label: l10n.tryAgain,
                onPressed: viewModel.retryMonth,
              ),
            ),
          ].map(_inMargin)
        else if (month == null)
          Semantics(
            label: l10n.loading,
            liveRegion: true,
            child: ScheduleCalendar.skeleton(),
          )
        else ...[
          ScheduleCalendar(
            month: month,
            selected: state.day,
            loading: state.monthLoading,
            showLegend: true,
            onDaySelected: (day) => unawaited(viewModel.selectDay(day)),
            onPrevious: viewModel.showPreviousMonth,
            onNext: viewModel.showNextMonth,
          ),
          ...[
            if (failure != null) ...[
              const SizedBox(height: HoreliaSpacing.s12),
              actionFailureNotice(
                l10n,
                failure,
                lead: l10n.bookingCalendarFailedLead,
                message: l10n.appointmentTryAgainSoon,
              ),
            ],
            const SizedBox(height: HoreliaSpacing.s16),
            ..._day(context, l10n),
          ].map(_inMargin),
        ],
      ],
    );
  }

  static Widget _inMargin(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.listMargin),
    child: child,
  );

  /// What comes under the calendar: the free times of the chosen day, or
  /// the closest ones when it is full.
  List<Widget> _day(BuildContext context, AppLocalizations l10n) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<BookingViewModel>();
    final day = state.day;
    if (day == null) {
      return [
        Text(
          l10n.reschedulePickDay,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ];
    }
    final slots = state.slots;
    final slotsFailure = state.slotsFailure;
    if (state.dayIsFull && slotsFailure == null) {
      final alternatives = state.alternatives;
      return [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            l10n.dayFullTitle(
              capitalize(l10n.weekdayName('d${day.weekday}')),
              day.day,
            ),
            style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Text(
          alternatives.isEmpty
              ? l10n.bookingDayFullAlone
              : l10n.bookingDayFullMessage,
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
        if (alternatives.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          SlotAlternatives(
            slots: alternatives,
            onChoose: (slot) => unawaited(viewModel.chooseAlternative(slot)),
          ),
        ],
      ];
    }
    return [
      DaySlotsHeader(day: day, count: slots?.length),
      const SizedBox(height: HoreliaSpacing.s10),
      if (slotsFailure != null) ...[
        actionFailureNotice(
          l10n,
          slotsFailure,
          lead: l10n.slotsFailedLead,
          message: l10n.appointmentTryAgainSoon,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HLink(label: l10n.tryAgain, onPressed: viewModel.retrySlots),
        ),
      ] else if (slots == null)
        const DaySlotsSkeleton()
      else
        DaySlots(
          slots: slots,
          selected: state.draft.start,
          onSelected: viewModel.selectSlot,
        ),
    ];
  }
}

/// The footer of "Quando fica bom?": the chosen day and time with
/// "Continuar", or the way into the waitlist on a full day.
class ScheduleFooter extends StatelessWidget {
  const ScheduleFooter({
    required this.state,
    required this.onWaitlist,
    super.key,
  });

  final BookingReady state;

  /// Opens the waitlist of the chosen day.
  final VoidCallback onWaitlist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final day = state.day;
    if (day != null && state.dayIsFull && state.slotsFailure == null) {
      return HActionBar(
        children: [
          Expanded(
            child: HButton.primary(
              label: l10n.bookingJoinWaitlistOf(
                l10n.weekdayName('d${day.weekday}'),
              ),
              expand: true,
              onPressed: onWaitlist,
            ),
          ),
        ],
      );
    }
    final start = state.draft.start;
    final end = state.draft.end;
    final (title, caption) = switch ((day, start)) {
      (_, final start?) => (
        l10n.summaryDayTime(
          capitalize(formatWeekdayDate(l10n, start)),
          formatTime(start),
        ),
        end == null ? '' : l10n.bookingEndsAt(formatTime(end)),
      ),
      (final day?, _) => (
        capitalize(formatWeekdayDate(l10n, day)),
        l10n.reschedulePickSlot,
      ),
      _ => (l10n.reschedulePick, l10n.reschedulePickDay),
    };
    return BookingFooter(
      title: title,
      caption: caption,
      captionFirst: false,
      button: HButton.primary(
        label: l10n.bookingContinue,
        expand: HoreliaTextScale.isLarge(context),
        onPressed: start == null ? null : context.read<BookingViewModel>().next,
      ),
    );
  }
}
