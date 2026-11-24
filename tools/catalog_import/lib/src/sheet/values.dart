import 'dart:math';

import 'package:horelia_catalog_import/src/sheet/text_fold.dart';
import 'package:horelia_catalog_import/src/sheet/workbook.dart';

/// A cell that does not read as its column asks, with the [code] the
/// list of errors shows (`invalid_price`, `invalid_duration`...).
class CellError implements Exception {
  /// A refusal with [code].
  const CellError(this.code);

  /// The code of the refusal.
  final String code;

  @override
  String toString() => 'CellError($code)';
}

/// The text of a cell, trimmed, or `null` when empty. Numbers read as
/// written: `12` and not `12.0`.
String? readText(Object? cell) => switch (cell) {
  null => null,
  final String s => s.trim().isEmpty ? null : s.trim(),
  final int i => '$i',
  final double d => d == d.roundToDouble() ? '${d.toInt()}' : '$d',
  final bool b => b ? 'sim' : 'não',
  final SheetDate date => date.iso,
  final Duration time => formatTime(time),
  _ => '$cell',
};

/// Reais to cents: `120`, `120,00`, `R$ 1.200,50`, `89.9` or a number cell.
/// Empty is `null`.
int? readMoneyCents(Object? cell) {
  if (cell == null) return null;
  if (cell is num) {
    if (cell < 0) throw const CellError('invalid_price');
    return (cell * 100).round();
  }
  var text = readText(cell);
  if (text == null) return null;
  text = text.replaceAll(RegExp(r'[R$\s]', caseSensitive: false), '');
  if (text.contains(',')) {
    text = text.replaceAll('.', '').replaceAll(',', '.');
  } else if (!RegExp(r'^\d+\.\d{1,2}$').hasMatch(text)) {
    text = text.replaceAll('.', '');
  }
  final value = double.tryParse(text);
  if (value == null || value < 0) throw const CellError('invalid_price');
  return (value * 100).round();
}

/// Minutes: `90`, `90 min`, `1h30`, `1h`, `1:30`, `2h 15min`, or a time
/// cell (01:30). Empty is `null`.
int? readDurationMinutes(Object? cell) {
  if (cell == null) return null;
  if (cell is Duration) return cell.inMinutes;
  if (cell is num) {
    if (cell < 0 || cell != cell.roundToDouble()) {
      throw const CellError('invalid_duration');
    }
    return cell.toInt();
  }
  final text = fold(readText(cell) ?? '').replaceAll(' ', '');
  if (text.isEmpty) return null;
  final plain = RegExp(r'^(\d+)(min|m)?$').firstMatch(text);
  if (plain != null) return int.parse(plain.group(1)!);
  final hours = RegExp(r'^(\d+)(h|:)(\d{1,2})?(min|m)?$').firstMatch(text);
  if (hours != null) {
    final minutes = int.parse(hours.group(3) ?? '0');
    if (minutes > 59) throw const CellError('invalid_duration');
    return int.parse(hours.group(1)!) * 60 + minutes;
  }
  throw const CellError('invalid_duration');
}

/// `HH:MM` from `9:00`, `09:00`, `9h`, `9h30`, `24:00`, a time cell or a
/// fraction of a day. Empty is `null`.
String? readTime(Object? cell) {
  if (cell == null) return null;
  if (cell is Duration) return formatTime(cell);
  if (cell is double && cell >= 0 && cell <= 1) {
    return formatTime(Duration(minutes: (cell * 24 * 60).round()));
  }
  final text = fold(readText(cell) ?? '').replaceAll(' ', '');
  if (text.isEmpty) return null;
  final match = RegExp(r'^(\d{1,2})(?:[:h](\d{2})?)?$').firstMatch(text);
  if (match == null) throw const CellError('invalid_time');
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2) ?? '0');
  if (hour > 24 || minute > 59 || (hour == 24 && minute > 0)) {
    throw const CellError('invalid_time');
  }
  return formatTime(Duration(hours: hour, minutes: minute));
}

/// `HH:MM` of a time of day.
String formatTime(Duration time) =>
    '${time.inHours.toString().padLeft(2, '0')}:'
    '${(time.inMinutes % 60).toString().padLeft(2, '0')}';

