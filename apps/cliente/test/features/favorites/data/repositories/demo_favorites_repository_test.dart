import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  late DemoController demo;
  late DemoFavoritesRepository repository;

  setUp(() {
    demo = DemoController(latency: Duration.zero);
    repository = DemoFavoritesRepository(demo);
  });

  tearDown(() => demo.dispose());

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
}
