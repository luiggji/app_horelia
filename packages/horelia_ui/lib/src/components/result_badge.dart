import 'package:flutter/material.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';

/// The mark on top of a result (CLI-35 "Horário marcado", CLI-37 "Esse
/// horário acabou de ser reservado"): an icon in a circle with three
/// confetti dots around it. Decorative, so screen readers skip it; the title
/// under it says what happened.
class HResultBadge extends StatelessWidget {
  /// A mark with [icon], filled for what went well at once.
  const HResultBadge({required this.icon, this.filled = false, super.key});

  /// What happened: a check, a calendar with no slot.
  final IconData icon;

  /// Framboesa with a white icon, for what went well at once; white with an
  /// Ameixa icon otherwise.
  final bool filled;

  /// The whole mark, with the dots around the circle.
  static const Size size = Size(112, 88);

  /// The circle with the icon.
  static const double circle = 64;

  /// The icon in the circle.
  static const double iconSize = 28;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    Widget dot(double diameter, Color color) => Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: circle,
              height: circle,
              decoration: BoxDecoration(
                color: filled ? colors.raspberry : colors.surface,
                shape: BoxShape.circle,
                boxShadow: filled ? HoreliaShadows.action : HoreliaShadows.card,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: filled ? colors.white : colors.plum,
              ),
            ),
            // The confetti, as on the boards.
            Positioned(left: 8, top: 14, child: dot(10, colors.lilac)),
            Positioned(right: 14, top: 2, child: dot(6, colors.raspberry)),
            Positioned(right: 8, bottom: 14, child: dot(8, colors.taupe)),
          ],
        ),
      ),
    );
  }
}
