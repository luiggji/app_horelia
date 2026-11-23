import 'package:flutter/material.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// The Horélia symbol (the flower with the clock hands), as a picture.
///
/// Up to 36 wide it uses the small export; above that, the 56 one, so the
/// flower stays sharp on 3× screens. Decorative: screen readers skip it.
class HBrandSymbol extends StatelessWidget {
  /// Creates the symbol, [size] wide and tall.
  const HBrandSymbol({this.size = 56, super.key});

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    size <= 36 ? 'assets/brand/symbol.png' : 'assets/brand/symbol_medium.png',
    package: 'horelia_ui',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}

/// The name "Horélia" as drawn in the logo, on its own: inside the app the
/// brand shows only by its name, without the symbol. Decorative: screen
/// readers skip it, so say the name in a label where it matters.
class HBrandWordmark extends StatelessWidget {
  /// Creates the name, [height] tall.
  const HBrandWordmark({this.height = 24, super.key});

  /// The height; the width follows the drawing.
  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/wordmark.png',
    package: 'horelia_ui',
    height: height,
    excludeFromSemantics: true,
  );
}

/// Where the blush glow of [HGlowBackground] sits.
enum HGlowCorner {
  /// Behind the top bar, as in sign-in, code and sign-up (CLI-03 to CLI-05).
  topEnd,

  /// Behind the buttons, as in the welcome screens (CLI-02).
  bottomEnd,
}

/// The off-white background with a soft baby pink glow in one corner, used
/// by the first-entry screens.
class HGlowBackground extends StatelessWidget {
  /// Creates the background behind [child].
  const HGlowBackground({
    required this.child,
    this.corner = HGlowCorner.topEnd,
    super.key,
  });

  /// The screen content.
  final Widget child;

  /// Where the glow sits.
  final HGlowCorner corner;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final glow = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            colors.babyPink.withValues(alpha: 0.75),
            colors.babyPink.withValues(alpha: 0),
          ],
        ),
      ),
    );
    return ColoredBox(
      color: colors.offWhite,
      child: Stack(
        children: [
          switch (corner) {
            HGlowCorner.topEnd => PositionedDirectional(
              end: -130,
              top: -130,
              width: 360,
              height: 360,
              child: glow,
            ),
            HGlowCorner.bottomEnd => PositionedDirectional(
              end: -110,
              bottom: -130,
              width: 340,
              height: 340,
              child: glow,
            ),
          },
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// An icon in a baby pink circle, at the top of a step (CLI-04, the e-mail
/// icon of the code screen).
class HIconBadge extends StatelessWidget {
  /// Creates the badge.
  const HIconBadge({required this.icon, this.size = 56, super.key});

  /// The icon, 24 wide, in plum.
  final IconData icon;

  /// Width and height of the circle.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.babyPink,
        ),
        child: Icon(icon, size: HoreliaSizes.iconLg, color: colors.plum),
      ),
    );
  }
}
