import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/fit_in_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/booking_frame.dart';
import 'package:horelia_negocios/features/services/ui/service_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The end of a fit-in at [time] on [date] lasting [length], in the
/// salon's clock; null when that hour does not exist there.
String? fitInEnd(
  SalonDate date,
  FitInTime time,
  Duration length,
  EstablishmentTimeZone zone,
) {
  final start = ZonedDateTime.local(
    zone,
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  if (start.hour != time.hour || start.minute != time.minute) return null;
  return formatInstant(start.utc.add(length), zone);
}

/// The month of the calendar: free days as the app shows them; for a
/// fit-in any day from today on, closed ones too (the database asks).
class BookingCalendar extends StatelessWidget {
  const BookingCalendar({
    required this.year,
    required this.month,
    required this.today,
    required this.days,
    required this.selected,
    required this.onSelected,
    required this.onMonth,
    this.anyDay = false,
    super.key,
  });

  final int year;
  final int month;
  final SalonDate today;
  final MonthAvailability? days;
  final SalonDate? selected;
  final ValueChanged<SalonDate> onSelected;
  final void Function(int year, int month) onMonth;

  /// A fit-in: every day from today is open to choose.
  final bool anyDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = DateTime.utc(year, month + 1, 0).day;
    final chosen =
        selected != null && selected!.year == year && selected!.month == month
        ? selected!.day
        : null;
    final isCurrentMonth = year == today.year && month == today.month;
    HDayAvailability availability(SalonDate date) {
      if (date.isBefore(today)) return HDayAvailability.closed;
      if (anyDay) return HDayAvailability.available;
      return switch (days?.levelOf(date.day)) {
        null => HDayAvailability.available,
        DayLevel.available => HDayAvailability.available,
        DayLevel.few => HDayAvailability.few,
        DayLevel.full => HDayAvailability.full,
        DayLevel.closed => HDayAvailability.closed,
      };
    }

    String state(HDayAvailability value) => switch (value) {
      HDayAvailability.available => l10n.bookDayAvailable,
      HDayAvailability.few => l10n.bookDayFew,
      HDayAvailability.full => l10n.bookDayFull,
      HDayAvailability.closed => l10n.bookDayClosed,
    };

    return HMonthCalendar(
      year: year,
      month: month,
      title: l10n.bookMonthYear(
        _capitalize(l10n.monthName('m$month')),
        '$year',
      ),
      weekdayLabels: [
        for (final weekday in const [7, 1, 2, 3, 4, 5, 6])
          l10n.bookWeekdayInitial('d$weekday'),
      ],
      days: [
        for (var day = 1; day <= count; day++)
          () {
            final date = SalonDate(year, month, day);
            final value = availability(date);
            return HCalendarDay(
              day: day,
              availability: value,
              isToday: date == today,
              semanticLabel: [
                formatLongDay(l10n, date),
                if (date == today) l10n.bookDayToday,
                state(value),
                if (day == chosen) l10n.bookDaySelected,
              ].join(', '),
            );
          }(),
      ],
      selectedDay: chosen,
      onDaySelected: (day) => onSelected(SalonDate(year, month, day)),
      previousLabel: l10n.bookPreviousMonth,
      nextLabel: l10n.bookNextMonth,
      onPrevious: isCurrentMonth ? null : () => onMonth(year, month - 1),
      onNext: () => onMonth(year, month + 1),
      legend: anyDay
          ? const []
          : [
              HCalendarLegendItem(
                availability: HDayAvailability.available,
                label: l10n.bookLegendAvailable,
              ),
              HCalendarLegendItem(
                availability: HDayAvailability.few,
                label: l10n.bookLegendFew,
              ),
              HCalendarLegendItem(
                availability: HDayAvailability.full,
                label: l10n.bookLegendFull,
              ),
            ],
    );
  }

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// The free slots of a day, by morning, afternoon and evening of the
/// salon's clock.
class BookingSlots extends StatelessWidget {
  const BookingSlots({
    required this.slots,
    required this.zone,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<DateTime> slots;
  final EstablishmentTimeZone zone;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = <(String, IconData, List<DateTime>)>[
      (l10n.bookMorning, HoreliaIcons.morning, []),
      (l10n.bookAfternoon, HoreliaIcons.afternoon, []),
      (l10n.bookEvening, HoreliaIcons.evening, []),
    ];
    for (final slot in slots) {
      final hour = ZonedDateTime.fromUtc(slot, zone).hour;
      groups[hour < 12
              ? 0
              : hour < 18
              ? 1
              : 2]
          .$3
          .add(slot);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s12,
      children: [
        for (final (label, icon, items) in groups)
          if (items.isNotEmpty)
            HTimeSlotGroup<DateTime>(
              label: label,
              icon: icon,
              semanticLabel: label,
              slots: [
                for (final slot in items)
                  HTimeSlot(value: slot, label: formatInstant(slot, zone)),
              ],
              selected: selected,
              onSelected: onSelected,
            ),
      ],
    );
  }
}

/// NGW-22, the day and the time (US-080, US-082): the free slots the client
/// sees in the app, or "Encaixe" at any minute, typed in the salon's clock.
class TimeStep extends StatelessWidget {
  const TimeStep({required this.flow, required this.wide, super.key});

  final BookingFlow flow;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final fitIn = flow.mode == BookingTimeMode.fitIn;
    final calendar = BookingCalendar(
      year: flow.year,
      month: flow.month,
      today: flow.today,
      days: flow.monthDays,
      selected: flow.date,
      anyDay: fitIn,
      onSelected: viewModel.chooseDate,
      onMonth: viewModel.showMonth,
    );
    final date = flow.date;
    final Widget right;
    if (date == null) {
      right = const SizedBox.shrink();
    } else if (fitIn) {
      right = _FitIn(flow: flow, date: date);
    } else {
      right = _FreeSlots(flow: flow, date: date);
    }
    final failure = flow.monthFailure;
    return BookingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s12,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.bookTimeTitle,
                  style: HoreliaTextStyles.headline.copyWith(
                    color: colors.plum,
                  ),
                ),
              ),
              // With large text the two options become chips, which wrap
              // instead of overflowing.
              if (HoreliaTextScale.isLarge(context))
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  runSpacing: HoreliaSpacing.s8,
                  children: [
                    for (final (mode, label) in [
                      (BookingTimeMode.free, l10n.bookFreeSlots),
                      (BookingTimeMode.fitIn, l10n.bookFitIn),
                    ])
                      HChip(
                        label: label,
                        selected: flow.mode == mode,
                        onPressed: () => viewModel.setMode(mode),
                      ),
                  ],
                )
              else
                HSegmentedControl<BookingTimeMode>(
                  semanticLabel: '${l10n.bookFreeSlots} / ${l10n.bookFitIn}',
                  segments: [
                    HSegment(
                      value: BookingTimeMode.free,
                      label: l10n.bookFreeSlots,
                    ),
                    HSegment(
                      value: BookingTimeMode.fitIn,
                      label: l10n.bookFitIn,
                    ),
                  ],
                  value: flow.mode,
                  onChanged: viewModel.setMode,
                ),
            ],
          ),
          if (failure != null && !fitIn) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            HAlert(
              tone: HAlertTone.error,
              message: failureLine(l10n, failure),
              announce: true,
            ),
            const SizedBox(height: HoreliaSpacing.s8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: HButton.outline(
                label: l10n.retry,
                size: HButtonSize.compact,
                onPressed: viewModel.retryTime,
              ),
            ),
          ],
          const SizedBox(height: HoreliaSpacing.s16),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s24,
              children: [
                SizedBox(width: 340, child: calendar),
                Expanded(child: right),
              ],
            )
          else ...[
            calendar,
            const SizedBox(height: HoreliaSpacing.s16),
            right,
          ],
        ],
      ),
    );
  }
}

