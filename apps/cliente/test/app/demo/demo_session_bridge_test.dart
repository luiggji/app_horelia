import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/demo/demo_session_bridge.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;
  late StreamController<ClientProfile?> profiles;
  late DemoController demo;
  late DemoSessionBridge bridge;

  setUp(() {
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    profiles = StreamController<ClientProfile?>.broadcast();
    demo = DemoController(latency: Duration.zero);
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    bridge = DemoSessionBridge(
      auth: auth,
      demo: demo,
      profiles: profiles.stream,
    )..start();
  });

  tearDown(() async {
    bridge.dispose();
    await sessions.close();
    await profiles.close();
    demo.dispose();
  });

  test('an open sign-up counts as a guest for the demonstration data', () {
    expect(DemoSessionBridge.demoSessionOf(AuthSession.none), DemoSession.none);
    expect(
      DemoSessionBridge.demoSessionOf(AuthSession.guest),
      DemoSession.guest,
    );
    expect(
      DemoSessionBridge.demoSessionOf(AuthSession.needsProfile),
      DemoSession.guest,
    );
    expect(
      DemoSessionBridge.demoSessionOf(AuthSession.signedIn),
      DemoSession.signedIn,
    );
  });

  test('copies each change of the real session', () async {
    for (final (real, copy) in [
      (AuthSession.guest, DemoSession.guest),
      (AuthSession.needsProfile, DemoSession.guest),
      (AuthSession.signedIn, DemoSession.signedIn),
      (AuthSession.none, DemoSession.none),
    ]) {
      sessions.add(real);
      await pumpEventQueue();
      expect(demo.session.value, copy, reason: '$real');
    }
  });

  test('copies the real profile, for the greeting of Início', () async {
    final profile = ClientProfile(
      name: _valueOf(PersonName.parse('Ana Souza')),
      phone: _valueOf(BrazilianMobilePhone.parse('43 99999-8888')),
    );

    profiles.add(profile);
    await pumpEventQueue();
    expect(demo.accountProfile, same(profile));

    // "Recomeçar" keeps the real account.
    demo.reset();
    expect(demo.accountProfile, same(profile));

    profiles.add(null);
    await pumpEventQueue();
    expect(demo.accountProfile, isNull);
  });

  test('starting twice listens once', () async {
    bridge.start();
    sessions.add(AuthSession.signedIn);
    await pumpEventQueue();

    verify(() => auth.watchSession()).called(1);
  });
}
