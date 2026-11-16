import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';

/// A legacy JWT key with the given role. The signature is not checked.
String jwtWithRole(String role) {
  String part(Map<String, Object> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'iss': 'supabase', 'role': role})}.signature';
}

void main() {
  const url = 'https://abcdefgh.supabase.co';
  // A fake test value; gitleaks reads any quoted string next to "key".
  const key = 'sb_publishable_abc123'; // gitleaks:allow

  group('SupabaseConfig', () {
    test('accepts an https URL and a publishable key, trimmed', () {
      final config = SupabaseConfig(url: ' $url ', publishableKey: ' $key ');

      expect(config.url, url);
      expect(config.publishableKey, key);
    });

    test('accepts http only for local development addresses', () {
      for (final local in [
        'http://localhost:54321',
        'http://127.0.0.1:54321',
        'http://10.0.2.2:54321',
      ]) {
        expect(
          SupabaseConfig(url: local, publishableKey: key).url,
          local,
          reason: local,
        );
      }
    });

    test('refuses a missing or insecure URL', () {
      for (final bad in [
        '',
        '  ',
        'http://abcdefgh.supabase.co',
        'ftp://x.y',
        'abc',
      ]) {
        expect(
          () => SupabaseConfig(url: bad, publishableKey: key),
          throwsArgumentError,
          reason: bad,
        );
      }
    });

    test('refuses a missing key', () {
      expect(
        () => SupabaseConfig(url: url, publishableKey: ' '),
        throwsArgumentError,
      );
    });

    test('refuses secret keys, new and legacy', () {
      for (final secret in ['sb_secret_abc123', jwtWithRole('service_role')]) {
        expect(
          () => SupabaseConfig(url: url, publishableKey: secret),
          throwsArgumentError,
        );
        expect(SupabaseConfig.isSecretKey(secret), isTrue);
      }
    });

    test('accepts the legacy anon key and keys that are not JWTs', () {
      for (final public in [jwtWithRole('anon'), 'a.b.c', 'a.#.c', key]) {
        expect(SupabaseConfig.isSecretKey(public), isFalse, reason: public);
      }
      expect(
        SupabaseConfig(url: url, publishableKey: jwtWithRole('anon')).url,
        url,
      );
    });

    test('fails at start when the build has no config', () {
      expect(SupabaseConfig.fromEnvironment, throwsArgumentError);
    });

    test('equality, hash code and a toString without the key', () {
      final config = SupabaseConfig(url: url, publishableKey: key);

      expect(config, SupabaseConfig(url: url, publishableKey: key));
      expect(
        config.hashCode,
        SupabaseConfig(url: url, publishableKey: key).hashCode,
      );
      expect(config, isNot(SupabaseConfig(url: url, publishableKey: 'other')));
      expect(config.toString(), 'SupabaseConfig($url)');
      expect(config.toString(), isNot(contains(key)));
    });

    test('names the defines read from the config file', () {
      expect(SupabaseConfig.urlKey, 'SUPABASE_URL');
      expect(SupabaseConfig.publishableKeyKey, 'SUPABASE_PUBLISHABLE_KEY');
    });
  });
}
