import 'package:excel_community/excel_community.dart' as xl;
import 'package:horelia_catalog_import/src/sheet/text_fold.dart';
import 'package:meta/meta.dart';

/// A date read from a cell, without time and without time zone.
@immutable
class SheetDate {
  /// The day [year]-[month]-[day].
  const SheetDate(this.year, this.month, this.day);

  /// The year.
  final int year;

  /// The month, 1 to 12.
  final int month;

  /// The day of the month.
  final int day;

  /// `yyyy-mm-dd`, as the database reads a date.
  String get iso =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is SheetDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}

/// One data row of a sheet: its number in the spreadsheet (as the owner
/// sees it) and its cells by column key. A cell is `null` (empty), a
/// [String], a [num], a [bool], a [SheetDate] or a [Duration] (a time of
/// day).
class SheetRow {
  /// A row numbered [number] with [cells].
  const SheetRow(this.number, this.cells);

  /// The row number in the spreadsheet, from 1.
  final int number;

  /// The cells by column key ([columnKey]).
  final Map<String, Object?> cells;

  /// The cell of [column], or `null`.
  Object? operator [](String column) => cells[column];
}

/// A sheet read by the name of its columns: the order of the columns does
/// not matter.
class SheetTable {
  /// A sheet named [name] with [columns] and [rows].
  const SheetTable(this.name, this.columns, this.rows);

  /// The name of the sheet, as in the file.
  final String name;

  /// The column keys of the header row, in order.
  final List<String> columns;

  /// The rows below the header that have any value.
  final List<SheetRow> rows;

  /// Whether the header has [column].
  bool has(String column) => columns.contains(column);
}

/// The sheets of an `.xlsx` file.
class Workbook {
  /// A workbook with [tables].
  const Workbook(this.tables);

  /// Reads an `.xlsx` file. For each sheet, the header row is the first of
  /// the top five rows that has [headerMarkers] of that sheet (by default
  /// any of them): the sheets that cite photos ("Salão", "Serviços",
  /// "Equipe" and "Fotos") have the authorization statement above the
  /// header.
  factory Workbook.decode(
    List<int> bytes, {
    Map<String, String> headerMarkers = const {},
  }) {
    final excel = xl.Excel.decodeBytes(bytes);
    final tables = <String, SheetTable>{};
    for (final entry in excel.tables.entries) {
      final marker = headerMarkers[fold(entry.key)];
      tables[fold(entry.key)] = _table(entry.key, entry.value.rows, marker);
    }
    return Workbook(tables);
  }

  /// The sheets by folded name.
  final Map<String, SheetTable> tables;

  /// The sheet called [name] (accents and case aside), or `null`.
  SheetTable? table(String name) => tables[fold(name)];

  static SheetTable _table(
    String name,
    List<List<xl.Data?>> raw,
    String? marker,
  ) {
    final values = [
      for (final row in raw) [for (final cell in row) cellValue(cell?.value)],
    ];
    var headerIndex = -1;
    for (var i = 0; i < values.length && i < 5; i++) {
      final keys = values[i]
          .whereType<String>()
          .map(columnKey)
          .where((k) => k.isNotEmpty)
          .toList();
      if (marker == null ? keys.length >= 2 : keys.contains(marker)) {
        headerIndex = i;
        break;
      }
    }
    if (headerIndex < 0) return SheetTable(name, const [], const []);

    final header = [
      for (final cell in values[headerIndex])
        if (cell is String) columnKey(cell) else '',
    ];
    final rows = <SheetRow>[];
    for (var i = headerIndex + 1; i < values.length; i++) {
      final cells = <String, Object?>{};
      for (var c = 0; c < header.length && c < values[i].length; c++) {
        if (header[c].isEmpty) continue;
        cells[header[c]] = values[i][c];
      }
      if (cells.values.any((v) => v != null)) rows.add(SheetRow(i + 1, cells));
    }
    return SheetTable(name, [
      for (final h in header)
        if (h.isNotEmpty) h,
    ], rows);
  }

  /// The value of a cell of the excel package, as a [SheetRow] keeps it.
  static Object? cellValue(xl.CellValue? value) => switch (value) {
    null => null,
    xl.TextCellValue() => _text(value.value.toString()),
    xl.IntCellValue(:final value) => value,
    xl.DoubleCellValue(:final value) => value,
    xl.BoolCellValue(:final value) => value,
    xl.DateCellValue(:final year, :final month, :final day) => SheetDate(
      year,
      month,
      day,
    ),
    xl.DateTimeCellValue() =>
      value.hour == 0 && value.minute == 0 && value.second == 0
          ? SheetDate(value.year, value.month, value.day)
          : Duration(hours: value.hour, minutes: value.minute),
    xl.TimeCellValue() => Duration(
      hours: value.hour,
      minutes: value.minute,
      seconds: value.second,
    ),
    xl.FormulaCellValue(:final cachedValue) => cellValue(cachedValue),
  };

  static String? _text(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
