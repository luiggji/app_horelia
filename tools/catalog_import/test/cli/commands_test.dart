import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  late final String photos;
  late FakeTerminal terminal;
  late FakeGateway gateway;
  late CatalogCommandRunner runner;

  setUpAll(() => photos = examplePhotoFolder().path);
  tearDownAll(() => Directory(photos).deleteSync(recursive: true));

  setUp(() {
    terminal = FakeTerminal(['s']);
    gateway = FakeGateway();
    runner = CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async {
        expect(env, 'local');
        return gateway;
      },
    );
  });

  test('check: the example sheet has no error (quickstart, step 2)', () async {
    final code = await runner.run([
      'check',
      '--sheet',
      'test/fixtures/demonstracao.xlsx',
      '--photos',
      photos,
    ]);
    expect(code, 0);
    expect(terminal.lines.last, startsWith('Nenhum erro: 3 salão(ões)'));
  });

  test('check: the sheet with errors lists them and sends nothing', () async {
    final code = await runner.run([
      'check',
      '--sheet',
      'test/fixtures/demonstracao-com-erros.xlsx',
      '--photos',
      photos,
    ]);
    expect(code, 1);
    expect(terminal.warnings, [
      '3 erro(s); nada foi enviado:',
      '  - Horários, linha 24, coluna fecha: invalid_time_range',
      '  - Serviços, linha 5, coluna preco: price_required',
      '  - Fotos, linha 11, coluna arquivo: photo_not_found',
    ]);
  });

  test('import: checks, uploads and imports each salon', () async {
    gateway.functions['admin_import_salon_catalog'] = (params) => {
      'created': true,
      'summary': {'services_created': 1},
      'replaced_paths': <String>[],
    };
    final code = await runner.run([
      'import',
      '--env',
      'local',
      '--sheet',
      'test/fixtures/demonstracao.xlsx',
      '--photos',
      photos,
    ]);
    expect(code, 0);
    expect(
      gateway.calls.where((c) => c.$1 == 'admin_import_salon_catalog'),
      hasLength(3),
    );
    expect(terminal.lines.last, startsWith('exemplo-iris: criado'));
    expect(gateway.closed, isTrue);
  });

  test(
    'import --submit stops at once: the owner sends (spec 010, FR-003)',
    () async {
      final code = await runner.run([
        'import',
        '--env',
        'local',
        '--sheet',
        'test/fixtures/demonstracao.xlsx',
        '--photos',
        photos,
        '--submit',
      ]);
      expect(code, 64);
      expect(terminal.warnings.single, contains('é a dona'));
      expect(gateway.calls, isEmpty);
      expect(gateway.uploads, isEmpty);
    },
  );

  test('publish without --off stops: turning the listing on is the '
      "owner's (spec 010, FR-003)", () async {
    final code = await runner.run([
      'publish',
      '--env',
      'local',
      '--slug',
      'exemplo-iris',
      '--reason',
      'Confirmado pela dona por WhatsApp',
    ]);
    expect(code, 64);
    expect(terminal.warnings.single, contains('é da dona'));
    expect(gateway.calls, isEmpty);
  });

  test('import: the sheet with errors never reaches the database', () async {
    final code = await runner.run([
      'import',
      '--env',
      'local',
      '--sheet',
      'test/fixtures/demonstracao-com-erros.xlsx',
      '--photos',
      photos,
    ]);
    expect(code, 1);
    expect(gateway.calls, isEmpty);
  });

  test('template writes the model', () async {
    final dir = Directory.systemTemp.createTempSync('template');
    addTearDown(() => dir.deleteSync(recursive: true));
    final code = await runner.run([
      'template',
      '--out',
      '${dir.path}/catalogo-horelia.xlsx',
    ]);
    expect(code, 0);
    expect(
      File('${dir.path}/catalogo-horelia.xlsx').lengthSync(),
      greaterThan(0),
    );
  });

  test(
    'plan, approve and publish --off call the functions of the admin',
    () async {
      gateway.tables['establishments'] = [
        {'id': 'e1', 'slug': 'exemplo-iris', 'name': 'Ateliê Íris'},
      ];
      expect(
        await runner.run([
          'plan',
          'set',
          '--env',
          'local',
          '--slug',
          'exemplo-iris',
          '--plan',
          'flor',
        ]),
        0,
      );
      expect(
        await runner.run([
          'approve',
          '--env',
          'local',
          '--slug',
          'exemplo-iris',
        ]),
        0,
      );
      expect(
        await runner.run([
          'publish',
          '--env',
          'local',
          '--slug',
          'exemplo-iris',
          '--reason',
          ' Fotos de outro salão no perfil ',
          '--off',
        ]),
        0,
      );
      expect(gateway.calls.map((c) => c.$1), [
        'admin_set_establishment_plan',
        'get_establishment_review',
        'approve_establishment',
        'admin_set_listed',
      ]);
      expect(gateway.calls.last.$2, {
        'p_establishment_id': 'e1',
        'p_listed': false,
        'p_reason': 'Fotos de outro salão no perfil',
      });
      expect(
        await runner.run(['approve', '--env', 'local', '--slug', 'nao-existe']),
        78,
      );
    },
  );

  test(
    'takedown moves both files to catalog-held; restore brings them back',
    () async {
      gateway
        ..tables['catalog_photos'] = [
          {'id': 'f1', 'path': 'e/gallery/a.jpg', 'deleted_at': null},
        ]
        ..files[mediaBucket]!.addAll({
          'e/gallery/a.jpg': fakePhoto('1').large,
          'e/gallery/a.sm.jpg': fakePhoto('1').small,
        });
      expect(
        await runner.run([
          'takedown',
          '--env',
          'local',
          '--photo',
          'f1',
          '--reason',
          'Foto de outro salão',
        ]),
        0,
      );
      expect(gateway.calls.single.$1, 'admin_take_down_photo');
      expect(gateway.files[mediaBucket], isEmpty);
      expect(gateway.files[heldBucket]!.keys, hasLength(2));
      expect(
        await runner.run(['restore', '--env', 'local', '--photo', 'f1']),
        0,
      );
      expect(gateway.files[heldBucket], isEmpty);
      expect(gateway.files[mediaBucket]!.keys, hasLength(2));
      expect(await runner.run(['restore', '--env', 'local']), 64);
    },
  );

  test('reconcile asks before it changes anything', () async {
    gateway.functions['admin_plan_media_reconcile'] = (_) => [
      {
        'action': 'delete',
        'bucket': mediaBucket,
        'name': 'x.jpg',
        'reason': 'unregistered',
      },
    ];
    gateway.files[mediaBucket]!['x.jpg'] = fakePhoto('1').large;
    expect(await runner.run(['reconcile', '--env', 'local']), 0);
    expect(gateway.files[mediaBucket], isEmpty);
    expect(terminal.lines.last, 'Apagados 1, guardados 0, devolvidos 0.');

    terminal = FakeTerminal(['n']);
    runner = CatalogCommandRunner(
      terminal: terminal,
      connect: (env, terminal, {email, enrolling = false}) async => gateway,
    );
    gateway.files[mediaBucket]!['x.jpg'] = fakePhoto('1').large;
    expect(await runner.run(['reconcile', '--env', 'local']), 0);
    expect(gateway.files[mediaBucket]!.keys, ['x.jpg']);
    expect(terminal.lines.last, 'Nada foi feito.');
  });

  test('a command without --env is a usage error', () async {
    expect(await runner.run(['list', '--slug', 'x']), 64);
  });

  group('salon edits in Horélia Negócios (spec 009, US-099)', () {
    final sheet = ['--sheet', 'test/fixtures/demonstracao.xlsx'];

    void editedSalon(String slug) =>
        gateway.functions['admin_get_import_state'] = (params) =>
            params['p_slug'] == slug
            ? {
                'establishment_id': 'e-$slug',
                'salon_edited_at': '2026-12-12T14:30:00Z',
              }
            : null;

    test('import without the option stops that salon, the others go', () async {
      editedSalon('exemplo-iris');
      gateway.functions['admin_import_salon_catalog'] = (_) => {
        'created': true,
        'summary': {'services_created': 1},
        'replaced_paths': <String>[],
      };
      final code = await runner.run([
        'import',
        '--env',
        'local',
        ...sheet,
        '--photos',
        photos,
      ]);
      expect(code, 1);
      const stopped =
          'exemplo-iris: nada foi gravado. O salão edita pelo Negócios desde '
          '12/12/2026. Para substituir, rode de novo com '
          '--replace-salon-edits.';
      expect(terminal.warnings, [stopped]);
      final imports = gateway.calls.where(
        (c) => c.$1 == 'admin_import_salon_catalog',
      );
      expect(imports, hasLength(2));
      expect(
        imports.every((c) => c.$2['p_replace_salon_edits'] == false),
        isTrue,
      );
      expect(
        gateway.uploads.where((u) => u.contains('e-exemplo-iris')),
        isEmpty,
      );
    });

    test('import with --replace-salon-edits shows the new summary', () async {
      editedSalon('exemplo-iris');
      gateway.functions['admin_import_salon_catalog'] = (params) =>
          (params['p_document']! as Map)['establishment'] is Map &&
              ((params['p_document']! as Map)['establishment'] as Map)['id'] ==
                  'e-exemplo-iris'
          ? {
              'created': false,
              'summary': {
                'services_updated': 1,
                'time_off_released': 2,
                'blocks_released': 0,
                'replaced_salon_edits': true,
                'salon_edited_at': '2026-12-12T14:30:00Z',
              },
              'replaced_paths': <String>[],
            }
          : {
              'created': true,
              'summary': {'services_created': 1},
              'replaced_paths': <String>[],
            };
      final code = await runner.run([
        'import',
        '--env',
        'local',
        ...sheet,
        '--photos',
        photos,
        '--replace-salon-edits',
      ]);
      const replaced =
          '  substituiu o que o salão mudou pelo Negócios desde 12/12/2026 '
          '(fica no histórico).';
      expect(code, 0);
      expect(terminal.warnings, isEmpty);
      expect(
        gateway.calls
            .where((c) => c.$1 == 'admin_import_salon_catalog')
            .every((c) => c.$2['p_replace_salon_edits'] == true),
        isTrue,
      );
      expect(terminal.lines.sublist(terminal.lines.length - 2), [
        startsWith(
          'exemplo-iris: atualizado: services_updated 1, '
          'time_off_released 2;',
        ),
        replaced,
      ]);
    });

    test('check with --env warns about the salon that edits', () async {
      editedSalon('exemplo-dalia');
      final code = await runner.run([
        'check',
        ...sheet,
        '--photos',
        photos,
        '--env',
        'local',
      ]);
      expect(code, 0);
      const notice =
          'exemplo-dalia: O salão edita pelo Negócios desde 12/12/2026. A '
          'importação só grava com --replace-salon-edits.';
      expect(terminal.warnings, [notice]);
      expect(gateway.calls.map((c) => c.$1).toSet(), {
        'admin_get_import_state',
      });
      expect(gateway.closed, isTrue);
    });

    test('check with --env shows the refusal of the state', () async {
      gateway.functions['admin_get_import_state'] = (params) =>
          params['p_slug'] == 'exemplo-iris'
          ? const RemoteError('establishment_not_imported', sqlState: 'P0001')
          : null;
      final code = await runner.run([
        'check',
        ...sheet,
        '--photos',
        photos,
        '--env',
        'local',
      ]);
      expect(code, 1);
      expect(terminal.warnings, [
        'exemplo-iris: a importação vai recusar (establishment_not_imported).',
      ]);
    });

    test('check without --env never signs in', () async {
      editedSalon('exemplo-dalia');
      final code = await runner.run(['check', ...sheet, '--photos', photos]);
      expect(code, 0);
      expect(gateway.calls, isEmpty);
      expect(terminal.warnings, isEmpty);
    });
  });
}
