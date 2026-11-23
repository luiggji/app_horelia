import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/button.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// The brand loader of DS-01: the Horélia flower stays still and the clock
/// hand turns once every 2.4 s.
///
/// 72 for a full screen, 40 inside cards and when pulling a list, 144 on the
/// splash. The flower is the logo image without hands; the hands are drawn on
/// top, where the symbol has them. With reduced motion the hand stays still,
/// and the loader looks exactly like the symbol.
class HBrandLoader extends StatefulWidget {
  /// Creates the loader. [semanticLabel] is read by screen readers; leave it
  /// null when a text next to the loader already says what is happening.
  const HBrandLoader({this.size = 72, this.semanticLabel, super.key});

  /// Full-screen size.
  static const double large = 72;

  /// Size inside cards and when pulling a list.
  static const double small = 40;

  /// Size on the splash.
  static const double splash = 144;

  /// Width and height of the flower.
  final double size;

  /// What is loading, for screen readers.
  final String? semanticLabel;

  @override
  State<HBrandLoader> createState() => _HBrandLoaderState();
}

class _HBrandLoaderState extends State<HBrandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: HoreliaMotion.loaderTurn,
  );

  // The easing of the sheet: cubic-bezier(.65, 0, .35, 1).
  static const Curve _curve = Cubic(0.65, 0, 0.35, 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = SizedBox.square(
      dimension: widget.size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            widget.size > HBrandLoader.large
                ? 'assets/brand/symbol_without_hands_large.png'
                : 'assets/brand/symbol_without_hands.png',
            package: 'horelia_ui',
            width: widget.size,
            height: widget.size,
            excludeFromSemantics: true,
          ),
          AnimatedBuilder(
            animation: _turn,
            builder: (context, _) => CustomPaint(
              painter: _HandsPainter(turn: _curve.transform(_turn.value)),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: loader,
    );
  }
}

/// Draws the two hands and the hub of the clock in the flower, as in the
/// symbol: the hour hand stays still and the minute hand turns inside the
/// clock face, without reaching the petals.
class _HandsPainter extends CustomPainter {
  _HandsPainter({required this.turn});

  /// Progress of the minute hand along one turn, from 0 to 1.
  final double turn;

  // Colors of the logo drawing (not of the palette).
  static const Color _hand = Color(0xFF5E1B3C);
  static const List<Color> _hub = [
    Color(0xFFC76D93),
    Color(0xFF7E2A50),
    Color(0xFF4A0E2A),
  ];

  // The clock of `horelia-simbolo.svg`, as fractions of the exported image
  // (the frame of `tools/design/build_brand.cjs`): hub, hand lengths, the
  // angle of each hand in degrees from 12 o'clock, stroke and hub radius.
  static const double _centerX = 0.6528;
  static const double _centerY = 0.5105;
  static const double _hourLength = 0.0798;
  static const double _hourAngle = 305;
  static const double _minuteLength = 0.125;
  static const double _minuteStart = 60;
  static const double _stroke = 0.0226;
  static const double _hubRadius = 0.0237;

  // Below this the hands vanish on the smallest loader (40).
  static const double _minStroke = 1.25;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s * _centerX, s * _centerY);
    final paint = Paint()
      ..color = _hand
      ..strokeWidth = math.max(_minStroke, s * _stroke)
      ..strokeCap = StrokeCap.round;

    void hand(double degrees, double length) {
      final radians = degrees * math.pi / 180;
      final tip =
          center + Offset(math.sin(radians), -math.cos(radians)) * (length * s);
      canvas.drawLine(center, tip, paint);
    }

    hand(_hourAngle, _hourLength);
    hand(_minuteStart + 360 * turn, _minuteLength);
    final hub = Rect.fromCircle(
      center: center,
      radius: math.max(_minStroke, s * _hubRadius),
    );
    canvas.drawOval(
      hub,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.28, -0.4),
          radius: 0.75,
          colors: _hub,
          stops: [0, 0.35, 1],
        ).createShader(hub),
    );
  }

  @override
  bool shouldRepaint(_HandsPainter oldDelegate) => oldDelegate.turn != turn;
}

/// The ring of DS-01 and DS-03: inside buttons (20) and in small spots (24).
///
/// A light track with a quarter in the main color, one turn every 0.8 s.
/// With reduced motion it stays still.
class HRing extends StatefulWidget {
  /// Creates a ring. The colors default to raspberry on baby pink.
  const HRing({this.size = 24, this.color, this.trackColor, super.key});

  /// Size inside buttons.
  static const double inButton = 20;

  /// Width and height of the ring.
  final double size;

  /// The turning quarter.
  final Color? color;

  /// The rest of the circle.
  final Color? trackColor;

  @override
  State<HRing> createState() => _HRingState();
}

class _HRingState extends State<HRing> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: RotationTransition(
        turns: _spin,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _RingPainter(
            color: widget.color ?? colors.raspberry,
            track: widget.trackColor ?? colors.babyPink,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.color, required this.track});

  final Color color;
  final Color track;

  static const double _stroke = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = rect.deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..color = track;
    // As a CSS circle with only border-top colored: the top quarter.
    canvas
      ..drawOval(circle, paint)
      ..drawArc(
        circle,
        -math.pi * 3 / 4,
        math.pi / 2,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.track != track;
}

