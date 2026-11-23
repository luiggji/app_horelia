import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/icon_button.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// How free a day of the [HMonthCalendar] is (DS-05 and DS-06, "Situação do
/// horário e vagas"). The dot under the number says it, never the color
/// alone: each day also carries its words for screen readers.
enum HDayAvailability {
  /// Green dot: there are free times.
  available,

  /// Amber dot: few times left.
  few,

  /// Hollow dot: every time is taken. Still opens, to offer the waitlist.
  full,

  /// Faded, with no dot and no answer to taps: a day that is gone or when
  /// the place is closed.
  closed,
}

/// One day of the [HMonthCalendar].
@immutable
class HCalendarDay {
  /// Creates a day.
  const HCalendarDay({
    required this.day,
    required this.semanticLabel,
    this.availability = HDayAvailability.available,
    this.isToday = false,
    this.isMarked = false,
  });

  /// The day of the month, from 1.
  final int day;

  /// What a screen reader says: "11, hoje, poucas vagas".
  final String semanticLabel;

  /// How free the day is.
  final HDayAvailability availability;

  /// Today gets a plum outline.
  final bool isToday;

  /// A day to remember, such as the one the appointment being rescheduled is
  /// on today (CLI-43): baby pink with a taupe outline.
  final bool isMarked;
}

/// One entry of the legend under the [HMonthCalendar].
@immutable
class HCalendarLegendItem {
  /// Creates an entry.
  const HCalendarLegendItem({required this.availability, required this.label});

  /// The dot it explains.
  final HDayAvailability availability;

  /// What the dot means: "Com vagas".
  final String label;
}

/// The month calendar of DS-05, the same when booking (CLI-31) and when
/// rescheduling (CLI-43): the whole month in a card, with arrows to change
/// month and a dot under each day that says whether it still has free times.
///
/// The calendar only draws: the caller says which month it is, what each day
/// holds and which one is chosen. Each day is drawn 44 wide and answers taps
/// in 48 (ADR-0018).
class HMonthCalendar extends StatelessWidget {
  /// Creates the calendar of [month] of [year].
  const HMonthCalendar({
    required this.year,
    required this.month,
    required this.title,
    required this.weekdayLabels,
    required this.days,
    required this.selectedDay,
    required this.onDaySelected,
    required this.previousLabel,
    required this.nextLabel,
    this.onPrevious,
    this.onNext,
    this.legend = const [],
    super.key,
  }) : assert(weekdayLabels.length == 7, 'One label per day of the week.');

  /// The year of the month shown.
  final int year;

  /// The month shown, from 1 to 12.
  final int month;

  /// The name of the month: "Novembro de 2026".
  final String title;

  /// The initials of the days of the week, from Sunday: D, S, T, Q, Q, S, S.
  final List<String> weekdayLabels;

  /// The days of the month. A day left out is drawn as closed.
  final List<HCalendarDay> days;

  /// The chosen day, in raspberry.
  final int? selectedDay;

  /// Receives the day that was tapped.
  final ValueChanged<int> onDaySelected;

  /// What the arrow to the left does: "Mês anterior".
  final String previousLabel;

  /// What the arrow to the right does: "Próximo mês".
  final String nextLabel;

  /// Goes to the month before; null turns the arrow off.
  final VoidCallback? onPrevious;

  /// Goes to the month after; null turns the arrow off.
  final VoidCallback? onNext;

  /// What each dot means, under the days. Empty hides the legend.
  final List<HCalendarLegendItem> legend;

