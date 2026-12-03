import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_merge_requests.dart';
import 'package:horelia_cliente/features/salon_merge/data/repositories/demo_merge_request_repository.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  // 10:00 of a Thursday in Santo Antônio da Platina.
  final now = DateTime.utc(2026, 12, 3, 13);
  const id = DemoMergeRequests.belaFlorId;

  late DemoController demo;
  late DemoMergeRequestRepository repository;

  void open({DemoSession session = DemoSession.signedIn}) {
    demo = DemoController(latency: Duration.zero, clock: FixedClock(now))
      ..session.value = session;
    repository = DemoMergeRequestRepository(demo);
    addTearDown(demo.dispose);
  }

  test('the request of Studio Bela Flor, pending for six days', () async {
    open();

    final request = (await repository.get(id)).valueOrNull!;

    expect(request.status, MergeRequestStatus.pending);
    expect(request.establishmentName, 'Studio Bela Flor');
    expect((request.completedCount, request.upcomingCount), (6, 1));
    expect(request.expiresAt.zone.name, 'America/Sao_Paulo');
    expect(
      (request.expiresAt.day, request.expiresAt.month, request.expiresAt.hour),
      (9, 12, 12),
    );
  });

  test(
    'accepting keeps the state; the same answer again changes nothing',
    () async {
      open();

      final first = (await repository.answer(id, accept: true)).valueOrNull!;
      final again = (await repository.answer(id, accept: true)).valueOrNull!;

      expect(first.status, MergeRequestStatus.accepted);
      expect(first.movedAppointments, 7);
      expect(again.status, MergeRequestStatus.accepted);
      expect(
        (await repository.get(id)).valueOrNull?.status,
        MergeRequestStatus.accepted,
      );
    },
  );

  test('the other answer after one is refused with the state it has', () async {
    open();
    await repository.answer(id, accept: false);

    final refused =
        (await repository.answer(id, accept: true)).failureOrNull!
            as ConflictFailure;

    expect(refused.code, ConflictCodes.mergeRequestAnswered);
    expect(
      (refused.cause! as AnsweredMergeRequest).status,
      MergeRequestStatus.declined,
    );
  });

  test('declining moves nothing', () async {
    open();

    final declined = (await repository.answer(id, accept: false)).valueOrNull!;

    expect(declined.status, MergeRequestStatus.declined);
    expect(declined.movedAppointments, 0);
  });

  test('another id is not found', () async {
    open();

    expect(
      (await repository.get('other')).failureOrNull,
      isA<NotFoundFailure>(),
    );
    expect(
      (await repository.answer('other', accept: true)).failureOrNull,
      isA<NotFoundFailure>(),
    );
  });

  test('a guest is asked to sign in', () async {
    open(session: DemoSession.guest);

    expect(
      (await repository.get(id)).failureOrNull,
      isA<UnauthenticatedFailure>(),
    );
    expect(
      (await repository.answer(id, accept: true)).failureOrNull,
      isA<UnauthenticatedFailure>(),
    );
  });

  test('the scenario of the demo panel decides first', () async {
    open();
    demo.scenario.value = DemoScenario.offline;

    expect((await repository.get(id)).failureOrNull, isA<NetworkFailure>());
    expect(
      (await repository.answer(id, accept: true)).failureOrNull,
      isA<NetworkFailure>(),
    );
  });
}
