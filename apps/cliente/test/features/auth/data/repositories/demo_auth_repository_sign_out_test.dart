import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_core/horelia_core.dart';

void main() {
  late DemoController demo;
  late DemoAuthRepository repository;

  setUp(() {
    demo = DemoController(latency: Duration.zero)
      ..session.value = DemoSession.signedIn;
    repository = DemoAuthRepository(demo);
  });

  tearDown(() => demo.dispose());

  test('signing out ends the session and keeps the account', () async {
    demo.memory(DemoAccount.new).lastMethod = SignInMethod.google;
    final sessions = <AuthSession>[];
    final subscription = repository.watchSession().listen(sessions.add);
    addTearDown(subscription.cancel);

    expect(await repository.signOut(), isA<Success<void>>());
    await pumpEventQueue();

    expect(demo.session.value, DemoSession.none);
    expect(sessions, [AuthSession.none]);
    expect(demo.memory(DemoAccount.new).lastMethod, SignInMethod.google);
  });

  test('signing out fails as the scenario says, staying in', () async {
    demo.scenario.value = DemoScenario.offline;

    expect(await repository.signOut(), const Failure<void>(NetworkFailure()));
    expect(demo.session.value, DemoSession.signedIn);
  });
}
