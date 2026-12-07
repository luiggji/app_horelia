import 'dart:convert';
import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

String jwt(Map<String, Object> payload) =>
    'eyJhbGciOiJIUzI1NiJ9.'
    '${base64Url.encode(utf8.encode(jsonEncode(payload))).replaceAll('=', '')}'
    '.assinatura';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('repo');
    Directory('${root.path}/apps/cliente/config').createSync(recursive: true);
  });
  tearDown(() => root.deleteSync(recursive: true));

  void config(String env, Map<String, Object> json) =>
      File('${root.path}/apps/cliente/config/$env.json')
          .writeAsStringSync(jsonEncode(json));

  test('reads the address and the publishable key of the app config', () {
    config('local', {
      'SUPABASE_URL': 'http://127.0.0.1:54321/',
      'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_local',
    });
    final project = ProjectConfig.load('local', repositoryRoot: root.path);
    expect(project.url, 'http://127.0.0.1:54321');
    expect(project.key, 'sb_publishable_local');
    expect(
      findRepositoryRoot('${root.path}/apps/cliente/config'),
      root.absolute.path,
    );
  });

  test('the Turnstile page carries the site key (spec 010, ADR-0039)', () {
    config('stg', {
      'SUPABASE_URL': 'https://x.supabase.co',
      'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_x',
      'TURNSTILE_PAGE_URL': 'https://negocios.pages.dev/turnstile.html',
      'TURNSTILE_SITE_KEY': '1x00000000000000000000AA',
    });
    final project = ProjectConfig.load('stg', repositoryRoot: root.path);
    expect(
      project.turnstilePage.toString(),
      'https://negocios.pages.dev/turnstile.html'
      '?sitekey=1x00000000000000000000AA',
    );
    final fromEnvironment = ProjectConfig.load(
      'stg',
      repositoryRoot: root.path,
      environment: {'HORELIA_TURNSTILE_SITE_KEY': ''},
    );
    expect(fromEnvironment.turnstilePage, isNull);
  });

  test('without the page or the key, no Turnstile token is asked', () {
    config('local', {
      'SUPABASE_URL': 'http://127.0.0.1:54321',
      'SUPABASE_PUBLISHABLE_KEY': 'sb_publishable_local',
      'TURNSTILE_SITE_KEY': '1x00000000000000000000AA',
    });
    final project = ProjectConfig.load('local', repositoryRoot: root.path);
    expect(project.turnstilePage, isNull);
  });

  test('the environment takes the place of the file', () {
    final project = ProjectConfig.load(
      'stg',
      repositoryRoot: root.path,
      environment: {
        'HORELIA_SUPABASE_URL': 'https://x.supabase.co',
        'HORELIA_SUPABASE_PUBLISHABLE_KEY': jwt({'role': 'anon'}),
      },
    );
    expect(project.url, 'https://x.supabase.co');
  });

  test('refuses a secret key, in either format', () {
    config('stg', {
      'SUPABASE_URL': 'https://x.supabase.co',
      'SUPABASE_PUBLISHABLE_KEY': 'sb_secret_abc',
    });
    expect(
      () => ProjectConfig.load('stg', repositoryRoot: root.path),
      throwsA(isA<ConfigError>()),
    );
    expect(ProjectConfig.isSecretKey(jwt({'role': 'service_role'})), isTrue);
    expect(ProjectConfig.isSecretKey(jwt({'role': 'anon'})), isFalse);
    expect(ProjectConfig.isSecretKey('sb_publishable_x'), isFalse);
  });

  test('says what to create when there is no config', () {
    expect(
      () => ProjectConfig.load('local', repositoryRoot: root.path),
      throwsA(
        isA<ConfigError>().having(
          (e) => e.message,
          'message',
          contains('local.json'),
        ),
      ),
    );
    expect(
      () => ProjectConfig.load('../x', repositoryRoot: root.path),
      throwsA(isA<ConfigError>()),
    );
  });
}