/// A date from a date cell, `25/12/2026`, `25/12/26` or `2026-12-25`.
/// Empty is `null`.
SheetDate? readDate(Object? cell) {
  if (cell == null) return null;
  if (cell is SheetDate) return cell;
  if (cell is num && cell > 0) {
    // A serial number of a spreadsheet: days since 1899-12-30.
    final day = DateTime.utc(1899, 12, 30).add(Duration(days: cell.floor()));
    return SheetDate(day.year, day.month, day.day);
  }
  final text = readText(cell);
  if (text == null) return null;
  final br = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{2}|\d{4})$').firstMatch(text);
  final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  late int year;
  late int month;
  late int day;
  if (br != null) {
    day = int.parse(br.group(1)!);
    month = int.parse(br.group(2)!);
    year = int.parse(br.group(3)!);
    if (year < 100) year += 2000;
  } else if (iso != null) {
    year = int.parse(iso.group(1)!);
    month = int.parse(iso.group(2)!);
    day = int.parse(iso.group(3)!);
  } else {
    throw const CellError('invalid_date');
  }
  final date = DateTime.utc(year, month, day);
  if (date.month != month || date.day != day) {
    throw const CellError('invalid_date');
  }
  return SheetDate(year, month, day);
}

/// `sim` or `não` (also `s`, `x`, `n`, true and false cells). Empty is
/// `null`.
bool? readYesNo(Object? cell) {
  if (cell == null) return null;
  if (cell is bool) return cell;
  final text = fold(readText(cell) ?? '');
  if (text.isEmpty) return null;
  if (const {'sim', 's', 'x', 'yes', 'true', '1'}.contains(text)) return true;
  if (const {'nao', 'n', 'no', 'false', '0'}.contains(text)) return false;
  throw const CellError('invalid_yes_no');
}

/// A whole number (minutes, days). Empty is `null`.
int? readInt(Object? cell) {
  if (cell == null) return null;
  if (cell is num) {
    if (cell != cell.roundToDouble()) throw const CellError('invalid_number');
    return cell.toInt();
  }
  final text = readText(cell);
  if (text == null) return null;
  return int.tryParse(text) ?? (throw const CellError('invalid_number'));
}

/// A decimal number with a dot or a comma (`-23,2958`). Empty is `null`.
double? readDecimal(Object? cell) {
  if (cell == null) return null;
  if (cell is num) return cell.toDouble();
  final text = readText(cell);
  if (text == null) return null;
  return double.tryParse(text.replaceAll(',', '.')) ??
      (throw const CellError('invalid_number'));
}

/// The items of a cell separated by commas or semicolons. Empty is an
/// empty list.
List<String> readList(Object? cell) => [
  for (final item in (readText(cell) ?? '').split(RegExp('[,;]')))
    if (item.trim().isNotEmpty) item.trim(),
];

/// One choice of [choices] (folded keys to values). Empty is `null`.
T? readChoice<T>(Object? cell, Map<String, T> choices, String code) {
  final text = readText(cell);
  if (text == null) return null;
  return choices[fold(text)] ?? (throw CellError(code));
}

/// A Brazilian phone in E.164: `(43) 99999-0000` and `43999990000` become
/// `+5543999990000`. Anything else goes as written, for the database to
/// judge. Empty is `null`.
String? readPhone(Object? cell) {
  final text = readText(cell);
  if (text == null) return null;
  final digits = text.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 10 || digits.length == 11) return '+55$digits';
  if ((digits.length == 12 || digits.length == 13) && digits.startsWith('55')) {
    return '+$digits';
  }
  return text;
}

/// The accent [color] (`#RRGGBB`) when it reads on the off-white background
/// of the app (contrast of 4.5 or more, as `private.is_valid_accent_color`),
/// or the nearest darker tone that does (US-028, scenario 1). `null` when it
/// is not a color.
String? readableAccent(String color) {
  final match = RegExp(r'^#([0-9A-F]{2})([0-9A-F]{2})([0-9A-F]{2})$')
      .firstMatch(color.toUpperCase());
  if (match == null) return null;
  var rgb = [
    for (var i = 1; i <= 3; i++) int.parse(match.group(i)!, radix: 16),
  ];
  for (var step = 0; step < 100; step++) {
    if (_contrast(rgb, const [0xF8, 0xF5, 0xF2]) >= 4.5) {
      return '#${rgb.map((c) => c.toRadixString(16).padLeft(2, '0')).join()}'
          .toUpperCase();
    }
    rgb = [for (final c in rgb) (c * 0.95).floor()];
  }
  return null;
}

double _luminance(List<int> rgb) {
  double channel(int c) {
    final s = c / 255;
    return s <= 0.03928 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(rgb[0]) +
      0.7152 * channel(rgb[1]) +
      0.0722 * channel(rgb[2]);
}

double _contrast(List<int> a, List<int> b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}
