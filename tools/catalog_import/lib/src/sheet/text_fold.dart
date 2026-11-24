/// Lower case without accents and with single spaces, the way the sheet
/// compares a header, a choice of a list or a name of the taxonomy.
String fold(String value) {
  final buffer = StringBuffer();
  for (final rune in value.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_plain[char] ?? char);
  }
  return buffer.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// The header of a column as a key: folded, without hyphens and with
/// spaces as underscores ("Endereço web" is `endereco_web`, "E-mail da
/// dona" is `email_da_dona`).
String columnKey(String header) =>
    fold(header).replaceAll('-', '').replaceAll(' ', '_');

const Map<String, String> _plain = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};
