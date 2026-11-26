import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The picture of a photo that does not exist: a calm, plain surface in a
/// color token, in place of a cover, a gallery photo, a service or a niche
/// the salon has no photo for (spec 004, FR-012). It goes wherever an
/// `ImageProvider` goes, so every frame keeps its size and shape.
@immutable
class HNeutralImage extends ImageProvider<HNeutralImage> {
  /// Creates the surface in [color].
  const HNeutralImage({this.color = defaultColor});

  /// The neutral of the design system: the color of the dividers.
  static const Color defaultColor = Color(0xFFEBDDDC);

  /// The surface used when nothing else is said.
  static const HNeutralImage surface = HNeutralImage();

  /// Its color: a token of `HoreliaColors` (`line` by default).
  final Color color;

  @override
  Future<HNeutralImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<HNeutralImage>(this);

  @override
  ImageStreamCompleter loadImage(
    HNeutralImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_paint(key.color));

  static Future<ImageInfo> _paint(Color color) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(color, BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(1, 1);
    picture.dispose();
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) =>
      other is HNeutralImage && other.color == color;

  @override
  int get hashCode => color.hashCode;

  @override
  String toString() => 'HNeutralImage($color)';
}
