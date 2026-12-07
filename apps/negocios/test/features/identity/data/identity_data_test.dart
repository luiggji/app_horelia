import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/identity/data/mappers/identity_mapper.dart';
import 'package:horelia_negocios/features/identity/data/models/identity_dto.dart';
import 'package:horelia_negocios/features/identity/data/repositories/supabase_catalog_photos_repository.dart';
import 'package:horelia_negocios/features/identity/data/repositories/supabase_salon_identity_repository.dart';
import 'package:horelia_negocios/features/identity/data/services/demo_salon_identity_service.dart';
import 'package:horelia_negocios/features/identity/data/services/salon_identity_service.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../identity_fixtures.dart';

class _MockService extends Mock implements SalonIdentityService;

const _mapper = IdentityMapper(_url);

String? _url(String path) => 'https://media/$path';

UploadedPhoto _files(String establishmentId, String area) => UploadedPhoto(
  path: '$establishmentId/$area/a1e0c000-0000-4000-8000-0000000000aa.jpg',
  smallPath:
      '$establishmentId/$area/a1e0c000-0000-4000-8000-0000000000aa.sm.jpg',
  width: 10,
  height: 10,
  byteSize: 10,
);

void main() {
  group('IdentityMapper', () {
    test('reads the answer of the contract', () {
      final salon = _mapper.identity(
        SalonIdentityDto.fromJson(salonIdentityAnswer),
      );
      expect(salon.canEdit, isTrue);
      expect(salon.name, 'Studio Lírio');
      expect(salon.saved.accentColor, '#B63B64');
      expect(salon.saved.tagline, 'Seu momento, sua cor');
      expect(salon.saved.amenities, {Amenity.wifi});
      expect(salon.saved.paymentMethods, {
        PaymentMethod.pix,
        PaymentMethod.cash,
      });
      expect(salon.saved.description, '');
      expect(salon.logo?.smallPath, 'e/brand/l1.sm.jpg');
      expect(salon.logo?.url, 'https://media/e/brand/l1.jpg');
      expect(salon.cover, isNull);
      expect(salon.gallery, hasLength(2));
      expect(salon.gallery.first.description, 'Bancada');
      expect(salon.gallery.last.smallPath, 'e/gallery/g2.sm.jpg');
      expect(salon.gallery.last.takenDown?.reason, 'rosto');
      expect(salon.gallery.last.takenDown?.at, DateTime.utc(2026, 11, 30, 15));
      expect(salon.limits.gallery, 12);
    });

    test('an odd answer reads as an empty identity', () {
      final salon = _mapper.identity(SalonIdentityDto.fromJson('x'));
      expect(salon.canEdit, isFalse);
      expect(salon.name, '');
      expect(salon.gallery, isEmpty);
      expect(salon.limits.portfolio, 30);
    });

    test('the columns sent: blank as null, the lists in their order', () {
      expect(
        IdentityMapper.draft(
          const IdentityDraft(
            accentColor: '#5E7A64',
            tagline: '  Frase ',
            initials: 'bf',
            instagramHandle: '@studio',
            amenities: {Amenity.coffee, Amenity.wifi},
            paymentMethods: {PaymentMethod.cash, PaymentMethod.pix},
          ),
        ),
        {
          'accent_color': '#5E7A64',
          'tagline': 'Frase',
          'initials': 'BF',
          'description': null,
          'instagram_handle': 'studio',
          'amenities': ['wifi', 'coffee'],
          'payment_methods': ['pix', 'cash'],
        },
      );
    });

    test('the suggested tone, in upper case', () {
      expect(
        IdentityMapper.suggestion(
          ColorSuggestionDto.fromJson({
            'valid': false,
            'chosen': '#e8a0b4',
            'suggested': '#8f636f',
          }),
          '#E8A0B4',
        ),
        const ColorSuggestion(
          chosen: '#E8A0B4',
          valid: false,
          suggested: '#8F636F',
        ),
      );
      expect(
        IdentityMapper.suggestion(
          ColorSuggestionDto.fromJson(null),
          '#000000',
        ).chosen,
        '#000000',
      );
    });

    test('add_photo: the portfolio takes title, label and its service', () {
      const target = PhotoTarget(
        kind: PhotoKind.portfolio,
        staffMemberId: 'st',
      );
      expect(
        IdentityMapper.newPhoto(
          target,
          uploadedPhoto,
          const PhotoDetails(
            description: ' Mechas ',
            title: 'Morena',
            serviceId: 's',
            authorized: true,
          ),
        ),
        {
          'kind': 'portfolio',
          'path': 'e/gallery/u.jpg',
          'width': 2048,
          'height': 1536,
          'byte_size': 2,
          'description': 'Mechas',
          'service_id': 's',
          'staff_member_id': 'st',
          'title': 'Morena',
          'tag': null,
          'authorization': {'statement_version': PhotoRules.statementVersion},
        },
      );
      final service = IdentityMapper.newPhoto(
        const PhotoTarget(kind: PhotoKind.service, serviceId: 's1'),
        uploadedPhoto,
        const PhotoDetails(),
      );
      expect(service['service_id'], 's1');
      expect(service.containsKey('title'), isFalse);
      expect(service.containsKey('authorization'), isFalse);
    });

    test('update_photo: the portfolio fields only in the portfolio', () {
      const details = PhotoDetails(
        description: 'D',
        title: 'T',
        serviceId: 's',
      );
      expect(IdentityMapper.photoFields(details, portfolio: false), {
        'description': 'D',
      });
      expect(IdentityMapper.photoFields(details, portfolio: true), {
        'description': 'D',
        'title': 'T',
        'tag': null,
        'service_id': 's',
      });
    });

    test('the photos of the services and of the team', () {
      final photos = _mapper.salonPhotos(
        identity: SalonIdentityDto.fromJson(salonIdentityAnswer),
        services: ServicePhotoDto.listFromJson({
          'categories': [
            {
              'services': [
                {
                  'id': 's1',
                  'name': 'Escova',
                  'photo': {'id': 'p', 'path': 'e/services/p.jpg'},
                },
                {'id': 's2', 'name': 'Excluído', 'status': 'deleted'},
                {'name': 'sem id'},
              ],
            },
          ],
        }),
        team: StaffPhotoDto.listFromJson({
          'staff': [
            {
              'id': 'st1',
              'display_name': 'Ana',
              'portfolio_count': 3,
              'service_ids': ['s1'],
              'can_edit_profile': true,
            },
            {'display_name': 'sem id'},
          ],
        }),
      );
      expect(photos.services.single.photo?.smallPath, 'e/services/p.sm.jpg');
      expect(photos.team.single.portfolioCount, 3);
      expect(photos.team.single.canEdit, isTrue);
      expect(photos.gallery, hasLength(2));
    });

    test('one professional asked comes with her portfolio', () {
      final [staff] = StaffPhotoDto.listFromJson({
        'staff': {
          'id': 'st1',
          'portfolio': [
            {'id': 'p1', 'path': 'x.jpg', 'title': 'T'},
          ],
        },
      });
      expect(staff.portfolio.single.title, 'T');
    });

    test('add_photo answers a row, or a table of one row', () {
      expect(
        AddedPhotoDto.fromJson([
          {
            'photo_id': 'p',
            'replaced_paths': ['a'],
          },
        ]),
        const AddedPhotoDto(photoId: 'p', replacedPaths: ['a']),
      );
      expect(AddedPhotoDto.fromJson({'photo_id': 'p'}).photoId, 'p');
      expect(AddedPhotoDto.fromJson(<Object?>[]).photoId, isNull);
    });
  });

  group('SupabaseSalonIdentityRepository', () {
    late _MockService service;
    late SupabaseSalonIdentityRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseSalonIdentityRepository(service, _mapper);
    });

    test('loads, and not hers is not found', () async {
      when(() => service.getSalonIdentity('e'))
          .thenAnswer((_) async => salonIdentityAnswer);
      expect((await repository.load('e')).valueOrNull?.name, 'Studio Lírio');
      when(() => service.getSalonIdentity('x')).thenThrow(
        const PostgrestException(message: 'not_found', code: 'P0002'),
      );
      expect(
        (await repository.load('x')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('saves; no row changed is not hers to change', () async {
      when(() => service.updateEstablishment('e', any())).thenAnswer(
        (_) async => [
          {'id': 'e'},
        ],
      );
      expect(
        (await repository.save('e', const IdentityDraft())).isSuccess,
        true,
      );
      when(() => service.updateEstablishment('e', any()))
          .thenAnswer((_) async => <Object?>[]);
      expect(
        (await repository.save('e', const IdentityDraft())).failureOrNull,
        isA<PermissionFailure>(),
      );
    });

    test('a refusal keeps the field it points at', () async {
      when(() => service.updateEstablishment('e', any())).thenThrow(
        const PostgrestException(
          message: 'vetoed_term',
          code: 'P0001',
          details: 'tagline',
        ),
      );
      expect(
        (await repository.save('e', const IdentityDraft())).failureOrNull,
        const ConflictFailure(code: 'vetoed_term', detail: 'tagline'),
      );
    });

    test('suggests a tone; a color out of the format is refused', () async {
      when(() => service.suggestAccentColor('#E8A0B4')).thenAnswer(
        (_) async => {
          'valid': false,
          'chosen': '#E8A0B4',
          'suggested': '#8F636F',
        },
      );
      expect(
        (await repository.suggestColor('#E8A0B4')).valueOrNull?.suggested,
        '#8F636F',
      );
      when(() => service.suggestAccentColor('x')).thenThrow(
        const PostgrestException(
          message: 'invalid_accent_color',
          code: 'P0001',
        ),
      );
      expect(
        (await repository.suggestColor('x')).failureOrNull,
        const ConflictFailure(code: ConflictCodes.invalidAccentColor),
      );
    });
  });

  group('SupabaseCatalogPhotosRepository', () {
    late _MockService service;
    late SupabaseCatalogPhotosRepository repository;

    setUp(() {
      service = _MockService();
      repository = SupabaseCatalogPhotosRepository(service, _mapper);
    });

    test('one read failing fails the screen with its own failure', () async {
      when(() => service.getSalonIdentity('e'))
          .thenAnswer((_) async => salonIdentityAnswer);
      when(() => service.getSalonServices('e')).thenAnswer((_) async => null);
      when(() => service.getSalonTeam('e')).thenThrow(
        const PostgrestException(message: 'forbidden', code: '42501'),
      );
      expect(
        (await repository.load('e')).failureOrNull,
        isA<PermissionFailure>(),
      );
    });

    test('add_photo without an id is unexpected', () async {
      when(() => service.addPhoto('e', any()))
          .thenAnswer((_) async => <Object?>[]);
      expect(
        (await repository.add(
          'e',
          const PhotoTarget(kind: PhotoKind.gallery),
          uploadedPhoto,
          const PhotoDetails(authorized: true),
        )).isFailure,
        isTrue,
      );
    });

    test('a refusal of the limit keeps the kind', () async {
      when(() => service.addPhoto('e', any())).thenThrow(
        const PostgrestException(
          message: 'photo_limit_reached',
          code: 'P0001',
          details: 'gallery',
        ),
      );
      expect(
        (await repository.add(
          'e',
          const PhotoTarget(kind: PhotoKind.gallery),
          uploadedPhoto,
          const PhotoDetails(authorized: true),
        )).failureOrNull,
        const ConflictFailure(
          code: ConflictCodes.photoLimitReached,
          detail: 'gallery',
        ),
      );
    });

    test(
      'the portfolio of a professional not in the answer is empty',
      () async {
        when(() => service.getSalonTeam('e', staffMemberId: 'st'))
            .thenAnswer((_) async => {'staff': <Object?>[]});
        expect((await repository.portfolio('e', 'st')).valueOrNull, isEmpty);
      },
    );
  });

  group('the demonstration, through the repositories', () {
    late DemoSalonIdentityService demo;
    late SupabaseSalonIdentityRepository identityRepository;
    late SupabaseCatalogPhotosRepository photos;

    setUp(() {
      demo = DemoSalonIdentityService();
      identityRepository = SupabaseSalonIdentityRepository(demo, _mapper);
      photos = SupabaseCatalogPhotosRepository(demo, _mapper);
    });

    test('Bela Flor: identity, gallery, services, team, portfolio', () async {
      final salon = (await identityRepository.load(DemoIds.belaFlor))
          .valueOrNull!;
      expect(salon.canEdit, isTrue);
      expect(salon.cover, isNotNull);
      expect(salon.gallery, hasLength(3));
      final all = (await photos.load(DemoIds.belaFlor)).valueOrNull!;
      expect(all.services.first.photo, isNotNull);
      expect(all.team, hasLength(3));
      final portfolio = (await photos.portfolio(
        DemoIds.belaFlor,
        DemoIds.anaPaula,
      )).valueOrNull!;
      expect(portfolio.single.title, 'Morena iluminada');
      expect(
        (await identityRepository.load('x')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await photos.portfolio(DemoIds.belaFlor, 'x')).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('Dália: only her own record; Primavera: nobody', () async {
      final dalia = (await photos.load(DemoIds.dalia)).valueOrNull!;
      expect(dalia.canEdit, isFalse);
      expect(dalia.team.single.staffMemberId, DemoIds.anaPaula);
      expect(dalia.services, isEmpty);
      final primavera = (await photos.load(DemoIds.primavera)).valueOrNull!;
      expect(primavera.team, isEmpty);
      expect(
        (await identityRepository.save(
          DemoIds.dalia,
          const IdentityDraft(),
        )).failureOrNull,
        isA<PermissionFailure>(),
      );
    });

    test('saving checks what the database checks', () async {
      Future<AppFailure?> save(IdentityDraft draft) async =>
          (await identityRepository.save(
            DemoIds.belaFlor,
            draft,
          )).failureOrNull;
      expect(
        await save(const IdentityDraft(accentColor: '#F2B8C6')),
        isA<ConflictFailure>(),
      );
      expect(
        await save(IdentityDraft(tagline: 'a' * 81)),
        isA<ConflictFailure>(),
      );
      expect(
        await save(const IdentityDraft(tagline: 'Botox já')),
        const ConflictFailure(code: 'vetoed_term', detail: 'tagline'),
      );
      expect(
        await save(const IdentityDraft(instagramHandle: 'A B')),
        const ConflictFailure(code: ConflictCodes.invalidInstagram),
      );
      expect(
        await save(const IdentityDraft(initials: '12')),
        const ConflictFailure(code: ConflictCodes.invalidInitials),
      );
      expect(await save(const IdentityDraft(tagline: 'Nova frase')), isNull);
      expect(
        (await identityRepository.load(DemoIds.belaFlor))
            .valueOrNull
            ?.saved
            .tagline,
        'Nova frase',
      );
    });

    test('the tone suggested for a light color', () async {
      final light = (await identityRepository.suggestColor('#F2B8C6'))
          .valueOrNull!;
      expect(light.valid, isFalse);
      expect(light.suggested, '#916E77');
      expect(
        (await identityRepository.suggestColor('#5E7A64')).valueOrNull?.valid,
        isTrue,
      );
      expect(
        (await identityRepository.suggestColor('rosa')).failureOrNull,
        const ConflictFailure(code: ConflictCodes.invalidAccentColor),
      );
    });

    test('photos: add, replace, update, reorder, delete, refusals', () async {
      const bela = DemoIds.belaFlor;
      // The gallery: up to 12, with the declaration.
      final added = await photos.add(
        bela,
        const PhotoTarget(kind: PhotoKind.gallery),
        _files(bela, 'gallery'),
        const PhotoDetails(description: 'Nova', authorized: true),
      );
      expect(added.isSuccess, isTrue);
      expect(
        (await photos.add(
          bela,
          const PhotoTarget(kind: PhotoKind.gallery),
          _files(bela, 'gallery'),
          const PhotoDetails(),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.photoAuthorizationRequired),
      );
      for (var i = 0; i < 8; i++) {
        await photos.add(
          bela,
          const PhotoTarget(kind: PhotoKind.gallery),
          _files(bela, 'gallery'),
          const PhotoDetails(authorized: true),
        );
      }
      expect(
        (await photos.add(
          bela,
          const PhotoTarget(kind: PhotoKind.gallery),
          _files(bela, 'gallery'),
          const PhotoDetails(authorized: true),
        )).failureOrNull,
        const ConflictFailure(
          code: ConflictCodes.photoLimitReached,
          detail: 'gallery',
        ),
      );
      // The photo of a service replaces the one before.
      final service = await photos.add(
        bela,
        const PhotoTarget(kind: PhotoKind.service, serviceId: DemoIds.escova),
        _files(bela, 'services'),
        const PhotoDetails(authorized: true),
      );
      expect(service.valueOrNull?.replacedPaths, hasLength(2));
      // The portfolio: a service she does, and a title.
      const portfolio = PhotoTarget(
        kind: PhotoKind.portfolio,
        staffMemberId: DemoIds.anaPaula,
      );
      final staffFiles = _files(bela, 'staff/${DemoIds.anaPaula}');
      expect(
        (await photos.add(
          bela,
          portfolio,
          staffFiles,
          const PhotoDetails(authorized: true),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.portfolioServiceRequired),
      );
      expect(
        (await photos.add(
          bela,
          portfolio,
          staffFiles,
          const PhotoDetails(authorized: true, serviceId: DemoIds.manicure),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.portfolioServiceNotDone),
      );
      expect(
        (await photos.add(
          bela,
          portfolio,
          staffFiles,
          const PhotoDetails(authorized: true, serviceId: DemoIds.corte),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.titleRequired),
      );
      final work = await photos.add(
        bela,
        portfolio,
        staffFiles,
        const PhotoDetails(
          authorized: true,
          serviceId: DemoIds.corte,
          title: 'Long bob',
        ),
      );
      final workId = work.valueOrNull!.id;
      expect(
        (await photos.update(
          workId,
          PhotoKind.portfolio,
          const PhotoDetails(
            title: 'Bob',
            serviceId: DemoIds.escova,
            description: 'Corte reto',
          ),
        )).isSuccess,
        isTrue,
      );
      expect(
        (await photos.update(
          workId,
          PhotoKind.portfolio,
          const PhotoDetails(title: 'Bob'),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.portfolioServiceRequired),
      );
      expect(
        (await photos.update(
          workId,
          PhotoKind.portfolio,
          const PhotoDetails(title: 'Bob', serviceId: DemoIds.manicure),
        )).failureOrNull,
        const ConflictFailure(code: ConflictCodes.portfolioServiceNotDone),
      );
      final list = (await photos.portfolio(
        bela,
        DemoIds.anaPaula,
      )).valueOrNull!;
      expect(list.last.title, 'Bob');
      expect(
        (await photos.reorder(bela, PhotoKind.portfolio, [
          for (final photo in list.reversed) photo.id,
        ], staffMemberId: DemoIds.anaPaula)).isSuccess,
        isTrue,
      );
      expect(
        (await photos.reorder(bela, PhotoKind.gallery, ['x'])).failureOrNull,
        const ConflictFailure(code: ConflictCodes.invalidOrder),
      );
      // Delete gives both files; one taken down stays.
      expect((await photos.delete(workId)).valueOrNull, hasLength(2));
      expect(
        (await photos.delete('a1e0c000-0000-4000-8000-000000000004'))
            .failureOrNull,
        const ConflictFailure(code: ConflictCodes.takenDown),
      );
      expect((await photos.delete('x')).failureOrNull, isA<NotFoundFailure>());
      expect(
        (await photos.update(
          'x',
          PhotoKind.gallery,
          const PhotoDetails(),
        )).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });

    test('Dália: Ana Paula sends her own portfolio, nothing else', () async {
      const dalia = DemoIds.dalia;
      expect(
        (await photos.add(
          dalia,
          const PhotoTarget(kind: PhotoKind.gallery),
          _files(dalia, 'gallery'),
          const PhotoDetails(authorized: true),
        )).failureOrNull,
        isA<PermissionFailure>(),
      );
      expect(
        (await photos.add(
          dalia,
          const PhotoTarget(
            kind: PhotoKind.staff,
            staffMemberId: DemoIds.anaPaula,
          ),
          _files(dalia, 'staff/${DemoIds.anaPaula}'),
          const PhotoDetails(authorized: true),
        )).isSuccess,
        isTrue,
      );
      final bytes = Uint8List(0);
      expect(bytes, isEmpty);
    });
  });
}
