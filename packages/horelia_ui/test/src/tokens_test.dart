import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

void main() {
  group('HoreliaTextStyles', () {
    // Size, line height and weight from design-system.md.
    const spec = {
      'displayLg': (32.0, 40.0, FontWeight.w600, HoreliaFonts.playfair),
      'displayMd': (30.0, 36.0, FontWeight.w600, HoreliaFonts.playfair),
      'titleLg': (28.0, 36.0, FontWeight.w600, HoreliaFonts.playfair),
      'titleMd': (22.0, 28.0, FontWeight.w600, HoreliaFonts.playfair),
      'titleSm': (18.0, 24.0, FontWeight.w600, HoreliaFonts.playfair),
      'headline': (18.0, 24.0, FontWeight.w600, HoreliaFonts.montserrat),
      'label': (16.0, 22.0, FontWeight.w600, HoreliaFonts.montserrat),
      'bodyLg': (16.0, 24.0, FontWeight.w400, HoreliaFonts.montserrat),
      'body': (14.0, 20.0, FontWeight.w400, HoreliaFonts.montserrat),
      'caption': (12.0, 16.0, FontWeight.w400, HoreliaFonts.montserrat),
      'overline': (12.0, 16.0, FontWeight.w600, HoreliaFonts.montserrat),
    };

    test('match the scale of design-system.md', () {
      expect(HoreliaTextStyles.all.keys, spec.keys);
      for (final MapEntry(key: name, value: style)
          in HoreliaTextStyles.all.entries) {
        final (size, lineHeight, weight, family) = spec[name]!;
        expect(style.fontSize, size, reason: name);
        expect(style.fontSize! * style.height!, closeTo(lineHeight, 0.001));
        expect(style.fontWeight, weight, reason: name);
        expect(style.fontFamily, 'packages/horelia_ui/$family', reason: name);
        expect(style.color, isNull, reason: '$name has no color');
        expect(style.fontSize, greaterThanOrEqualTo(12), reason: name);
      }
    });

    test('Playfair uses lining figures', () {
      for (final style in [
        HoreliaTextStyles.displayLg,
        HoreliaTextStyles.titleSm,
      ]) {
        expect(style.fontFeatures, [const FontFeature.liningFigures()]);
      }
      expect(HoreliaTextStyles.body.fontFeatures, isNull);
    });

    test('button is bodyLg in 600 and overline has letter spacing', () {
      expect(HoreliaTextStyles.button.fontSize, 16);
      expect(HoreliaTextStyles.button.fontWeight, FontWeight.w600);
      expect(HoreliaTextStyles.overline.letterSpacing, 0.6);
    });
  });

  test('spacing follows steps of 4, with half steps inside components', () {
    expect(HoreliaSpacing.scale, [4, 8, 12, 16, 20, 24, 32]);
    expect(HoreliaSpacing.halfSteps, [6, 10, 14]);
    expect(HoreliaSpacing.listPadding.horizontal, 40);
    expect(HoreliaSpacing.readingPadding.horizontal, 48);
  });

  test('radii match design-system.md', () {
    expect(
      [
        HoreliaRadii.thumb,
        HoreliaRadii.field,
        HoreliaRadii.card,
        HoreliaRadii.cardLg,
        HoreliaRadii.sheet,
      ],
      [12, 14, 16, 20, 28],
    );
    expect(HoreliaRadii.pillRadius.topLeft.x, HoreliaRadii.pill);
    expect(HoreliaRadii.thumbRadius.bottomRight.x, 12);
    expect(HoreliaRadii.fieldRadius.topLeft.x, 14);
    expect(HoreliaRadii.cardRadius.topLeft.x, 16);
    expect(HoreliaRadii.cardLgRadius.topLeft.x, 20);
    expect(HoreliaRadii.sheetRadius.topLeft.x, 28);
    expect(HoreliaRadii.sheetRadius.bottomLeft, Radius.zero);
  });

  test('sizes match design-system.md', () {
    expect(HoreliaSizes.touchTarget, 48);
    expect(HoreliaSizes.control, 52);
    expect(HoreliaSizes.controlCompact, 44);
    expect(
      [HoreliaSizes.chipFilter, HoreliaSizes.chipTime, HoreliaSizes.tag],
      [40, 44, 24],
    );
    expect([HoreliaSizes.topBar, HoreliaSizes.bottomBar], [56, 64]);
    expect([HoreliaSizes.listRow, HoreliaSizes.listRowTwoLines], [52, 56]);
    expect(HoreliaSizes.calendarDay, 44);
    expect(
      [
        HoreliaSizes.strokeHairline,
        HoreliaSizes.strokeEmphasis,
        HoreliaSizes.strokeRing,
      ],
      [1, 1.5, 2],
    );
    expect(
      [HoreliaSizes.iconLg, HoreliaSizes.iconMd, HoreliaSizes.iconSm],
      [24, 20, 16],
    );
    expect([HoreliaSizes.screenWidth, HoreliaSizes.screenHeight], [390, 844]);
  });

  group('HoreliaShadows', () {
    double sigma(BoxShadow shadow) => shadow.blurRadius * 0.57735 + 0.5;

    test('convert the CSS blur so the Gaussian matches', () {
      final shadow = HoreliaShadows.css(0, 8, 24, Colors.black);

      expect(sigma(shadow), closeTo(12, 0.001));
      expect(shadow.offset, const Offset(0, 8));
      expect(HoreliaShadows.css(0, 0, 0, Colors.black).blurRadius, 0);
      expect(
        HoreliaShadows.css(0, 0, 0, Colors.black, spread: 4).spreadRadius,
        4,
      );
    });

    test('match design-system.md', () {
      final expected = {
        'shadowCard': (0.0, 8.0, 24.0, 0x146B3B52),
        'shadowRaised': (0.0, 12.0, 28.0, 0x1F6B3B52),
        'shadowFloat': (0.0, 4.0, 12.0, 0x3345243A),
        'shadowBar': (0.0, -8.0, 24.0, 0x0F6B3B52),
        'shadowSheet': (0.0, -12.0, 40.0, 0x3345243A),
        'shadowAction': (0.0, 8.0, 20.0, 0x3DB63B64),
        'focusRing': (0.0, 0.0, 0.0, 0x1FB63B64),
      };
      expect(HoreliaShadows.all.keys, expected.keys);
      for (final MapEntry(key: name, value: shadows)
          in HoreliaShadows.all.entries) {
        final (x, y, blur, argb) = expected[name]!;
        final shadow = shadows.single;
        expect(shadow.offset, Offset(x, y), reason: name);
        if (blur == 0) {
          expect(shadow.blurRadius, 0, reason: name);
        } else {
          expect(sigma(shadow), closeTo(blur / 2, 0.001), reason: name);
        }
        expect(shadow.color.toARGB32(), argb, reason: name);
      }
      expect(HoreliaShadows.focusRing.single.spreadRadius, 4);
    });
  });

  group('HoreliaSpacing.bottomAction', () {
    Future<double> under(
      WidgetTester tester,
      double inset, {
      double? min,
    }) async {
      late double result;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(padding: EdgeInsets.only(bottom: inset)),
          child: Builder(
            builder: (context) {
              result = min == null
                  ? HoreliaSpacing.bottomAction(context)
                  : HoreliaSpacing.bottomAction(context, min: min);
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('keeps 24 where the app ends above the system bar', (
      tester,
    ) async {
      expect(await under(tester, 0), 24);
    });

    testWidgets('clears a thin gesture bar with the 34 of the designs', (
      tester,
    ) async {
      expect(await under(tester, 16), 34);
      expect(await under(tester, 24), 34);
    });

    testWidgets('is the gesture area on the phone of the designs', (
      tester,
    ) async {
      expect(await under(tester, 34), HoreliaSizes.gestureArea);
    });

    testWidgets('keeps a taller system bar whole', (tester) async {
      expect(await under(tester, 48), 48);
    });

    testWidgets('a bar with its own background starts from 12', (tester) async {
      expect(await under(tester, 0, min: HoreliaSpacing.s12), 12);
      expect(await under(tester, 16, min: HoreliaSpacing.s12), 28);
      expect(await under(tester, 24, min: HoreliaSpacing.s12), 34);
      expect(await under(tester, 34, min: HoreliaSpacing.s12), 34);
    });
  });

  group('HoreliaMotion', () {
    test('has the proposed durations', () {
      expect(HoreliaMotion.splashOpening.inMilliseconds, 900);
      expect(HoreliaMotion.screenFade.inMilliseconds, 360);
      expect(HoreliaMotion.tap.inMilliseconds, 120);
      expect(HoreliaMotion.stateChange.inMilliseconds, 200);
      expect(HoreliaMotion.sheet.inMilliseconds, 280);
      expect(HoreliaMotion.loaderTurn.inMilliseconds, 2400);
    });

    testWidgets('becomes instant when the device asks for reduced motion', (
      tester,
    ) async {
      final results = <Duration>[];
      Widget probe({required bool reduce}) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Builder(
          builder: (context) {
            results.add(HoreliaMotion.of(context, HoreliaMotion.sheet));
            return const SizedBox();
          },
        ),
      );

      await tester.pumpWidget(probe(reduce: false));
      await tester.pumpWidget(probe(reduce: true));

      expect(results, [HoreliaMotion.sheet, Duration.zero]);
    });
  });

  group('HoreliaTextScale', () {
    testWidgets('counts the font as large from 1.3x up', (tester) async {
      final results = <bool>[];
      Widget probe(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Builder(
          builder: (context) {
            results.add(HoreliaTextScale.isLarge(context));
            return const SizedBox();
          },
        ),
      );

      for (final scale in [1.0, 1.3, 1.31, 2.0]) {
        await tester.pumpWidget(probe(scale));
      }

      expect(results, [false, false, true, true]);
    });
  });

  test('an icon of 16 sits 2 down on the body text, a dot of 14, 3', () {
    expect(
      HoreliaSpacing.onFirstLine(HoreliaSizes.iconSm, HoreliaTextStyles.body),
      2,
    );
    expect(HoreliaSpacing.onFirstLine(14, HoreliaTextStyles.body), 3);
    expect(
      HoreliaColors.light.pressed,
      HoreliaColors.light.ink.withValues(alpha: 0.04),
    );
  });
}
