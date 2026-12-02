import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// One choice of an [HSegmentedControl].
@immutable
class HSegment<T> {
  /// Creates a choice.
  const HSegment({
    required this.value,
    required this.label,
    this.icon,
    this.count,
    this.countLabel,
  });

  /// What the choice stands for.
  final T value;

  /// The text: "Lista", "Mapa".
  final String label;

  /// A small icon before the text.
  final IconData? icon;

  /// A number in a badge after the text, such as how many reviews each
  /// filter has ("Todas 128", NGW-05). Null shows no badge.
  final int? count;

  /// What a screen reader says for the choice when [count] shows: "Sem
  /// resposta, 3". Without it, the text and the number.
  final String? countLabel;
}

/// The switch between two or three views of the same content, such as the
/// list and map of Descobrir (CLI-12, CLI-16): a light pill with the chosen
/// view in raspberry.
class HSegmentedControl<T> extends StatelessWidget {
  /// Creates the control.
  const HSegmentedControl({
    required this.segments,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.expand = false,
    super.key,
  });

  /// The choices, in order.
  final List<HSegment<T>> segments;

  /// The chosen one.
  final T value;

  /// Receives the new choice.
  final ValueChanged<T> onChanged;

  /// What is being chosen: "Ver em lista ou em mapa".
  final String semanticLabel;

  /// Fills the width and gives every choice the same share of it, as the
  /// "Próximos" and "Anteriores" of Agendamentos (CLI-40). Otherwise the
  /// control is as wide as its texts.
  final bool expand;

  // The pill is drawn 44 high; each choice answers taps in the 48 around it.
  static const double _segmentHeight = 38;
  static const double _inset = 3;
  static const double _touchMargin =
      (HoreliaSizes.touchTarget - _segmentHeight) / 2;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Stack(
        children: [
          Positioned.fill(
            top: _touchMargin - _inset - HoreliaSizes.strokeHairline,
            bottom: _touchMargin - _inset - HoreliaSizes.strokeHairline,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: HoreliaRadii.pillRadius,
                border: Border.all(color: colors.line),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _inset + HoreliaSizes.strokeHairline,
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              children: [
                for (final segment in segments)
                  if (expand)
                    Expanded(child: _segment(segment))
                  else
                    _segment(segment),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segment(HSegment<T> segment) => _Segment<T>(
    segment: segment,
    selected: segment.value == value,
    onPressed: () => onChanged(segment.value),
  );
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.segment,
    required this.selected,
    required this.onPressed,
  });

  final HSegment<T> segment;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final count = segment.count;
    return HPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: count == null
          ? segment.label
          : segment.countLabel ?? '${segment.label} $count',
      builder: (context, states) {
        final foreground = selected ? colors.white : colors.muted;
        final label = Text(
          segment.label,
          style: HoreliaTextStyles.body.copyWith(
            color: foreground,
            fontWeight: FontWeight.w600,
          ),
        );
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: HSegmentedControl._touchMargin,
          ),
          child: AnimatedContainer(
            duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
            constraints: const BoxConstraints(
              minHeight: HSegmentedControl._segmentHeight,
            ),
            padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s14),
            decoration: BoxDecoration(
              color: selected
                  ? (states.contains(WidgetState.pressed)
                        ? colors.raspberryPressed
                        : colors.raspberry)
                  : null,
              borderRadius: HoreliaRadii.pillRadius,
              boxShadow: states.contains(WidgetState.focused)
                  ? HoreliaShadows.focusRing
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: HoreliaSpacing.s6,
              children: [
                if (segment.icon != null)
                  Icon(
                    segment.icon,
                    size: HoreliaSizes.iconSm,
                    color: foreground,
                  ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    // With a number, the text and the badge shrink together
                    // when the font is large.
                    child: count == null
                        ? label
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: HoreliaSpacing.s6,
                            children: [
                              label,
                              _CountBadge(count: count, selected: selected),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The number of a choice (NGW-05): a small pill, white with raspberry on
/// the chosen choice and baby pink with plum on the others (both AA).
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: HoreliaSizes.tag),
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s6,
        vertical: HoreliaSpacing.s2,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.white : colors.babyPink,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      child: Text(
        '$count',
        style: HoreliaTextStyles.caption.copyWith(
          color: selected ? colors.raspberry : colors.plum,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
