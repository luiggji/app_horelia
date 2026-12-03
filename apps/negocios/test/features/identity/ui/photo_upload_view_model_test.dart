import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/domain/use_cases/upload_catalog_photo.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photo_upload_state.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photo_upload_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../identity_fixtures.dart';

class _MockFiles extends Mock implements CatalogPhotoFiles;

class _MockUpload extends Mock implements UploadCatalogPhoto;

void main() {
  late _MockFiles files;
  late _MockUpload upload;
  late RecordingAnalytics analytics;
  const target = PhotoTarget(kind: PhotoKind.gallery);

  setUpAll(() {
    registerFallbackValue(pickedPhoto);
    registerFallbackValue(preparedPhoto);
    registerFallbackValue(target);
    registerFallbackValue(const PhotoDetails());
  });

  setUp(() {
    files = _MockFiles();
    upload = _MockUpload();
    analytics = RecordingAnalytics();
  });

  PhotoUploadViewModel build() => PhotoUploadViewModel(
    files,
    upload,
    analytics,
    establishmentId: 'e',
    target: target,
  );

  void picks() {
    when(files.pick).thenAnswer((_) async => Success(pickedPhoto));
    when(() => files.prepare(pickedPhoto))
        .thenAnswer((_) async => Success(preparedPhoto));
  }

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'chosen: prepared, then ready to describe',
    setUp: picks,
    build: build,
    act: (vm) => vm.choose(),
    expect: () => [
      const PhotoUploadState.preparing(),
      PhotoUploadState.ready(preparedPhoto, const PhotoDetails()),
    ],
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'cancelled: nothing changes',
    setUp: () => when(files.pick).thenAnswer((_) async => const Success(null)),
    build: build,
    act: (vm) => vm.choose(),
    expect: () => <PhotoUploadState>[],
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'too large: says why and lets her choose another',
    setUp: () {
      when(files.pick).thenAnswer((_) async => Success(pickedPhoto));
      when(() => files.prepare(pickedPhoto)).thenAnswer(
        (_) async => const Failure(ConflictFailure(code: PhotoCodes.tooLarge)),
      );
    },
    build: build,
    act: (vm) => vm.choose(),
    expect: () => [
      const PhotoUploadState.preparing(),
      const PhotoUploadState.choosing(
        failure: ConflictFailure(code: PhotoCodes.tooLarge),
      ),
    ],
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'the chooser failing keeps the photo chosen before, and what she typed',
    setUp: () =>
        when(files.pick)
            .thenAnswer((_) async => const Failure(UnexpectedFailure())),
    build: build,
    seed: () => PhotoUploadState.ready(
      preparedPhoto,
      const PhotoDetails(description: 'D'),
    ),
    act: (vm) => vm.choose(),
    expect: () => [
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(description: 'D'),
        failure: const UnexpectedFailure(),
      ),
    ],
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'another file keeps what she typed',
    setUp: picks,
    build: build,
    seed: () => PhotoUploadState.ready(
      preparedPhoto,
      const PhotoDetails(description: 'D'),
    ),
    act: (vm) => vm.choose(),
    skip: 1,
    expect: () => [
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(description: 'D'),
      ),
    ],
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'describing; without the declaration "Publicar" does nothing',
    build: build,
    seed: () => PhotoUploadState.ready(preparedPhoto, const PhotoDetails()),
    act: (vm) async {
      vm
        ..setDescription('Sala')
        ..setTitle('T')
        ..setTag('Antes')
        ..setService('s');
      await vm.publish();
    },
    expect: () => [
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(description: 'Sala'),
      ),
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(description: 'Sala', title: 'T'),
      ),
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(description: 'Sala', title: 'T', tag: 'Antes'),
      ),
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(
          description: 'Sala',
          title: 'T',
          tag: 'Antes',
          serviceId: 's',
        ),
      ),
    ],
    verify: (_) => verifyZeroInteractions(upload),
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'declared and published once, with the event of the kind',
    setUp: () =>
        when(() => upload('e', target, preparedPhoto, any()))
            .thenAnswer((_) async => const Success(AddedPhoto(id: 'p'))),
    build: build,
    seed: () => PhotoUploadState.ready(preparedPhoto, const PhotoDetails()),
    act: (vm) async {
      vm.setAuthorized(authorized: true);
      final first = vm.publish();
      expect(vm.busy, isTrue);
      await vm.publish();
      await vm.choose();
      await first;
    },
    expect: () => [
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(authorized: true),
      ),
      PhotoUploadState.sending(
        preparedPhoto,
        const PhotoDetails(authorized: true),
      ),
      const PhotoUploadState.sent(AddedPhoto(id: 'p')),
    ],
    verify: (_) {
      verify(() => upload('e', target, preparedPhoto, any())).called(1);
      expect(analytics.described, ['photo_added {kind: gallery}']);
    },
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'a failure keeps the photo chosen for "Tentar de novo"',
    setUp: () =>
        when(() => upload('e', target, preparedPhoto, any()))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    seed: () => PhotoUploadState.ready(
      preparedPhoto,
      const PhotoDetails(authorized: true),
    ),
    act: (vm) => vm.publish(),
    skip: 1,
    expect: () => [
      PhotoUploadState.ready(
        preparedPhoto,
        const PhotoDetails(authorized: true),
        failure: const NetworkFailure(),
      ),
    ],
    verify: (_) => expect(analytics.events, isEmpty),
  );

  blocTest<PhotoUploadViewModel, PhotoUploadState>(
    'editing outside of "ready" does nothing',
    build: build,
    act: (vm) => vm.setDescription('x'),
    expect: () => <PhotoUploadState>[],
  );
}
