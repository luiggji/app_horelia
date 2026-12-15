import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/app/config/account_config.dart';
import 'package:horelia_core/horelia_core.dart';

/// The Google window of the device, as [GoogleSignInService] uses it: the
/// `google_sign_in` package in the app, a fake in the tests.
abstract interface class GoogleWindow {
  /// Whether this platform can open the window at all.
  bool get available;

  /// Prepares the window, once per run of the app.
  Future<void> initialize({
    required String serverClientId,
    required String nonce,
    String? clientId,
  });

  /// Opens the window and answers the ID token of the account she chose.
  /// Throws [GoogleSignInException] when it did not end in a sign-in.
  Future<String?> idToken();
}

/// [GoogleWindow] over the `google_sign_in` package (version 7).
class PluginGoogleWindow implements GoogleWindow {
  const PluginGoogleWindow();

  @override
  bool get available => GoogleSignIn.instance.supportsAuthenticate();

  @override
  Future<void> initialize({
    required String serverClientId,
    required String nonce,
    String? clientId,
  }) => GoogleSignIn.instance.initialize(
    clientId: clientId,
    serverClientId: serverClientId,
    nonce: nonce,
  );

  @override
  Future<String?> idToken() async =>
      (await GoogleSignIn.instance.authenticate()).authentication.idToken;
}

/// "Continuar com Google" on the device (spec 003, US-016, research R13):
/// the window of the system, prepared with the web client of Google Cloud
/// (`GOOGLE_WEB_CLIENT_ID`, the `serverClientId`) and a nonce, hands over
/// the ID token Supabase Auth checks.
///
/// The window takes the hash (SHA-256) of the nonce and Supabase the raw
/// one. Version 7 of the package prepares the window once per run, so the
/// nonce is one per run of the app, new at each opening of the app.
class GoogleSignInService implements ProviderSignIn {
  GoogleSignInService({
    required this.serverClientId,
    this.clientId,
    this._window = const PluginGoogleWindow(),
    Random? random,
  }) : _random = random ?? Random.secure();

  /// The web client of Google Cloud.
  final String serverClientId;

  /// The iPhone client of Google Cloud (Apple phase); null on Android.
  final String? clientId;

  final GoogleWindow _window;
  final Random _random;
  Future<void>? _ready;
  String? _nonce;

  static const Failure<ProviderToken?> _unavailable = Failure(
    ConflictFailure(code: ConflictCodes.providerUnavailable),
  );

  /// The hash the window takes for [nonce].
  static String hashOf(String nonce) =>
      sha256.convert(utf8.encode(nonce)).toString();

  @override
  Future<Result<ProviderToken?>> signIn() async {
    if (!_window.available) return _unavailable;
    try {
      await (_ready ??= _prepare());
    } on GoogleSignInException catch (error, stackTrace) {
      _ready = null;
      return _failure(error, stackTrace);
    } on Object catch (error, stackTrace) {
      // Without the services of Google the window cannot be prepared.
      _ready = null;
      return Failure(
        ConflictFailure(
          code: ConflictCodes.providerUnavailable,
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
    try {
      final token = await _window.idToken();
      if (token == null || token.isEmpty) {
        return const Failure(UnexpectedFailure());
      }
      return Success(ProviderToken(idToken: token, nonce: _nonce));
    } on GoogleSignInException catch (error, stackTrace) {
      return _failure(error, stackTrace);
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
  }

  Future<void> _prepare() async {
    final nonce = base64UrlEncode(
      List<int>.generate(32, (_) => _random.nextInt(256)),
    );
    await _window.initialize(
      serverClientId: serverClientId,
      clientId: clientId,
      nonce: hashOf(nonce),
    );
    _nonce = nonce;
  }

  /// Closing the window is no failure (FR-015); a device or a build that
  /// cannot use Google says so; the rest is the standard error.
  Result<ProviderToken?> _failure(
    GoogleSignInException error,
    StackTrace stackTrace,
  ) => switch (error.code) {
    GoogleSignInExceptionCode.canceled ||
    GoogleSignInExceptionCode.interrupted => const Success(null),
    GoogleSignInExceptionCode.uiUnavailable ||
    GoogleSignInExceptionCode.clientConfigurationError ||
    GoogleSignInExceptionCode.providerConfigurationError => Failure(
      ConflictFailure(
        code: ConflictCodes.providerUnavailable,
        cause: error,
        stackTrace: stackTrace,
      ),
    ),
    GoogleSignInExceptionCode.userMismatch ||
    GoogleSignInExceptionCode.unknownError => Failure(
      ServerFailure(
        code: error.code.name,
        cause: error,
        stackTrace: stackTrace,
      ),
    ),
  };
}

/// The Google window of this build: none without the web client of Google
/// Cloud (`GOOGLE_WEB_CLIENT_ID`) or on the web preview, where the button is
/// hidden. The iPhone client goes only to the iPhone.
ProviderSignIn? googleSignIn(
  AccountConfig config, {
  bool isWeb = kIsWeb,
  TargetPlatform platform = TargetPlatform.android,
}) {
  final serverClientId = config.googleWebClientId;
  if (isWeb || serverClientId == null) return null;
  return GoogleSignInService(
    serverClientId: serverClientId,
    clientId: platform == TargetPlatform.iOS ? config.googleIosClientId : null,
  );
}
