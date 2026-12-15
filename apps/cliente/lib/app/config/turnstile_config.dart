import 'package:flutter/foundation.dart';

/// The entry check of the code request (Turnstile, spec 010, ADR-0039),
/// read from the build config file (`--dart-define-from-file=config/<flavor>.json`).
///
/// `TURNSTILE_SITE_KEY` is the public key of the site; `TURNSTILE_PAGE_URL`
/// is the `turnstile.html` published with Horélia Negócios. Both empty (the
/// default) turn the check off and the code is asked for as before: the
/// owner fills them before turning the CAPTCHA on in the Auth (ADR-0039,
/// "Ordem de ligar").
@immutable
class TurnstileConfig {
  const TurnstileConfig({this.siteKey = '', this.pageUrl = ''});

  /// Builds the config from the raw values of the defines, trimmed.
  factory TurnstileConfig.fromValues({
    required String siteKey,
    required String pageUrl,
  }) => TurnstileConfig(siteKey: siteKey.trim(), pageUrl: pageUrl.trim());

  /// Reads `TURNSTILE_SITE_KEY` and `TURNSTILE_PAGE_URL` from the build
  /// defines.
  factory TurnstileConfig.fromEnvironment() => TurnstileConfig.fromValues(
    siteKey: const String.fromEnvironment(siteKeyKey),
    pageUrl: const String.fromEnvironment(pageUrlKey),
  );

  static const String siteKeyKey = 'TURNSTILE_SITE_KEY';
  static const String pageUrlKey = 'TURNSTILE_PAGE_URL';

  /// The format the page itself checks before handing the key to the
  /// widget (`turnstile.js`).
  static final RegExp _siteKeyFormat = RegExp(r'^[0-9A-Za-z_-]{10,64}$');

  /// The public key of the site.
  final String siteKey;

  /// Where `turnstile.html` is published.
  final String pageUrl;

  /// The page with the key in its address, or null when the check is off:
  /// an empty key, or a key or an address that cannot be right. Only HTTPS
  /// (HTTP only on the local stack, for the end-to-end tests).
  Uri? get page {
    if (!_siteKeyFormat.hasMatch(siteKey)) return null;
    final base = Uri.tryParse(pageUrl);
    if (base == null || !base.hasAuthority) return null;
    final local = const {
      'localhost',
      '127.0.0.1',
      '10.0.2.2',
    }.contains(base.host);
    if (base.scheme != 'https' && !(base.scheme == 'http' && local)) {
      return null;
    }
    return base.replace(
      queryParameters: {...base.queryParameters, 'sitekey': siteKey},
    );
  }

  /// Whether the code request goes through the check.
  bool get enabled => page != null;

  @override
  bool operator ==(Object other) =>
      other is TurnstileConfig &&
      other.siteKey == siteKey &&
      other.pageUrl == pageUrl;

  @override
  int get hashCode => Object.hash(siteKey, pageUrl);

  @override
  String toString() => 'TurnstileConfig(enabled: $enabled)';
}
