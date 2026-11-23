import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:horelia_ui/src/components/loaders.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// How [HSplash] comes on screen after the system splash, which shows only
/// the symbol in the middle of the screen.
enum HSplashEntrance {
  /// Still as the system splash: only the flower, in the middle of the
  /// screen. For the moment before the app opens the splash.
  waiting,

  /// Opens from the system splash: the flower goes up to its place while the
  /// background, the name, the phrase and the bar appear. With reduced
  /// motion the splash is whole at once.
  opening,

  /// Already open, whole at once. For the web preview, whose page draws the
  /// splash before Flutter starts.
  open,
}

/// The neutral splash of CLI-01: the flower with the turning hand, the name
/// Horélia, the phrase in small capitals and a short bar sliding below, on
/// off-white with soft pink shapes.
///
/// The app shows it while it gets ready. It starts as the system splash ends
/// (the flower alone in the middle of the screen) and opens from there; see
/// [HSplashEntrance]. The texts come from the app's localizations. With
/// reduced motion, nothing moves.
class HSplash extends StatefulWidget {
  /// Creates the splash.
  const HSplash({
    required this.tagline,
    required this.semanticLabel,
    required this.loadingLabel,
    this.entrance = HSplashEntrance.opening,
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

  /// How the splash comes on screen.
  final HSplashEntrance entrance;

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

  @override
  State<HSplash> createState() => _HSplashState();
}

class _HSplashState extends State<HSplash> with SingleTickerProviderStateMixin {
  late final AnimationController _opening = AnimationController(
    vsync: this,
    duration: HoreliaMotion.splashOpening,
  );

  // The flower leaves the middle first; the rest appears on the way.
  late final CurvedAnimation _rise = CurvedAnimation(
    parent: _opening,
    curve: const Interval(0, 0.85, curve: Curves.easeInOutCubic),
  );
  late final CurvedAnimation _backdrop = CurvedAnimation(
    parent: _opening,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );
  late final CurvedAnimation _texts = CurvedAnimation(
    parent: _opening,
    curve: const Interval(0.4, 1, curve: Curves.easeOut),
  );

  final GlobalKey _frame = GlobalKey();

  // The bottom of the CLI-01 gradient, a step warmer than the off-white.
  static const Color _blush = Color(0xFFF6ECEB);

  // Room kept under the brand: the column is centered above it.
  static const double _bottomRoom = 56;

  // The tallest system bar a phone keeps under the app.
  static const double _maxSystemBar = 64;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncEntrance();
  }

  @override
  void didUpdateWidget(HSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entrance != widget.entrance) _syncEntrance();
  }

  void _syncEntrance() {
    switch (widget.entrance) {
      case HSplashEntrance.waiting:
        _opening
          ..stop()
          ..value = 0;
      case HSplashEntrance.open:
        _opening
          ..stop()
          ..value = 1;
      case HSplashEntrance.opening:
        if (MediaQuery.disableAnimationsOf(context)) {
          _opening
            ..stop()
            ..value = 1;
        } else if (_opening.isDismissed) {
          _opening.forward();
        }
    }
  }

  @override
  void dispose() {
    _rise.dispose();
    _backdrop.dispose();
    _texts.dispose();
    _opening.dispose();
    super.dispose();
  }

  /// How far below the middle of the splash the middle of the screen is.
  ///
  /// The system splash centres the symbol on the whole screen. Where the app
  /// does not draw under the navigation bar, the screen is taller than the
  /// app by that bar, and its middle is half a bar lower.
  double _screenCentreOffset(BuildContext context) {
    final view = View.of(context);
    final below =
        (view.display.size.height - view.physicalSize.height) /
        view.devicePixelRatio;
    return below > 0 && below <= _maxSystemBar ? below / 2 : 0;
  }

