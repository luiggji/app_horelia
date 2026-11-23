import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_scale.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// How an [HOptionRow] is chosen (DS-03).
enum HOptionKind {
  /// One among several: a circle with a dot.
  radio,

  /// Any number of them: a square with a check.
  check,
}

/// A choice in a list (DS-03, CLI-21): the mark, the name and, on the right,
/// what it changes, such as the time and the price of a hair length. Put the
/// rows of one question inside an `HListGroup`.
class HOptionRow extends StatelessWidget {
  /// Creates the row.
  const HOptionRow({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.kind = HOptionKind.radio,
    this.detail,
    this.value,
    super.key,
  });

  /// The choice: "Médio".
  final String label;

  /// Whether it is chosen.
  final bool selected;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// One among several, or any number of them.
  final HOptionKind kind;

  /// A lighter note on the right: "2h30".
  final String? detail;

  /// What it costs, in bold on the right: "R$ 220,00".
  final String? value;

  static const double _mark = 22;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    // With large text the notes go one above the other, so the name keeps
    // room to be read.
    final stacked = HoreliaTextScale.isLarge(context);
    final detailText = detail == null
        ? null
        : Text(
            detail!,
            textAlign: TextAlign.end,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          );
    final valueText = value == null
        ? null
        : Text(
            value!,
            textAlign: TextAlign.end,
            style: HoreliaTextStyles.body.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          );
    return HPressable(
      onPressed: onPressed,
      checked: selected,
      isButton: false,
      builder: (context, states) => Container(
        constraints: const BoxConstraints(
          minHeight: HoreliaSizes.listRowTwoLines,
        ),
        color: states.contains(WidgetState.pressed)
            ? colors.ink.withValues(alpha: 0.04)
            : null,
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s16,
          vertical: HoreliaSpacing.s8,
        ),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            _Mark(kind: kind, selected: selected, size: _mark),
            Expanded(
              child: Text(
                label,
                style: HoreliaTextStyles.bodyLg.copyWith(
                  color: selected && kind == HOptionKind.radio
                      ? colors.plum
                      : colors.ink,
                  fontWeight: selected && kind == HOptionKind.radio
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
            if (stacked)
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [?detailText, ?valueText],
              )
            else ...[
              if (detailText != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 52),
                  child: detailText,
                ),
              if (valueText != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 88),
                  child: valueText,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.kind, required this.selected, required this.size});

  final HOptionKind kind;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final radio = kind == HOptionKind.radio;
    return AnimatedContainer(
      duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: radio ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radio ? null : const BorderRadius.all(Radius.circular(7)),
        color: selected && !radio
            ? colors.raspberry
            : colors.raspberry.withValues(alpha: 0),
        border: Border.all(
          color: selected ? colors.raspberry : colors.taupe,
          width: HoreliaSizes.strokeEmphasis,
        ),
      ),
      child: !selected
          ? null
          : radio
          ? Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.raspberry,
              ),
            )
          : Icon(HoreliaIcons.selected, size: 14, color: colors.white),
    );
  }
}
