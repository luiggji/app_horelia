/// How a review names whoever wrote it: "Juliana M." and the letters of the
/// circle beside it (spec 007, answer 4). The database writes the name; the
/// app only draws the letters when an answer does not bring them.
abstract final class ReviewAuthor {
  /// The letters of the circle: the first of the first word and the first
  /// of the last, in capitals. "Juliana M." → "JM", "Lívia" → "L", and an
  /// empty name → "".
  static String initialsOf(String name) {
    final words = [
      for (final word in name.trim().split(RegExp(r'\s+')))
        if (word.isNotEmpty) word,
    ];
    if (words.isEmpty) return '';
    String first(String word) =>
        String.fromCharCode(word.runes.first).toUpperCase();
    if (words.length == 1) return first(words.single);
    return '${first(words.first)}${first(words.last)}';
  }
}