/// Heights of the skeleton blocks of DS-01 on the screens of the app, each
/// the height of what it stands for, so a screen that loads keeps the shape
/// of the one that is coming.
abstract final class HoreliaSkeletonSizes {
  /// A line of small text, under a name.
  static const double line = 12;

  /// The label of a group, over the cards.
  static const double label = 20;

  /// The big title of a screen.
  static const double title = 28;

  /// A sheet while what it shows loads.
  static const double sheet = 200;

  /// The strip with the place on top of the booking steps.
  static const double bookingHeader = 80;

  /// The calendar of a booking step, before its days are known.
  static const double bookingCalendar = 200;

  /// The month calendar of Remarcar (CLI-43).
  static const double calendar = 320;

  /// The cover of a place (CLI-20).
  static const double cover = 180;

  /// A service of a place (CLI-20).
  static const double serviceCard = 88;

  /// The detail of a service (CLI-21).
  static const double serviceDetail = 168;

  /// A professional of the team (CLI-22).
  static const double teamCard = 200;

  /// The head of the page of a professional (CLI-23).
  static const double profileCard = 120;

  /// A photo of a portfolio (CLI-23).
  static const double photo = 240;

  /// A review (CLI-24).
  static const double reviewCard = 120;

  /// An appointment to come (CLI-40).
  static const double appointmentCard = 156;

  /// A past appointment (CLI-40, Anteriores).
  static const double pastAppointmentCard = 126;

  /// The ticket of an appointment (CLI-41).
  static const double ticket = 264;

  /// The group of rows under the ticket (CLI-41).
  static const double rowsGroup = 208;
}

/// The skeleton of DS-01: the shape of the content that is coming, with a
/// light sweeping across it every 1.6 s. With reduced motion it stays still.
class HSkeleton extends StatefulWidget {
  /// Creates a skeleton block.
  const HSkeleton({
    this.width,
    this.height = 16,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    super.key,
  });

  /// Width of the block; null fills the available width.
  final double? width;

  /// Height of the block.
  final double height;

  /// Corners of the block.
  final BorderRadius borderRadius;

  @override
  State<HSkeleton> createState() => _HSkeletonState();
}

class _HSkeletonState extends State<HSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _sweep,
        builder: (context, _) {
          // As the CSS of DS-06: a gradient twice as wide as the block,
          // moved from background-position 100% to -100%.
          final start = -3 + 4 * _sweep.value;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              gradient: LinearGradient(
                begin: Alignment(start, 0),
                end: Alignment(start + 4, 0),
                colors: [
                  colors.skeleton,
                  colors.skeletonShine,
                  colors.skeleton,
                ],
                stops: const [0.25, 0.5, 0.75],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Holds the skeleton of a screen ([child]) back while the answer is quick
/// (DS-01): it shows only after [delay], so an answer that comes sooner never
/// flashes it. Until then its room stays empty, with the same size, so the
/// screen does not jump when it shows. A screen that is still coming in (a
/// route pushed, a sheet rising) shows it at once: it never slides in blank.
///
/// Wrap the whole skeleton of a screen, with its label for screen readers,
/// which is read only once the skeleton shows.
class HDelayedLoading extends StatefulWidget {
  /// Creates the delay around a skeleton.
  const HDelayedLoading({
    required this.child,
    this.delay = HoreliaMotion.loadingDelay,
    super.key,
  });

  /// The skeleton.
  final Widget child;

  /// How long a quick answer may take without the skeleton.
  final Duration delay;

  @override
  State<HDelayedLoading> createState() => _HDelayedLoadingState();
}

class _HDelayedLoadingState extends State<HDelayedLoading> {
  Timer? _timer;
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown || _timer != null) return;
    // A pushed route is first built offstage (where its animation reads as
    // done, for the heroes to measure) and then comes in.
    final entering = switch (ModalRoute.of(context)) {
      final ModalRoute<Object?> route =>
        route.offstage || !(route.animation?.isCompleted ?? true),
      null => false,
    };
    if (entering || widget.delay <= Duration.zero) {
      _shown = true;
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Visibility(
    visible: _shown,
    maintainState: true,
    maintainAnimation: true,
    maintainSize: true,
    child: widget.child,
  );
}

/// The full-screen loading of DS-01: the brand loader and a short phrase that
/// says what is happening. For screen changes that take more than 1 s.
class HLoadingView extends StatelessWidget {
  /// Creates the full-screen loading.
  const HLoadingView({required this.message, super.key});

  /// What is happening, such as "Preparando tudo para você".
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Center(
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const HBrandLoader(),
            const SizedBox(height: HoreliaSpacing.s16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// When loading takes too long (DS-01, after 8 s): the small loader, what
/// happened and a way out.
class HSlowLoadingView extends StatelessWidget {
  /// Creates the slow loading message.
  const HSlowLoadingView({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  /// Such as "Está demorando mais que o normal".
  final String title;

  /// Such as "Sua internet pode estar lenta.".
  final String message;

  /// Such as "Tentar de novo".
  final String actionLabel;

  /// Called by the action.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const HBrandLoader(size: HBrandLoader.small),
          const SizedBox(height: HoreliaSpacing.s12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.button.copyWith(color: colors.plum),
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          HButton.text(label: actionLabel, onPressed: onAction),
        ],
      ),
    );
  }
}
