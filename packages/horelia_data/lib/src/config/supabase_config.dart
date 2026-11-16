import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Where the app finds its Supabase project, per environment.
///
/// The values come from `--dart-define-from-file=config/<env>.json`
/// (CLAUDE.md, section 6) with the keys [urlKey] and [publishableKeyKey]. The
/// app only ever knows the public key: a secret key (`sb_secret_…` or a legacy
/// JWT with the `service_role` role) is refused before anything starts.
@immutable
class SupabaseConfig {
  /// Validates the values and builds the config.
  ///
  /// Throws an [ArgumentError] for a missing value, a URL that is not HTTPS
  /// (local addresses for development are allowed) or a secret key. These are
  /// setup mistakes, so the app should fail at start, not later.
  factory SupabaseConfig({
    required String url,
    required String publishableKey,
  }) {
    final cleanUrl = url.trim();
    final cleanKey = publishableKey.trim();
    if (cleanUrl.isEmpty) {
      throw ArgumentError.value(url, 'url', 'is missing');
    }
    final uri = Uri.tryParse(cleanUrl);
    if (uri == null || !uri.hasAuthority || !_allowedScheme(uri)) {
      throw ArgumentError.value(
        url,
        'url',
        'must be https (http only for local development)',
      );
    }
    if (cleanKey.isEmpty) {
      throw ArgumentError.value('', 'publishableKey', 'is missing');
    }
    if (isSecretKey(cleanKey)) {
      throw ArgumentError(
        'publishableKey is a secret key. The app only takes the publishable '
        '(or legacy anon) key; the secret key never leaves the server.',
      );
    }
    return SupabaseConfig._(cleanUrl, cleanKey);
  }

  /// Reads the config given to the build with `--dart-define-from-file`.
  factory SupabaseConfig.fromEnvironment() => SupabaseConfig(
    url: const String.fromEnvironment(urlKey),
    publishableKey: const String.fromEnvironment(publishableKeyKey),
  );

  const SupabaseConfig._(this.url, this.publishableKey);

  /// The define with the project URL.
  static const String urlKey = 'SUPABASE_URL';

  /// The define with the publishable key.
  static const String publishableKeyKey = 'SUPABASE_PUBLISHABLE_KEY';

  // Hosts the emulators and simulators use to reach the computer.
  static const Set<String> _localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};

  static bool _allowedScheme(Uri uri) =>
      uri.scheme == 'https' ||
      (uri.scheme == 'http' && _localHosts.contains(uri.host));

  /// Whether [key] is a secret key: the new `sb_secret_` keys or a legacy JWT
  /// whose role is `service_role`.
  static bool isSecretKey(String key) {
    if (key.startsWith('sb_secret_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      return claims is Map && claims['role'] == 'service_role';
    } on FormatException {
      return false;
    }
  }

  /// The project URL, such as `https://<ref>.supabase.co`.
  final String url;

  /// The publishable (public) key of the project.
  final String publishableKey;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SupabaseConfig &&
          other.url == url &&
          other.publishableKey == publishableKey;

  @override
  int get hashCode => Object.hash(url, publishableKey);

  /// Shows the URL only; the key stays out of logs.
  @override
  String toString() => 'SupabaseConfig($url)';
}
