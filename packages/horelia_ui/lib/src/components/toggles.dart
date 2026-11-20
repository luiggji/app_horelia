import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A row with a sentence and a switch (CLI-13: "Atende a domicílio"). The
/// whole row answers the tap.
class HSwitchRow extends StatelessWidget {
  /// Creates the row.
  const HSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// What the switch turns on.
  final String label;

  /// On or off.
  final bool value;

  /// Receives the new value; null turns the row off.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      isButton: false,
      toggled: value,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      builder: (context, states) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.listRow),
        child: Row(
          spacing: HoreliaSpacing.s12,
          children: [
            Expanded(
              child: Text(
                label,
                style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
              ),
            ),
            ExcludeSemantics(
              child: HSwitch(
                value: value,
                focused: states.contains(WidgetState.focused),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The drawing of a switch (DS-03): 52 × 32, taupe when off and raspberry
/// when on. It does not answer taps on its own: use [HSwitchRow].
class HSwitch extends StatelessWidget {
  /// Creates the drawing.
  const HSwitch({required this.value, this.focused = false, super.key});

  /// On or off.
  final bool value;

  /// Shows the focus halo.
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final duration = HoreliaMotion.of(context, HoreliaMotion.stateChange);
    return AnimatedContainer(
      duration: duration,
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value ? colors.raspberry : colors.taupe,
        borderRadius: HoreliaRadii.pillRadius,
        boxShadow: focused ? HoreliaShadows.focusRing : null,
      ),
      child: AnimatedAlign(
        duration: duration,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.white,
            boxShadow: [
              HoreliaShadows.css(0, 2, 6, colors.ink.withValues(alpha: 0.2)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The two-handle slider of a range, such as the price in the filters
/// (CLI-13): a thin line with the chosen part in raspberry.
class HRangeSlider extends StatelessWidget {
  /// Creates the slider.
  const HRangeSlider({
    required this.values,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.semanticFormatter,
    this.divisions,
    super.key,
  });

  /// The chosen range.
  final RangeValues values;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Receives the new range; null turns the slider off.
  final ValueChanged<RangeValues>? onChanged;

  /// How a value is read aloud: "R$ 40,00".
  final String Function(double value) semanticFormatter;

  /// The number of steps; null is continuous.
  final int? divisions;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: colors.raspberry,
        inactiveTrackColor: colors.line,
        overlayColor: colors.raspberry.withValues(alpha: 0.12),
        overlayShape: const RoundSliderOverlayShape(
          overlayRadius: _Handle.radius,
        ),
        rangeThumbShape: _Handle(
          fill: colors.white,
          border: colors.raspberry,
          shadow: colors.plum.withValues(alpha: 0.18),
        ),
        rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        showValueIndicator: ShowValueIndicator.never,
        padding: EdgeInsets.zero,
      ),
      child: SizedBox(
        height: HoreliaSizes.touchTarget,
        child: RangeSlider(
          values: values,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          semanticFormatterCallback: semanticFormatter,
        ),
      ),
    );
  }
}

/// The handle of [HRangeSlider]: a white circle of 28 with a raspberry
/// border.
class _Handle extends RangeSliderThumbShape {
  const _Handle({
    required this.fill,
    required this.border,
    required this.shadow,
  });

  final Color fill;
  final Color border;
  final Color shadow;

  static const double radius = 14;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required SliderThemeData sliderTheme,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    context.canvas
      ..drawCircle(
        center.translate(0, 4),
        radius,
        Paint()
          ..color = shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawCircle(center, radius, Paint()..color = fill)
      ..drawCircle(
        center,
        radius - HoreliaSizes.strokeEmphasis / 2,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = HoreliaSizes.strokeEmphasis,
      );
  }
}
