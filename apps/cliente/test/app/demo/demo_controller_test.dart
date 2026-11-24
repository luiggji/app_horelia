import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_core/horelia_core.dart';

/// Success holding a list equal to [items] (lists compare by identity).
Matcher _successWith(List<int> items) => isA<Success<List<int>>>().having(
  (success) => success.value,
  'value',
  items,
);

void main() {
  late DemoController demo;

  setUp(() => demo = DemoController(latency: Duration.zero));
  tearDown(() => demo.dispose());

  test('answers the data in the normal scenario', () async {
    expect(await demo.respond(() => 1), const Success(1));
    expect(await demo.respondList(() => [1, 2]), _successWith([1, 2]));
    expect(await demo.respondBooking(() => 'ok'), const Success('ok'));
  });

  test('fails with no connection or with an error', () async {
    demo.scenario.value = DemoScenario.offline;
    expect(await demo.respond(() => 1), const Failure<int>(NetworkFailure()));

    demo.scenario.value = DemoScenario.error;
    expect(await demo.respondList(() => [1]), isA<Failure<List<int>>>());
  });

  test('empties lists in the empty scenario', () async {
    demo.scenario.value = DemoScenario.empty;

    expect(await demo.respondList(() => [1, 2]), _successWith(<int>[]));
    expect(await demo.respond(() => 1), const Success(1));
  });

  test('a booking finds the time taken', () async {
    demo.scenario.value = DemoScenario.slotUnavailable;

    expect(
      await demo.respondBooking(() => 'ok'),
      const Failure<String>(
        ConflictFailure(code: ConflictCodes.slotUnavailable),
      ),
    );
    expect(await demo.respond(() => 1), const Success(1));
  });

  test('the loading scenario keeps the answer waiting', () async {
    final slow = DemoController(
      latency: Duration.zero,
      loadingLatency: const Duration(milliseconds: 50),
    )..scenario.value = DemoScenario.loading;
    addTearDown(slow.dispose);

    final watch = Stopwatch()..start();
    await slow.respond(() => 1);

    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(50));
  });

  test('keeps memory per type until reset, and the real session', () {
    final first = demo.memory<List<String>>(() => ['a']);
    expect(demo.memory<List<String>>(() => ['b']), same(first));

    demo
      ..scenario.value = DemoScenario.error
      ..session.value = DemoSession.guest
      ..reset();

    expect(demo.scenario.value, DemoScenario.normal);
    // "Recomeçar" never touches the real session (spec 003, R17).
    expect(demo.session.value, DemoSession.guest);
    expect(demo.memory<List<String>>(() => ['b']), ['b']);
  });
}
