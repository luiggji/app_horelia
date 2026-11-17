import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The neutral splash of CLI-01: the flower with the turning hand, the name
/// Horélia, the phrase in small capitals and a short bar sliding below, on
/// off-white with soft pink shapes.
///
/// The app shows it while it gets ready. The texts come from the app's
/// localizations. With reduced motion, the hand and the bar stay still.
class HSplash extends StatelessWidget {
  /// Creates the splash.
  const HSplash({
    required this.tagline,
    required this.semanticLabel,
    required this.loadingLabel,
    super.key,
  });

  /// The brand phrase under the name, such as "Beleza no seu tempo". It is
  /// shown in upper case.
  final String tagline;

  /// What a screen reader says for the brand, such as "Horélia. Beleza no
  /// seu tempo".
  final String semanticLabel;

  /// What a screen reader says for the bar, such as "Carregando".
  final String loadingLabel;

  // The bottom of the CLI-01 gradient, a step warmer than the off-white.
  static const Color _blush = Color(0xFFF6ECEB);

  /// The flower and the name, as images of this package.
  static const List<AssetImage> images = [
    AssetImage(
      'assets/brand/symbol_without_hands_large.png',
      package: 'horelia_ui',
    ),
    AssetImage('assets/brand/wordmark.png', package: 'horelia_ui'),
  ];

  /// Loads the images of the splash, so it appears whole at once. The app
  /// starts counting the splash time after this.
  static Future<void> precache(BuildContext context) =>
      Future.wait([for (final image in images) precacheImage(image, context)]);

  // Room kept under the brand: the column is centered above it.
  static const double _bottomRoom = 56;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.surface, colors.offWhite, _blush],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -130,
            top: -110,
            child: _Leaf(
              size: 320,
              turns: 18,
              colors: [
                colors.lilac.withValues(alpha: 0.22),
                colors.babyPink.withValues(alpha: 0.10),
              ],
            ),
          ),
          Positioned(
            left: -150,
            bottom: -120,
            child: _Leaf(
              size: 360,
              turns: -24,
              colors: [
                colors.babyPink.withValues(alpha: 0.5),
                colors.babyPink.withValues(alpha: 0.08),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: _bottomRoom),
            child: Center(
              child: Semantics(
                label: semanticLabel,
                image: true,
                excludeSemantics: true,
                child: _Brand(tagline: tagline, colors: colors),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 84,
            child: Center(
              child: Semantics(
                label: loadingLabel,
                excludeSemantics: true,
                child: _SlidingBar(colors: colors),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The flower, the name and the phrase, with the pink glow behind the flower.
class _Brand extends StatelessWidget {
  const _Brand({required this.tagline, required this.colors});

  final String tagline;
  final HoreliaColors colors;

  static const double _glow = 520;

  @override
  Widget build(BuildContext context) {
    // CLI-01: 12/16, weight 500, 3.6 of letter spacing, in plum.
    final style = HoreliaTextStyles.caption.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 3.6,
      color: colors.plum,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: HBrandLoader.splash,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: (HBrandLoader.splash - _glow) / 2,
                top: (HBrandLoader.splash - _glow) / 2,
                width: _glow,
                height: _glow,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        colors.babyPink.withValues(alpha: 0.85),
                        colors.babyPink.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              const HBrandLoader(size: HBrandLoader.splash),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Image(
          image: HSplash.images.last,
          height: 48,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 14),
        Padding(
          // Balances the spacing Flutter adds after the last letter.
          padding: EdgeInsets.only(left: style.letterSpacing!),
          child: Text(
            tagline.toUpperCase(),
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// A leaf of CLI-01: a square with two opposite corners fully round, turned
/// by [turns] degrees and filled with a diagonal gradient.
class _Leaf extends StatelessWidget {
  const _Leaf({required this.size, required this.turns, required this.colors});

  final double size;
  final double turns;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: turns * math.pi / 180,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(size),
          bottomLeft: Radius.circular(size),
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    ),
  );
}

/// The bar under the splash: a raspberry piece going back and forth on a
/// line-colored track. With reduced motion it rests in the middle.
class _SlidingBar extends StatefulWidget {
  const _SlidingBar({required this.colors});

  final HoreliaColors colors;

  @override
  State<_SlidingBar> createState() => _SlidingBarState();
}

class _SlidingBarState extends State<_SlidingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: HoreliaMotion.splashBar,
  );

  static const double _width = 96;
  static const double _height = 3;
  static const double _piece = 36;

  // CLI-01 slides the piece from -8 to 68.
  static const double _from = -8;
  static const double _to = 68;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _slide
        ..stop()
        ..value = 0.5;
    } else if (!_slide.isAnimating) {
      _slide.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(2);
    return ClipRRect(
      borderRadius: radius,
      child: Container(
        width: _width,
        height: _height,
        color: widget.colors.line,
        alignment: Alignment.centerLeft,
        child: AnimatedBuilder(
          animation: _slide,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_slide.value);
            return Transform.translate(
              offset: Offset(_from + (_to - _from) * t, 0),
              child: child,
            );
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.colors.raspberry,
              borderRadius: radius,
            ),
            child: const SizedBox(width: _piece, height: _height),
          ),
        ),
      ),
    );
  }
}
