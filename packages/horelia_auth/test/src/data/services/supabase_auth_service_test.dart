import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/src/data/services/supabase_auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/fake_supabase.dart';

void main() {
  late FakeSupabase server;
  late SupabaseAuthService service;

  setUp(() {
    server = FakeSupabase();
    service = SupabaseAuthService(server.client.auth);
  });

  test('asks for the code, creating the account only when told', () async {
    await service.sendEmailCode(fakeEmail, createUser: true);

    expect(server.last.method, 'POST');
    expect(server.last.url.path, '/auth/v1/otp');
    expect(server.lastBody['email'], fakeEmail);
    expect(server.lastBody['create_user'], isTrue);

    await service.sendEmailCode(fakeEmail, createUser: false);
    expect(server.lastBody['create_user'], isFalse);
  });

  test('sends the token of the entry check only when there is one', () async {
    await service.sendEmailCode(fakeEmail, createUser: true);
    expect(
      (server.lastBody['gotrue_meta_security'] as Map)['captcha_token'],
      isNull,
    );

    await service.sendEmailCode(
      fakeEmail,
      createUser: true,
      captchaToken: 'turnstile-token',
    );
    expect(
      (server.lastBody['gotrue_meta_security'] as Map)['captcha_token'],
      'turnstile-token',
    );
  });

  test('signs out everywhere with the global scope', () async {
    server.respond = (_) async => json200(sessionJson());
    await service.verifyEmailCode(email: fakeEmail, code: '123456');
    server.respond = (_) async => http.Response('', 204);

    await service.signOutEverywhere();

    expect(server.last.url.path, '/auth/v1/logout');
    expect(server.last.url.queryParameters['scope'], 'global');
    expect(service.currentSession, isNull);
  });

  test('checks the code as an e-mail code and keeps the session', () async {
    server.respond = (_) async => json200(sessionJson());
    final changes = <AuthChangeEvent>[];
    service.authStateChanges.listen((state) => changes.add(state.event));

    final response = await service.verifyEmailCode(
      email: fakeEmail,
      code: '123456',
    );

    expect(server.last.url.path, '/auth/v1/verify');
    expect(server.lastBody['type'], 'email');
    expect(server.lastBody['token'], '123456');
    expect(response.user?.id, fakeAccountId);
    expect(service.currentSession, isNotNull);
    expect(service.currentUser?.id, fakeAccountId);
    await pumpEventQueue();
    expect(changes, contains(AuthChangeEvent.signedIn));
  });

  test('signs in with the id token and its nonce', () async {
    server.respond = (_) async => json200(sessionJson());

    await service.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: 'id-token',
      nonce: 'raw-nonce',
    );

    expect(server.last.url.path, '/auth/v1/token');
    expect(server.last.url.queryParameters['grant_type'], 'id_token');
    expect(server.lastBody['provider'], 'google');
    expect(server.lastBody['id_token'], 'id-token');
    expect(server.lastBody['nonce'], 'raw-nonce');
  });

  test('signs out on this device, even when the server fails', () async {
    server.respond = (_) async => json200(sessionJson());
    await service.verifyEmailCode(email: fakeEmail, code: '123456');
    final reasons = <SignOutReason?>[];
    service.authStateChanges.listen((state) {
      if (state.event == AuthChangeEvent.signedOut) {
        reasons.add(state.signOutReason);
      }
    });
    server.respond = (_) async => authError(500, 'unexpected_failure');

    await expectLater(service.signOutHere(), throwsA(isA<AuthException>()));

    expect(server.last.url.path, '/auth/v1/logout');
    expect(server.last.url.queryParameters['scope'], 'local');
    expect(service.currentSession, isNull);
    await pumpEventQueue();
    expect(reasons, [SignOutReason.userInitiated]);
  });
}
