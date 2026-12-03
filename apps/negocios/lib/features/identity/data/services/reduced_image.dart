import 'dart:typed_data';

/// A JPEG made from a photo, with its size in pixels.
typedef ReducedImage = ({Uint8List bytes, int width, int height});

/// Makes a JPEG of [source] no wider nor taller than [maxSide], with
/// [quality] from 0 to 1. Throws [UnsupportedPhotoException] when the file
/// cannot be opened as an image.
typedef PhotoReducer = Future<ReducedImage> Function(
  Uint8List source, {
  required int maxSide,
  required double quality,
});

/// The browser could not open the file as an image (a HEIC in Chrome, a
/// broken file).
class UnsupportedPhotoException implements Exception {
  const UnsupportedPhotoException();
}

/// The size of a picture reduced to fit [maxSide], never enlarged.
({int width, int height}) fitInside(int width, int height, int maxSide) {
  final longest = width > height ? width : height;
  if (longest <= maxSide) return (width: width, height: height);
  final scale = maxSide / longest;
  int side(int value) {
    final scaled = (value * scale).round();
    return scaled < 1 ? 1 : scaled;
  }

  return (width: side(width), height: side(height));
}
