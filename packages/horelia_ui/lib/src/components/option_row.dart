import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/checkbox.dart';
import 'package:horelia_ui/src/components/option.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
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
/// rows of one question inside an `HListGroup`, or use [HOptionGroup] for a
/// plain list of names.
///
/// The whole row answers the tap; a chosen single choice is in plum 600.
class HOptionRow extends StatelessWidget {
  /// Creates the row.
  const HOptionRow({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.kind = HOptionKind.radio,
    this.detail,
    this.value,
    this.markAtEnd = false,
    this.horizontalPadding = HoreliaSpacing.s16,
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

  /// The mark at the end of the row instead of before the name, as in the
  /// list of CLI-46.
  final bool markAtEnd;

  /// The space on both sides: 16 inside a group, none where the screen
  /// already gives the margin.
  final double horizontalPadding;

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
    final mark = ExcludeSemantics(
      child: switch (kind) {
        HOptionKind.radio => HRadioMark(selected: selected),
        HOptionKind.check => HCheckMark(selected: selected, size: _mark),
      },
    );
    return HPressable(
      onPressed: onPressed,
      checked: selected,
      isButton: false,
      builder: (context, states) => Container(
        constraints: const BoxConstraints(
          minHeight: HoreliaSizes.listRowTwoLines,
        ),
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? colors.ink.withValues(alpha: 0.04)
              : null,
          boxShadow: states.contains(WidgetState.focused)
              ? HoreliaShadows.focusRing
              : null,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: HoreliaSpacing.s8,
        ),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            if (!markAtEnd) mark,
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
            if (stacked && (detailText != null || valueText != null))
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
            if (markAtEnd) mark,
          ],
        ),
      ),
    );
  }
}
