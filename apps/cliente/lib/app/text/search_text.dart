/// Text as a search compares it: lowercase, without accents and without
/// spaces at the ends. "Estética " and "estetica" are the same search.
String foldForSearch(String text) {
  final buffer = StringBuffer();
  for (final rune in text.trim().toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_unaccented[char] ?? char);
  }
  return buffer.toString();
}

/// How many characters at the start of [text] match [query], ignoring case
/// and accents; zero when [text] does not start with it. The search screen
/// marks that part in bold (CLI-14).
int matchedPrefixLength(String text, String query) {
  final folded = foldForSearch(query);
  if (folded.isEmpty || !foldForSearch(text).startsWith(folded)) return 0;
  return folded.length;
}

const Map<String, String> _unaccented = {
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

/// The most characters a search takes (spec 004, contracts/public-read.md).
const int searchMaxLength = 100;
