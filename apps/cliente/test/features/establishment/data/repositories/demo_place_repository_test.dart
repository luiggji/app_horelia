import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/demo_place_repository.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../../helpers/flow_e_fixtures.dart';

T _value<T>(Result<T> result) => (result as Success<T>).value;

AppFailure _failure<T>(Result<T> result) => (result as Failure<T>).failure;

void main() {
  late DemoController demo;
  late DemoPlaceRepository places;

  setUp(() {
    // 10:00 of a Friday in the city of the demonstration.
    demo = DemoController(
      latency: Duration.zero,
      clock: FixedClock(DateTime.utc(2026, 11, 20, 13)),
    );
    places = DemoPlaceRepository(demo);
  });

  tearDown(() => demo.dispose());

  group('getPlace', () {
    test('answers the place of the slug with its identity', () async {
      final place = _value(await places.getPlace('studio-bela-flor'));

      expect(place.name, 'Studio Bela Flor');
      expect(place.identity.initials, 'BF');
      expect(place.identity.accentColor, 0xFF5E7A64);
      expect(place.rating, 4.9);
      expect(place.reviewCount, 128);
      expect(place.address.street, 'Rua das Flores, 120');
      expect(place.openStatus(demo.clock.nowUtc()).isOpen, isTrue);
    });

    test('a slug that does not exist is not found', () async {
      expect(
        _failure(await places.getPlace('salao-fantasma')),
        isA<NotFoundFailure>(),
      );
    });

    test('marks the place saved only for who has an account', () async {
      demo.session.value = DemoSession.signedIn;
      expect(_value(await places.getPlace('espaco-dalia')).isFavorite, isTrue);
      expect(
        _value(await places.getPlace('studio-bela-flor')).isFavorite,
        isFalse,
      );

      // What the favorites repository saves shows on the profile.
      demo.memory(DemoFavorites.new).placeIds.add('place-studio-bela-flor');
      expect(
        _value(await places.getPlace('studio-bela-flor')).isFavorite,
        isTrue,
      );

      demo.session.value = DemoSession.guest;
      expect(_value(await places.getPlace('espaco-dalia')).isFavorite, isFalse);
    });

    test('in the empty scenario the place has no reviews yet', () async {
      demo.scenario.value = DemoScenario.empty;

      final place = _value(await places.getPlace('atelie-iris'));

      expect(place.rating, isNull);
      expect(place.reviewCount, 0);
    });

    test('fails as the scenario says', () async {
      demo.scenario.value = DemoScenario.offline;
      expect(
        _failure(await places.getPlace('studio-bela-flor')),
        isA<NetworkFailure>(),
      );
    });
  });

  group('getServices and getService', () {
    test('answers the services of the place, by category', () async {
      final services = _value(
        await places.getServices('place-studio-bela-flor'),
      );

      expect(services.first.name, 'Escova modelada');
      expect(services.map((service) => service.category).toSet(), {
        'Cabelo',
        'Unhas',
        'Sobrancelhas',
      });
      expect(
        services.every((s) => s.placeId == 'place-studio-bela-flor'),
        isTrue,
      );
    });

    test('an unknown place and the empty scenario have no services', () async {
      expect(_value(await places.getServices('place-fantasma')), isEmpty);
      demo.scenario.value = DemoScenario.empty;
      expect(
        _value(await places.getServices('place-studio-bela-flor')),
        isEmpty,
      );
    });

    test('answers one service with its options and extras', () async {
      final service = _value(await places.getService('bela-flor-progressiva'));

      expect(service.options.map((option) => option.name), [
        'Curto',
        'Médio',
        'Longo',
      ]);
      expect(service.addOns.single.name, 'Hidratação');
      expect(service.preparation, isNotNull);
    });

    test('a service that does not exist is not found; errors pass', () async {
      expect(
        _failure(await places.getService('servico-fantasma')),
        isA<NotFoundFailure>(),
      );
      demo.scenario.value = DemoScenario.error;
      expect(
        _failure(await places.getService('bela-flor-progressiva')),
        isA<ServerFailure>(),
      );
      expect(
        _failure(await places.getServices('place-studio-bela-flor')),
        isA<ServerFailure>(),
      );
    });
  });

  group('getTeam and getProfessional', () {
    test('answers who attends, with the next free time of each', () async {
      final team = _value(await places.getTeam('place-studio-bela-flor'));
      final zone = EstablishmentTimeZone.saoPaulo;

      expect(team.map((member) => member.name), [
        'Ana Paula',
        'Bianca',
        'Carol',
      ]);
      // The first free time of her agenda: today is a day of few times,
      // Ana Paula and Bianca are taken this morning and Carol all day.
      expect(
        [for (final member in team) member.nextFreeSlot],
        [
          ZonedDateTime.local(zone, 2026, 11, 20, 16, 30),
          ZonedDateTime.local(zone, 2026, 11, 20, 16, 30),
          ZonedDateTime.local(zone, 2026, 11, 21, 9),
        ],
      );
      expect(team[2].portfolio, isEmpty);
    });

    test('a booked time is not her next free time any more', () async {
      final zone = EstablishmentTimeZone.saoPaulo;
      final afternoon = ZonedDateTime.local(zone, 2026, 11, 20, 16, 30);
      final booked = appointmentAt(afternoon);
      final withAna = booked.copyWith(
        services: [
          booked.services.first.copyWith(
            start: afternoon,
            durationMinutes: 60,
            professionalId: 'pro-ana-paula',
          ),
        ],
      );
      final agenda = DemoPlaceRepository(demo, booked: () => [withAna]);

      final team = _value(await agenda.getTeam('place-studio-bela-flor'));
      final ana = _value(await agenda.getProfessional('pro-ana-paula'));

      final next = ZonedDateTime.local(zone, 2026, 11, 21, 9);
      expect(team.first.nextFreeSlot, next);
      expect(ana.nextFreeSlot, next);
      // The others keep their time.
      expect(team[1].nextFreeSlot, afternoon);
    });

    test('a time that already passed today is not offered', () async {
      final late = DemoController(
        latency: Duration.zero,
        // 15:00 in the city: 11:00 is gone, 16:30 is still ahead.
        clock: FixedClock(DateTime.utc(2026, 11, 20, 18)),
      );
      addTearDown(late.dispose);

      final ana = _value(
        await DemoPlaceRepository(late).getProfessional('pro-ana-paula'),
      );

      expect(
        ana.nextFreeSlot,
        ZonedDateTime.local(
          EstablishmentTimeZone.saoPaulo,
          2026,
          11,
          20,
          16,
          30,
        ),
      );
    });

    test('an unknown place and the empty scenario have no team', () async {
      expect(_value(await places.getTeam('place-fantasma')), isEmpty);
      demo.scenario.value = DemoScenario.empty;
      expect(_value(await places.getTeam('place-studio-bela-flor')), isEmpty);
    });

    test('answers one professional with her place and portfolio', () async {
      final ana = _value(await places.getProfessional('pro-ana-paula'));

      expect(ana.placeId, 'place-studio-bela-flor');
      expect(ana.portfolio, hasLength(6));
      expect(ana.fullRole, contains('mechas'));
      // A professional may have no photo: her initials show.
      final iris = _value(await places.getProfessional('pro-iris'));
      expect(iris.photoRef, isNull);
      expect(iris.initials, 'ÍN');
    });

    test('someone who does not exist is not found; errors pass', () async {
      expect(
        _failure(await places.getProfessional('pro-fantasma')),
        isA<NotFoundFailure>(),
      );
      demo.scenario.value = DemoScenario.offline;
      expect(
        _failure(await places.getProfessional('pro-ana-paula')),
        isA<NetworkFailure>(),
      );
    });
  });

  group('getReviews', () {
    test('answers the summary and the reviews, dated from today', () async {
      final reviews = _value(await places.getReviews('place-studio-bela-flor'));

      expect(reviews.average, 4.9);
      expect(reviews.total, 128);
      expect(reviews.starCounts, [110, 13, 4, 1, 0]);
      expect(reviews.reviews.first.authorName, 'Juliana M.');
      // 18 days before the 20th of November.
      expect(reviews.reviews.first.createdAt, DateTime.utc(2026, 11, 2, 13));
      expect(reviews.reviews.first.reply, isNotNull);
    });

    test('an unknown place and the empty scenario have no reviews', () async {
      expect(
        _value(await places.getReviews('place-fantasma')),
        PlaceReviews.none,
      );
      demo.scenario.value = DemoScenario.empty;
      expect(
        _value(await places.getReviews('place-studio-bela-flor')).isEmpty,
        isTrue,
      );
    });
  });

  group('the demonstration data', () {
    test('every photo it points to is in the app', () {
      final refs = <String>{
        for (final profile in DemoPlaceProfiles.all) ...[
          for (final photo in profile.photos) photo.ref,
          for (final service in profile.services) ...[
            service.imageRef,
            ?service.coverRef,
          ],
          for (final member in profile.team) ...[
            ?member.photo,
            for (final item in member.portfolio) ...[
              item.imageRef,
              ?item.largeImageRef,
            ],
          ],
          for (final review in profile.reviews)
            for (final photo in review.photos) photo.ref,
        ],
      };

      expect(refs, isNotEmpty);
      for (final ref in refs) {
        expect(File(ref).existsSync(), isTrue, reason: '$ref is missing');
      }
    });

    test('ids are unique and what points to a service finds it', () {
      final serviceIds = [
        for (final profile in DemoPlaceProfiles.all)
          for (final service in profile.services) service.id,
      ];
      final memberIds = [
        for (final profile in DemoPlaceProfiles.all)
          for (final member in profile.team) member.id,
      ];
      expect(serviceIds.toSet(), hasLength(serviceIds.length));
      expect(memberIds.toSet(), hasLength(memberIds.length));

      for (final profile in DemoPlaceProfiles.all) {
        final own = {for (final service in profile.services) service.id};
        for (final service in profile.services) {
          expect(service.placeId, profile.summary.id);
          // The separator of the booking address never shows in an id.
          expect(service.id.contains('~'), isFalse);
        }
        for (final member in profile.team) {
          expect(own.containsAll(member.serviceIds), isTrue);
          for (final item in member.portfolio) {
            if (item.serviceId != null) {
              expect(own, contains(item.serviceId));
            }
          }
        }
      }
    });

    test('the profile agrees with the card of the same place', () {
      for (final profile in DemoPlaceProfiles.all) {
        final card = profile.summary;
        // The stars add up to the number of reviews of the card.
        expect(
          profile.starCounts.reduce((a, b) => a + b),
          card.reviewCount,
          reason: card.name,
        );
        // "A partir de" on the filters is its cheapest service.
        final cheapest = profile.services
            .map((service) => service.price)
            .reduce((a, b) => a < b ? a : b);
        expect(cheapest, card.fromPrice, reason: card.name);
        // What the search finds there is on its list of services.
        final names = {for (final service in profile.services) service.name};
        expect(names.containsAll(card.services), isTrue, reason: card.name);
        // And its types of service are the ones of the card.
        expect(
          {for (final service in profile.services) service.category},
          containsAll(card.niches),
          reason: card.name,
        );
      }
    });

    test('finds a profile by slug and by id', () {
      expect(
        DemoPlaceProfiles.bySlug('espaco-dalia'),
        DemoPlaceProfiles.espacoDalia,
      );
      expect(
        DemoPlaceProfiles.byId('place-atelie-iris'),
        DemoPlaceProfiles.atelieIris,
      );
      expect(DemoPlaceProfiles.bySlug('nenhum'), isNull);
      expect(DemoPlaceProfiles.byId('nenhum'), isNull);
    });
  });
}
