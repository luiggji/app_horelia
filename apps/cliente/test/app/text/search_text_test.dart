import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/text/search_text.dart';

void main() {
  test('folds case, accents and outer spaces', () {
    expect(foldForSearch('  Estética Façial '), 'estetica facial');
    expect(foldForSearch('ÀÉÎÕÜ ñ'), 'aeiou n');
    expect(foldForSearch(''), '');
  });

  test('measures the prefix a search matches', () {
    expect(matchedPrefixLength('Estética facial', 'es'), 2);
    expect(matchedPrefixLength('Estética facial', 'ESTÉ'), 4);
    expect(matchedPrefixLength('Ateliê Íris', 'atelie'), 6);
    expect(matchedPrefixLength('Design de sobrancelhas', 'es'), 0);
    expect(matchedPrefixLength('Escova', ''), 0);
  });
}
