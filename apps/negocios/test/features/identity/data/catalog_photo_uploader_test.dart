import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/data/repositories/catalog_photo_files_repository.dart';
import 'package:horelia_negocios/features/identity/data/services/catalog_photo_uploader.dart';
import 'package:horelia_negocios/features/identity/data/services/photo_reducer.dart';
import 'package:horelia_negocios/features/identity/data/services/reduced_image.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../identity_fixtures.dart';

class _FakeStorage implements CatalogMediaStorage {
  final List<String> uploaded = [];
  final List<String> removed = [];
  Object? failOn;

  @override
  Future<void> upload(String path, Uint8List bytes) async {
    if (failOn != null && path.endsWith(failOn! as String)) {
      throw const StorageException('down', statusCode: '500');
    }
    uploaded.add(path);
  }

  @override
  Future<void> remove(List<String> paths) async {
    if (failOn == 'remove') throw const StorageException('down');
    removed.addAll(paths);
  }
}

void main() {
  late _FakeStorage storage;
  late List<int> sides;

  /// A reducer that reports a 4000 × 3000 photo fitted to each side.
  Future<ReducedImage> fakeReduce(
    Uint8List source, {
    required int maxSide,
    required double quality,
  }) async {
    sides.add(maxSide);
    expect(quality, PhotoRules.quality);
    final size = fitInside(4000, 3000, maxSide);
    return (
      bytes: Uint8List(maxSide ~/ 100),
      width: size.width,
      height: size.height,
    );
  }

  CatalogPhotoUploader uploader({PhotoReducer? reduce, PickedPhoto? picked}) =>
      CatalogPhotoUploader(
        choose: () async => picked,
        reduce: reduce ?? fakeReduce,
        storage: storage,
        newId: () => 'a1e0c000-0000-4000-8000-0000000000aa',
      );

  setUp(() {
    storage = _FakeStorage();
    sides = [];
  });

  test('fits inside without enlarging', () {
    expect(fitInside(4000, 3000, 2048), (width: 2048, height: 1536));
    expect(fitInside(3000, 4000, 800), (width: 600, height: 800));
    expect(fitInside(500, 300, 800), (width: 500, height: 300));
    expect(fitInside(8000, 1, 800), (width: 800, height: 1));
  });

  test('random file names are UUIDs of version 4', () {
    final id = randomFileId(Random(1));
    expect(
      RegExp(
        '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-'
        r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(id),
      isTrue,
    );
    expect(randomFileId(), isNot(randomFileId()));
  });

  test('the type comes from the browser, else from the extension', () {
    PickedPhoto named(String name, [String? type]) =>
        PickedPhoto(name: name, bytes: Uint8List(1), mimeType: type);
    expect(CatalogPhotoUploader.typeOf(named('a.JPEG')), 'image/jpeg');
    expect(CatalogPhotoUploader.typeOf(named('a.jpg')), 'image/jpeg');
    expect(CatalogPhotoUploader.typeOf(named('a.png')), 'image/png');
    expect(CatalogPhotoUploader.typeOf(named('a.webp')), 'image/webp');
    expect(CatalogPhotoUploader.typeOf(named('a.heic')), isNull);
    expect(CatalogPhotoUploader.typeOf(named('a', 'IMAGE/PNG')), 'image/png');
  });

  test('both versions: 2048 from the file, 800 from the large one', () async {
    final prepared = await uploader().prepare(pickedPhoto);
    expect(sides, [2048, 800]);
    expect(prepared.width, 2048);
    expect(prepared.height, 1536);
    expect(prepared.large, hasLength(20));
    expect(prepared.small, hasLength(8));
    expect(prepared.sourceBytes, 3);
  });

  test('over 15 MB or out of the formats: refused before reducing', () async {
    final big = PickedPhoto(
      name: 'big.jpg',
      bytes: Uint8List(PhotoRules.maxSourceBytes + 1),
      mimeType: 'image/jpeg',
    );
    await expectLater(
      uploader().prepare(big),
      throwsA(
        isA<PhotoRefused>().having((r) => r.code, 'code', PhotoCodes.tooLarge),
      ),
    );
    final heic = PickedPhoto(name: 'a.heic', bytes: Uint8List(1));
    await expectLater(
      uploader().prepare(heic),
      throwsA(
        isA<PhotoRefused>().having(
          (r) => r.code,
          'code',
          PhotoCodes.formatNotAccepted,
        ),
      ),
    );
    expect(sides, isEmpty);
  });

  test('a file the browser cannot open is a format not accepted', () async {
    final files = CatalogPhotoFilesRepository(
      uploader(
        reduce: (_, {required maxSide, required quality}) async =>
            throw const UnsupportedPhotoException(),
      ),
    );
    expect(
      (await files.prepare(pickedPhoto)).failureOrNull,
      const ConflictFailure(code: PhotoCodes.formatNotAccepted),
    );
  });

  test('off the web the reducer cannot reduce', () async {
    await expectLater(
      reducePhoto(Uint8List(1), maxSide: 800, quality: 0.82),
      throwsA(isA<UnsupportedPhotoException>()),
    );
  });

  test('an unexpected error while reducing', () async {
    final files = CatalogPhotoFilesRepository(
      uploader(
        reduce: (_, {required maxSide, required quality}) async =>
            throw StateError('x'),
      ),
    );
    expect(
      (await files.prepare(pickedPhoto)).failureOrNull,
      isA<UnexpectedFailure>(),
    );
  });

  test('sends both files with the names of spec 004', () async {
    final files = CatalogPhotoFilesRepository(uploader());
    final sent = await files.upload(
      'e',
      const PhotoTarget(kind: PhotoKind.portfolio, staffMemberId: 'st'),
      preparedPhoto,
    );
    expect(storage.uploaded, [
      'e/staff/st/a1e0c000-0000-4000-8000-0000000000aa.jpg',
      'e/staff/st/a1e0c000-0000-4000-8000-0000000000aa.sm.jpg',
    ]);
    expect(sent.valueOrNull?.byteSize, 2);
    expect(sent.valueOrNull?.width, 2048);
  });

  test('the small file failing removes the large one', () async {
    storage.failOn = '.sm.jpg';
    final files = CatalogPhotoFilesRepository(uploader());
    final sent = await files.upload(
      'e',
      const PhotoTarget(kind: PhotoKind.gallery),
      preparedPhoto,
    );
    expect(sent.failureOrNull, isA<ServerFailure>());
    expect(storage.removed, [
      'e/gallery/a1e0c000-0000-4000-8000-0000000000aa.jpg',
    ]);
  });

  test('even when removing fails, the failure of the send comes', () async {
    storage.failOn = '.sm.jpg';
    final failing = _FailingRemove(storage);
    final files = CatalogPhotoFilesRepository(
      CatalogPhotoUploader(
        choose: () async => null,
        reduce: fakeReduce,
        storage: failing,
        newId: () => 'id',
      ),
    );
    expect(
      (await files.upload(
        'e',
        const PhotoTarget(kind: PhotoKind.gallery),
        preparedPhoto,
      )).failureOrNull,
      isA<ServerFailure>(),
    );
  });

  test('pick: the file chosen, or nothing when she cancels', () async {
    expect(
      (await CatalogPhotoFilesRepository(uploader()).pick()).valueOrNull,
      isNull,
    );
    expect(
      (await CatalogPhotoFilesRepository(
        uploader(picked: pickedPhoto),
      ).pick()).valueOrNull?.name,
      'sala.jpg',
    );
  });

  test('remove goes to the Storage', () async {
    final files = CatalogPhotoFilesRepository(uploader());
    expect((await files.remove(['a', 'b'])).isSuccess, isTrue);
    expect(storage.removed, ['a', 'b']);
  });
}

class _FailingRemove implements CatalogMediaStorage {
  _FailingRemove(this._inner);

  final _FakeStorage _inner;

  @override
  Future<void> upload(String path, Uint8List bytes) =>
      _inner.upload(path, bytes);

  @override
  Future<void> remove(List<String> paths) async =>
      throw const StorageException('down');
}
