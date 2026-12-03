import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';

/// What a marker of the real map shows (US-030).
enum HMapMarkerKind {
  /// A place: a raspberry circle with the pin.
  place,

  /// The chosen place: a larger plum circle with a halo.
  selectedPlace,

  /// "Você está aqui": a lilac dot.
  user,
}

/// The markers of the real map, drawn from the tokens.
///
/// A map SDK draws its markers from images, not from widgets, so the drawing
/// of `HMapMarker` and `HMapUserDot` is repeated here on a canvas: [png]
/// gives the image for the map, and [HMapMarkerGraphic] shows the same
/// drawing on screen (golden).
abstract final class HMapMarkerImage {
  /// The size of the image of [kind], in logical pixels. The shadow and the
  /// halo fit inside it.
  static Size sizeOf(HMapMarkerKind kind) => switch (kind) {
    HMapMarkerKind.place => const Size.square(48),
    HMapMarkerKind.selectedPlace => const Size.square(72),
    HMapMarkerKind.user => const Size.square(30),
  };

  /// Where the image touches the point on the map, as a fraction of its
  /// size: the center, as on the illustrated map.
  static const Offset anchor = Offset(0.5, 0.5);

  /// The PNG of [kind] at [devicePixelRatio] pixels per logical pixel.
  static Future<Uint8List> png(
    HMapMarkerKind kind, {
    HoreliaColors colors = HoreliaColors.light,
    double devicePixelRatio = 1,
  }) async {
    final size = sizeOf(kind);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(devicePixelRatio);
    HMapMarkerPainter(kind: kind, colors: colors).paint(canvas, size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (size.width * devicePixelRatio).ceil(),
      (size.height * devicePixelRatio).ceil(),
    );
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      image.dispose();
      picture.dispose();
    }
  }
}

/// Paints a marker of the real map ([HMapMarkerImage]).
class HMapMarkerPainter extends CustomPainter {
  /// Creates the painter of [kind] in [colors].
  const HMapMarkerPainter({required this.kind, required this.colors});

  /// What the marker shows.
  final HMapMarkerKind kind;

  /// The tokens to paint with.
  final HoreliaColors colors;

  // As [HMapMarker]: the circles, the white ring and the halo.
  static const double _placeCircle = 38;
  static const double _selectedCircle = 52;
  static const double _halo = 72;
  static const double _userCircle = 20;
  static const double _ring = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    switch (kind) {
      case HMapMarkerKind.place:
        _circle(canvas, center, _placeCircle / 2, colors.raspberry);
        _icon(canvas, center, HoreliaSizes.iconSm);
      case HMapMarkerKind.selectedPlace:
        canvas.drawCircle(
          center,
          _halo / 2,
          Paint()..color = colors.raspberry.withValues(alpha: 0.16),
        );
        _circle(canvas, center, _selectedCircle / 2, colors.plum);
        _icon(canvas, center, HoreliaSizes.iconLg);
      case HMapMarkerKind.user:
        canvas.drawCircle(
          center,
          size.shortestSide / 2,
          Paint()..color = colors.lilac.withValues(alpha: 0.36),
        );
        _circle(canvas, center, _userCircle / 2, colors.lilac);
    }
  }

  void _circle(Canvas canvas, Offset center, double radius, Color fill) {
    // The "float" shadow of the illustrated map: 0 4 12, ink 20%.
    canvas
      ..drawCircle(
        center.translate(0, 2),
        radius,
        Paint()
          ..color = colors.ink.withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawCircle(center, radius, Paint()..color = colors.white)
      ..drawCircle(center, radius - _ring, Paint()..color = fill);
  }

  void _icon(Canvas canvas, Offset center, double size) {
    const icon = HoreliaIcons.place;
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          height: 1,
          color: colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(HMapMarkerPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.colors != colors;
}

/// The drawing of a marker of the real map, as a widget: the same pixels the
/// map receives from [HMapMarkerImage.png].
class HMapMarkerGraphic extends StatelessWidget {
  /// Creates the drawing of [kind].
  const HMapMarkerGraphic({required this.kind, super.key});

  /// What the marker shows.
  final HMapMarkerKind kind;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: HMapMarkerImage.sizeOf(kind),
    painter: HMapMarkerPainter(kind: kind, colors: HoreliaColors.of(context)),
  );
}

/// The look of the real map in the Horélia colors (US-030): light ground,
/// white streets with soft borders, green parks, pale lilac water and no
/// business points, so only the pins of the search stand out.
abstract final class HoreliaMapStyle {
  /// The style as the JSON of the Google Maps styling, from [colors].
  static String json([HoreliaColors colors = HoreliaColors.light]) {
    String hex(Color color) {
      final rgb = color.toARGB32() & 0xFFFFFF;
      return '#${rgb.toRadixString(16).padLeft(6, '0')}';
    }

    Map<String, Object> rule({
      String? feature,
      String? element,
      String? color,
      String? visibility,
    }) => {
      'featureType': ?feature,
      'elementType': ?element,
      'stylers': [
        if (color != null) {'color': color},
        if (visibility != null) {'visibility': visibility},
      ],
    };

    final water = Color.lerp(colors.lilac, colors.white, 0.55)!;
    return jsonEncode([
      rule(element: 'geometry', color: hex(colors.offWhite)),
      rule(element: 'labels.icon', visibility: 'off'),
      rule(element: 'labels.text.fill', color: hex(colors.muted)),
      rule(element: 'labels.text.stroke', color: hex(colors.white)),
      rule(
        feature: 'administrative',
        element: 'geometry.stroke',
        color: hex(colors.taupe),
      ),
      rule(
        feature: 'administrative.locality',
        element: 'labels.text.fill',
        color: hex(colors.ink),
      ),
      rule(feature: 'poi', visibility: 'off'),
      rule(
        feature: 'poi.park',
        element: 'geometry',
        color: hex(colors.successBg),
      ),
      rule(feature: 'poi.park', visibility: 'simplified'),
      rule(feature: 'road', element: 'geometry', color: hex(colors.white)),
      rule(
        feature: 'road',
        element: 'geometry.stroke',
        color: hex(colors.line),
      ),
      rule(
        feature: 'road.highway',
        element: 'geometry',
        color: hex(colors.babyPink),
      ),
      rule(feature: 'transit', visibility: 'off'),
      rule(feature: 'water', element: 'geometry', color: hex(water)),
    ]);
  }
}
