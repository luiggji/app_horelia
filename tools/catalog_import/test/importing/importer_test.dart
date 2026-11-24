import 'dart:convert';
import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  final read = SheetReader().read(
    Workbook.decode(
      File('test/fixtures/demonstracao.xlsx').readAsBytesSync(),
      headerMarkers: headerMarkers,
    ),
  );
  final iris = read.salons.last;
  final bela = read.salons.first;
  final photos = {
    for (final salon in read.salons)
      for (final (i, file) in salon.photoFiles.indexed)
        file: fakePhoto('${salon.slug.length}$i'),
  };

  Future<List<SalonResult>> run(FakeGateway gateway, List<SalonSheet> salons) =>
      Importer(gateway).run(
        salons,
        photos: photos,
        fileName: 'demonstracao.xlsx',
        documentHash: 'b' * 64,
        submit: true,
      );

  test(
    'uploads the photos first, then imports, then deletes what was replaced',
    () async {
      final gateway = FakeGateway()
        ..functions['admin_import_catalog'] = (params) => {
          'establishment_id':
              (params['p_document']! as Map)['establishment'] is Map
              ? ((params['p_document']! as Map)['establishment'] as Map)['id']
              : null,
          'created': true,
          'summary': {'services_created': 3, 'staff_created': 1},
          'replaced_paths': ['old/a.jpg', 'old/a.sm.jpg'],
        };
      gateway.files[mediaBucket]!['old/a.jpg'] = fakePhoto('x').large;
      final result = (await run(gateway, [iris])).single;
      expect(result.ok, isTrue);
      expect(result.created, isTrue);
      expect(result.summary['services_created'], 3);
      expect(result.uploadedPhotos, 1);
      expect(result.deletedFiles, 2);
      expect(gateway.calls.map((c) => c.$1), [
        'admin_get_import_state',
        'admin_import_catalog',
      ]);
      expect(gateway.calls.last.$2['p_submit'], isTrue);
      expect(gateway.uploads, hasLength(2));
      expect(gateway.files[mediaBucket]!.containsKey('old/a.jpg'), isFalse);
      // The document goes as JSON.
      expect(() => jsonEncode(gateway.calls.last.$2), returnsNormally);
    },
  );

  test('a refusal of the database deletes what was just uploaded', () async {
    final gateway = FakeGateway()
      ..functions['admin_import_catalog'] = (_) => RemoteError(
        'import_invalid',
        detail: jsonEncode([
          {
            'sheet': 'Equipe',
            'row': 4,
            'field': 'plan',
            'code': 'staff_limit_reached',
          },
        ]),
        sqlState: 'P0001',
      );
    final result = (await run(gateway, [bela])).single;
    expect(result.ok, isFalse);
    expect(
      result.errors.single.describe(),
      'Equipe, linha 4, coluna plan: staff_limit_reached',
    );
    expect(gateway.uploads, hasLength(28));
    expect(gateway.files[mediaBucket], isEmpty);
  });

  test('a salon created in the app is not taken by the import', () async {
    final gateway = FakeGateway()
      ..functions['admin_get_import_state'] = (_) =>
          const RemoteError('establishment_not_imported', sqlState: 'P0001');
    final result = (await run(gateway, [iris])).single;
    expect(result.errors.single.code, 'establishment_not_imported');
    expect(gateway.uploads, isEmpty);
  });

  test('a failed upload stops the salon and deletes the others', () async {
    final gateway = FakeGateway();
    var count = 0;
    gateway.failUpload = (_) => ++count == 3;
    final result = (await run(gateway, [bela])).single;
    expect(result.errors.single.code, startsWith('upload_failed'));
    expect(gateway.files[mediaBucket], isEmpty);
    expect(gateway.calls.map((c) => c.$1), ['admin_get_import_state']);
  });

  test('the same photos again upload nothing', () async {
    final gateway = FakeGateway();
    final first = await run(gateway, [iris]);
    expect(first.single.ok, isTrue);
    final doc = gateway.calls.last.$2['p_document']! as Map;
    final cover = (doc['establishment']! as Map)['cover']! as Map;
    gateway
      ..uploads.clear()
      ..functions['admin_get_import_state'] = (_) => {
        'establishment_id': (doc['establishment']! as Map)['id'],
        'photos': {
          'cover': {
            'id': 'c',
            'path': cover['path'],
            'source_hash': cover['source_hash'],
          },
        },
      };
    final second = (await run(gateway, [iris])).single;
    expect(second.uploadedPhotos, 0);
    expect(gateway.uploads, isEmpty);
  });
}