  static const double _offOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final byDay = {for (final day in days) day.day: day};
    final count = DateUtils.getDaysInMonth(year, month);
    // Columns start on Sunday; DateTime counts Monday as 1 and Sunday as 7.
    final leading = DateTime.utc(year, month).weekday % 7;
    final cells = <Widget>[
      for (var i = 0; i < leading; i++) const SizedBox.shrink(),
      for (var day = 1; day <= count; day++)
        _Day(
          data:
              byDay[day] ??
              HCalendarDay(
                day: day,
                semanticLabel: '$day',
                availability: HDayAvailability.closed,
              ),
          selected: day == selectedDay,
          onPressed: () => onDaySelected(day),
        ),
    ];
    final rows = <Widget>[
      for (var start = 0; start < cells.length; start += 7)
        Row(
          children: [
            for (var i = start; i < start + 7; i++)
              Expanded(
                child: i < cells.length ? cells[i] : const SizedBox.shrink(),
              ),
          ],
        ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.s6,
        HoreliaSpacing.s4,
        HoreliaSpacing.s6,
        HoreliaSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardLgRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: HoreliaSpacing.s12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: HoreliaTextStyles.bodyLg.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // An arrow that leads nowhere fades, as on the DS-05 sheet.
              Opacity(
                opacity: onPrevious == null ? _offOpacity : 1,
                child: HIconButton(
                  icon: HoreliaIcons.previous,
                  label: previousLabel,
                  small: true,
                  onPressed: onPrevious,
                ),
              ),
              Opacity(
                opacity: onNext == null ? _offOpacity : 1,
                child: HIconButton(
                  icon: HoreliaIcons.open,
                  label: nextLabel,
                  small: true,
                  onPressed: onNext,
                ),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final label in weekdayLabels)
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          ...rows,
          if (legend.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: HoreliaSpacing.s6),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: HoreliaSpacing.s14,
                runSpacing: HoreliaSpacing.s4,
                children: [
                  for (final item in legend)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: HoreliaSpacing.s6,
                      children: [
                        _Dot(
                          availability: item.availability,
                          size: 6,
                          selected: false,
                        ),
                        Text(
                          item.label,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.data,
    required this.selected,
    required this.onPressed,
  });

  final HCalendarDay data;
  final bool selected;
  final VoidCallback onPressed;

  // DS-05: the chosen day lifts with 0 8 16, raspberry 24%.
  static final List<BoxShadow> _selectedShadow = [
    HoreliaShadows.css(0, 8, 16, const Color.fromRGBO(182, 59, 100, 0.24)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final closed = data.availability == HDayAvailability.closed;
    final full = data.availability == HDayAvailability.full;
    return HPressable(
      onPressed: closed ? null : onPressed,
      selected: selected,
      semanticLabel: data.semanticLabel,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        final Color? background;
        final BoxBorder? border;
        if (selected) {
          background = pressed ? colors.raspberryPressed : colors.raspberry;
          border = null;
        } else if (data.isMarked) {
          background = colors.babyPink;
          border = Border.all(
            color: colors.taupe,
            width: HoreliaSizes.strokeEmphasis,
          );
        } else {
          background = pressed ? colors.ink.withValues(alpha: 0.06) : null;
          border = data.isToday
              ? Border.all(
                  color: colors.plum,
                  width: HoreliaSizes.strokeEmphasis,
                )
              : null;
        }
        final foreground = selected
            ? colors.white
            : (closed || full ? colors.muted : colors.ink);
        final circle = AnimatedContainer(
          duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
          width: HoreliaSizes.calendarDay,
          height: HoreliaSizes.calendarDay,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: background,
            border: border,
            boxShadow: [
              if (selected) ..._selectedShadow,
              if (states.contains(WidgetState.focused))
                ...HoreliaShadows.focusRing,
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 2,
            children: [
              Text(
                '${data.day}',
                maxLines: 1,
                // The day keeps its size: it has to fit the circle of 44.
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.3),
                style: HoreliaTextStyles.bodyLg.copyWith(
                  height: 20 / 16,
                  color: foreground,
                  fontWeight: closed || full
                      ? FontWeight.w500
                      : FontWeight.w600,
                ),
              ),
              _Dot(
                availability: data.availability,
                size: 5,
                selected: selected,
              ),
            ],
          ),
        );
        // The invisible margin completes the 48 touch height (ADR-0018).
        return SizedBox(
          height: HoreliaSizes.touchTarget,
          child: Center(
            child: Opacity(opacity: closed ? 0.45 : 1, child: circle),
          ),
        );
      },
    );
  }
}

/// The dot under a day and in the legend.
class _Dot extends StatelessWidget {
  const _Dot({
    required this.availability,
    required this.size,
    required this.selected,
  });

  final HDayAvailability availability;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final (Color? fill, Color? outline) = switch (availability) {
      HDayAvailability.available => (colors.success, null),
      HDayAvailability.few => (colors.warning, null),
      HDayAvailability.full => (null, colors.taupe),
      HDayAvailability.closed => (null, null),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected && fill != null ? colors.white : fill,
        border: outline == null
            ? null
            : Border.all(
                color: selected ? colors.white : outline,
                width: HoreliaSizes.strokeEmphasis,
              ),
      ),
    );
  }
}