class _DayTitle extends StatelessWidget {
  const _DayTitle({required this.date, required this.subtitle});

  final SalonDate date;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            formatLongDay(l10n, date),
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
        ),
        Text(
          subtitle,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

class _FreeSlots extends StatelessWidget {
  const _FreeSlots({required this.flow, required this.date});

  final BookingFlow flow;
  final SalonDate date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final slots = flow.slots;
    final failure = flow.slotsFailure;
    final Widget body;
    if (failure != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          HAlert(
            tone: HAlertTone.error,
            message: failureLine(l10n, failure),
            announce: true,
          ),
          HButton.outline(
            label: l10n.retry,
            size: HButtonSize.compact,
            onPressed: viewModel.retryTime,
          ),
        ],
      );
    } else if (flow.slotsLoading || slots == null) {
      body = Semantics(
        label: l10n.bookSlotsLoading,
        child: const Column(
          spacing: HoreliaSpacing.s8,
          children: [HSkeleton(height: 44), HSkeleton(height: 44)],
        ),
      );
    } else if (slots.isEmpty) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.bookNoSlots,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          ),
          HButton.outline(
            label: l10n.bookUseFitIn,
            size: HButtonSize.compact,
            onPressed: () => viewModel.setMode(BookingTimeMode.fitIn),
          ),
        ],
      );
    } else {
      body = BookingSlots(
        slots: slots,
        zone: flow.catalog.zone,
        selected: flow.slot,
        onSelected: viewModel.chooseSlot,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayTitle(
          date: date,
          subtitle: '${_capitalize(l10n.bookTimezone)} · ${l10n.bookSameAsApp}',
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        body,
        const SizedBox(height: HoreliaSpacing.s16),
        HAlert(icon: HoreliaIcons.time, message: l10n.bookFitInTip),
      ],
    );
  }

  static String _capitalize(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

class _FitIn extends StatelessWidget {
  const _FitIn({required this.flow, required this.date});

  final BookingFlow flow;
  final SalonDate date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final noStaff = flow.lines.any((line) => line.staffMemberId == null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DayTitle(date: date, subtitle: l10n.bookFitInHint),
        const SizedBox(height: HoreliaSpacing.s12),
        FitInTimeField(
          initial: flow.fitInTime,
          date: date,
          duration: flow.duration,
          zone: flow.catalog.zone,
          onChanged: viewModel.setFitInTime,
        ),
        if (noStaff) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          HAlert(
            tone: HAlertTone.warning,
            message: l10n.bookFitInStaffRequired,
          ),
        ],
      ],
    );
  }
}

