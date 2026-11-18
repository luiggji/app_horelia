import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// Size of the permission illustrations of CLI-06.
const Size _illustrationSize = Size(342, 296);

/// The location illustration of CLI-06: a soft map with the person (lilac,
/// pulsing), places nearby and the card of the closest one. The texts come
/// from the app. With reduced motion the pulse stands still.
class HLocationIllustration extends StatelessWidget {
  /// Creates the illustration.
  const HLocationIllustration({
    required this.placeName,
    required this.placeDetail,
    required this.distance,
    required this.semanticLabel,
    super.key,
  });

  /// Such as "Studio Bela Flor".
  final String placeName;

  /// Such as "Cabelo · Unhas".
  final String placeDetail;

  /// Such as "450 m".
  final String distance;

  /// What a screen reader says for the whole picture.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HoreliaRadii.sheet),
        child: Container(
          width: _illustrationSize.width,
          height: _illustrationSize.height,
          color: colors.line,
          child: Stack(
            children: [
              Positioned(
                left: -70,
                top: -80,
                width: 490,
                height: 460,
                child: Transform.rotate(
                  angle: -12 * math.pi / 180,
                  child: _MapBlocks(colors: colors),
                ),
              ),
              const Positioned(left: 156, top: 118, child: _Pulse()),
              Positioned(
                left: 161,
                top: 123,
                child: _Dot(size: 20, color: colors.lilac, ring: 3),
              ),
              Positioned(left: 58, top: 54, child: _Pin(colors: colors)),
              Positioned(left: 246, top: 84, child: _Pin(colors: colors)),
              Positioned(
                left: 214,
                top: 22,
                child: _Dot(size: 30, color: colors.plum, ring: 3),
              ),
              Positioned(
                left: HoreliaSpacing.s12,
                right: HoreliaSpacing.s12,
                bottom: HoreliaSpacing.s12,
                child: _PlaceCard(
                  name: placeName,
                  detail: placeDetail,
                  distance: distance,
                  colors: colors,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapBlocks extends StatelessWidget {
  const _MapBlocks({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) {
    Color block(int index) => switch (index) {
      2 || 11 => colors.babyPink,
      5 => colors.successBg,
      _ => colors.offWhite,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (var row = 0; row < 4; row++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (var column = 0; column < 4; column++)
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: block(row * 4 + column),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.size, required this.color, required this.ring});

  final double size;
  final Color color;
  final double ring;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: HoreliaColors.of(context).white, width: ring),
      boxShadow: HoreliaShadows.float,
    ),
  );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.colors});

  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(
      color: colors.raspberry,
      shape: BoxShape.circle,
      border: Border.all(color: colors.white, width: 3),
      boxShadow: HoreliaShadows.float,
    ),
    child: Icon(
      HoreliaIcons.place,
      size: HoreliaSizes.iconSm,
      color: colors.white,
    ),
  );
}

class _Pulse extends StatefulWidget {
  const _Pulse();

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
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
    final lilac = HoreliaColors.of(context).lilac;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_pulse.value);
        return Transform.scale(
          scale: 1 + t,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: lilac.withValues(alpha: 0.6 * (1 - t)),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.name,
    required this.detail,
    required this.distance,
    required this.colors,
  });

  final String name;
  final String detail;
  final String distance;
  final HoreliaColors colors;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(HoreliaSpacing.s12),
    decoration: BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      boxShadow: HoreliaShadows.card,
    ),
    child: Row(
      spacing: HoreliaSpacing.s12,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.babyPink,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            HoreliaIcons.place,
            size: HoreliaSizes.iconMd,
            color: colors.raspberry,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.plum,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: colors.babyPink,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            distance,
            style: HoreliaTextStyles.caption.copyWith(
              color: colors.plum,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One notification of the [HNotificationsIllustration].
@immutable
class HNotificationSample {
  /// Creates a sample notification.
  const HNotificationSample({
    required this.title,
    required this.body,
    required this.time,
  });

  /// Such as "Lembrete: amanhã às 14:30".
  final String title;

  /// Such as "Manicure em gel no Studio Bela Flor".
  final String body;

  /// Such as "agora".
  final String time;
}

/// The notifications illustration of CLI-06: two Horélia notifications on a
/// soft pink background, the newest in front.
class HNotificationsIllustration extends StatelessWidget {
  /// Creates the illustration.
  const HNotificationsIllustration({
    required this.appName,
    required this.front,
    required this.back,
    required this.semanticLabel,
    super.key,
  });

  /// The app name over each notification, "Horélia".
  final String appName;

  /// The notification in front.
  final HNotificationSample front;

  /// The older notification behind.
  final HNotificationSample back;

  /// What a screen reader says for the whole picture.
  final String semanticLabel;

  // The middle stop of the CLI-06 gradient, between baby pink and off-white.
  static const Color _blushMiddle = Color(0xFFF8E9EC);

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HoreliaRadii.sheet),
        child: Container(
          width: _illustrationSize.width,
          height: _illustrationSize.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              // CSS 160deg.
              begin: const Alignment(-0.34, -0.94),
              end: const Alignment(0.34, 0.94),
              colors: [colors.babyPink, _blushMiddle, colors.offWhite],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -70,
                top: -70,
                child: Transform.rotate(
                  angle: 18 * math.pi / 180,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: colors.lilac.withValues(alpha: 0.28),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(200),
                        bottomLeft: Radius.circular(200),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 36,
                right: 36,
                top: 170,
                child: Opacity(
                  opacity: 0.94,
                  child: _NotificationCard(
                    appName: appName,
                    sample: back,
                    iconSize: 32,
                    padding: 14,
                    shadow: HoreliaShadows.card,
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                top: 44,
                child: _NotificationCard(
                  appName: appName,
                  sample: front,
                  iconSize: 36,
                  padding: HoreliaSpacing.s16,
                  shadow: HoreliaShadows.raised,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.appName,
    required this.sample,
    required this.iconSize,
    required this.padding,
    required this.shadow,
  });

  final String appName;
  final HNotificationSample sample;
  final double iconSize;
  final double padding;
  final List<BoxShadow> shadow;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final small = HoreliaTextStyles.caption.copyWith(color: colors.muted);
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: shadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          Image.asset(
            'assets/brand/symbol.png',
            package: 'horelia_ui',
            width: iconSize,
            height: iconSize,
            excludeFromSemantics: true,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  spacing: HoreliaSpacing.s8,
                  children: [
                    Expanded(
                      child: Text(
                        appName,
                        style: small.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(sample.time, style: small),
                  ],
                ),
                Text(
                  sample.title,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sample.body,
                  style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
