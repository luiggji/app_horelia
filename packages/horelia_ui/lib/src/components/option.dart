import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/option_row.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// One choice of an [HOptionGroup].
@immutable
class HOption<T> {
  /// Creates a choice.
  const HOption({required this.value, required this.label});

  /// What the choice stands for.
  final T value;

  /// The text: "24 horas antes".
  final String label;
}

/// A list where only one choice is on at a time (DS-03 "opção", CLI-46):
/// [HOptionRow]s of 56 with the text on the left and the round mark on the
/// right, a line between them. The whole row answers the tap; the chosen one
/// is in plum 600 with a raspberry mark.
class HOptionGroup<T> extends StatelessWidget {
  /// Creates the list.
  const HOptionGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    super.key,
  });

  /// The choices, in order.
  final List<HOption<T>> options;

  /// The chosen one.
  final T value;

  /// Receives the new choice; null turns the list off.
  final ValueChanged<T>? onChanged;

  /// What is being chosen: "Quando avisar você?".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, option) in options.indexed) ...[
            if (index > 0)
              Container(
                height: HoreliaSizes.strokeHairline,
                color: colors.line,
              ),
            HOptionRow(
              label: option.label,
              selected: option.value == value,
              markAtEnd: true,
              horizontalPadding: 0,
              onPressed: onChanged == null
                  ? null
                  : () => onChanged!(option.value),
            ),
          ],
        ],
      ),
    );
  }
}

/// The drawing of a single choice mark (DS-03): a circle of 22 with a taupe
/// outline; chosen, a raspberry outline and a raspberry dot of 12. It does
/// not answer taps on its own: use [HOptionRow] or [HOptionGroup].
class HRadioMark extends StatelessWidget {
  /// Creates the drawing.
  const HRadioMark({required this.selected, super.key});

  /// Chosen or not.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final duration = HoreliaMotion.of(context, HoreliaMotion.stateChange);
    return AnimatedContainer(
      duration: duration,
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? colors.raspberry : colors.taupe,
          width: HoreliaSizes.strokeEmphasis,
        ),
      ),
      child: AnimatedContainer(
        duration: duration,
        width: selected ? 12 : 0,
        height: selected ? 12 : 0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.raspberry,
        ),
      ),
    );
  }
}
