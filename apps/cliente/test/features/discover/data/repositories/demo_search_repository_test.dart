import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/discover/data/repositories/demo_search_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_core/horelia_core.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  // 10:00 of a Friday in Santo Antônio da Platina.
  final morning = DateTime.utc(2026, 11, 20, 13);
  late DemoController demo;
  late DemoSearchRepository repository;

  setUp(() {
    demo = DemoController(latency: Duration.zero, clock: FixedClock(morning))
      ..session.value = DemoSession.signedIn;
    repository = DemoSearchRepository(demo);
  });

  tearDown(() => demo.dispose());

  Future<List<String>> names(String query, [SearchFilters? filters]) async {
    final results = _valueOf(
      await repository.search(query, filters ?? const SearchFilters()),
    );
    expect(results.total, results.places.length);
    return [for (final place in results.places) place.name];
  }

  group('search', () {
    test('without words, brings every place, nearest first', () async {
      final results = _valueOf(
        await repository.search('', const SearchFilters()),
      );

      expect(results.places.map((place) => place.name), [
        'Studio Bela Flor',
        'Espaço Dália',
        'Ateliê Íris',
      ]);
      expect(results.cityName, DemoPlaces.city);
      expect(results.latitude, DemoPlaces.latitude);
      expect(results.alternatives, isEmpty);
      expect(
        results.places.singleWhere((place) => place.isFavorite).name,
        'Espaço Dália',
      );
    });

    test('finds by service, type or name, ignoring accents', () async {
      expect(await names('manicure'), ['Studio Bela Flor', 'Espaço Dália']);
      expect(await names('MASSAGEM'), ['Espaço Dália']);
      expect(await names('atelie iris'), ['Ateliê Íris']);
      expect(await names('tatuagem'), isEmpty);
    });

    test('filters by day, distance, price and what the place offers', () async {
      const any = SearchFilters();
      expect(await names('', any.copyWith(when: SearchWhen.today)), [
        'Studio Bela Flor',
        'Espaço Dália',
      ]);
      expect(await names('', any.copyWith(when: SearchWhen.tomorrow)), [
        'Studio Bela Flor',
        'Espaço Dália',
        'Ateliê Íris',
      ]);
      expect(await names('', any.copyWith(maxDistanceKm: 1)), [
        'Studio Bela Flor',
      ]);
      expect(
        await names('', any.copyWith(maxPrice: const Money.fromReais(50))),
        ['Studio Bela Flor'],
      );
      expect(await names('', any.copyWith(homeService: true)), [
        'Espaço Dália',
      ]);
      expect(await names('', any.copyWith(wheelchairAccessible: true)), [
        'Studio Bela Flor',
      ]);
      expect(await names('', any.copyWith(openNow: true)), [
        'Studio Bela Flor',
        'Espaço Dália',
      ]);
    });

    test('a place without a rating goes to the end of "Melhor avaliados" '
        '(FR-027)', () {
      DemoPlace place(String id, double rating, int reviews) => DemoPlace(
        id: id,
        slug: id,
        name: id,
        niches: const [],
        services: const [],
        distanceMeters: 0,
        latitude: 0,
        longitude: 0,
        cover: '',
        rating: rating,
        reviewCount: reviews,
        fromPrice: const Money.fromReais(1),
      );
      final places = [
        place('new', 5, 2),
        place('good', 4.2, 10),
        place('best', 4.9, 3),
        place('empty', 0, 0),
      ]..sort(bestRatedOrder);

      expect(places.map((p) => p.id), ['best', 'good', 'new', 'empty']);
    });

    test('sorts by rating and by price', () async {
      const any = SearchFilters();
      expect(await names('', any.copyWith(sort: SearchSort.bestRated)), [
        'Studio Bela Flor',
        'Espaço Dália',
        'Ateliê Íris',
      ]);
      expect(
        await names('sobrancelhas', any.copyWith(sort: SearchSort.lowestPrice)),
        ['Studio Bela Flor', 'Ateliê Íris'],
      );
      expect(await names('', any.copyWith(sort: SearchSort.nearest)), [
        'Studio Bela Flor',
        'Espaço Dália',
        'Ateliê Íris',
      ]);
    });

    test('keeps only the places rated at least the chosen rating', () async {
      const any = SearchFilters();
      // Every demonstration place has 4.7 or more.
      expect(await names('', any.copyWith(minRating: 4.5)), hasLength(3));
      expect(await names('', any.copyWith(minRating: 4.85)), [
        'Studio Bela Flor',
      ]);
    });

    test('late in the day, nothing is free today', () async {
      final late = DemoController(
        latency: Duration.zero,
        clock: FixedClock(DateTime.utc(2026, 11, 21)),
      );
      addTearDown(late.dispose);
      final results = _valueOf(
        await DemoSearchRepository(late)
            .search('manicure', const SearchFilters(when: SearchWhen.today)),
      );

      expect(results.places, isEmpty);
      expect(results.alternatives, DemoPlaces.alternatives);
    });

    test('a guest sees no saved place', () async {
      demo.session.value = DemoSession.guest;
      final results = _valueOf(
        await repository.search('', const SearchFilters()),
      );
      expect(results.places.any((place) => place.isFavorite), isFalse);
    });

    test('follows the scenario of the demonstration panel', () async {
      demo.scenario.value = DemoScenario.empty;
      expect(await names('manicure'), isEmpty);

      demo.scenario.value = DemoScenario.offline;
      expect(
        await repository.search('', const SearchFilters()),
        const Failure<SearchResults>(NetworkFailure()),
      );
    });
  });

  group('suggestions', () {
    test('without text, only the recent searches', () async {
      final suggestions = _valueOf(await repository.suggestions(' '));

      expect(suggestions.services, isEmpty);
      expect(suggestions.places, isEmpty);
      expect(suggestions.recent, DemoPlaces.recentSearches);
    });

    test('suggests services and places whose words start with it', () async {
      final suggestions = _valueOf(await repository.suggestions('es'));

      expect(suggestions.services.map((service) => service.name), [
        'Escova modelada',
        'Esmaltação em gel',
        'Estética facial',
      ]);
      expect(suggestions.services.first.nicheName, 'Cabelo');
      expect(suggestions.services.first.placeCount, 2);
      expect(suggestions.places.single.name, 'Espaço Dália');
      expect(suggestions.recent, DemoPlaces.recentSearches);
    });

    test(
      'counts the places Descobrir shows when a service is picked',
      () async {
        for (final (name, _) in DemoPlaces.serviceCatalog) {
          final suggestion = _valueOf(
            await repository.suggestions(name.split(' ').first),
          ).services.firstWhere((service) => service.name == name);
          expect(
            suggestion.placeCount,
            (await names(name)).length,
            reason: name,
          );
        }
      },
    );

    test('matches a word in the middle of the name', () async {
      final suggestions = _valueOf(await repository.suggestions('sobran'));
      expect(suggestions.services.single.name, 'Design de sobrancelhas');
    });

    test('the "empty" scenario suggests nothing', () async {
      demo.scenario.value = DemoScenario.empty;
      expect(_valueOf(await repository.suggestions('es')).isEmpty, isTrue);
    });
  });

  group('recent searches', () {
    test('remembers each search once, newest first', () async {
      await repository.search('Pedicure', const SearchFilters());
      await repository.search('MANICURE ', const SearchFilters());
      await repository.search('', const SearchFilters());

      expect(_valueOf(await repository.suggestions('')).recent, [
        'MANICURE',
        'Pedicure',
        'design de sobrancelhas',
      ]);
    });

    test('keeps only the latest six', () async {
      for (var i = 1; i <= 8; i++) {
        await repository.search('busca $i', const SearchFilters());
      }
      final recent = _valueOf(await repository.suggestions('')).recent;

      expect(recent, hasLength(6));
      expect(recent.first, 'busca 8');
      expect(recent.last, 'busca 3');
    });

    test('forgets them when asked', () async {
      await repository.clearRecent();
      expect(_valueOf(await repository.suggestions('')).isEmpty, isTrue);
    });
  });
}
