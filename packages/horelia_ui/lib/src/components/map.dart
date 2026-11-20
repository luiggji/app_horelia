import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The drawn city blocks of the illustrated maps (CLI-06, CLI-16): a tilted
/// grid of light blocks, a few of them in pink or green, with the streets
/// showing between them. It stands in for the real map until it arrives.
class HMapBlocks extends StatelessWidget {
  /// Creates the grid, which fills its parent and bleeds past it.
  const HMapBlocks({
    this.columns = 5,
    this.rows = 6,
    this.gap = 12,
    this.pink = const {3, 15, 29},
    this.green = const {6, 14, 22},
    this.widthFactor = 1.8,
    this.heightFactor = 1.6,
    super.key,
  });

  /// Blocks per row.
  final int columns;

  /// Rows of blocks.
  final int rows;

  /// Width of the streets.
  final double gap;

  /// The blocks in baby pink, counted from the top left.
  final Set<int> pink;

  /// The blocks in green (squares and parks).
  final Set<int> green;

  /// How much wider than the area the grid is. It is tilted, so it has to
  /// be larger than the area to bleed past every edge.
  final double widthFactor;

  /// How much taller than the area the grid is.
  final double heightFactor;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ClipRect(
      child: CustomPaint(
        painter: _BlocksPainter(
          columns: columns,
          rows: rows,
          gap: gap,
          pink: pink,
          green: green,
          widthFactor: widthFactor,
          heightFactor: heightFactor,
          street: colors.line,
          block: colors.offWhite,
          pinkBlock: colors.babyPink,
          greenBlock: colors.successBg,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _BlocksPainter extends CustomPainter {
  const _BlocksPainter({
    required this.columns,
    required this.rows,
    required this.gap,
    required this.pink,
    required this.green,
    required this.widthFactor,
    required this.heightFactor,
    required this.street,
    required this.block,
    required this.pinkBlock,
    required this.greenBlock,
  });

  final int columns;
  final int rows;
  final double gap;
  final Set<int> pink;
  final Set<int> green;
  final double widthFactor;
  final double heightFactor;
  final Color street;
  final Color block;
  final Color pinkBlock;
  final Color greenBlock;

  static const double _tilt = -12 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = street);
    final width = size.width * widthFactor;
    final height = size.height * heightFactor;
    final cellWidth = (width - gap * (columns - 1)) / columns;
    final cellHeight = (height - gap * (rows - 1)) / rows;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(_tilt)
      ..translate(-width / 2, -height / 2);
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        final index = row * columns + column;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              column * (cellWidth + gap),
              row * (cellHeight + gap),
              cellWidth,
              cellHeight,
            ),
            const Radius.circular(HoreliaRadii.thumb),
          ),
          Paint()
            ..color = pink.contains(index)
                ? pinkBlock
                : green.contains(index)
                ? greenBlock
                : block,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BlocksPainter oldDelegate) =>
      oldDelegate.columns != columns ||
      oldDelegate.rows != rows ||
      oldDelegate.gap != gap ||
      oldDelegate.pink != pink ||
      oldDelegate.green != green ||
      oldDelegate.widthFactor != widthFactor ||
      oldDelegate.heightFactor != heightFactor ||
      oldDelegate.street != street ||
      oldDelegate.block != block;
}

/// The drawing of a place on the map: a raspberry circle with the pin, or,
/// when chosen, a larger plum one with a halo.
class HMapMarker extends StatelessWidget {
  /// Creates the drawing.
  const HMapMarker({this.selected = false, super.key});

  /// The chosen place.
  final bool selected;

  /// Width of a marker.
  static const double size = 38;

  /// Width of the chosen marker.
  static const double selectedSize = 52;

