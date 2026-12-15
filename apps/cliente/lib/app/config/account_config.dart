import 'package:flutter/foundation.dart';

/// Keys of the sign-in and the legal pages, read from the build config file
/// (`--dart-define-from-file=config/<flavor>.json`; spec 003, plan "Onde vai
/// cada chave").
///
/// They are public values: the Google client ids ship inside every app that
/// signs in with Google, and the legal pages are public. An empty value
/// becomes `null`, so a build without them still runs: "Continuar com
/// Google" says it is not available and suggests the code
/// (contracts/auth-config.md), and the legal links open the "Em breve"
/// notice.
@immutable
class AccountConfig {
  const AccountConfig({
    this.googleWebClientId,
    this.googleIosClientId,
    this.termsUrl,
    this.privacyUrl,
  });

  /// Builds the config from raw values, turning blank ones into `null`. A
  /// legal address that is not `https` is dropped too, so the app never opens
  /// a page it cannot trust.
  factory AccountConfig.fromValues({
    String googleWebClientId = '',
    String googleIosClientId = '',
    String termsUrl = '',
    String privacyUrl = '',
  }) => AccountConfig(
    googleWebClientId: _orNull(googleWebClientId),
    googleIosClientId: _orNull(googleIosClientId),
    termsUrl: _httpsOrNull(termsUrl),
    privacyUrl: _httpsOrNull(privacyUrl),
  );

  /// Reads `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `TERMS_URL` and
  /// `PRIVACY_URL` from the build defines.
  ///
  /// The analyzer sees each define as empty, the default; the build may not.
  // ignore_for_file: avoid_redundant_argument_values
  factory AccountConfig.fromEnvironment() => AccountConfig.fromValues(
    googleWebClientId: const String.fromEnvironment(googleWebClientIdKey),
    googleIosClientId: const String.fromEnvironment(googleIosClientIdKey),
    termsUrl: const String.fromEnvironment(termsUrlKey),
    privacyUrl: const String.fromEnvironment(privacyUrlKey),
  );

  static const String googleWebClientIdKey = 'GOOGLE_WEB_CLIENT_ID';
  static const String googleIosClientIdKey = 'GOOGLE_IOS_CLIENT_ID';
  static const String termsUrlKey = 'TERMS_URL';
  static const String privacyUrlKey = 'PRIVACY_URL';

  /// The web client of Google Cloud, the `serverClientId` of the Google
  /// window, whose id token Supabase Auth checks (research R13).
  final String? googleWebClientId;

  /// The iPhone client of Google Cloud (Apple phase).
  final String? googleIosClientId;

  /// The page of the Terms of Use.
  final Uri? termsUrl;

  /// The page of the Privacy Policy.
  final Uri? privacyUrl;

  /// Whether the Google button can work in this build.
  bool get googleEnabled => googleWebClientId != null;

  static String? _orNull(String value) {
    final clean = value.trim();
    return clean.isEmpty ? null : clean;
  }

  static Uri? _httpsOrNull(String value) {
    final clean = _orNull(value);
    if (clean == null) return null;
    final uri = Uri.tryParse(clean);
    return uri != null && uri.scheme == 'https' && uri.hasAuthority
        ? uri
        : null;
  }

  /// Never prints the ids.
  @override
  String toString() =>
      'AccountConfig(google: $googleEnabled, terms: ${termsUrl != null}, '
      'privacy: ${privacyUrl != null})';
}
