import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_state.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../identity_fixtures.dart';

class _MockPhotos extends Mock implements CatalogPhotosRepository;

class _MockFiles extends Mock implements CatalogPhotoFiles;

void main() {
  late _MockPhotos photos;
  late _MockFiles files;

  setUpAll(() {
    registerFallbackValue(PhotoKind.gallery);
    registerFallbackValue(const PhotoDetails());
  });

  setUp(() {
    photos = _MockPhotos();
    files = _MockFiles();
    when(() => photos.load('e'))
        .thenAnswer((_) async => Success(salonPhotos()));
    when(() => photos.portfolio('e', any()))
        .thenAnswer((_) async => Success([photo('p1'), photo('p2')]));
    when(() => files.remove(any()))
        .thenAnswer((_) async => const Success(null));
  });

  PhotosViewModel build({
    PhotoSection section = PhotoSection.gallery,
    String? staff,
    String? service,
  }) => PhotosViewModel(
    photos,
    files,
    establishmentId: 'e',
    section: section,
    staffMemberId: staff,
    serviceId: service,
  );

  final view = PhotosView(photos: salonPhotos(), staffMemberId: 'st1');

  group('open', () {
    blocTest<PhotosViewModel, PhotosState>(
      'the gallery, with the first professional chosen',
      build: build,
      act: (vm) => vm.open(),
      expect: () => [const PhotosState.loading(), PhotosState.success(view)],
      verify: (vm) {
        expect(vm.view?.canEditSalon, isTrue);
        expect(vm.view?.canEditStaff, isTrue);
        expect(vm.view?.staff?.name, 'Ana');
        expect(vm.busy, isFalse);
      },
    );

    blocTest<PhotosViewModel, PhotosState>(
      'by the address, the portfolio of a professional, read at once',
      build: () => build(section: PhotoSection.portfolio, staff: 'st2'),
      act: (vm) => vm.open(),
      verify: (vm) {
        expect(vm.view?.section, PhotoSection.portfolio);
        expect(vm.view?.staffMemberId, 'st2');
        expect(vm.view?.canEditStaff, isFalse);
        expect(vm.view?.portfolio, hasLength(2));
      },
    );

    blocTest<PhotosViewModel, PhotosState>(
      'a professional of another salon by the address is not found',
      build: () => build(section: PhotoSection.portfolio, staff: 'x'),
      act: (vm) => vm.open(),
      skip: 1,
      expect: () => [const PhotosState.failure(NotFoundFailure())],
    );

    blocTest<PhotosViewModel, PhotosState>(
      'by the address of a service (NGW-08), the photos of the services',
      build: () => build(section: PhotoSection.services, service: 's2'),
      act: (vm) => vm.open(),
      verify: (vm) => expect(vm.view?.section, PhotoSection.services),
    );

    blocTest<PhotosViewModel, PhotosState>(
      'a service of another salon by the address is not found',
      build: () => build(section: PhotoSection.services, service: 'x'),
      act: (vm) => vm.open(),
      skip: 1,
      expect: () => [const PhotosState.failure(NotFoundFailure())],
    );

    group('a professional (T077)', () {
      setUp(
        () =>
            when(() => photos.load('e'))
                .thenAnswer((_) async => Success(salonPhotos(canEdit: false))),
      );

      blocTest<PhotosViewModel, PhotosState>(
        'opens on her own portfolio, never the gallery nor the services',
        build: build,
        act: (vm) async {
          await vm.open();
          await vm.selectSection(PhotoSection.gallery);
          await vm.selectSection(PhotoSection.services);
        },
        verify: (vm) {
          expect(vm.view?.photos.onlyHers, isTrue);
          expect(vm.view?.section, PhotoSection.portfolio);
          expect(vm.view?.staffMemberId, 'st1');
          expect(vm.view?.photos.shownTeam.map((s) => s.staffMemberId), [
            'st1',
          ]);
        },
      );

      blocTest<PhotosViewModel, PhotosState>(
        'a colleague by the address is not found',
        build: () => build(section: PhotoSection.portfolio, staff: 'st2'),
        act: (vm) => vm.open(),
        skip: 1,
        expect: () => [const PhotosState.failure(NotFoundFailure())],
      );
    });

    blocTest<PhotosViewModel, PhotosState>(
      'the management changes nothing and consults everything',
      setUp: () => when(() => photos.load('e')).thenAnswer(
        (_) async => Success(
          salonPhotos(canEdit: false).copyWith(
            team: const [
              StaffPhotoSlot(staffMemberId: 'st1', name: 'Ana'),
              StaffPhotoSlot(staffMemberId: 'st2', name: 'Bia'),
            ],
          ),
        ),
      ),
      build: build,
      act: (vm) async {
        await vm.open();
        await vm.selectSection(PhotoSection.services);
      },
      verify: (vm) {
        expect(vm.view?.photos.onlyHers, isFalse);
        expect(vm.view?.section, PhotoSection.services);
        expect(vm.view?.photos.shownTeam, hasLength(2));
      },
    );

    blocTest<PhotosViewModel, PhotosState>(
      'offline; retry reads again',
      setUp: () =>
          when(() => photos.load('e'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (vm) => vm.retry(),
      expect: () => [
        const PhotosState.loading(),
        const PhotosState.failure(NetworkFailure()),
      ],
      verify: (vm) => expect(vm.view, isNull),
    );

    blocTest<PhotosViewModel, PhotosState>(
      'a salon without team has nobody chosen',
      setUp: () => when(() => photos.load('e')).thenAnswer(
        (_) async => Success(salonPhotos().copyWith(team: const [])),
      ),
      build: () => build(section: PhotoSection.portfolio),
      act: (vm) => vm.open(),
      verify: (vm) {
        expect(vm.view?.staffMemberId, isNull);
        expect(vm.view?.staff, isNull);
        expect(vm.view?.canEditStaff, isFalse);
      },
    );
  });

  group('choosing', () {
    blocTest<PhotosViewModel, PhotosState>(
      'the services, then the portfolio read for the professional',
      build: build,
      seed: () => PhotosState.success(view),
      act: (vm) async {
        await vm.selectSection(PhotoSection.services);
        await vm.selectSection(PhotoSection.portfolio);
      },
      expect: () => [
        PhotosState.success(view.copyWith(section: PhotoSection.services)),
        PhotosState.success(view.copyWith(section: PhotoSection.portfolio)),
        PhotosState.success(
          view.copyWith(
            section: PhotoSection.portfolio,
            portfolioLoading: true,
          ),
        ),
        PhotosState.success(
          view.copyWith(
            section: PhotoSection.portfolio,
            portfolio: [photo('p1'), photo('p2')],
          ),
        ),
      ],
    );

    blocTest<PhotosViewModel, PhotosState>(
      'another professional: her portfolio; a failure says why',
      setUp: () =>
          when(() => photos.portfolio('e', 'st2'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () =>
          PhotosState.success(view.copyWith(section: PhotoSection.portfolio)),
      act: (vm) => vm.selectStaff('st2'),
      skip: 1,
      expect: () => [
        PhotosState.success(
          view.copyWith(
            section: PhotoSection.portfolio,
            staffMemberId: 'st2',
            portfolioFailure: const NetworkFailure(),
          ),
        ),
      ],
    );

    blocTest<PhotosViewModel, PhotosState>(
      'the answer of a professional chosen before does not count',
      setUp: () {
        final slow = Completer<Result<List<CatalogPhoto>>>();
        when(() => photos.portfolio('e', 'st1')).thenAnswer((_) => slow.future);
        when(() => photos.portfolio('e', 'st2'))
            .thenAnswer((_) async => Success([photo('b1')]));
        addTearDown(() => slow.complete(Success([photo('a1')])));
      },
      build: build,
      seed: () => PhotosState.success(view.copyWith(staffMemberId: null)),
      act: (vm) async {
        unawaited(vm.selectStaff('st1'));
        await vm.selectStaff('st2');
      },
      verify: (vm) => expect(vm.view?.portfolio.single.id, 'b1'),
    );

    blocTest<PhotosViewModel, PhotosState>(
      'the same professional, already read, is not read again',
      build: build,
      seed: () => PhotosState.success(view.copyWith(portfolio: [photo('p')])),
      act: (vm) => vm.selectStaff('st1'),
      expect: () => <PhotosState>[],
    );

    blocTest<PhotosViewModel, PhotosState>(
      'nothing is chosen while an action is sent',
      build: build,
      seed: () => PhotosState.success(view, busy: true),
      act: (vm) async {
        await vm.selectSection(PhotoSection.services);
        await vm.selectStaff('st2');
        await vm.delete(photo('g1'));
      },
      expect: () => <PhotosState>[],
    );
  });

  group('actions', () {
    blocTest<PhotosViewModel, PhotosState>(
      'deleting locks, removes the files and reads again',
      setUp: () =>
          when(() => photos.delete('g1'))
              .thenAnswer((_) async => const Success(['a.jpg', 'a.sm.jpg'])),
      build: build,
      seed: () => PhotosState.success(view),
      act: (vm) => vm.delete(photo('g1')),
      expect: () => [
        PhotosState.success(view, busy: true),
        PhotosState.success(view, notice: PhotosNotice.deleted),
      ],
      verify: (_) =>
          verify(() => files.remove(['a.jpg', 'a.sm.jpg'])).called(1),
    );

    blocTest<PhotosViewModel, PhotosState>(
      'a photo taken down is not deleted: the refusal is told',
      setUp: () => when(() => photos.delete('g2')).thenAnswer(
        (_) async => const Failure(ConflictFailure(code: 'taken_down')),
      ),
      build: build,
      seed: () => PhotosState.success(view),
      act: (vm) => vm.delete(photo('g2')),
      skip: 1,
      expect: () => [
        PhotosState.success(
          view,
          failure: const ConflictFailure(code: 'taken_down'),
        ),
      ],
      verify: (_) => verifyNever(() => files.remove(any())),
    );

    blocTest<PhotosViewModel, PhotosState>(
      'describing a photo',
      setUp: () =>
          when(() => photos.update('g1', PhotoKind.gallery, any()))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => PhotosState.success(view),
      act: (vm) => vm.saveDetails(
        photo('g1'),
        PhotoKind.gallery,
        const PhotoDetails(description: 'Nova'),
      ),
      skip: 1,
      expect: () => [PhotosState.success(view, notice: PhotosNotice.saved)],
    );

    blocTest<PhotosViewModel, PhotosState>(
      'moving in the gallery sends the new order',
      setUp: () =>
          when(() => photos.reorder('e', PhotoKind.gallery, ['g2', 'g1']))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => PhotosState.success(view),
      act: (vm) async {
        await vm.move(photo('g1'), 1);
        // Out of the list: nothing.
        await vm.move(photo('g1'), 5);
        await vm.move(photo('zz'), 1);
      },
      verify: (vm) {
        verify(() => photos.reorder('e', PhotoKind.gallery, ['g2', 'g1']))
            .called(1);
        expect((vm.state as PhotosSuccess).notice, PhotosNotice.moved);
      },
    );

    blocTest<PhotosViewModel, PhotosState>(
      'moving in the portfolio sends hers, then reads it again',
      setUp: () => when(
        () => photos.reorder('e', PhotoKind.portfolio, [
          'p2',
          'p1',
        ], staffMemberId: 'st1'),
      ).thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => PhotosState.success(
        view.copyWith(
          section: PhotoSection.portfolio,
          portfolio: [photo('p1'), photo('p2')],
        ),
      ),
      act: (vm) => vm.move(photo('p2'), -1),
      verify: (_) {
        verify(
          () => photos.reorder('e', PhotoKind.portfolio, [
            'p2',
            'p1',
          ], staffMemberId: 'st1'),
        ).called(1);
        verify(() => photos.portfolio('e', 'st1')).called(1);
      },
    );

    blocTest<PhotosViewModel, PhotosState>(
      'published: reads everything again; offline says why',
      setUp: () =>
          when(() => photos.load('e'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => PhotosState.success(view),
      act: (vm) => vm.published(),
      expect: () => [
        PhotosState.success(view, failure: const NetworkFailure()),
      ],
    );

    blocTest<PhotosViewModel, PhotosState>(
      'actions before it opens do nothing',
      build: build,
      act: (vm) async {
        await vm.move(photo('g1'), 1);
        await vm.published();
        await vm.selectSection(PhotoSection.services);
      },
      expect: () => <PhotosState>[],
    );
  });
}
