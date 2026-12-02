import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

import '../support/fakes.dart';

void main() {
  group('printable', () {
    test(
      'strips C0, DEL and C1 controls, so no escape reaches the terminal',
      () {
        expect(printable('a\x1b[2Jb'), 'a[2Jb');
        expect(
          printable('\x1b]8;;https://x.example\x07clique\x1b]8;;\x07'),
          ']8;;https://x.exampleclique]8;;',
        );
        expect(printable('x\u009b31my\u0085z\u007f'), 'x31myz');
        expect(printable('\x00\x08\x0b\x0c'), '');
      },
    );

    test('strips the marks that reorder text on the screen', () {
      expect(printable('nota \u202e5\u202c \u2066a\u2069'), 'nota 5 a');
    });

    test('keeps accents, emoji, tabs and line breaks readable', () {
      const text = 'Ótima, voltarei! 💅\tAção\nsegunda linha';
      expect(printable(text), text);
      expect(printable('um\r\ndois\rtrês'), 'um\ndois\ntrês');
    });
  });

  test('PrintableTerminal cleans what it shows, warns and asks', () async {
    final inner = FakeTerminal(['s']);
    final terminal = PrintableTerminal(inner);
    expect(
      await (terminal
            ..say('a\x1b[2Jb')
            ..warn('c\x1b[1Ad'))
          .ask('e\x07?'),
      's',
    );
    expect(inner.lines, ['a[2Jb']);
    expect(inner.warnings, ['c[1Ad']);
  });
}
