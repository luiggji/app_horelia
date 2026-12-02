import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/catalog_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/repositories/supabase_place_repository.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/review.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/catalog_fixtures.dart';

class _MockPlaceRepository extends Mock implements PlaceRepository;

class _Here implements LocationRepository {
  @override
  Future<GeoPosition?> currentPosition() async =>
      const GeoPosition(latitude: -23.2951, longitude: -50.0769);
}

void main() {
  late FakeCatalogRpc rpc;
  late SupabasePlaceRepository repository;

  setUp(() {
    rpc = FakeCatalogRpc();
    repository = SupabasePlaceRepository(
      catalog: PublicCatalogService(rpc.call),
      mapper: testCatalogMapper(),
      isSaved: (id) => id == placeId,
    );
  });

  test('isCatalogId knows the ids of the real catalog', () {
    expect(isCatalogId(placeId), isTrue);
    expect(isCatalogId('place-studio-bela-flor'), isFalse);
    expect(isCatalogId(''), isFalse);
  });

  group('getPlace', () {
    test('reads the place by its address, with the heart saved', () async {
      rpc.answers['get_public_place'] = placeJson();

      final result = await repository.getPlace('teste-studio-flor');

      final place = result.valueOrNull!;
      expect(place.name, 'Teste · Studio Flor');
      expect(place.isFavorite, isTrue);
      expect(rpc.lastParams('get_public_place'), {
        'p_slug': 'teste-studio-flor',
      });
    });

    test('shows the heart the database answers for the account', () async {
      final plain = SupabasePlaceRepository(
        catalog: PublicCatalogService(rpc.call),
        mapper: testCatalogMapper(),
      );
      rpc.answers['get_public_place'] = {...placeJson(), 'is_favorite': true};
      expect(
        (await plain.getPlace('teste-studio-flor')).valueOrNull!.isFavorite,
        isTrue,
      );

      // A choice still on its way to the account wins (spec 007, R1).
      final choosing = SupabasePlaceRepository(
        catalog: PublicCatalogService(rpc.call),
        mapper: testCatalogMapper(),
        isSaved: (_) => false,
      );
      expect(
        (await choosing.getPlace('teste-studio-flor')).valueOrNull!.isFavorite,
        isFalse,
      );
    });

    test('sends where she is, rounded, when it is known', () async {
      rpc.answers['get_public_place'] = placeJson();
      final located = SupabasePlaceRepository(
        catalog: PublicCatalogService(rpc.call),
        mapper: testCatalogMapper(),
        location: _Here(),
      );

      await located.getPlace('teste-studio-flor');

      expect(rpc.lastParams('get_public_place'), {
        'p_slug': 'teste-studio-flor',
        'p_latitude': -23.295,
        'p_longitude': -50.077,
      });
    });

    test('a profile without its zone is unexpected, never a guess', () async {
      rpc.answers['get_public_place'] = {...placeJson()}..remove('timezone');

      final result = await repository.getPlace('teste-studio-flor');

      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });

    test('a place that is not shown is not found', () async {
      final result = await repository.getPlace('nao-existe');

      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('an address too long to be one is not found either', () async {
      rpc.errors['get_public_place'] = refusal(ConflictCodes.invalidFilter);

      final result = await repository.getPlace('x' * 300);

      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('without internet it is a network failure', () async {
      rpc.errors['get_public_place'] = const SocketException('off');

      final result = await repository.getPlace('teste-studio-flor');

      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('an answer out of shape is unexpected, never a crash', () async {
      rpc.answers['get_public_place'] = {'id': placeId};

      final result = await repository.getPlace('teste-studio-flor');

      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });

  group('services and team', () {
    test('lists the services of the place in its order', () async {
      rpc.answers['list_public_services'] = [
        serviceJson(),
        serviceJson(id: optionsServiceId, withOptions: true),
      ];

      final result = await repository.getServices(placeId);

      expect(result.valueOrNull!.map((service) => service.id), [
        serviceId,
        optionsServiceId,
      ]);
      expect(rpc.lastParams('list_public_services'), {
        'p_establishment_id': placeId,
      });
    });

    test('a place without visible services has an empty list', () async {
      rpc.answers['list_public_services'] = <Object?>[];

      expect((await repository.getServices(placeId)).valueOrNull, isEmpty);
    });

    test('one service, or not found when it is no longer shown', () async {
      rpc.answers['get_public_service'] = serviceJson(
        slug: 'teste-studio-flor',
      );

      final found = await repository.getService(serviceId);
      expect(found.valueOrNull!.name, 'Escova modelada');

      rpc.answers.remove('get_public_service');
      final gone = await repository.getService(serviceId);
      expect(gone.failureOrNull, isA<NotFoundFailure>());
    });

    test('an id that is not of the catalog is not asked for', () async {
      expect(
        (await repository.getService('bela-flor-corte')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect(
        (await repository.getProfessional('ana')).failureOrNull,
        isA<NotFoundFailure>(),
      );
      expect((await repository.getServices('studio')).valueOrNull, isEmpty);
      expect((await repository.getTeam('studio')).valueOrNull, isEmpty);
      expect(rpc.calls, isEmpty);
    });

    test('lists the team and reads one professional', () async {
      rpc.answers['list_public_team'] = [staffJson()];
      rpc.answers['get_public_staff_member'] = staffJson(slug: 'x');

      final team = await repository.getTeam(placeId);
      final one = await repository.getProfessional(staffId);

      expect(team.valueOrNull!.single.name, 'Ana Paula');
      expect(one.valueOrNull!.id, staffId);
    });

    test('a professional no longer shown is not found', () async {
      final result = await repository.getProfessional(staffId);

      expect(result.failureOrNull, isA<NotFoundFailure>());
    });

    test('reviews have their own spec: a real place has none yet', () async {
      final result = await repository.getReviews(placeId);

      expect(result.valueOrNull, PlaceReviews.none);
      expect(rpc.calls, isEmpty);
    });
  });

  group('CatalogPlaceRepository', () {
    late _MockPlaceRepository demo;
    late _MockPlaceRepository real;
    late CatalogPlaceRepository catalog;

    setUp(() {
      demo = _MockPlaceRepository();
      real = _MockPlaceRepository();
      catalog = CatalogPlaceRepository(
        demo: demo,
        real: real,
        demoSlugs: const {'studio-bela-flor'},
      );
      for (final repository in [demo, real]) {
        when(() => repository.getPlace(any()))
            .thenAnswer((_) async => const Failure<Place>(NotFoundFailure()));
        when(() => repository.getServices(any()))
            .thenAnswer((_) async => const Success<List<Service>>([]));
        when(() => repository.getService(any()))
            .thenAnswer((_) async => const Failure<Service>(NotFoundFailure()));
        when(() => repository.getTeam(any()))
            .thenAnswer((_) async => const Success<List<Professional>>([]));
        when(() => repository.getProfessional(any())).thenAnswer(
          (_) async => const Failure<Professional>(NotFoundFailure()),
        );
        when(() => repository.getReviews(any()))
            .thenAnswer((_) async => const Success(PlaceReviews.none));
      }
    });

    test('the three demonstration places stay in the demonstration', () async {
      await catalog.getPlace('studio-bela-flor');
      await catalog.getServices('place-studio-bela-flor');
      await catalog.getService('bela-flor-corte');
      await catalog.getTeam('place-studio-bela-flor');
      await catalog.getProfessional('ana-paula');
      await catalog.getReviews('place-studio-bela-flor');

      verify(() => demo.getPlace('studio-bela-flor')).called(1);
      verify(() => demo.getServices('place-studio-bela-flor')).called(1);
      verify(() => demo.getService('bela-flor-corte')).called(1);
      verify(() => demo.getTeam('place-studio-bela-flor')).called(1);
      verify(() => demo.getProfessional('ana-paula')).called(1);
      verify(() => demo.getReviews('place-studio-bela-flor')).called(1);
      verifyZeroInteractions(real);
    });

    test('everything else is the real catalog', () async {
      await catalog.getPlace('teste-studio-flor');
      await catalog.getServices(placeId);
      await catalog.getService(serviceId);
      await catalog.getTeam(placeId);
      await catalog.getProfessional(staffId);
      await catalog.getReviews(placeId);

      verify(() => real.getPlace('teste-studio-flor')).called(1);
      verify(() => real.getServices(placeId)).called(1);
      verify(() => real.getService(serviceId)).called(1);
      verify(() => real.getTeam(placeId)).called(1);
      verify(() => real.getProfessional(staffId)).called(1);
      verify(() => real.getReviews(placeId)).called(1);
      verifyZeroInteractions(demo);
    });
  });
}
