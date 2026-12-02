import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The kind of an [HChip].
enum HChipVariant {
  /// 40 high, sized to the text: filters and quick choices.
  filter,

  /// 44 high, filling its cell: the time slots in a four-column grid.
  time,
}

/// A chip to tap (DS-03). The chosen one is always solid raspberry with white
/// text. A chip is for tapping; to only inform, use `HTag`.
///
/// [disabled] draws it locked, as the chips of CLI-44 while the review is
/// sent: it cannot be tapped and fades, the chosen one to baby pink with
/// plum text and the others to muted text, both readable (AA).
class HChip extends StatelessWidget {
  /// Creates a chip.
  const HChip({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.variant = HChipVariant.filter,
    this.icon,
    this.disabled = false,
    super.key,
  });

  /// The text, such as "Horário hoje" or "15:00".
  final String label;

  /// Whether it is chosen.
  final bool selected;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// Shows it locked: faded and not tappable, whatever [onPressed] is.
  final bool disabled;

  /// Filter or time slot.
  final HChipVariant variant;

  /// A small icon before the text, such as the clock of a recent search.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final time = variant == HChipVariant.time;
    final foreground = disabled
        ? (selected ? colors.plum : colors.muted)
        : (selected ? colors.white : colors.ink);
    return HPressable(
      onPressed: disabled ? null : onPressed,
      selected: selected,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        final background = disabled
            ? (selected ? colors.babyPink : colors.surface)
            : selected
            ? (pressed ? colors.raspberryPressed : colors.raspberry)
            : (pressed
                  ? Color.alphaBlend(colors.pressed, colors.surface)
                  : colors.surface);
        final chip = AnimatedContainer(
          duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
          constraints: BoxConstraints(
            minHeight: time ? HoreliaSizes.chipTime : HoreliaSizes.chipFilter,
            minWidth: time ? 78 : 0,
          ),
          // A time sits centered in its column of the grid: its padding
          // only keeps the text off the edge, so "09:00" fits four to a row
          // on a phone 360 wide.
          padding: time
              ? const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s8)
              : EdgeInsetsDirectional.only(
                  start: icon == null ? HoreliaSpacing.s16 : HoreliaSpacing.s12,
                  end: HoreliaSpacing.s16,
                ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: HoreliaRadii.pillRadius,
            border: Border.all(color: selected ? background : colors.line),
            boxShadow: [
              if (selected && time && !disabled) ..._selectedTimeShadow,
              if (states.contains(WidgetState.focused))
                ...HoreliaShadows.focusRing,
            ],
          ),
          // Centered, but only as tall and wide as the text needs.
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s6,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    size: HoreliaSizes.iconSm,
                    color: disabled || !selected ? colors.muted : colors.white,
                  ),
                Flexible(
                  child: Text(
                    label,
                    maxLines: time ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: HoreliaTextStyles.body.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        // The chip is drawn 40 (filter) or 44 (time) high; the invisible
        // margin completes the 48 touch area (ADR-0018).
        final drawn = time ? HoreliaSizes.chipTime : HoreliaSizes.chipFilter;
        final margin = EdgeInsets.symmetric(
          vertical: (HoreliaSizes.touchTarget - drawn) / 2,
        );
        return time
            ? Padding(padding: margin, child: chip)
            : Padding(
                padding: margin,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Flexible(child: chip)],
                ),
              );
      },
    );
  }

  // DS-03 and DS-05: the chosen time slot lifts with 0 8 16, raspberry 24%.
  static final List<BoxShadow> _selectedTimeShadow = [
    HoreliaShadows.css(0, 8, 16, const Color.fromRGBO(182, 59, 100, 0.24)),
  ];
}
