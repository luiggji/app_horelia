import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// The project the tool talks to: its address and its publishable key,
/// never a secret one (ADR-0028).
class ProjectConfig {
  /// The project at [url] with the publishable [key], and the page of the
  /// Turnstile widget at [turnstilePageUrl] with the [turnstileSiteKey]
  /// (spec 010, ADR-0039; both empty while the CAPTCHA is off).
  const ProjectConfig(
    this.env,
    this.url,
    this.key, {
    this.turnstilePageUrl = '',
    this.turnstileSiteKey = '',
  });

  /// Reads `apps/cliente/config/<env>.json` (the same file of the app,
  /// outside git) under [repositoryRoot], with `HORELIA_SUPABASE_URL` and
  /// `HORELIA_SUPABASE_PUBLISHABLE_KEY` of [environment] taking its place
  /// when set. The same for `TURNSTILE_PAGE_URL` and `TURNSTILE_SITE_KEY`
  /// (`HORELIA_TURNSTILE_PAGE_URL`, `HORELIA_TURNSTILE_SITE_KEY`). Refuses a
  /// secret key.
  factory ProjectConfig.load(
    String env, {
    required String repositoryRoot,
    Map<String, String> environment = const {},
  }) {
    if (!RegExp(r'^[a-z]+$').hasMatch(env)) {
      throw ConfigError('ambiente inválido: $env');
    }
    var url = environment['HORELIA_SUPABASE_URL'];
    var key = environment['HORELIA_SUPABASE_PUBLISHABLE_KEY'];
    var page = environment['HORELIA_TURNSTILE_PAGE_URL'];
    var siteKey = environment['HORELIA_TURNSTILE_SITE_KEY'];
    final file = File(
      p.join(repositoryRoot, 'apps', 'cliente', 'config', '$env.json'),
    );
    if ((url == null || key == null || page == null || siteKey == null) &&
        file.existsSync()) {
      final json = jsonDecode(file.readAsStringSync());
      if (json is Map) {
        url ??= json['SUPABASE_URL'] as String?;
        key ??= json['SUPABASE_PUBLISHABLE_KEY'] as String?;
        page ??= json['TURNSTILE_PAGE_URL'] as String?;
        siteKey ??= json['TURNSTILE_SITE_KEY'] as String?;
      }
    }
    if (url == null || url.isEmpty || key == null || key.isEmpty) {
      throw ConfigError(
        'sem endereço ou chave publicável para "$env": crie ${file.path} a '
        'partir do dev.example.json',
      );
    }
    if (isSecretKey(key)) {
      throw const ConfigError(
        'a chave do arquivo é secreta: a ferramenta usa só a chave '
        'publicável',
      );
    }
    return ProjectConfig(
      env,
      url.replaceFirst(RegExp(r'/+$'), ''),
      key,
      turnstilePageUrl: (page ?? '').trim(),
      turnstileSiteKey: (siteKey ?? '').trim(),
    );
  }

  /// The name of the environment (`local`, `stg`).
  final String env;

  /// The address of the project.
  final String url;

  /// The publishable (or anon) key.
  final String key;

  /// The address of `turnstile.html` (published with Horélia Negócios);
  /// empty while the site is not live.
  final String turnstilePageUrl;

  /// The site key of the Turnstile widget (public); empty turns it off.
  final String turnstileSiteKey;

  /// The page the admin opens to get a Turnstile token, with the site key
  /// in the address (contracts/web-e-avisos.md); `null` when either is
  /// empty, and then the code is asked without a token.
  Uri? get turnstilePage {
    if (turnstilePageUrl.isEmpty || turnstileSiteKey.isEmpty) return null;
    final page = Uri.parse(turnstilePageUrl);
    return page.replace(
      queryParameters: {...page.queryParameters, 'sitekey': turnstileSiteKey},
    );
  }

  /// Whether [key] is a secret key: `sb_secret_...` or a JWT of the
  /// `service_role`.
  static bool isSecretKey(String key) {
    if (key.startsWith('sb_secret_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final json = jsonDecode(payload);
      return json is Map && json['role'] == 'service_role';
    } on FormatException {
      return false;
    }
  }
}

/// A configuration the tool cannot use.
class ConfigError implements Exception {
  /// A refusal with [message].
  const ConfigError(this.message);

  /// What is wrong, for the admin.
  final String message;

  @override
  String toString() => message;
}

/// The root of the repository: the first folder above [start] with
/// `apps/cliente`.
String findRepositoryRoot(String start) {
  var dir = Directory(start).absolute;
  while (true) {
    if (Directory(p.join(dir.path, 'apps', 'cliente')).existsSync()) {
      return dir.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) return start;
    dir = parent;
  }
}
