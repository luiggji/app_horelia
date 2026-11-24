import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

void main() {
  final bytes = writeCatalogWorkbook();
  final workbook = Workbook.decode(bytes, headerMarkers: headerMarkers);

  test('has every sheet of the contract, the lists and the help', () {
    for (final spec in dataSheets) {
      final table = workbook.table(spec.name);
      expect(table, isNotNull, reason: spec.name);
      expect(table!.columns, [for (final c in spec.columns) c.key]);
      expect(table.rows, isEmpty);
    }
    expect(workbook.table(listsSheetName), isNotNull);
    expect(workbook.table(helpSheetName), isNotNull);
  });

  test('puts the statement of the photos above "Equipe" and "Fotos"', () {
    final archive = ZipDecoder().decodeBytes(bytes);
    final strings = utf8.decode(
      archive.findFile('xl/sharedStrings.xml')!.content as List<int>,
    );
    expect(strings, contains('para publicá-la na Horélia'));
    expect(strings, contains('versão 2026-11'));
  });

  test('offers dropdown lists, the taxonomy from the Listas sheet', () {
    final archive = ZipDecoder().decodeBytes(bytes);
    final sheets = [
      for (final file in archive.files)
        if (file.name.startsWith('xl/worksheets/sheet'))
          String.fromCharCodes(file.content as List<int>),
    ];
    final validations = sheets.join().split('<dataValidation ').length - 1;
    expect(validations, greaterThanOrEqualTo(15));
    expect(sheets.join(), contains('Listas'));
  });

  test('an empty template has no salon yet', () {
    final read = SheetReader().read(workbook);
    expect(read.salons, isEmpty);
    expect(read.issues.single.code, 'salon_missing');
  });
}
