import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:image/image.dart' as img;
import 'package:test/test.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('photos'));
  tearDown(() => dir.deleteSync(recursive: true));

  String write(String name, List<int> bytes) =>
      (File('${dir.path}/$name')..writeAsBytesSync(bytes)).path;

  test('makes a 2,048 px and an 800 px JPEG of a large PNG', () async {
    final source = img.encodePng(
      img.Image(width: 3000, height: 1500)..clear(img.ColorRgb8(182, 59, 100)),
    );
    final photo = await const PhotoPreparer().prepare(write('a.png', source));
    expect((photo.width, photo.height), (2048, 1024));
    final small = img.decodeJpg(photo.small)!;
    expect((small.width, small.height), (800, 400));
    expect(photo.large.sublist(0, 3), [0xFF, 0xD8, 0xFF]);
    expect(photo.sourceHash, PhotoPreparer.sha256Of(source));
    expect(photo.sourceHash, matches(RegExp(r'^[0-9a-f]{64}$')));
  });

  test('keeps a small photo at its size and drops its metadata', () {
    final image = img.Image(width: 640, height: 480)
      ..clear(img.ColorRgb8(10, 20, 30));
    image.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(23, 1);
    final source = img.encodeJpg(image);
    expect(img.decodeJpg(source)!.exif.gpsIfd.isEmpty, isFalse);
    final photo = PhotoPreparer.prepareBytes(source);
    expect((photo.width, photo.height), (640, 480));
    expect(img.decodeJpg(photo.large)!.exif.gpsIfd.isEmpty, isTrue);
  });

  test('a photo of pure noise still fits the 5 MB of the bucket', () {
    final random = Random(7);
    final noise = img.Image(width: 2048, height: 2048);
    for (final p in noise) {
      p
        ..r = random.nextInt(256)
        ..g = random.nextInt(256)
        ..b = random.nextInt(256);
    }
    final photo = PhotoPreparer.prepareBytes(img.encodePng(noise));
    expect(photo.large.length, lessThanOrEqualTo(maxPublishedBytes));
  });

  test('refuses HEIC with the way out, other formats, size and junk', () async {
    final heic = Uint8List(32)..setRange(4, 12, 'ftypheic'.codeUnits);
    await expectLater(
      PhotoPreparer.readSource(write('a.heic', heic)),
      throwsA(
        isA<PhotoError>()
            .having((e) => e.code, 'code', 'photo_format')
            .having((e) => e.hint, 'hint', contains('WhatsApp')),
      ),
    );
    await expectLater(
      PhotoPreparer.readSource(write('a.gif', 'GIF89a......'.codeUnits)),
      throwsA(isA<PhotoError>().having((e) => e.code, 'code', 'photo_format')),
    );
    final large = Uint8List(maxSourceBytes + 1)
      ..setRange(0, 3, [0xFF, 0xD8, 0xFF]);
    await expectLater(
      PhotoPreparer.readSource(write('big.jpg', large)),
      throwsA(
        isA<PhotoError>().having((e) => e.code, 'code', 'photo_too_large'),
      ),
    );
    await expectLater(
      PhotoPreparer.readSource('${dir.path}/none.jpg'),
      throwsA(
        isA<PhotoError>().having((e) => e.code, 'code', 'photo_not_found'),
      ),
    );
    expect(
      () =>
          PhotoPreparer.prepareBytes(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0])),
      throwsA(
        isA<PhotoError>().having((e) => e.code, 'code', 'photo_unreadable'),
      ),
    );
  });

  test('prepareAll returns each photo or its error', () async {
    final ok = write('ok.png', img.encodePng(img.Image(width: 10, height: 10)));
    final results = await const PhotoPreparer(parallel: 2)
        .prepareAll([ok, '${dir.path}/missing.jpg']);
    expect(results[ok], isA<PreparedPhoto>());
    expect(results['${dir.path}/missing.jpg'], isA<PhotoError>());
  });

  test('randomUuid has the shape the Storage policy asks (finding F)', () {
    final v4 = RegExp(
      '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-'
      r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final names = {for (var i = 0; i < 200; i++) randomUuid()};
    expect(names, hasLength(200));
    for (final name in names) {
      expect(name, matches(v4));
    }
    expect(smallPathOf('a/b/c.jpg'), 'a/b/c.sm.jpg');
  });
}
