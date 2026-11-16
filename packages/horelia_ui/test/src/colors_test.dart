import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

void main() {
  const colors = HoreliaColors.light;

  group('HoreliaColors', () {
    test('has the values of design-system.md', () {
      expect(colors.toMap(), {
        'raspberry': const Color(0xFFB63B64),
        'raspberryPressed': const Color(0xFFA03458),
        'plum': const Color(0xFF6B3B52),
        'babyPink': const Color(0xFFFAD8E2),
        'lilac': const Color(0xFFC9A1D9),
        'taupe': const Color(0xFFC9A7A3),
        'offWhite': const Color(0xFFF8F5F2),
        'ink': const Color(0xFF45243A),
        'muted': const Color(0xFF7A5A67),
        'surface': const Color(0xFFFFFDFB),
        'line': const Color(0xFFEBDDDC),
        'white': const Color(0xFFFFFFFF),
        'success': const Color(0xFF2F6B4F),
        'successBg': const Color(0xFFE4F0E8),
        'warning': const Color(0xFF8A5A0B),
        'warningBg': const Color(0xFFFBF0DC),
        'error': const Color(0xFFA3262E),
        'errorBg': const Color(0xFFFBE9E7),
        'scrim': const Color(0x7545243A),
        'skeleton': const Color(0xFFEBDDDC),
        'skeletonShine': const Color(0xFFF6EEED),
      });
    });

    group('contrast (WCAG AA needs 4.5 for text)', () {
      double ratio(Color a, Color b) => HoreliaColors.contrastRatio(a, b);

      test('text colors pass AA on the background', () {
        for (final text in [
          colors.raspberry,
          colors.plum,
          colors.ink,
          colors.muted,
        ]) {
          expect(ratio(text, colors.offWhite), greaterThanOrEqualTo(4.5));
          expect(ratio(text, colors.surface), greaterThanOrEqualTo(4.5));
        }
      });

      test('pairs used on top of each other pass AA', () {
        expect(ratio(colors.plum, colors.babyPink), greaterThanOrEqualTo(4.5));
        expect(
          ratio(colors.white, colors.raspberry),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.white, colors.raspberryPressed),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.success, colors.successBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          ratio(colors.warning, colors.warningBg),
          greaterThanOrEqualTo(4.5),
        );
        expect(ratio(colors.error, colors.errorBg), greaterThanOrEqualTo(4.5));
      });

      test('lilac and taupe are never text', () {
        expect(ratio(colors.lilac, colors.offWhite), lessThan(3));
        expect(ratio(colors.taupe, colors.offWhite), lessThan(3));
      });

      test('the ratio does not depend on the order', () {
        expect(
          ratio(colors.ink, colors.offWhite),
          ratio(colors.offWhite, colors.ink),
        );
        expect(ratio(colors.white, colors.white), 1);
      });
    });

    test('copyWith changes only the given tokens', () {
      final changed = colors.copyWith(raspberry: const Color(0xFF000000));

      expect(changed.raspberry, const Color(0xFF000000));
      expect(changed.copyWith().toMap(), changed.toMap());
      expect(
        changed.toMap()..remove('raspberry'),
        colors.toMap()..remove('raspberry'),
      );
    });

    test('lerp mixes every token and keeps itself without another', () {
      const black = HoreliaColors(
        raspberry: Colors.black,
        raspberryPressed: Colors.black,
        plum: Colors.black,
        babyPink: Colors.black,
        lilac: Colors.black,
        taupe: Colors.black,
        offWhite: Colors.black,
        ink: Colors.black,
        muted: Colors.black,
        surface: Colors.black,
        line: Colors.black,
        white: Colors.black,
        success: Colors.black,
        successBg: Colors.black,
        warning: Colors.black,
        warningBg: Colors.black,
        error: Colors.black,
        errorBg: Colors.black,
        scrim: Colors.black,
        skeleton: Colors.black,
        skeletonShine: Colors.black,
      );

      expect(colors.lerp(black, 0).toMap(), colors.toMap());
      expect(colors.lerp(black, 1).toMap(), black.toMap());
      expect(colors.lerp(null, 0.5), same(colors));
    });

    testWidgets('of reads the theme, or falls back to the light tokens', (
      tester,
    ) async {
      HoreliaColors? fromTheme;
      HoreliaColors? withoutExtension;

      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light().copyWith(
            extensions: [colors.copyWith(plum: Colors.black)],
          ),
          home: Builder(
            builder: (context) {
              fromTheme = HoreliaColors.of(context);
              return Theme(
                data: ThemeData(),
                child: Builder(
                  builder: (inner) {
                    withoutExtension = HoreliaColors.of(inner);
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(fromTheme?.plum, Colors.black);
      expect(withoutExtension, same(HoreliaColors.light));
    });
  });
}
