import 'dart:typed_data';

import 'package:horelia_negocios/features/identity/data/services/reduced_image.dart';

/// Off the web there is no `canvas`: the file cannot be reduced here.
Future<ReducedImage> reducePhoto(
  Uint8List source, {
  required int maxSide,
  required double quality,
}) async => throw const UnsupportedPhotoException();
