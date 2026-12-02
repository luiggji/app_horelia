import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/favorites/data/mappers/favorites_mapper.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/supabase_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/data/services/favorites_service.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorite_change.dart';
import 'package:horelia_cliente/features/favorites/domain/entities/favorites_page.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/geo_position.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/location_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/catalog_fixtures.dart';

class _MockLocation extends Mock implements LocationRepository;

/// A server whose every call waits for the test to answer it.
class _Server {
  final List<({String function, Map<String, Object?> params})> calls = [];
  final List<Completer<Object?>> _answers = [];

  Future<Object?> call(String function, Map<String, Object?> params) {
    calls.add((function: function, params: params));
    final answer = Completer<Object?>();
    _answers.add(answer);
    return answer.future;
  }

  /// The choices sent to `set_favorite`, in order.
  List<bool> get sent => [
    for (final call in calls)
      if (call.function == 'set_favorite') call.params['p_favorite']! as bool,
  ];

  void answer(int index, {required bool favorite}) => _answers[index].complete({
    'establishment_id': placeId,
    'is_favorite': favorite,
    'favorited_at': favorite ? '2026-12-02T14:03:00Z' : null,
  });

  void fail(int index, Object error) => _answers[index].completeError(error);
}

void main() {
  late _Server server;
  late String? account;
  late List<FavoriteChange> changes;
  late SupabaseFavoritesRepository repository;
  late _MockLocation location;
  const window = Duration(milliseconds: 300);

  setUp(() {
    server = _Server();
    account = 'account-1';
    changes = [];
    location = _MockLocation();
    when(() => location.currentPosition()).thenAnswer((_) async => null);
    repository = SupabaseFavoritesRepository(
      service: FavoritesService(server.call, accountId: () => account),
      mapper: FavoritesMapper(testCatalogMapper()),
      location: location,
    );
  });

  /// Runs [body] on the fake clock, listening to the changes.
  void onClock(void Function(FakeAsync async) body) => fakeAsync((async) {
    final subscription = repository.changes().listen(changes.add);
    body(async);
    unawaited(subscription.cancel());
    unawaited(repository.dispose());
    async.flushMicrotasks();
  });

  group('choose', () {
    test('the change goes out before the answer, which comes later', () {
      onClock((async) {
        Result<bool>? result;
        unawaited(
          repository
              .choose(placeId, favorite: true)
              .then((value) => result = value),
        );
        async.flushMicrotasks();
        expect(changes, [(placeId: placeId, isFavorite: true)]);
        expect(repository.localChoice(placeId), isTrue);
        expect(server.calls, isEmpty);

        async.elapse(window);
        expect(server.calls.single.function, 'set_favorite');
        expect(server.calls.single.params, {
          'p_establishment_id': placeId,
          'p_favorite': true,
        });
        server.answer(0, favorite: true);
        async.flushMicrotasks();

        expect(result, const Success(true));
        expect(changes, hasLength(1));
        expect(repository.localChoice(placeId), isNull);
      });
    });

    test('a double tap sends one call, with the last choice', () {
      onClock((async) {
        final results = <Result<bool>>[];
        unawaited(repository.choose(placeId, favorite: true).then(results.add));
        async.elapse(const Duration(milliseconds: 120));
        unawaited(
          repository.choose(placeId, favorite: false).then(results.add),
        );
        async.elapse(window);

        expect(server.sent, [false]);
        server.answer(0, favorite: false);
        async.flushMicrotasks();

        expect(results, const [Success(false), Success(false)]);
        expect(changes, [
          (placeId: placeId, isFavorite: true),
          (placeId: placeId, isFavorite: false),
        ]);
      });
    });

    test('a failure goes back to before the first tap, for every tap', () {
      onClock((async) {
        final results = <Result<bool>>[];
        unawaited(repository.choose(placeId, favorite: true).then(results.add));
        unawaited(
          repository.choose(placeId, favorite: false).then(results.add),
        );
        unawaited(repository.choose(placeId, favorite: true).then(results.add));
        async.elapse(window);
        server.fail(0, refusal('favorites_limit_reached'));
        async.flushMicrotasks();

        const limit = Failure<bool>(
          ConflictFailure(code: ConflictCodes.favoritesLimitReached),
        );
        expect(results, const [limit, limit, limit]);
        expect(changes.last, (placeId: placeId, isFavorite: false));
        expect(repository.localChoice(placeId), isNull);
      });
    });

    test('a tap while a call is on its way waits, and the last one wins', () {
      onClock((async) {
        final results = <Result<bool>>[];
        unawaited(repository.choose(placeId, favorite: true).then(results.add));
        async.elapse(window);
        expect(server.sent, [true]);

        // She taps again before the first answer.
        unawaited(
          repository.choose(placeId, favorite: false).then(results.add),
        );
        async.elapse(window);
        expect(server.sent, [true], reason: 'calls never overlap');

        server.answer(0, favorite: true);
        async.flushMicrotasks();
        expect(server.sent, [true, false]);
        expect(results, isEmpty, reason: 'the last tap is not answered yet');

        server.answer(1, favorite: false);
        async.flushMicrotasks();
        expect(results, const [Success(false), Success(false)]);
        expect(changes.last, (placeId: placeId, isFavorite: false));
      });
    });

    test('a failure after a call that worked goes back to what the '
        'database has', () {
      onClock((async) {
        final results = <Result<bool>>[];
        unawaited(repository.choose(placeId, favorite: true).then(results.add));
        async.elapse(window);
        // She taps again while the first call is out.
        unawaited(
          repository.choose(placeId, favorite: false).then(results.add),
        );
        async.elapse(window);
        server.answer(0, favorite: true);
        async.flushMicrotasks();
        expect(server.sent, [true, false]);

        server.fail(1, Exception('offline'));
        async.flushMicrotasks();

        // The database kept the first choice: the heart shows it.
        expect(changes.last, (placeId: placeId, isFavorite: true));
        expect(results, hasLength(2));
        expect(results.every((result) => result is Failure), isTrue);
        expect(repository.localChoice(placeId), isNull);
      });
    });

    test('a tap whose window runs while the call is out sends after it', () {
      onClock((async) {
        unawaited(repository.choose(placeId, favorite: true));
        async.elapse(window);
        unawaited(repository.choose(placeId, favorite: false));
        async.elapse(const Duration(milliseconds: 100));
        // The first answer comes while the second tap still waits.
        server.answer(0, favorite: true);
        async
          ..flushMicrotasks()
          ..elapse(window);
        expect(server.sent, [true, false]);
        server.answer(1, favorite: false);
        async.flushMicrotasks();
        expect(repository.localChoice(placeId), isNull);
      });
    });

    test('the database deciding otherwise goes out as a change', () {
      onClock((async) {
        unawaited(repository.choose(placeId, favorite: false));
        async.elapse(window);
        server.answer(0, favorite: true);
        async.flushMicrotasks();
        expect(changes, [
          (placeId: placeId, isFavorite: false),
          (placeId: placeId, isFavorite: true),
        ]);
      });
    });

    test('places are joined each on its own', () {
      onClock((async) {
        unawaited(repository.choose(placeId, favorite: true));
        unawaited(repository.choose(homeServiceId, favorite: true));
        async.elapse(window);
        expect(server.calls, hasLength(2));
      });
    });

    test('a guest saves nothing and is asked to sign in', () async {
      account = null;
      expect(
        await repository.choose(placeId, favorite: true),
        const Failure<bool>(UnauthenticatedFailure()),
      );
      expect(server.calls, isEmpty);
    });

    test('dispose drops the taps still waiting', () {
      fakeAsync((async) {
        unawaited(repository.choose(placeId, favorite: true));
        unawaited(repository.dispose());
        async.elapse(window);
        expect(server.calls, isEmpty);
      });
    });
  });

  group('list', () {
    Map<String, Object?> page() => {
      'total': 2,
      'places': [
        summaryJson(),
        summaryJson(id: homeServiceId, slug: 'outro', name: 'Outro'),
      ],
    };

    test('reads a page of the saved places, hearts full', () {
      fakeAsync((async) {
        Result<FavoritesPage>? result;
        unawaited(repository.list(offset: 20).then((value) => result = value));
        async.flushMicrotasks();
        expect(server.calls.single.function, 'list_my_favorites');
        expect(server.calls.single.params, {
          'p_latitude': null,
          'p_longitude': null,
          'p_limit': 20,
          'p_offset': 20,
        });
        server._answers.single.complete(page());
        async.flushMicrotasks();

        final value = result!.valueOrNull!;
        expect(value.total, 2);
        expect(value.places.map((place) => place.id), [placeId, homeServiceId]);
        expect(value.places.every((place) => place.isFavorite), isTrue);
      });
    });

    test('sends her position rounded, only for the distance', () {
      fakeAsync((async) {
        when(() => location.currentPosition()).thenAnswer(
          (_) async =>
              const GeoPosition(latitude: -23.295678, longitude: -50.077891),
        );
        unawaited(repository.list());
        async.flushMicrotasks();
        final params = server.calls.single.params;
        expect(params['p_latitude'], -23.296);
        expect(params['p_longitude'], -50.078);
      });
    });

    test('leaves out a place taken off a moment ago', () {
      fakeAsync((async) {
        unawaited(repository.choose(placeId, favorite: false));
        Result<FavoritesPage>? result;
        unawaited(repository.list().then((value) => result = value));
        async.flushMicrotasks();
        server._answers.single.complete(page());
        async.flushMicrotasks();
        expect(result!.valueOrNull!.places.map((place) => place.id), [
          homeServiceId,
        ]);
        unawaited(repository.dispose());
      });
    });

    test('a guest has no list', () async {
      account = null;
      expect(
        await repository.list(),
        const Failure<FavoritesPage>(UnauthenticatedFailure()),
      );
    });

    test('a refusal arrives as a failure', () {
      fakeAsync((async) {
        Result<FavoritesPage>? result;
        unawaited(repository.list().then((value) => result = value));
        async.flushMicrotasks();
        server.fail(0, refusal('invalid_filter'));
        async.flushMicrotasks();
        expect(
          result,
          const Failure<FavoritesPage>(
            ConflictFailure(code: ConflictCodes.invalidFilter),
          ),
        );
      });
    });
  });
}
