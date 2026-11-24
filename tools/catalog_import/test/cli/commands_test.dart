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
      connect: (env, terminal, {email}) async {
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
      '  - Serviços, linha 4, coluna preco: price_required',
      '  - Fotos, linha 11, coluna arquivo: photo_not_found',
    ]);
  });

  test('import: checks, uploads and imports each salon', () async {
    gateway.functions['admin_import_catalog'] = (params) => {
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
      '--submit',
    ]);
    expect(code, 0);
    expect(
      gateway.calls.where((c) => c.$1 == 'admin_import_catalog'),
      hasLength(3),
    );
    expect(terminal.lines.last, startsWith('exemplo-iris: criado'));
    expect(gateway.closed, isTrue);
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

  test('plan, approve and publish call the functions of the admin', () async {
    gateway.tables['establishments'] = [
      {'id': 'e1', 'slug': 'exemplo-iris', 'name': 'Ateliê Íris'},
    ];
    expect(
      await runner.run([
        'plan',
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
      await runner.run(['approve', '--env', 'local', '--slug', 'exemplo-iris']),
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
        'Confirmado pela dona por WhatsApp',
      ]),
      0,
    );
    expect(gateway.calls.map((c) => c.$1), [
      'admin_set_establishment_plan',
      'approve_establishment',
      'admin_set_listed',
    ]);
    expect(gateway.calls.last.$2, {
      'p_establishment_id': 'e1',
      'p_listed': true,
      'p_reason': 'Confirmado pela dona por WhatsApp',
    });
    expect(
      await runner.run(['approve', '--env', 'local', '--slug', 'nao-existe']),
      78,
    );
  });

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
      connect: (env, terminal, {email}) async => gateway,
    );
    gateway.files[mediaBucket]!['x.jpg'] = fakePhoto('1').large;
    expect(await runner.run(['reconcile', '--env', 'local']), 0);
    expect(gateway.files[mediaBucket]!.keys, ['x.jpg']);
    expect(terminal.lines.last, 'Nada foi feito.');
  });

  test('a command without --env is a usage error', () async {
    expect(await runner.run(['list', '--slug', 'x']), 64);
  });
}
