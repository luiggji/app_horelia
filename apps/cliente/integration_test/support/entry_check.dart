import 'package:horelia_cliente/app/config/turnstile_config.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/auth/auth_di.dart';

/// The public test keys of the Turnstile site (Cloudflare, "Testing"):
/// they work on any address, the local stack included, and answer the
/// same every time. Never a real key here.
abstract final class TurnstileTestKeys {
  /// Always passes: hands over the dummy token, which the test secret key
  /// of the local Auth accepts (T112).
  static const String alwaysPasses = '1x00000000000000000000AA';

  /// Always fails: the page answers with an error.
  static const String alwaysFails = '2x00000000000000000000AB';
}

/// Where `turnstile.html` is served for the end-to-end tests
/// (`TURNSTILE_PAGE_URL` of `config/e2e.json`, the Negócios of the local
/// stack as the phone reaches it).
const String _pageUrl = String.fromEnvironment(TurnstileConfig.pageUrlKey);

/// Puts the entry check of [siteKey] in place of the one of the build, for
/// the screens opened from now on. Fails when `config/e2e.json` has no
/// `TURNSTILE_PAGE_URL`: E75 needs the page served and the CAPTCHA of the
/// local Auth on (spec 010, T112).
Future<void> useTurnstileKey(String siteKey) async {
  final config = TurnstileConfig.fromValues(
    siteKey: siteKey,
    pageUrl: _pageUrl,
  );
  if (!config.enabled) {
    throw StateError(
      'E75 needs TURNSTILE_PAGE_URL in config/e2e.json, with turnstile.html '
      'served and the CAPTCHA of the local Auth on (spec 010, T112).',
    );
  }
  await registerEntryCheck(getIt, config);
}
