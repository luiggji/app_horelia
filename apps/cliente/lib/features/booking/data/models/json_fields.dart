/// Reads the fields of a JSON answer of the agenda functions. A field that
/// is missing or of another type throws a [FormatException], which
/// `guardSupabase` turns into an `UnexpectedFailure`: the answer is not the
/// one of the contract (specs/005-agenda-e-agendamento/contracts).
abstract final class JsonFields {
  /// [value] as an object.
  static Map<String, Object?> object(Object? value, [String what = 'answer']) {
    if (value is Map) return Map<String, Object?>.from(value);
    throw FormatException('$what is not an object');
  }

  /// The objects of the list under [key]; an empty list when it is null.
  static List<Map<String, Object?>> objects(
    Map<String, Object?> json,
    String key,
  ) => [for (final item in list(json, key)) object(item, key)];

  /// The list under [key]; an empty list when it is null.
  static List<Object?> list(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) return const [];
    if (value is List) return value;
    throw FormatException('$key is not a list');
  }

  /// The text under [key].
  static String text(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is String) return value;
    throw FormatException('$key is not a text');
  }

  /// The text under [key], or null when it is missing or blank.
  static String? optionalText(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) throw FormatException('$key is not a text');
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// The whole number under [key].
  static int integer(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is int) return value;
    if (value is num && value == value.roundToDouble()) return value.toInt();
    throw FormatException('$key is not a whole number');
  }

  /// The whole number under [key], or null.
  static int? optionalInteger(Map<String, Object?> json, String key) =>
      json[key] == null ? null : integer(json, key);

  /// The yes or no under [key]; [fallback] when it is missing.
  static bool flag(Map<String, Object?> json, String key, {bool? fallback}) {
    final value = json[key];
    if (value is bool) return value;
    if (value == null && fallback != null) return fallback;
    throw FormatException('$key is not a yes or no');
  }

  /// The instant under [key], in UTC. The functions send `timestamptz` with
  /// `Z` or an offset; a time with neither is refused, because it would be
  /// read in the zone of the device.
  static DateTime instant(Map<String, Object?> json, String key) =>
      parseInstant(text(json, key), key);

  /// The instant under [key], in UTC, or null.
  static DateTime? optionalInstant(Map<String, Object?> json, String key) =>
      json[key] == null ? null : instant(json, key);

  /// [value] as an instant in UTC; it must say its offset.
  static DateTime parseInstant(String value, [String what = 'instant']) {
    if (!_offset.hasMatch(value.trim())) {
      throw FormatException('$what has no offset');
    }
    final parsed = DateTime.tryParse(value.trim());
    if (parsed == null) throw FormatException('$what is not an instant');
    return parsed.toUtc();
  }

  /// The calendar date under [key] (`YYYY-MM-DD`, a day of the place), as
  /// midnight UTC of that date: only its year, month and day count.
  static DateTime date(Map<String, Object?> json, String key) =>
      parseDate(text(json, key), key);

  /// [value] (`YYYY-MM-DD`) as midnight UTC of that date.
  static DateTime parseDate(String value, [String what = 'date']) {
    final match = _date.firstMatch(value.trim());
    if (match == null) throw FormatException('$what is not a date');
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime.utc(year, month, day);
    if (date.month != month || date.day != day) {
      throw FormatException('$what is not a date');
    }
    return date;
  }

  /// [date] as `YYYY-MM-DD`, for the parameters of type `date`.
  static String formatDate(int year, int month, int day) =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

  static String _two(int value) => value.toString().padLeft(2, '0');

  static final RegExp _date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  static final RegExp _offset = RegExp(r'(Z|[+-]\d{2}(:?\d{2})?)$');
}
