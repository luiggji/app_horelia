import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// The project the tool talks to: its address and its publishable key,
/// never a secret one (ADR-0028).
class ProjectConfig {
  /// The project at [url] with the publishable [key].
  const ProjectConfig(this.env, this.url, this.key);

  /// Reads `apps/cliente/config/<env>.json` (the same file of the app,
  /// outside git) under [repositoryRoot], with `HORELIA_SUPABASE_URL` and
  /// `HORELIA_SUPABASE_PUBLISHABLE_KEY` of [environment] taking its place
  /// when set. Refuses a secret key.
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
    final file = File(
      p.join(repositoryRoot, 'apps', 'cliente', 'config', '$env.json'),
    );
    if ((url == null || key == null) && file.existsSync()) {
      final json = jsonDecode(file.readAsStringSync());
      if (json is Map) {
        url ??= json['SUPABASE_URL'] as String?;
        key ??= json['SUPABASE_PUBLISHABLE_KEY'] as String?;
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
    return ProjectConfig(env, url.replaceFirst(RegExp(r'/+$'), ''), key);
  }

  /// The name of the environment (`local`, `stg`).
  final String env;

  /// The address of the project.
  final String url;

  /// The publishable (or anon) key.
  final String key;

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
