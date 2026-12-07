import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/domain/use_cases/upload_catalog_photo.dart';
import 'package:mocktail/mocktail.dart';

import '../identity_fixtures.dart';

class _MockFiles extends Mock implements CatalogPhotoFiles;

class _MockPhotos extends Mock implements CatalogPhotosRepository;

void main() {
  group('kinds and keys', () {
    test('each kind, comfort and payment by its key', () {
      for (final kind in PhotoKind.values) {
        expect(PhotoKind.byKey(kind.key), kind);
      }
      expect(PhotoKind.byKey('x'), isNull);
      expect(PhotoKind.logo.single, isTrue);
      expect(PhotoKind.gallery.single, isFalse);
      expect(PhotoKind.portfolio.single, isFalse);
      expect(Amenity.byKey('kids_area'), Amenity.kidsArea);
      expect(Amenity.byKey('x'), isNull);
      expect(PaymentMethod.byKey('cash'), PaymentMethod.cash);
      expect(PaymentMethod.byKey(null), isNull);
    });

    test('the folder of each kind in catalog-media', () {
      expect(const PhotoTarget(kind: PhotoKind.logo).area, 'brand');
      expect(const PhotoTarget(kind: PhotoKind.cover).area, 'brand');
      expect(const PhotoTarget(kind: PhotoKind.gallery).area, 'gallery');
      expect(
        const PhotoTarget(kind: PhotoKind.service, serviceId: 's').area,
        'services',
      );
      expect(
        const PhotoTarget(kind: PhotoKind.portfolio, staffMemberId: 'st').area,
        'staff/st',
      );
      expect(const PhotoTarget(kind: PhotoKind.staff).area, 'staff/');
    });
  });

  group('IdentityDraft', () {
    test('the counter of the phrase of 80', () {
      expect(const IdentityDraft().taglineLeft, 80);
      expect(IdentityDraft(tagline: 'a' * 80).taglineLeft, 0);
      expect(IdentityDraft(tagline: 'a' * 81).taglineLeft, -1);
      expect(IdentityDraft(tagline: ' ${'a' * 80} ').taglineLeft, 0);
    });

    test('the fields over their limit', () {
      expect(const IdentityDraft().tooLong, isEmpty);
      expect(
        IdentityDraft(
          tagline: 'a' * 81,
          initials: 'ABCD',
          description: 'a' * 301,
          instagramHandle: '@${'a' * 31}',
        ).tooLong,
        IdentityField.values.toSet()..remove(IdentityField.color),
      );
      expect(IdentityDraft(instagramHandle: '@${'a' * 30}').tooLong, isEmpty);
    });
  });

  group('SalonIdentity and photos', () {
    test('the initials shown, hers or the suggested ones', () {
      expect(identity().shownInitials, 'SL');
      expect(
        identity().copyWith(saved: const IdentityDraft()).shownInitials,
        'SL',
      );
      expect(
        identity()
            .copyWith(saved: const IdentityDraft(), suggestedInitials: null)
            .shownInitials,
        '',
      );
    });

    test('a photo taken down is not live', () {
      expect(photo('a').live, isTrue);
      expect(photo('a', takenDown: 'x').live, isFalse);
    });

    test('the photos find their services and professionals', () {
      final photos = salonPhotos();
      expect(photos.staffById('st1')?.name, 'Ana');
      expect(photos.staffById('x'), isNull);
      expect(photos.serviceName('s2'), 'Corte');
      expect(photos.serviceName(null), isNull);
      expect(photos.galleryLeft, 10);
      expect(salonPhotos(gallery: 12).galleryLeft, 0);
    });

    test('a picked photo knows its size', () {
      expect(pickedPhoto.byteSize, 3);
    });
  });

  group('UploadCatalogPhoto', () {
    late _MockFiles files;
    late _MockPhotos photos;
    late UploadCatalogPhoto upload;
    const target = PhotoTarget(kind: PhotoKind.gallery);
    const details = PhotoDetails(description: 'Sala', authorized: true);

    setUpAll(() {
      registerFallbackValue(target);
      registerFallbackValue(preparedPhoto);
      registerFallbackValue(uploadedPhoto);
      registerFallbackValue(details);
    });

    setUp(() {
      files = _MockFiles();
      photos = _MockPhotos();
      upload = UploadCatalogPhoto(files, photos);
      when(() => files.remove(any()))
          .thenAnswer((_) async => const Success(null));
    });

    test('without the declaration nothing is sent', () async {
      final result = await upload(
        'e',
        target,
        preparedPhoto,
        const PhotoDetails(),
      );
      expect(
        result.failureOrNull,
        const ConflictFailure(code: ConflictCodes.photoAuthorizationRequired),
      );
      verifyZeroInteractions(files);
      verifyZeroInteractions(photos);
    });

    test('a failure of the Storage stops before the record', () async {
      when(() => files.upload('e', target, preparedPhoto))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      final result = await upload('e', target, preparedPhoto, details);
      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyZeroInteractions(photos);
    });

    test('a refused record removes the files just sent', () async {
      when(() => files.upload('e', target, preparedPhoto))
          .thenAnswer((_) async => const Success(uploadedPhoto));
      when(() => photos.add('e', target, uploadedPhoto, details)).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(
            code: ConflictCodes.photoLimitReached,
            detail: 'gallery',
          ),
        ),
      );
      final result = await upload('e', target, preparedPhoto, details);
      expect((result.failureOrNull! as ConflictFailure).detail, 'gallery');
      verify(() => files.remove(['e/gallery/u.jpg', 'e/gallery/u.sm.jpg']))
          .called(1);
    });

    test('saved: the files of the photo replaced leave', () async {
      when(() => files.upload('e', target, preparedPhoto))
          .thenAnswer((_) async => const Success(uploadedPhoto));
      when(() => photos.add('e', target, uploadedPhoto, details)).thenAnswer(
        (_) async => const Success(
          AddedPhoto(id: 'p', replacedPaths: ['old.jpg', 'old.sm.jpg']),
        ),
      );
      final result = await upload('e', target, preparedPhoto, details);
      expect(result.valueOrNull?.id, 'p');
      verify(() => files.remove(['old.jpg', 'old.sm.jpg'])).called(1);
    });

    test('saved without a photo replaced: nothing to remove', () async {
      when(() => files.upload('e', target, preparedPhoto))
          .thenAnswer((_) async => const Success(uploadedPhoto));
      when(() => photos.add('e', target, uploadedPhoto, details))
          .thenAnswer((_) async => const Success(AddedPhoto(id: 'p')));
      await upload('e', target, preparedPhoto, details);
      verifyNever(() => files.remove(any()));
    });
  });
}
