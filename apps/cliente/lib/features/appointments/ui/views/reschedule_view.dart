import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/l10n/schedule_formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Remarcar (CLI-43): the same calendar of booking, with the current time
/// remembered on top and "Mesmos serviços e equipe" in the footer.
class RescheduleView extends StatelessWidget {
  const RescheduleView({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<RescheduleViewModel>(param1: id);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: RescheduleContent(id: id),
  );
}

class RescheduleContent extends StatelessWidget {
  const RescheduleContent({required this.id, super.key});

  final String id;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : AppointmentRoute(id: id).go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<RescheduleViewModel, RescheduleState>(
      listener: (context, state) {
        // Moved: back to the appointment, which shows the new time.
        if (state is RescheduleDone) _back(context);
      },
      builder: (context, state) => Scaffold(
        appBar: HTopBar.inner(
          title: l10n.appointmentReschedule,
          onBack: () => _back(context),
        ),
        body: switch (state) {
          RescheduleInitial() ||
          RescheduleLoading() ||
          RescheduleDone() => _Skeleton(label: l10n.loading),
          RescheduleFailure(:final failure) => _failure(context, l10n, failure),
          RescheduleSuccess() => _Body(state: state),
        },
        bottomNavigationBar: state is RescheduleSuccess
            ? _Summary(state: state)
            : null,
      ),
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    final found = failure is! NotFoundFailure && failure is! ConflictFailure;
    final message = failureMessage(l10n, failure);
    return Center(
      child: SingleChildScrollView(
        child: found
            ? HStateView(
                icon: message.icon,
                title: message.title,
                message: message.message,
                actionLabel: l10n.tryAgain,
                onAction: context.read<RescheduleViewModel>().load,
              )
            // Gone, or not to come anymore: nothing to move.
            : HStateView(
                icon: HoreliaIcons.calendar,
                title: l10n.appointmentNotFoundTitle,
                message: l10n.appointmentNotFoundMessage,
                actionLabel: l10n.appointmentsSeeMine,
                onAction: () => const AppointmentsRoute().go(context),
              ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final RescheduleSuccess state;

  static HDayAvailability _dot(AvailabilityLevel level) => switch (level) {
    AvailabilityLevel.available => HDayAvailability.available,
    AvailabilityLevel.few => HDayAvailability.few,
    AvailabilityLevel.full => HDayAvailability.full,
    AvailabilityLevel.closed => HDayAvailability.closed,
  };

  static bool _sameDay(ZonedDateTime a, ZonedDateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<RescheduleViewModel>();
    final appointment = state.appointment;
    final month = state.month;
    final zone = appointment.start.zone;
    final chosen = state.day;
    final chosenHere =
        chosen != null &&
            chosen.year == month.year &&
            chosen.month == month.month
        ? chosen.day
        : null;
    final failure = state.failure;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s4,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.rescheduleHeading,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s8,
          children: [
            // The same mark the calendar puts on the day it is on today.
            ExcludeSemantics(
              child: Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.babyPink,
                  border: Border.all(
                    color: colors.taupe,
                    width: HoreliaSizes.strokeEmphasis,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '${l10n.rescheduleCurrent} ',
                  children: [
                    TextSpan(
                      text: l10n.dayCommaTime(
                        formatWeekdayDate(l10n, appointment.start),
                        formatClock(appointment.start),
                      ),
                      style: TextStyle(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        HMonthCalendar(
          year: month.year,
          month: month.month,
          title: formatMonthYear(l10n, month.year, month.month),
          weekdayLabels: [
            for (final weekday in const [7, 1, 2, 3, 4, 5, 6])
              l10n.weekdayInitial('d$weekday'),
          ],
          days: [
            for (final entry in month.days)
              HCalendarDay(
                day: entry.day.day,
                availability: _dot(entry.level),
                isToday: _sameDay(entry.day, month.today),
                isMarked: _sameDay(entry.day, appointment.start),
                semanticLabel: [
                  '${entry.day.day}',
                  if (_sameDay(entry.day, month.today)) l10n.dayToday,
                  if (_sameDay(entry.day, appointment.start))
                    l10n.calendarMarkedDay,
                  l10n.availabilityName(entry.level.name),
                  if (entry.day.day == chosenHere) l10n.calendarSelectedDay,
                ].join(', '),
              ),
          ],
          selectedDay: chosenHere,
          onDaySelected: (day) => unawaited(
            viewModel.selectDay(
              ZonedDateTime.local(zone, month.year, month.month, day),
            ),
          ),
          previousLabel: l10n.calendarPrevious,
          nextLabel: l10n.calendarNext,
          onPrevious: month.hasPrevious && !state.monthLoading
              ? viewModel.showPreviousMonth
              : null,
          onNext: month.hasNext && !state.monthLoading
              ? viewModel.showNextMonth
              : null,
        ),
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          if (failure case ConflictFailure(code: ConflictCodes.slotUnavailable))
            HStatusNotice(
              tone: HNoticeTone.error,
              lead: l10n.slotTakenLead,
              message: l10n.slotTakenMessage,
              announce: true,
            )
          else
            actionFailureNotice(
              l10n,
              failure,
              lead: l10n.rescheduleFailedLead,
              message: l10n.rescheduleFailedMessage,
            ),
        ],
        const SizedBox(height: HoreliaSpacing.s16),
        ..._day(context, l10n, colors),
      ],
    );
  }

  /// What comes under the calendar: the free times of the chosen day.
  List<Widget> _day(
    BuildContext context,
    AppLocalizations l10n,
    HoreliaColors colors,
  ) {
    final viewModel = context.read<RescheduleViewModel>();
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
    if (slots != null && slots.isEmpty && slotsFailure == null) {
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
          l10n.dayFullMessage,
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
      ];
    }
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: HoreliaSpacing.s12,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                capitalize(formatLongWeekdayDate(l10n, day)),
                style: HoreliaTextStyles.bodyLg.copyWith(
                  color: colors.plum,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (slots != null)
            Text(
              l10n.slotsFree(slots.length),
              style: HoreliaTextStyles.caption.copyWith(
                color: colors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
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
        Semantics(
          label: l10n.loading,
          liveRegion: true,
          child: Row(
            spacing: HoreliaSpacing.s8,
            children: [
              for (var i = 0; i < 4; i++)
                const Expanded(
                  child: HSkeleton(
                    height: HoreliaSizes.chipTime,
                    borderRadius: HoreliaRadii.pillRadius,
                  ),
                ),
            ],
          ),
        )
      else
        for (final (index, period) in [
          for (final period in DayPart.values)
            if (slots.any((slot) => DayPart.of(slot) == period)) period,
        ].indexed) ...[
          // Each chip brings 2 of touch margin above and below.
          if (index > 0) const SizedBox(height: HoreliaSpacing.s8),
          HTimeSlotGroup<ZonedDateTime>(
            label: l10n.periodTitle(period.name),
            icon: switch (period) {
              DayPart.morning => HoreliaIcons.morning,
              DayPart.afternoon => HoreliaIcons.afternoon,
              DayPart.evening => HoreliaIcons.evening,
            },
            semanticLabel: l10n.periodSlotsLabel(period.name),
            slots: [
              for (final slot in slots)
                if (DayPart.of(slot) == period)
                  HTimeSlot(value: slot, label: formatClock(slot)),
            ],
            selected: state.slot,
            onSelected: viewModel.selectSlot,
          ),
        ],
    ];
  }
}

/// The footer: what was chosen so far and the button that moves the
/// appointment.
class _Summary extends StatelessWidget {
  const _Summary({required this.state});

  final RescheduleSuccess state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final day = state.day;
    final slot = state.slot;
    final (title, caption) = switch ((day, slot)) {
      (_, final slot?) => (
        l10n.summaryDayTime(
          capitalize(formatWeekdayDate(l10n, slot)),
          formatClock(slot),
        ),
        l10n.rescheduleSame,
      ),
      (final day?, _) => (
        capitalize(formatWeekdayDate(l10n, day)),
        l10n.reschedulePickSlot,
      ),
      _ => (l10n.reschedulePick, l10n.rescheduleSame),
    };
    final large = usesLargeText(context);
    final summary = Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: HoreliaTextStyles.bodyLg.copyWith(
              color: colors.plum,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            caption,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
    final confirm = HButton.primary(
      label: state.submitting
          ? l10n.rescheduleConfirming
          : l10n.rescheduleConfirm,
      expand: large,
      loading: state.submitting,
      onPressed: slot == null
          ? null
          : context.read<RescheduleViewModel>().confirm,
    );
    return HActionBar(
      children: large
          ? [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s8,
                  children: [summary, confirm],
                ),
              ),
            ]
          : [
              Expanded(child: summary),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: confirm,
              ),
            ],
    );
  }
}

/// Remarcar while it loads: the shape of the title and of the calendar.
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          HoreliaSpacing.listMargin,
          HoreliaSpacing.s8,
          HoreliaSpacing.listMargin,
          HoreliaSpacing.s24,
        ),
        children: const [
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 0.7,
            child: HSkeleton(height: 28),
          ),
          SizedBox(height: HoreliaSpacing.s20),
          HSkeleton(height: 320, borderRadius: HoreliaRadii.cardLgRadius),
        ],
      ),
    ),
  );
}
