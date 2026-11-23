import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// A button over a photo (DS-03, DS-05): a light circle of 40 with a shadow,
/// as the back button over the cover of a place. The touch area is 48.
class HPhotoButton extends StatelessWidget {
  /// Creates the button.
  const HPhotoButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.toggled,
    super.key,
  });

  /// The icon, 20 wide.
  final IconData icon;

  /// What the button does, read by screen readers.
  final String label;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// The icon color; plum by default.
  final Color? color;

  /// Whether it is on, for buttons that turn something on and off.
  final bool? toggled;

  static const double _circle = 40;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      toggled: toggled,
      semanticLabel: label,
      builder: (context, states) => SizedBox.square(
        dimension: HoreliaSizes.touchTarget,
        child: Center(
          child: AnimatedContainer(
            duration: HoreliaMotion.of(context, HoreliaMotion.tap),
            width: _circle,
            height: _circle,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: states.contains(WidgetState.pressed)
                  ? Color.alphaBlend(
                      colors.ink.withValues(alpha: 0.06),
                      colors.surface,
                    )
                  : colors.surface.withValues(alpha: 0.95),
              boxShadow: [
                ...HoreliaShadows.float,
                if (states.contains(WidgetState.focused))
                  ...HoreliaShadows.focusRing,
              ],
            ),
            child: Icon(
              icon,
              size: HoreliaSizes.iconMd,
              color: color ?? colors.plum,
            ),
          ),
        ),
      ),
    );
  }
}

/// A small dark pill over a photo that says which photo it is: "1/8".
class HPhotoCounter extends StatelessWidget {
  /// Creates the pill.
  const HPhotoCounter({
    required this.label,
    required this.semanticLabel,
    this.icon,
    super.key,
  });

  /// The short text: "3/12".
  final String label;

  /// What a screen reader says: "Foto 3 de 12".
  final String semanticLabel;

  /// A small icon before the text.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: HoreliaSizes.tag),
          padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s10),
          decoration: BoxDecoration(
            color: colors.ink.withValues(alpha: 0.72),
            borderRadius: HoreliaRadii.pillRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s6,
            children: [
              if (icon != null) Icon(icon, size: 12, color: colors.white),
              Text(
                label,
                textScaler: TextScaler.noScaling,
                style: HoreliaTextStyles.caption.copyWith(
                  color: colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dots under a photo that can be swiped (CLI-23): white, with the
/// current one longer. At most five show; with more photos they slide along.
class HPhotoDots extends StatelessWidget {
  /// Creates the dots.
  const HPhotoDots({required this.count, required this.current, super.key});

  /// How many photos there are.
  final int count;

  /// The photo on screen, from zero.
  final int current;

  static const int _max = 5;

  @override
  Widget build(BuildContext context) {
    if (count < 2) return const SizedBox.shrink();
    final colors = HoreliaColors.of(context);
    final shown = count < _max ? count : _max;
    final first = (current - shown ~/ 2).clamp(0, count - shown);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HoreliaSpacing.s6,
        children: [
          for (var index = first; index < first + shown; index++)
            AnimatedContainer(
              duration: HoreliaMotion.of(context, HoreliaMotion.stateChange),
              width: index == current ? 22 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: index == current
                    ? colors.white
                    : colors.white.withValues(alpha: 0.7),
                borderRadius: const BorderRadius.all(Radius.circular(3)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Where an [HPhotoScrim] darkens the photo.
enum HPhotoScrimEdge {
  /// The top, under the buttons and the status bar.
  top,

  /// The bottom, under a name written in white (CLI-20).
  bottom,
}

/// The shade over a photo that lets white buttons and words read on it
/// (DS-05): ink at 42% fading out from the top, or growing to 86% at the
/// bottom. A child of the `Stack` of the photo; it lets taps through.
class HPhotoScrim extends StatelessWidget {
  /// Creates the shade, [height] tall, on [edge].
  const HPhotoScrim({
    required this.height,
    this.edge = HPhotoScrimEdge.top,
    super.key,
  });

  /// How far into the photo it reaches.
  final double height;

  /// The top or the bottom of the photo.
  final HPhotoScrimEdge edge;

  @override
  Widget build(BuildContext context) {
    final ink = HoreliaColors.of(context).ink;
    final top = edge == HPhotoScrimEdge.top;
    return Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      height: height,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: top ? null : const [0, 0.48, 1],
              colors: top
                  ? [ink.withValues(alpha: 0.42), ink.withValues(alpha: 0)]
                  : [
                      ink.withValues(alpha: 0),
                      ink.withValues(alpha: 0.5),
                      ink.withValues(alpha: 0.86),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The rounded top of the screen that rises over the bottom of a photo
/// (CLI-20, CLI-21, CLI-23): the page background with the corners of a
/// sheet, [overlap] tall. A child of the `Stack` of the photo; it lets taps
/// through.
class HSheetEdge extends StatelessWidget {
  /// Creates the edge.
  const HSheetEdge({required this.overlap, super.key});

  /// How much of the photo it covers.
  final double overlap;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    bottom: 0,
    height: overlap,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HoreliaColors.of(context).offWhite,
          borderRadius: HoreliaRadii.sheetRadius,
        ),
      ),
    ),
  );
}
