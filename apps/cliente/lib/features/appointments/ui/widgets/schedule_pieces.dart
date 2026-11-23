import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/waitlist_item.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The pieces booking (CLI-31) and rescheduling (CLI-43) share: the calendar
/// of a month as the agenda sees it and the free times of a day.

HDayAvailability _dot(AvailabilityLevel level) => switch (level) {
  AvailabilityLevel.available => HDayAvailability.available,
  AvailabilityLevel.few => HDayAvailability.few,
  AvailabilityLevel.full => HDayAvailability.full,
  AvailabilityLevel.closed => HDayAvailability.closed,
};

/// A month of the agenda of a place, with how free each day is. It takes the
/// whole width of the screen and keeps the list margin on each side, less on
/// a phone too narrow for days of 48 to the touch (ADR-0018).
class ScheduleCalendar extends StatelessWidget {
  const ScheduleCalendar({
    required this.month,
    required this.onDaySelected,
    this.selected,
    this.marked,
    this.loading = false,
    this.onPrevious,
    this.onNext,
    this.showLegend = false,
    super.key,
  });

  /// The calendar while its month loads, as wide as the calendar.
  static Widget skeleton() => LayoutBuilder(
    builder: (context, constraints) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: HMonthCalendar.marginFor(
          constraints.maxWidth,
          HoreliaSpacing.listMargin,
        ),
      ),
      child: const HSkeleton(
        height: HoreliaSkeletonSizes.calendar,
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
    ),
  );

  final MonthAvailability month;

  /// The chosen day, in any month.
  final ZonedDateTime? selected;

  /// The day an appointment is on today, when rescheduling.
  final ZonedDateTime? marked;

  /// Changing month: the arrows wait.
  final bool loading;
  final ValueChanged<ZonedDateTime> onDaySelected;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Shows what the dots mean under the days.
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final zone = month.today.zone;
    final chosen = selected;
    final marked = this.marked;
    final chosenHere =
        chosen != null &&
            chosen.year == month.year &&
            chosen.month == month.month
        ? chosen.day
        : null;
    return HMonthCalendar(
      margin: HoreliaSpacing.listMargin,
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
            isToday: isSameDay(entry.day, month.today),
            isMarked: marked != null && isSameDay(entry.day, marked),
            semanticLabel: [
              '${entry.day.day}',
              if (isSameDay(entry.day, month.today)) l10n.dayToday,
              if (marked != null && isSameDay(entry.day, marked))
                l10n.calendarMarkedDay,
              l10n.availabilityName(entry.level.name),
              if (entry.day.day == chosenHere) l10n.calendarSelectedDay,
            ].join(', '),
          ),
      ],
      selectedDay: chosenHere,
      onDaySelected: (day) => onDaySelected(
        ZonedDateTime.local(zone, month.year, month.month, day),
      ),
      previousLabel: l10n.calendarPrevious,
      nextLabel: l10n.calendarNext,
      onPrevious: month.hasPrevious && !loading ? onPrevious : null,
      onNext: month.hasNext && !loading ? onNext : null,
      legend: [
        if (showLegend)
          for (final level in const [
            AvailabilityLevel.available,
            AvailabilityLevel.few,
            AvailabilityLevel.full,
          ])
            HCalendarLegendItem(
              availability: _dot(level),
              label: capitalize(l10n.availabilityName(level.name)),
            ),
      ],
    );
  }
}

/// The title of the chosen day with how many times it has free: "Sexta, 13
/// de novembro" and "9 horários livres".
class DaySlotsHeader extends StatelessWidget {
  const DaySlotsHeader({required this.day, this.count, super.key});

  final ZonedDateTime day;

  /// How many free times; null while they load.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final count = this.count;
    return Row(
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
        if (count != null)
          Text(
            l10n.slotsFree(count),
            style: HoreliaTextStyles.caption.copyWith(
              color: colors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }
}

/// The free times of a day, by part of the day.
class DaySlots extends StatelessWidget {
  const DaySlots({
    required this.slots,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// In order.
  final List<ZonedDateTime> slots;
  final ZonedDateTime? selected;
  final ValueChanged<ZonedDateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  HTimeSlot(value: slot, label: formatTime(slot)),
            ],
            selected: selected,
            onSelected: onSelected,
          ),
        ],
      ],
    );
  }
}

/// The free times of a day while they load.
class DaySlotsSkeleton extends StatelessWidget {
  const DaySlotsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => HDelayedLoading(
    child: Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      child: ExcludeSemantics(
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
      ),
    ),
  );
}
