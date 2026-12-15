import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/config/turnstile_config.dart';

/// The public test key of Turnstile that always passes (Cloudflare,
/// "Testing").
const String _passKey = '1x00000000000000000000AA';

void main() {
  test('both keys on: the page with the site key in its address', () {
    final config = TurnstileConfig.fromValues(
      siteKey: ' $_passKey ',
      pageUrl: 'https://negocios.horelia.test/turnstile.html',
    );

    expect(config.enabled, isTrue);
    expect(
      config.page.toString(),
      'https://negocios.horelia.test/turnstile.html?sitekey=$_passKey',
    );
  });

  test('empty, as in the example files: off (ADR-0039)', () {
    expect(const TurnstileConfig().enabled, isFalse);
    expect(TurnstileConfig.fromEnvironment().enabled, isFalse);
    expect(
      TurnstileConfig.fromValues(
        siteKey: '',
        pageUrl: 'https://negocios.horelia.test/turnstile.html',
      ).page,
      isNull,
    );
  });

  test('a key or an address that cannot be right is off', () {
    const url = 'https://negocios.horelia.test/turnstile.html';
    for (final config in [
      TurnstileConfig.fromValues(siteKey: _passKey, pageUrl: ''),
      TurnstileConfig.fromValues(siteKey: 'short', pageUrl: url),
      TurnstileConfig.fromValues(siteKey: 'a key with spaces!', pageUrl: url),
      TurnstileConfig.fromValues(
        siteKey: _passKey,
        pageUrl: 'http://negocios.horelia.test/turnstile.html',
      ),
      TurnstileConfig.fromValues(siteKey: _passKey, pageUrl: 'turnstile.html'),
    ]) {
      expect(config.enabled, isFalse, reason: '$config');
    }
  });

  test('HTTP only on the local stack, for the end-to-end tests', () {
    expect(
      TurnstileConfig.fromValues(
        siteKey: _passKey,
        pageUrl: 'http://10.0.2.2:8080/turnstile.html',
      ).page.toString(),
      'http://10.0.2.2:8080/turnstile.html?sitekey=$_passKey',
    );
  });

  test('equality and a text without the keys', () {
    expect(
      TurnstileConfig.fromValues(siteKey: _passKey, pageUrl: 'x'),
      const TurnstileConfig(siteKey: _passKey, pageUrl: 'x'),
    );
    expect(
      const TurnstileConfig(siteKey: _passKey, pageUrl: 'x').hashCode,
      const TurnstileConfig(siteKey: _passKey, pageUrl: 'x').hashCode,
    );
    expect(
      const TurnstileConfig(siteKey: _passKey).toString(),
      isNot(contains(_passKey)),
    );
  });
}
