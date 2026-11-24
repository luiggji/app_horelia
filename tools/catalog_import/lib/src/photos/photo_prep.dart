import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;

/// The largest source file the owner may send (Q8d).
const int maxSourceBytes = 15 * 1024 * 1024;

/// The largest file the buckets take (5 MB): the published versions only.
const int maxPublishedBytes = 5 * 1024 * 1024;

/// The longest side of the large version (FR-033).
const int largeSide = 2048;

/// The longest side of the small version, for cards and lists.
const int smallSide = 800;

/// A photo that cannot be prepared, with the [code] the list of errors
/// shows and, for HEIC, what the owner can do (plan, P6).
class PhotoError implements Exception {
  /// A refusal with [code] and an optional [hint].
  const PhotoError(this.code, [this.hint]);

  /// `photo_not_found`, `photo_format`, `photo_too_large` or
  /// `photo_unreadable`.
  final String code;

  /// What to do about it, in the owner's words.
  final String? hint;

  @override
  String toString() => hint == null ? code : '$code ($hint)';
}

/// The two published versions of a source photo.
class PreparedPhoto {
  /// The versions of a source whose SHA-256 is [sourceHash].
  const PreparedPhoto({
    required this.sourceHash,
    required this.large,
    required this.small,
    required this.width,
    required this.height,
  });

  /// SHA-256 of the source file, so the import skips unchanged photos.
  final String sourceHash;

  /// The large version: JPEG, up to 2,048 px on the longest side.
  final Uint8List large;

  /// The small version (`.sm.jpg`): JPEG, up to 800 px.
  final Uint8List small;

  /// Width of the large version.
  final int width;

  /// Height of the large version.
  final int height;
}

/// Prepares the source photos of a sheet: JPEG, PNG or WebP up to 15 MB,
/// HEIC refused with the way out; the orientation applied and every
/// metadata dropped (no location of the phone goes public); two JPEG
/// versions with 4:2:0 chroma, quality 82 and 80, the quality lowered
/// when a version would not fit the 5 MB of the bucket.
class PhotoPreparer {
  /// A preparer that reads files and works in up to [parallel] isolates.
  const PhotoPreparer({this.parallel = 4});

  /// How many photos are prepared at the same time.
  final int parallel;

  /// The SHA-256 of [bytes], in hexadecimal.
  static String sha256Of(List<int> bytes) => sha256.convert(bytes).toString();

  /// Checks the file of [path] without decoding it: it exists, is not too
  /// large and is JPEG, PNG or WebP.
  static Future<Uint8List> readSource(String path) async {
    final file = File(path);
    if (!file.existsSync()) throw const PhotoError('photo_not_found');
    if (file.lengthSync() > maxSourceBytes) {
      throw const PhotoError('photo_too_large', 'até 15 MB');
    }
    final bytes = await file.readAsBytes();
    checkFormat(bytes);
    return bytes;
  }

  /// JPEG, PNG or WebP, by the first bytes of the file.
  static void checkFormat(Uint8List bytes) {
    bool startsWith(List<int> prefix, [int offset = 0]) =>
        bytes.length >= offset + prefix.length &&
        [for (var i = 0; i < prefix.length; i++) bytes[offset + i]].join(',') ==
            prefix.join(',');
    final jpeg = startsWith(const [0xFF, 0xD8, 0xFF]);
    final png = startsWith(const [0x89, 0x50, 0x4E, 0x47]);
    final webp =
        startsWith('RIFF'.codeUnits) && startsWith('WEBP'.codeUnits, 8);
    if (jpeg || png || webp) return;
    final heic =
        startsWith('ftyp'.codeUnits, 4) &&
        bytes.length >= 12 &&
        const {
          'heic',
          'heix',
          'hevc',
          'heim',
          'heis',
          'mif1',
          'msf1',
        }.contains(String.fromCharCodes(bytes.sublist(8, 12)));
    if (heic) {
      throw const PhotoError(
        'photo_format',
        'HEIC: mande pelo WhatsApp, que chega em JPEG, ou no iPhone use '
            'Ajustes > Câmera > Formatos > Mais compatível',
      );
    }
    throw const PhotoError('photo_format', 'só JPEG, PNG ou WebP');
  }

  /// Prepares the photo of [path].
  Future<PreparedPhoto> prepare(String path) async {
    final bytes = await readSource(path);
    return await Isolate.run(() => prepareBytes(bytes));
  }

  /// Prepares every file of [paths], [parallel] at a time; the result maps
  /// each path to its photo or to its [PhotoError].
  Future<Map<String, Object>> prepareAll(Iterable<String> paths) async {
    final results = <String, Object>{};
    final queue = paths.toSet().toList();
    for (var i = 0; i < queue.length; i += parallel) {
      final batch = queue.sublist(i, min(i + parallel, queue.length));
      final done = await Future.wait(
        batch.map((path) async {
          try {
            return await prepare(path);
          } on PhotoError catch (e) {
            return e;
          }
        }),
      );
      for (var j = 0; j < batch.length; j++) {
        results[batch[j]] = done[j];
      }
    }
    return results;
  }

  /// Prepares [bytes] (already checked by [checkFormat]).
  static PreparedPhoto prepareBytes(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const PhotoError('photo_unreadable');
    final upright = img.bakeOrientation(decoded)..exif = img.ExifData();
    final large = _fit(upright, largeSide);
    final small = _fit(upright, smallSide);
    return PreparedPhoto(
      sourceHash: sha256Of(bytes),
      large: _encode(large, 82),
      small: _encode(small, 80),
      width: large.width,
      height: large.height,
    );
  }

  static img.Image _fit(img.Image image, int side) {
    if (image.width <= side && image.height <= side) return image;
    return image.width >= image.height
        ? img.copyResize(
            image,
            width: side,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: side,
            interpolation: img.Interpolation.average,
          );
  }

  static Uint8List _encode(img.Image image, int quality) {
    for (var q = quality; q >= 42; q -= 10) {
      final jpeg = img.encodeJpg(
        image,
        quality: q,
        chroma: img.JpegChroma.yuv420,
      );
      if (jpeg.length <= maxPublishedBytes) return jpeg;
    }
    throw const PhotoError('photo_too_large', 'não cabe em 5 MB');
  }
}
