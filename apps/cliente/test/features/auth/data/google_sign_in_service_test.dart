import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/config/account_config.dart';
import 'package:horelia_cliente/features/auth/data/services/google_sign_in_service.dart';
import 'package:horelia_core/horelia_core.dart';

class _FakeWindow implements GoogleWindow {
  @override
  bool available = true;

  final List<Map<String, String?>> prepared = [];
  Object? prepareError;
  Object? openError;
  String? token = 'google-id-token';
  int opened = 0;

  @override
  Future<void> initialize({
    required String serverClientId,
    required String nonce,
    String? clientId,
  }) async {
    final error = prepareError;
    // Whatever the platform throws: an exception of Google or another error.
    // ignore: only_throw_errors
    if (error != null) throw error;
    prepared.add({
      'serverClientId': serverClientId,
      'nonce': nonce,
      'clientId': clientId,
    });
  }

  @override
  Future<String?> idToken() async {
    opened++;
    final error = openError;
    // As above: whatever the window throws.
    // ignore: only_throw_errors
    if (error != null) throw error;
    return token;
  }
}

/// "Continuar com Google" on the device (spec 003, T079).
void main() {
  late _FakeWindow window;

  setUp(() => window = _FakeWindow());

  GoogleSignInService build() => GoogleSignInService(
    serverClientId: 'web-client.apps.googleusercontent.com',
    window: window,
    random: Random(1),
  );

  Failure<ProviderToken?> unavailable() =>
      const Failure(ConflictFailure(code: ConflictCodes.providerUnavailable));

  test('the token, with the raw nonce whose hash went to Google', () async {
    final result = await build().signIn();

    final token = (result as Success<ProviderToken?>).value!;
    expect(token.idToken, 'google-id-token');
    expect(token.nonce, isNotEmpty);
    expect(window.prepared.single, {
      'serverClientId': 'web-client.apps.googleusercontent.com',
      'nonce': GoogleSignInService.hashOf(token.nonce!),
      'clientId': null,
    });
    // SHA-256 in hex.
    expect(GoogleSignInService.hashOf('abc'), hasLength(64));
  });

  test('prepared once per run: the same nonce on the next opening', () async {
    final service = build();

    final first = await service.signIn();
    final second = await service.signIn();

    expect(window.prepared, hasLength(1));
    expect(window.opened, 2);
    expect(
      (first as Success<ProviderToken?>).value!.nonce,
      (second as Success<ProviderToken?>).value!.nonce,
    );
  });

  test('closing the window is no failure (FR-015)', () async {
    for (final code in [
      GoogleSignInExceptionCode.canceled,
      GoogleSignInExceptionCode.interrupted,
    ]) {
      window.openError = GoogleSignInException(code: code);
      expect(await build().signIn(), const Success<ProviderToken?>(null));
    }
  });

  test('a device or a build that cannot use Google says so', () async {
    window.available = false;
    expect(await build().signIn(), unavailable());
    expect(window.opened, 0);

    window.available = true;
    for (final code in [
      GoogleSignInExceptionCode.uiUnavailable,
      GoogleSignInExceptionCode.clientConfigurationError,
      GoogleSignInExceptionCode.providerConfigurationError,
    ]) {
      window.openError = GoogleSignInException(code: code);
      expect(
        await build().signIn(),
        isA<Failure<ProviderToken?>>().having(
          (failure) => failure.failure,
          'failure',
          const ConflictFailure(code: ConflictCodes.providerUnavailable),
        ),
      );
    }
  });

  test('without the services of Google the window cannot be prepared, '
      'and the next tap tries again', () async {
    window.prepareError = StateError('no Google Play services');
    final service = build();

    expect(
      await service.signIn(),
      isA<Failure<ProviderToken?>>().having(
        (failure) => failure.failure,
        'failure',
        const ConflictFailure(code: ConflictCodes.providerUnavailable),
      ),
    );

    window.prepareError = null;
    expect(await service.signIn(), isA<Success<ProviderToken?>>());
    expect(window.prepared, hasLength(1));
  });

  test('a Google error while preparing is mapped too', () async {
    window.prepareError = const GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled,
    );

    expect(await build().signIn(), const Success<ProviderToken?>(null));
  });

  test('other answers of Google are the standard error', () async {
    window.openError = const GoogleSignInException(
      code: GoogleSignInExceptionCode.unknownError,
    );
    expect(
      await build().signIn(),
      const Failure<ProviderToken?>(ServerFailure(code: 'unknownError')),
    );

    window.openError = const GoogleSignInException(
      code: GoogleSignInExceptionCode.userMismatch,
    );
    expect(
      await build().signIn(),
      const Failure<ProviderToken?>(ServerFailure(code: 'userMismatch')),
    );

    window.openError = StateError('boom');
    expect(
      await build().signIn(),
      const Failure<ProviderToken?>(UnexpectedFailure()),
    );

    window
      ..openError = null
      ..token = '';
    expect(
      await build().signIn(),
      const Failure<ProviderToken?>(UnexpectedFailure()),
    );
  });

  group('the window of the build', () {
    const config = AccountConfig(
      googleWebClientId: 'web-client',
      googleIosClientId: 'ios-client',
    );

    test('none without the web client, or on the web preview', () {
      expect(googleSignIn(const AccountConfig(), isWeb: false), isNull);
      expect(googleSignIn(config, isWeb: true), isNull);
    });

    test('on Android with the web client only; the iPhone client too on '
        'the iPhone', () {
      final android = googleSignIn(config, isWeb: false)!;
      final iphone = googleSignIn(
        config,
        isWeb: false,
        platform: TargetPlatform.iOS,
      )!;

      expect((android as GoogleSignInService).serverClientId, 'web-client');
      expect(android.clientId, isNull);
      expect((iphone as GoogleSignInService).clientId, 'ios-client');
    });
  });
}
