import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/mappers/public_catalog_mapper.dart';
import 'package:horelia_cliente/features/establishment/data/models/public_catalog_models.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../../helpers/catalog_fixtures.dart';

void main() {
  final mapper = testCatalogMapper();

  group('the agenda of spec 005', () {
    test('the next free time in the zone of the place', () {
      final slot = PublicCatalogMapper.nextFreeSlot(
        '2026-11-27T13:00:00Z',
        'America/Sao_Paulo',
      );
      expect(slot!.hour, 10);
      // No zone, or one the app does not know: no time, never a guess.
      expect(
        PublicCatalogMapper.nextFreeSlot('2026-11-27T13:00:00Z', null),
        isNull,
      );
      expect(
        PublicCatalogMapper.nextFreeSlot('2026-11-27T13:00:00Z', 'Mars/X'),
        isNull,
      );
      expect(PublicCatalogMapper.nextFreeSlot(null, null), isNull);
      // A time without its offset would be read in the zone of the phone.
      expect(
        PublicCatalogMapper.nextFreeSlot('2026-11-27T13:00:00', null),
        isNull,
      );
    });

    test('the card and the professional carry it', () {
      final summary = mapper.summary(
        PublicPlaceDto.fromJson({
          ...summaryJson(),
          'next_free_slot': '2026-11-27T13:00:00Z',
          'timezone': 'America/Sao_Paulo',
        }),
      );
      expect(summary.nextFreeSlot!.utc, DateTime.utc(2026, 11, 27, 13));
      final professional = mapper.professional(
        PublicStaffDto.fromJson({
          ...staffJson(),
          'next_free_slot': '2026-11-27T14:00:00Z',
          'timezone': 'America/Sao_Paulo',
        }),
      );
      expect(professional.nextFreeSlot!.utc, DateTime.utc(2026, 11, 27, 14));
    });

    test('a profile without its zone breaks the contract', () {
      final json = {...placeJson()}..remove('timezone');
      expect(
        () => mapper.place(PublicPlaceDto.fromJson(json)),
        throwsFormatException,
      );
    });

    test('"sem preferência" as the salon chose, on by default', () {
      expect(
        mapper.place(PublicPlaceDto.fromJson(placeJson())).acceptsNoPreference,
        isTrue,
      );
      expect(
        mapper
            .place(
              PublicPlaceDto.fromJson({
                ...placeJson(),
                'accepts_no_preference': false,
              }),
            )
            .acceptsNoPreference,
        isFalse,
      );
    });
  });

  group('the rating (spec 007, FR-026)', () {
    PublicPlaceDto dto(Object? rating, Object? count) =>
        PublicPlaceDto.fromJson({
          ...placeJson(),
          'rating': rating,
          'review_count': count,
        });

    test('the card and the profile read rating and review_count', () {
      final card = mapper.summary(dto(4.9, 128));
      final place = mapper.place(dto(4.9, 128));

      expect(card.rating, 4.9);
      expect(card.reviewCount, 128);
      expect(place.rating, 4.9);
      expect(place.reviewCount, 128);
    });

    test('a whole number from the JSON is a rating too', () {
      expect(mapper.summary(dto(5, 3)).rating, 5.0);
    });

    test('no rating while the place has none on the air', () {
      final card = mapper.summary(dto(null, 0));

      expect(card.rating, isNull);
      expect(card.reviewCount, 0);
    });

    test('a rating with fewer than 3 reviews is not shown', () {
      expect(mapper.summary(dto(4.5, 2)).rating, isNull);
      expect(mapper.place(dto(4.5, 2)).rating, isNull);
    });
  });

  group('place', () {
    test('reads the profile with its address, hours and closed days', () {
      final place = mapper.place(PublicPlaceDto.fromJson(placeJson()));

      expect(place.id, placeId);
      expect(place.slug, 'teste-studio-flor');
      expect(place.identity.accentColor, 0xFF5E7A64);
      expect(place.identity.initials, 'SF');
      expect(place.identity.tagline, 'Beleza com calma.');
      expect(
        place.identity.logoRef,
        'https://media.test/places/flor/logo.sm.jpg',
      );
      expect(place.address.street, 'Rua das Flores, 120');
      expect(place.address.neighborhood, 'Centro');
      expect(place.address.city, 'Santo Antônio da Platina');
      expect(place.distanceMeters, 450);
      expect(place.whatsapp, '5543999990000');
      expect(place.instagram, 'studioflor');
      expect(place.timeZone, EstablishmentTimeZone.saoPaulo);
      expect(place.closedDays, [DateTime.utc(2026, 11, 20)]);
      expect(place.hasServices, isTrue);
      expect(place.rating, isNull);
      expect(place.reviewCount, 0);
      final wednesday = place.hoursOn(DateTime.wednesday)!;
      expect(wednesday.ranges, const [
        OpenRange(start: 540, end: 720),
        OpenRange(start: 780, end: 1080),
      ]);
      expect(place.hoursOn(DateTime.sunday)!.isClosed, isTrue);
    });

    test('reads the amenity codes and ignores the unknown ones', () {
      final place = mapper.place(PublicPlaceDto.fromJson(placeJson()));

      expect(place.amenities, [
        Amenity.wifi,
        Amenity.accessible,
        Amenity.kidsArea,
        Amenity.privateRoom,
      ]);
      expect(place.paymentMethods, [PaymentMethod.pix, PaymentMethod.card]);
    });

    test('photos without a text get one from the ARB (FR-033)', () {
      final place = mapper.place(PublicPlaceDto.fromJson(placeJson()));

      expect(place.photos.map((photo) => photo.description), [
        'Foto 1 de 2 do Teste · Studio Flor',
        'A recepção',
      ]);
      expect(place.photos.first.ref, 'https://media.test/places/flor/capa.jpg');
    });

    test('home service has no street, and the rest stays (FR-047)', () {
      final place = mapper.place(
        PublicPlaceDto.fromJson(placeJson(kind: 'home_service')),
      );

      expect(place.address.street, isNull);
      expect(place.address.neighborhood, 'Centro');
    });

    test('without location, a phrase or services, those stay empty', () {
      final place = mapper.place(
        PublicPlaceDto.fromJson(
          placeJson(tagline: '  ', distanceMeters: null, hasServices: false),
        ),
      );

      expect(place.distanceMeters, isNull);
      expect(place.identity.tagline, isNull);
      expect(place.hasServices, isFalse);
    });

    test('a salon without a point on the map still reads (no way there)', () {
      final json = placeJson()
        ..['latitude'] = null
        ..['longitude'] = null;
      final place = mapper.place(PublicPlaceDto.fromJson(json));
      final card = mapper.summary(PublicPlaceDto.fromJson(json));

      expect(place.address.latitude, isNull);
      expect(place.address.longitude, isNull);
      expect(place.address.street, isNotNull);
      expect(card.onMap, isFalse);
      expect(
        mapper.summary(PublicPlaceDto.fromJson(summaryJson())).onMap,
        isTrue,
      );
    });

    test('a color that does not read falls back to the plum of Horélia', () {
      expect(PublicCatalogMapper.parseAccentColor(null), 0xFF6B3B52);
      expect(PublicCatalogMapper.parseAccentColor('#12'), 0xFF6B3B52);
      expect(PublicCatalogMapper.parseAccentColor('#ZZZZZZ'), 0xFF6B3B52);
      expect(PublicCatalogMapper.parseAccentColor('#B63B64'), 0xFFB63B64);
    });

    test('the card takes the small cover, or no image', () {
      final card = mapper.summary(PublicPlaceDto.fromJson(summaryJson()));
      final bare = mapper.summary(
        PublicPlaceDto.fromJson(
          summaryJson(withCover: false, distanceMeters: null),
        ),
        isFavorite: true,
      );

      expect(card.coverRef, 'https://media.test/places/flor/capa.sm.jpg');
      expect(card.nicheNames, ['Cabelo', 'Unhas']);
      expect(bare.coverRef, PublicCatalogMapper.noImage);
      expect(bare.distanceMeters, isNull);
      expect(bare.isFavorite, isTrue);
    });
  });

  group('service', () {
    test('without a photo it takes the image of its niche (FR-012)', () {
      final service = mapper.service(PublicServiceDto.fromJson(serviceJson()));

      expect(service.imageRef, 'https://media.test/niches/cabelo.jpg');
      expect(service.coverRef, isNull);
      expect(service.category, 'Cabelo');
      expect(service.price, const Money.fromCents(6000));
      expect(service.priceMode, PriceMode.fixed);
      expect(service.hasOptions, isFalse);
      expect(service.optionsTitle, isNull);
    });

    test('with a photo, the small one on the card and a text for it', () {
      final service = mapper.service(
        PublicServiceDto.fromJson(serviceJson(withPhoto: true)),
      );

      expect(service.imageRef, 'https://media.test/services/escova.sm.jpg');
      expect(service.coverRef, 'https://media.test/services/escova.jpg');
      expect(service.coverDescription, 'Foto do serviço Escova modelada');
    });

    test('options with different prices are "a partir de" (FR-006)', () {
      final service = mapper.service(
        PublicServiceDto.fromJson(
          serviceJson(withOptions: true, priceMode: 'from'),
        ),
      );

      expect(service.priceMode, PriceMode.from);
      expect(service.optionsTitle, 'Escolha o comprimento');
      expect(service.options.map((option) => option.name), ['Curto', 'Longo']);
      expect(service.options.last.price, const Money.fromCents(22000));
      expect(service.addOns.single.durationMinutes, 20);
    });

    test('options with the same price keep the price fixed', () {
      final service = mapper.service(
        PublicServiceDto.fromJson(serviceJson(withOptions: true)),
      );

      expect(service.priceMode, PriceMode.fixed);
    });

    test('a service under evaluation has its price on request', () {
      final json = serviceJson(priceMode: 'on_evaluation')
        ..['price_cents'] = null;
      final service = mapper.service(PublicServiceDto.fromJson(json));

      expect(service.priceMode, PriceMode.onRequest);
      expect(service.price, Money.zero);
    });
  });

  group('professional', () {
    test('reads her, her services and her portfolio', () {
      final professional = mapper.professional(
        PublicStaffDto.fromJson(staffJson(bio: 'Cachos e cor.')),
      );

      expect(professional.name, 'Ana Paula');
      expect(professional.role, 'Cabeleireira');
      expect(professional.fullRole, isNull);
      expect(professional.bio, 'Cachos e cor.');
      expect(professional.photoRef, 'https://media.test/staff/ana.sm.jpg');
      final work = professional.portfolio.single;
      expect(work.imageRef, 'https://media.test/portfolio/penteado.sm.jpg');
      expect(work.largeImageRef, 'https://media.test/portfolio/penteado.jpg');
      expect(work.description, 'Penteado meio preso, trabalho de Ana Paula');
      expect(work.serviceId, serviceId);
    });

    test('what she left empty stays empty', () {
      final professional = mapper.professional(
        PublicStaffDto.fromJson(
          staffJson(roleShort: null, portfolioServiceId: null),
        ),
      );

      expect(professional.role, isEmpty);
      expect(professional.bio, isEmpty);
      expect(professional.portfolio.single.serviceId, isNull);
    });
  });

  group('taxonomy', () {
    test('a niche is known by its code; without image, no image', () {
      final niches = [
        for (final json in taxonomyJson())
          mapper.niche(NicheDto.fromJson(json)),
      ];

      expect(niches.first.id, 'cabelo');
      expect(niches.first.imageRef, 'https://media.test/niches/cabelo.jpg');
      expect(niches[1].imageRef, PublicCatalogMapper.noImage);
    });

    test('a suggestion is named by its type of service', () {
      final suggestion = mapper.suggestion(
        SuggestedTypeDto.fromJson(const {
          'name': 'Escova',
          'niche_code': 'cabelo',
          'niche_name': 'Cabelo',
          'place_count': 3,
        }),
      );

      expect(suggestion.name, 'Escova');
      expect(suggestion.nicheName, 'Cabelo');
      expect(suggestion.placeCount, 3);
    });
  });
}
