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
  final bela = read.salons.first;
  final photos = {
    for (final (i, file) in bela.photoFiles.indexed) file: fakePhoto('$i'),
  };
  var counter = 0;
  String nextId() =>
      '00000000-0000-4000-8000-${(++counter).toString().padLeft(12, '0')}';

  PlannedImport build(ImportState state) => DocumentBuilder(newId: nextId)
      .build(
        bela,
        state: state,
        photos: photos,
        fileName: 'demonstracao.xlsx',
        documentHash: 'a' * 64,
      );

  test('a new salon gets an id, and every photo is uploaded', () {
    final plan = build(const ImportState());
    final doc = plan.document;
    expect(doc['format_version'], 1);
    expect(doc['statement_version'], '2026-11');
    final est = doc['establishment']! as Map;
    expect(est['id'], plan.establishmentId);
    expect(est['slug'], 'exemplo-bela-flor');
    expect(est['owner_email'], 'dona.belaflor@example.com');
    // The statement takes row 1 of every sheet that cites photos.
    expect(est['source'], {'sheet': 'Salão', 'row': 3});
    expect(
      (est['cover']! as Map)['path'],
      startsWith('${plan.establishmentId}/brand/'),
    );
    // Every photo carries the declaration (owner's decision of 26/11/2026).
    expect((est['cover']! as Map)['authorization'], isTrue);
    expect(est.containsKey('logo'), isFalse);
    // Cover, 4 service photos, 3 staff photos, 6 gallery and portfolio.
    expect(plan.photoCount, 14);
    expect(
      plan.uploads.map((u) => u.path).where((p) => p.endsWith('.sm.jpg')),
      hasLength(14),
    );
  });

  test('has the keys of the contract for services, staff and photos', () {
    final doc = build(const ImportState()).document;
    final progressiva = (doc['services']! as List)[1] as Map;
    expect(progressiva['key'], 'S02');
    expect(progressiva['niche'], 'cabelo');
    expect(progressiva['service_type'], 'Progressiva e alisamento');
    expect((progressiva['variants'] as List).first, {
      'key': 'S02-O1',
      'name': 'Curto',
      'duration_minutes': 120,
      'price_cents': 18000,
    });
    expect((progressiva['photo'] as Map)['path'], contains('/services/'));
    expect((progressiva['photo'] as Map)['authorization'], isTrue);
    final gallery = (doc['photos']! as List).first as Map;
    expect(gallery['kind'], 'gallery');
    expect(gallery['authorization'], isTrue);
    final ana = (doc['staff']! as List).first as Map;
    expect(ana['is_owner'], isTrue);
    expect(ana['authorization'], isTrue);
    expect(ana['service_keys'], ['S01', 'S02', 'S03']);
    expect((ana['photo'] as Map)['path'], contains('/staff/${ana['id']}/'));
    final portfolio = (doc['photos']! as List)[3] as Map;
    expect(portfolio['kind'], 'portfolio');
    expect(portfolio['staff_key'], 'P01');
    expect(portfolio['service_key'], 'S01');
    expect(portfolio['authorization'], isTrue);
    expect(portfolio['path'], contains('/staff/${ana['id']}/'));
    // The statement takes row 1 and the header row 2 (Q8a).
    expect(portfolio['source'], {'sheet': 'Fotos', 'row': 6});
  });

  test('a known photo with the same source keeps its path; another is new', () {
    final first = build(const ImportState());
    final doc = first.document;
    final cover = (doc['establishment']! as Map)['cover']! as Map;
    final ana = (doc['staff']! as List).first as Map;
    final state = ImportState(
      establishmentId: first.establishmentId,
      staff: {'P01': ana['id']! as String},
      photos: {
        'cover': StatePhoto(
          'c1',
          cover['path']! as String,
          cover['source_hash'] as String?,
        ),
        'F01': const StatePhoto('f1', 'old/gallery/x.jpg', 'outro'),
      },
    );
    final again = build(state);
    final againCover =
        (again.document['establishment']! as Map)['cover']! as Map;
    expect(againCover['path'], cover['path']);
    expect(again.uploads.map((u) => u.path), isNot(contains(cover['path'])));
    final f01 = (again.document['photos']! as List).first as Map;
    expect(f01['path'], isNot('old/gallery/x.jpg'));
    expect(again.photoCount, 13);
    expect(((again.document['staff']! as List).first as Map)['id'], ana['id']);
  });

  test('ImportState reads the answer of admin_get_import_state', () {
    final state = ImportState.fromJson({
      'establishment_id': 'e1',
      'services': {'S01': 's1'},
      'staff': {'P01': 'p1'},
      'photos': {
        'F01': {
          'id': 'f1',
          'path': 'e1/gallery/a.jpg',
          'source_hash': 'h',
          'taken_down': true,
        },
      },
    });
    expect(state.establishmentId, 'e1');
    expect(state.services, {'S01': 's1'});
    expect(state.photos['F01']?.takenDown, isTrue);
    expect(ImportState.fromJson(null).establishmentId, isNull);
  });
}