  RenderBox? _frameBox() =>
      _frame.currentContext?.findRenderObject() as RenderBox?;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ColoredBox(
      key: _frame,
      // The color of the system splash, under everything that fades in.
      color: colors.offWhite,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(
            opacity: _backdrop,
            child: _Backdrop(colors: colors, blush: _blush),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: _bottomRoom),
            child: Center(
              child: Semantics(
                label: widget.semanticLabel,
                image: true,
                excludeSemantics: true,
                child: _Brand(
                  tagline: widget.tagline,
                  colors: colors,
                  rise: _rise,
                  glow: _backdrop,
                  texts: _texts,
                  frame: _frameBox,
                  screenCentreOffset: _screenCentreOffset(context),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 84,
            child: Center(
              child: FadeTransition(
                opacity: _texts,
                child: Semantics(
                  label: widget.loadingLabel,
                  excludeSemantics: true,
                  child: _SlidingBar(colors: colors),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The gradient and the two leaves of CLI-01.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.colors, required this.blush});

  final HoreliaColors colors;
  final Color blush;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colors.surface, colors.offWhite, blush],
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
      ],
    ),
  );
}

/// The flower, the name and the phrase, with the pink glow behind the flower.
///
/// While the splash opens, the flower comes from the middle of the screen
/// ([rise]) and the glow ([glow]), the name and the phrase ([texts]) appear.
class _Brand extends StatelessWidget {
  const _Brand({
    required this.tagline,
    required this.colors,
    required this.rise,
    required this.glow,
    required this.texts,
    required this.frame,
    required this.screenCentreOffset,
  });

  final String tagline;
  final HoreliaColors colors;
  final Animation<double> rise;
  final Animation<double> glow;
  final Animation<double> texts;
  final RenderBox? Function() frame;
  final double screenCentreOffset;

  static const double _glow = 520;

  // The name and the phrase come up this much as they appear.
  static const double _textsRise = 8;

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
        _FromScreenCentre(
          progress: rise,
          frame: frame,
          screenCentreOffset: screenCentreOffset,
          child: SizedBox.square(
            dimension: HBrandLoader.splash,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: (HBrandLoader.splash - _glow) / 2,
                  top: (HBrandLoader.splash - _glow) / 2,
                  width: _glow,
                  height: _glow,
                  child: FadeTransition(
                    opacity: glow,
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
                ),
                const HBrandLoader(size: HBrandLoader.splash),
              ],
            ),
          ),
        ),
        FadeTransition(
          opacity: texts,
          child: AnimatedBuilder(
            animation: texts,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, (1 - texts.value) * _textsRise),
              child: child,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
            ),
          ),
        ),
      ],
    );
  }
}

/// Paints its child between the middle of the screen and its own place.
///
/// At 0 of [progress] the centre of the child is `screenCentreOffset` below
/// the centre of the splash (the box of [frame]): where the system splash
/// leaves the symbol. At 1 the child is where the layout puts it. Only the
/// painting moves, so the layout of the splash is the same all along.
class _FromScreenCentre extends SingleChildRenderObjectWidget {
  const _FromScreenCentre({
    required this.progress,
    required this.frame,
    required this.screenCentreOffset,
    super.child,
  });

  final Animation<double> progress;
  final RenderBox? Function() frame;
  final double screenCentreOffset;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFromScreenCentre(
        progress: progress,
        frame: frame,
        screenCentreOffset: screenCentreOffset,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFromScreenCentre renderObject,
  ) {
    renderObject
      ..progress = progress
      ..frame = frame
      ..screenCentreOffset = screenCentreOffset;
  }
}

class _RenderFromScreenCentre extends RenderProxyBox {
  _RenderFromScreenCentre({
    required this._progress,
    required this.frame,
    required this._screenCentreOffset,
  });

  RenderBox? Function() frame;

  Animation<double> get progress => _progress;
  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (value == _progress) return;
    if (attached) _progress.removeListener(markNeedsPaint);
    _progress = value;
    if (attached) _progress.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  double get screenCentreOffset => _screenCentreOffset;
  double _screenCentreOffset;
  set screenCentreOffset(double value) {
    if (value == _screenCentreOffset) return;
    _screenCentreOffset = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsPaint);
    super.detach();
  }

  /// How far down the child is painted now.
  double get _shift {
    final left = 1 - _progress.value;
    final box = frame();
    if (left <= 0 || box == null || !box.hasSize) return 0;
    final centre = localToGlobal(size.center(Offset.zero), ancestor: box).dy;
    return (box.size.height / 2 + _screenCentreOffset - centre) * left;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child != null) context.paintChild(child, offset + Offset(0, _shift));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.translateByDouble(0, _shift, 0, 1);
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
