import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/observability/analytics_identity_binder.dart';
import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/recording_analytics.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository auth;
  late StreamController<AuthSession> sessions;
  late RecordingAnalytics analytics;
  late AnalyticsIdentityBinder binder;
  String? accountId;

  setUp(() {
    auth = _MockAuthRepository();
    sessions = StreamController<AuthSession>.broadcast();
    analytics = RecordingAnalytics();
    accountId = null;
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => auth.currentAccountId()).thenAnswer((_) => accountId);
    binder = AnalyticsIdentityBinder(auth: auth, analytics: analytics)
      ..start()
      ..start();
  });

  tearDown(() async {
    binder.dispose();
    await sessions.close();
  });

  Future<void> session(AuthSession value) async {
    sessions.add(value);
    await pumpEventQueue();
  }

  test('identifies by the account id when signing in, once', () async {
    accountId = 'account-a';

    await session(AuthSession.needsProfile);
    await session(AuthSession.signedIn);

    expect(analytics.identities, ['identify:account-a']);
  });

  test('resets after signing out, deleting or a session ended', () async {
    accountId = 'account-a';
    await session(AuthSession.signedIn);

    // Signing out or deleting goes to nobody; a session ended, to a guest.
    accountId = null;
    await session(AuthSession.none);
    accountId = 'account-b';
    await session(AuthSession.signedIn);
    await session(AuthSession.guest);

    expect(analytics.identities, [
      'identify:account-a',
      'reset',
      'identify:account-b',
      'reset',
    ]);
  });

  test('a guest who never signed in is never reset', () async {
    await session(AuthSession.guest);
    await session(AuthSession.none);

    expect(analytics.identities, isEmpty);
  });

  test('a session without an account id identifies nobody', () async {
    await session(AuthSession.signedIn);

    expect(analytics.identities, isEmpty);
  });
}
