import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:horelia_negocios/features/identity/data/services/reduced_image.dart';
import 'package:web/web.dart' as web;

/// Draws [source] on a `canvas` of the reduced size and asks the browser
/// for a JPEG (ADR-0037): no isolate and no package of images, the browser
/// decodes and encodes. A white background first, so a transparent PNG
/// does not turn black; the browser applies the EXIF orientation when it
/// opens the photo, and the JPEG leaves the metadata out.
Future<ReducedImage> reducePhoto(
  Uint8List source, {
  required int maxSide,
  required double quality,
}) async {
  final url = web.URL.createObjectURL(web.Blob([source.toJS].toJS));
  try {
    final image = web.HTMLImageElement()..src = url;
    try {
      await image.decode().toDart;
    } on Object {
      throw const UnsupportedPhotoException();
    }
    final size = fitInside(image.naturalWidth, image.naturalHeight, maxSide);
    final canvas = web.HTMLCanvasElement()
      ..width = size.width
      ..height = size.height;
    canvas.context2D
      ..imageSmoothingEnabled = true
      ..imageSmoothingQuality = 'high'
      ..fillStyle = 'white'.toJS
      ..fillRect(0, 0, size.width, size.height)
      ..drawImage(image, 0, 0, size.width, size.height);
    final done = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? blob) {
        done.complete(blob);
      }).toJS,
      'image/jpeg',
      quality.toJS,
    );
    final blob = await done.future;
    if (blob == null) throw const UnsupportedPhotoException();
    final buffer = await blob.arrayBuffer().toDart;
    return (
      bytes: buffer.toDart.asUint8List(),
      width: size.width,
      height: size.height,
    );
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
