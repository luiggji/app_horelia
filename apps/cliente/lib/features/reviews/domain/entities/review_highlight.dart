/// What the client liked most about a visit (CLI-44), in the order of the
/// screen. The same values as the `review_highlight` type of the database
/// (spec 007, data-model.md); it replaces the `ReviewPraise` of spec 002.
enum ReviewHighlight {
  /// "Atendimento".
  service('service'),

  /// "Pontualidade".
  punctuality('punctuality'),

  /// "Resultado".
  result('result'),

  /// "Ambiente".
  ambience('ambience'),

  /// "Preço justo".
  fairPrice('fair_price');

  ReviewHighlight(this.code);

  /// The value the database stores.
  final String code;

  /// The highlight of [code]; null for one this build does not know, which
  /// the screens leave out instead of failing.
  static ReviewHighlight? fromCode(String code) {
    for (final highlight in values) {
      if (highlight.code == code) return highlight;
    }
    return null;
  }

  /// [highlights] in the order of the screen, each once, whatever the order
  /// they were chosen in.
  static List<ReviewHighlight> ordered(Iterable<ReviewHighlight> highlights) {
    final chosen = highlights.toSet();
    return [
      for (final highlight in values)
        if (chosen.contains(highlight)) highlight,
    ];
  }
}
