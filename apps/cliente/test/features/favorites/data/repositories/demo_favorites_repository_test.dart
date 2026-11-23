import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  late DemoController demo;
  late DemoFavoritesRepository repository;

  setUp(() {
    // 10:00 of a Friday in Santo Antônio da Platina.
    demo = DemoController(
      latency: Duration.zero,
      clock: FixedClock(DateTime.utc(2026, 11, 20, 13)),
    );
    repository = DemoFavoritesRepository(demo);
  });

  tearDown(() async {
    await repository.dispose();
    demo.dispose();
  });

  test('a guest cannot save a place', () async {
    demo.session.value = DemoSession.guest;
    expect(
      await repository.toggle(DemoPlaces.studioBelaFlor.id),
      const Failure<bool>(UnauthenticatedFailure()),
    );
  });

  test('with an account, saves and removes in memory', () async {
    demo.session.value = DemoSession.signedIn;
    final studio = DemoPlaces.studioBelaFlor.id;
    expect(await repository.toggle(studio), const Success(true));
    expect(await repository.toggle(studio), const Success(false));
    // Espaço Dália starts saved.
    expect(
      await repository.toggle(DemoPlaces.espacoDalia.id),
      const Success(false),
    );
  });

  test('fails as the scenario says, without saving', () async {
    demo
      ..session.value = DemoSession.signedIn
      ..scenario.value = DemoScenario.offline;
    expect(
      await repository.toggle(DemoPlaces.studioBelaFlor.id),
      const Failure<bool>(NetworkFailure()),
    );
    expect(
      demo.memory(DemoFavorites.new).placeIds,
      isNot(contains(DemoPlaces.studioBelaFlor.id)),
    );
  });

  group('the list', () {
    List<PlaceSummary> listed(Result<List<PlaceSummary>> result) =>
        (result as Success<List<PlaceSummary>>).value;

    test('brings the saved places, nearest first, as favorites', () async {
      demo.session.value = DemoSession.signedIn;
      await repository.toggle(DemoPlaces.atelieIris.id);
      await repository.toggle(DemoPlaces.studioBelaFlor.id);

      final places = listed(await repository.list());

      expect(places.map((place) => place.name), [
        'Studio Bela Flor',
        'Espaço Dália',
        'Ateliê Íris',
      ]);
      expect(places.every((place) => place.isFavorite), isTrue);
      expect(places.first.nextFreeSlot, isNotNull);
    });

    test('leaves out what was removed', () async {
      demo.session.value = DemoSession.signedIn;
      await repository.toggle(DemoPlaces.espacoDalia.id);

      expect(listed(await repository.list()), isEmpty);
    });

    test('is not for a guest', () async {
      demo.session.value = DemoSession.guest;
      expect(
        await repository.list(),
        const Failure<List<PlaceSummary>>(UnauthenticatedFailure()),
      );
    });

    test('follows the scenario of the panel', () async {
      demo
        ..session.value = DemoSession.signedIn
        ..scenario.value = DemoScenario.empty;
      expect(listed(await repository.list()), isEmpty);

      demo.scenario.value = DemoScenario.error;
      expect(
        await repository.list(),
        const Failure<List<PlaceSummary>>(ServerFailure()),
      );
    });
  });

  test('tells every change, and only what was saved', () async {
    final changes = <FavoriteChange>[];
    final subscription = repository.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    final studio = DemoPlaces.studioBelaFlor.id;

    demo.session.value = DemoSession.guest;
    await repository.toggle(studio);
    demo.session.value = DemoSession.signedIn;
    await repository.toggle(studio);
    await repository.toggle(studio);
    await pumpEventQueue();

    expect(changes, [
      (placeId: studio, isFavorite: true),
      (placeId: studio, isFavorite: false),
    ]);
  });
}
