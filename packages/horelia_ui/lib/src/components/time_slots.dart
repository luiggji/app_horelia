import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/chip.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// One time of an [HTimeSlotGroup].
@immutable
class HTimeSlot<T> {
  /// Creates a time.
  const HTimeSlot({required this.value, required this.label});

  /// What the time stands for.
  final T value;

  /// The time as written: "15:00".
  final String label;
}

/// The free times of one part of the day (DS-05, "Horários do dia"): the
/// name of the period with its icon ("Manhã", "Tarde", "Noite") and the time
/// chips in four columns. Only times that can be booked are shown.
///
/// With the device font enlarged the grid uses fewer columns, so a time is
/// never cut.
class HTimeSlotGroup<T> extends StatelessWidget {
  /// Creates the group.
  const HTimeSlotGroup({
    required this.label,
    required this.icon,
    required this.slots,
    required this.selected,
    required this.onSelected,
    required this.semanticLabel,
    super.key,
  });

  /// The part of the day: "Manhã".
  final String label;

  /// The icon of the part of the day.
  final IconData icon;

  /// The free times, in order.
  final List<HTimeSlot<T>> slots;

  /// The chosen time, when it is in this group.
  final T? selected;

  /// Receives the time that was tapped.
  final ValueChanged<T> onSelected;

  /// What the group is, for screen readers: "Horários da manhã".
  final String semanticLabel;

  static const int _columns = 4;

  // The chip is drawn 44 high inside a touch height of 48; the grid closes
  // the difference so the chips stay 8 apart, as drawn.
  static const double _runSpacing =
      HoreliaSpacing.s8 - (HoreliaSizes.touchTarget - HoreliaSizes.chipTime);

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final columns = scale > 1.7
        ? 2
        : scale > 1.25
        ? 3
        : _columns;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            spacing: HoreliaSpacing.s8,
            children: [
              Icon(icon, size: 18, color: colors.muted),
              Flexible(
                child: Text(
                  label,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Semantics(
          container: true,
          label: semanticLabel,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: _runSpacing,
            children: [
              for (var start = 0; start < slots.length; start += columns)
                Row(
                  spacing: HoreliaSpacing.s8,
                  children: [
                    for (var i = start; i < start + columns; i++)
                      Expanded(
                        child: i < slots.length
                            ? HChip(
                                label: slots[i].label,
                                selected: slots[i].value == selected,
                                variant: HChipVariant.time,
                                onPressed: () => onSelected(slots[i].value),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