  static const double _halo = 72;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final circle = Container(
      width: selected ? selectedSize : size,
      height: selected ? selectedSize : size,
      decoration: BoxDecoration(
        color: selected ? colors.plum : colors.raspberry,
        shape: BoxShape.circle,
        border: Border.all(color: colors.white, width: 3),
        boxShadow: HoreliaShadows.float,
      ),
      child: Icon(
        HoreliaIcons.place,
        size: selected ? HoreliaSizes.iconLg : HoreliaSizes.iconSm,
        color: colors.white,
      ),
    );
    if (!selected) return circle;
    return Container(
      width: _halo,
      height: _halo,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.raspberry.withValues(alpha: 0.16),
      ),
      child: circle,
    );
  }
}

/// A place on the map that answers a tap (CLI-16).
class HMapPin extends StatelessWidget {
  /// Creates the pin.
  const HMapPin({
    required this.label,
    required this.onPressed,
    this.selected = false,
    super.key,
  });

  /// The name of the place, for screen readers.
  final String label;

  /// Called on tap.
  final VoidCallback? onPressed;

  /// The chosen place.
  final bool selected;

  @override
  Widget build(BuildContext context) => HPressable(
    onPressed: onPressed,
    selected: selected,
    semanticLabel: label,
    builder: (context, states) => ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: HoreliaSizes.touchTarget,
        minHeight: HoreliaSizes.touchTarget,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: HMapMarker(selected: selected),
      ),
    ),
  );
}

/// Several places too close to tell apart on the map: a white circle with
/// how many they are.
class HMapCluster extends StatelessWidget {
  /// Creates the cluster.
  const HMapCluster({
    required this.count,
    required this.label,
    required this.onPressed,
    super.key,
  });

  /// How many places.
  final int count;

  /// What it is, for screen readers: "3 lugares nesta região".
  final String label;

  /// Called on tap.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) => SizedBox.square(
        dimension: HoreliaSizes.touchTarget,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.raspberry,
                width: HoreliaSizes.strokeRing,
              ),
              boxShadow: HoreliaShadows.float,
            ),
            child: Text(
              '$count',
              textScaler: TextScaler.noScaling,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.plum,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Você está aqui" on the map: a lilac dot with a soft pulse around it.
/// With reduced motion the pulse stays still.
class HMapUserDot extends StatefulWidget {
  /// Creates the dot. [semanticLabel] null hides it from screen readers.
  const HMapUserDot({this.semanticLabel, super.key});

  /// What it is: "Você está aqui".
  final String? semanticLabel;

  /// Width and height, with the resting pulse.
  static const double size = 30;

  @override
  State<HMapUserDot> createState() => _HMapUserDotState();
}

class _HMapUserDotState extends State<HMapUserDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse
        ..stop()
        ..value = 0.4;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      child: SizedBox.square(
        dimension: HMapUserDot.size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                final t = Curves.easeOut.transform(_pulse.value);
                return Transform.scale(
                  scale: 1 + t,
                  child: Container(
                    width: HMapUserDot.size,
                    height: HMapUserDot.size,
                    decoration: BoxDecoration(
                      color: colors.lilac.withValues(alpha: 0.6 * (1 - t)),
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: colors.lilac,
                shape: BoxShape.circle,
                border: Border.all(color: colors.white, width: 3),
                boxShadow: HoreliaShadows.float,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A light pill that floats over a map or a photo with one action: "Buscar
/// nesta área" (CLI-16).
class HFloatingPill extends StatelessWidget {
  /// Creates the pill.
  const HFloatingPill({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  /// The action.
  final String label;

  /// Called on tap. Null disables it.
  final VoidCallback? onPressed;

  /// A small icon before the text.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final color = states.contains(WidgetState.pressed)
            ? colors.raspberryPressed
            : colors.raspberry;
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical:
                (HoreliaSizes.touchTarget - HoreliaSizes.controlCompact) / 2,
          ),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: HoreliaSizes.controlCompact,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: HoreliaRadii.pillRadius,
              boxShadow: [
                ...HoreliaShadows.float,
                if (states.contains(WidgetState.focused))
                  ...HoreliaShadows.focusRing,
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s8,
              children: [
                if (icon != null)
                  Icon(icon, size: HoreliaSizes.iconSm, color: color),
                Flexible(
                  child: Text(
                    label,
                    style: HoreliaTextStyles.body.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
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
