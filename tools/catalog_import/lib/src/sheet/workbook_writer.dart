import 'package:excel_community/excel_community.dart' as xl;
import 'package:horelia_catalog_import/src/sheet/layout.dart';
import 'package:horelia_catalog_import/src/sheet/taxonomy.dart';
import 'package:horelia_catalog_import/src/sheet/vocabulary.dart';
import 'package:horelia_catalog_import/src/sheet/workbook.dart';

/// The name of the sheet with the long lists of choice.
const String listsSheetName = 'Listas';

/// The name of the sheet that explains every column.
const String helpSheetName = 'Como preencher';

/// How many rows below the header take the dropdown lists.
const int listRows = 300;

/// Writes the template `catalogo-horelia.xlsx` (`template`) or a filled
/// sheet ([rows] by sheet name, each row by column key, for the examples
/// of the tests): the data sheets with their headers, the authorization
/// statement above the sheets that cite photos, the dropdown lists, the
/// "Listas" sheet with the taxonomy and the "Como preencher" sheet.
List<int> writeCatalogWorkbook({
  Map<String, List<Map<String, Object?>>> rows = const {},
}) {
  final excel = xl.Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet();
  final bold = xl.CellStyle(bold: true);

  for (final spec in dataSheets) {
    final sheet = excel[spec.name];
    var headerRow = 0;
    if (spec.statement) {
      sheet.appendRow([
        xl.TextCellValue(
          '$authorizationStatement (versão $authorizationStatementVersion)',
        ),
      ]);
      sheet.cell(xl.CellIndex.indexByString('A1')).cellStyle = bold;
      headerRow = 1;
    }
    sheet.appendRow([for (final c in spec.columns) xl.TextCellValue(c.key)]);
    for (var i = 0; i < spec.columns.length; i++) {
      sheet
              .cell(
                xl.CellIndex.indexByColumnRow(
                  columnIndex: i,
                  rowIndex: headerRow,
                ),
              )
              .cellStyle =
          bold;
      sheet.setColumnWidth(i, 22);
    }
    for (final row in rows[spec.name] ?? const <Map<String, Object?>>[]) {
      sheet.appendRow([for (final c in spec.columns) _cell(row[c.key])]);
    }
    for (var i = 0; i < spec.columns.length; i++) {
      final column = spec.columns[i];
      final letter = xl.getColumnAlphabet(i);
      final range =
          '$letter${headerRow + 2}:$letter${headerRow + 1 + listRows}';
      if (column.choices != null) {
        sheet.addDataValidation(
          range,
          xl.DataValidation.list(column.choices!)
              .withError('Valor fora da lista', 'Escolha um valor da lista.'),
        );
      } else if (column.choicesSheet != null) {
        final listColumn = column.choicesSheet == 'categoria' ? 'A' : 'B';
        final size = column.choicesSheet == 'categoria'
            ? niches.length
            : _typeNames.length;
        sheet.addDataValidation(
          range,
          xl.DataValidation.listFromRange(
            '${listColumn}2:$listColumn${size + 1}',
            sheetName: listsSheetName,
          ).withError('Valor fora da lista', 'Escolha um valor da lista.'),
        );
      }
    }
  }
  _writeLists(excel[listsSheetName]);
  _writeHelp(excel[helpSheetName], bold);
  if (defaultSheet != null &&
      !dataSheets.any((s) => s.name == defaultSheet) &&
      defaultSheet != listsSheetName &&
      defaultSheet != helpSheetName) {
    excel.delete(defaultSheet);
  }
  excel.setDefaultSheet(salonSheet.name);
  return excel.encode()!;
}

List<String> get _typeNames =>
    {for (final types in serviceTypes.values) ...types}.toList();

void _writeLists(xl.Sheet sheet) {
  sheet.appendRow([xl.TextCellValue('categoria'), xl.TextCellValue('tipo')]);
  final names = _typeNames;
  final count = names.length > niches.length ? names.length : niches.length;
  for (var i = 0; i < count; i++) {
    sheet.appendRow([
      if (i < niches.length) xl.TextCellValue(niches[i].name) else null,
      if (i < names.length) xl.TextCellValue(names[i]) else null,
    ]);
  }
}

void _writeHelp(xl.Sheet sheet, xl.CellStyle bold) {
  void line(List<String> cells) =>
      sheet.appendRow([for (final c in cells) xl.TextCellValue(c)]);
  line(['Como preencher o catálogo da Horélia']);
  const columns =
      'Os nomes das colunas ficam na linha de cima de cada aba; a ordem das '
      'colunas não importa. Cada serviço, opção, adicional, profissional e '
      'foto tem um código que a dona inventa e não muda depois.';
  const photos =
      'Fotos: JPEG, PNG ou WebP de até 15 MB, numa pasta, com os nomes que a '
      'planilha cita. HEIC não: mande pelo WhatsApp, que chega em JPEG.';
  const statement =
      'Declaração das fotos (versão $authorizationStatementVersion): '
      '$authorizationStatement Toda foto publicada precisa dela: o sim em '
      'autorizacao_logo, autorizacao_capa, autorizacao_foto e autorizacao é '
      'a declaração da dona.';
  line([columns]);
  line([photos]);
  line([statement]);
  line(['']);
  for (final spec in dataSheets) {
    line(['Aba ${spec.name}', spec.purpose]);
    sheet
            .cell(
              xl.CellIndex.indexByColumnRow(
                columnIndex: 0,
                rowIndex: sheet.maxRows - 1,
              ),
            )
            .cellStyle =
        bold;
    for (final column in spec.columns) {
      line([
        column.key,
        if (column.required) 'obrigatória' else 'opcional',
        column.help,
      ]);
    }
    line(['']);
  }
  sheet
    ..setColumnWidth(0, 28)
    ..setColumnWidth(1, 14)
    ..setColumnWidth(2, 90);
}

xl.CellValue? _cell(Object? value) => switch (value) {
  null => null,
  final String s => xl.TextCellValue(s),
  final int i => xl.IntCellValue(i),
  final double d => xl.DoubleCellValue(d),
  final bool b => xl.BoolCellValue(b),
  final SheetDate d => xl.DateCellValue(
    year: d.year,
    month: d.month,
    day: d.day,
  ),
  final Duration t => xl.TimeCellValue(
    hour: t.inHours,
    minute: t.inMinutes % 60,
  ),
  _ => xl.TextCellValue('$value'),
};
