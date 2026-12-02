import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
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
      await repository.choose(DemoPlaces.studioBelaFlor.id, favorite: true),
      const Failure<bool>(UnauthenticatedFailure()),
    );
  });

  test('with an account, saves and removes in memory', () async {
    demo.session.value = DemoSession.signedIn;
    final studio = DemoPlaces.studioBelaFlor.id;
    expect(
      await repository.choose(studio, favorite: true),
      const Success(true),
    );
    expect(
      await repository.choose(studio, favorite: true),
      const Success(true),
    );
    expect(
      await repository.choose(studio, favorite: false),
      const Success(false),
    );
    // Espaço Dália starts saved.
    expect(
      await repository.choose(DemoPlaces.espacoDalia.id, favorite: false),
      const Success(false),
    );
    expect(demo.memory(DemoFavorites.new).placeIds, isEmpty);
  });

  test('fails as the scenario says, going back to how it was', () async {
    demo
      ..session.value = DemoSession.signedIn
      ..scenario.value = DemoScenario.offline;
    final changes = <FavoriteChange>[];
    final subscription = repository.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    final studio = DemoPlaces.studioBelaFlor.id;

    expect(
      await repository.choose(studio, favorite: true),
      const Failure<bool>(NetworkFailure()),
    );
    await pumpEventQueue();
    expect(demo.memory(DemoFavorites.new).placeIds, isNot(contains(studio)));
    expect(changes, [
      (placeId: studio, isFavorite: true),
      (placeId: studio, isFavorite: false),
    ]);
  });

  test('taps that all fail go back to before the first of them', () async {
    demo
      ..session.value = DemoSession.signedIn
      ..scenario.value = DemoScenario.offline;
    final studio = DemoPlaces.studioBelaFlor.id;
    await Future.wait([
      repository.choose(studio, favorite: true),
      repository.choose(studio, favorite: false),
      repository.choose(studio, favorite: true),
    ]);
    expect(demo.memory(DemoFavorites.new).placeIds, isNot(contains(studio)));
  });

  test('the heart changes before the answer', () async {
    demo.session.value = DemoSession.signedIn;
    final studio = DemoPlaces.studioBelaFlor.id;
    final saving = repository.choose(studio, favorite: true);
    expect(demo.memory(DemoFavorites.new).placeIds, contains(studio));
    await saving;
  });

  group('the list', () {
    List<PlaceSummary> listed(Result<FavoritesPage> result) =>
        (result as Success<FavoritesPage>).value.places;

    test('brings the saved places as favorites, with the total', () async {
      demo.session.value = DemoSession.signedIn;
      await repository.choose(DemoPlaces.atelieIris.id, favorite: true);
      await repository.choose(DemoPlaces.studioBelaFlor.id, favorite: true);

      final result = await repository.list();
      final places = listed(result);

      expect(places.map((place) => place.name), [
        'Studio Bela Flor',
        'Espaço Dália',
        'Ateliê Íris',
      ]);
      expect(result.valueOrNull!.total, 3);
      expect(places.every((place) => place.isFavorite), isTrue);
      expect(places.first.nextFreeSlot, isNotNull);
    });

    test('pages from the offset', () async {
      demo.session.value = DemoSession.signedIn;
      await repository.choose(DemoPlaces.atelieIris.id, favorite: true);
      final result = await repository.list(offset: 1);
      expect(listed(result), hasLength(1));
      expect(result.valueOrNull!.total, 2);
    });

    test('leaves out what was removed', () async {
      demo.session.value = DemoSession.signedIn;
      await repository.choose(DemoPlaces.espacoDalia.id, favorite: false);

      expect(listed(await repository.list()), isEmpty);
    });

    test('is not for a guest', () async {
      demo.session.value = DemoSession.guest;
      expect(
        await repository.list(),
        const Failure<FavoritesPage>(UnauthenticatedFailure()),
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
        const Failure<FavoritesPage>(ServerFailure()),
      );
    });
  });

  test('tells every change, and only what was saved', () async {
    final changes = <FavoriteChange>[];
    final subscription = repository.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    final studio = DemoPlaces.studioBelaFlor.id;

    demo.session.value = DemoSession.guest;
    await repository.choose(studio, favorite: true);
    demo.session.value = DemoSession.signedIn;
    await repository.choose(studio, favorite: true);
    await repository.choose(studio, favorite: false);
    await pumpEventQueue();

    expect(changes, [
      (placeId: studio, isFavorite: true),
      (placeId: studio, isFavorite: false),
    ]);
  });
}
