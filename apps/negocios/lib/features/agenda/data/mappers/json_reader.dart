/// Small readers for the raw answers of the database functions. A value of
/// the wrong type reads as missing, so one odd row never breaks the screen.
abstract final class JsonReader {
  static Map<String, dynamic> map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};

  static List<Object?> list(Object? value) =>
      value is List ? value.cast<Object?>() : const [];

  static String? string(Object? value) => value is String ? value : null;

  static List<String> strings(Object? value) => [
    for (final item in list(value))
      if (item is String) item,
  ];

  static DateTime? instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static bool boolean(Object? value) => value == true;

  static int integer(Object? value, [int fallback = 0]) =>
      value is num ? value.toInt() : fallback;
}