/// The start of a fit-in typed in the salon's clock, and the end it gives
/// with [duration] ("Começa" and "Termina", NGW-22 and NGW-26).
class FitInTimeField extends StatefulWidget {
  const FitInTimeField({
    required this.initial,
    required this.date,
    required this.duration,
    required this.zone,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final FitInTime? initial;
  final SalonDate date;
  final Duration duration;
  final EstablishmentTimeZone zone;

  /// The hour typed, or null while the field does not hold one.
  final ValueChanged<FitInTime?> onChanged;
  final bool enabled;

  @override
  State<FitInTimeField> createState() => _FitInTimeFieldState();
}

class _FitInTimeFieldState extends State<FitInTimeField> {
  late final FitInViewModel _field = FitInViewModel(initial: widget.initial);
  late final TextEditingController _text = TextEditingController(
    text: _field.state.text,
  );

  @override
  void dispose() {
    _text.dispose();
    unawaited(_field.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<FitInViewModel, FitInFieldState>(
      bloc: _field,
      builder: (context, field) {
        final time = field.time;
        final end = time == null
            ? null
            : fitInEnd(widget.date, time, widget.duration, widget.zone);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s12,
          children: [
            Expanded(
              child: HTextField(
                label: l10n.bookFitInStart,
                controller: _text,
                enabled: widget.enabled,
                hintText: '08:30',
                leadingIcon: HoreliaIcons.time,
                keyboardType: TextInputType.datetime,
                errorText: field.invalid ? l10n.bookFitInInvalid : null,
                onChanged: (text) {
                  _field.edit(text);
                  widget.onChanged(_field.state.time);
                },
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s4,
                children: [
                  Text(
                    l10n.bookFitInEnd,
                    style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                  ),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      end ?? '—',
                      style: HoreliaTextStyles.titleMd.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                  Text(
                    l10n.bookFitInLength(
                      formatServiceDuration(widget.duration),
                    ),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
