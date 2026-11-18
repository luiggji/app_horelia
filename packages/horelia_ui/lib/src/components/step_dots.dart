import 'package:flutter/widgets.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';

/// The step dots of CLI-02 and CLI-06: the current step is a raspberry pill,
/// the others small taupe dots. The change of step animates its width.
class HStepDots extends StatelessWidget {
  /// Creates the dots. [semanticLabel] says the step for screen readers, such
  /// as "Foto 1 de 3".
  const HStepDots({
    required this.count,
    required this.current,
    required this.semanticLabel,
    super.key,
  });

  /// How many steps.
  final int count;

  /// The current step, from 0.
  final int current;

  /// What a screen reader says.
  final String semanticLabel;

  static const double _dot = 6;
  static const double _active = 22;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final duration = HoreliaMotion.of(context, HoreliaMotion.stateChange);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _dot,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOut,
              width: i == current ? _active : _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: i == current ? colors.raspberry : colors.taupe,
                borderRadius: BorderRadius.circular(_dot / 2),
              ),
            ),
        ],
      ),
    );
  }
}
