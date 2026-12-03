import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void main() {
  group('map marker goldens', () {
    unawaited(
      goldenTest(
        'the markers of the real map',
        fileName: 'map_markers',
        builder: () => GoldenTestGroup(
          columns: 3,
          children: [
            for (final (name, kind) in [
              ('Lugar', HMapMarkerKind.place),
              ('Lugar escolhido', HMapMarkerKind.selectedPlace),
              ('Você está aqui', HMapMarkerKind.user),
            ])
              GoldenTestScenario(
                name: name,
                child: stage(width: 120, HMapMarkerGraphic(kind: kind)),
              ),
          ],
        ),
      ),
    );
  });

  group('HMapMarkerImage', () {
    test('every kind has room for its shadow and halo', () {
      expect(
        HMapMarkerImage.sizeOf(HMapMarkerKind.place).shortestSide,
        greaterThanOrEqualTo(HMapMarker.size + 8),
      );
      expect(
        HMapMarkerImage.sizeOf(HMapMarkerKind.selectedPlace).shortestSide,
        greaterThanOrEqualTo(HMapMarker.selectedSize),
      );
      expect(
        HMapMarkerImage.sizeOf(HMapMarkerKind.user),
        const Size.square(HMapUserDot.size),
      );
      expect(HMapMarkerImage.anchor, const Offset(0.5, 0.5));
    });

    testWidgets('gives a PNG at the pixel ratio of the phone', (tester) async {
      await tester.runAsync(() async {
        final bytes = await HMapMarkerImage.png(
          HMapMarkerKind.selectedPlace,
          devicePixelRatio: 2.5,
        );
        // The PNG signature.
        expect(bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 180);
        expect(frame.image.height, 180);
        // Below the pin, inside the circle, the chosen marker is plum.
        final pixels = await frame.image.toByteData();
        const middle = ((90 + 45) * 180 + 90) * 4;
        final plum = HoreliaColors.light.plum;
        expect(pixels!.getUint8(middle), (plum.r * 255).round());
        frame.image.dispose();
        codec.dispose();
      });
    });

    test('repaints only when the kind or the colors change', () {
      const place = HMapMarkerPainter(
        kind: HMapMarkerKind.place,
        colors: HoreliaColors.light,
      );
      expect(place.shouldRepaint(place), isFalse);
      expect(
        place.shouldRepaint(
          const HMapMarkerPainter(
            kind: HMapMarkerKind.user,
            colors: HoreliaColors.light,
          ),
        ),
        isTrue,
      );
    });
  });

  group('HoreliaMapStyle', () {
    List<Map<String, dynamic>> rules() => [
      for (final rule in jsonDecode(HoreliaMapStyle.json()) as List<dynamic>)
        rule as Map<String, dynamic>,
    ];

    String hex(Color color) =>
        '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

    test('paints the ground, the streets and the parks with the tokens', () {
      const colors = HoreliaColors.light;
      final style = HoreliaMapStyle.json();
      expect(style, contains(hex(colors.offWhite)));
      expect(style, contains(hex(colors.white)));
      expect(style, contains(hex(colors.line)));
      expect(style, contains(hex(colors.successBg)));
      expect(hex(colors.offWhite), '#f8f5f2');
    });

    test('hides the business points and the transit, keeps the parks', () {
      bool off(String feature) => rules().any(
        (rule) =>
            rule['featureType'] == feature &&
            !rule.containsKey('elementType') &&
            (rule['stylers'] as List<dynamic>).any(
              (styler) => (styler as Map)['visibility'] == 'off',
            ),
      );
      expect(off('poi'), isTrue);
      expect(off('transit'), isTrue);
      expect(off('poi.park'), isFalse);
    });

    test('every rule has stylers, and no field is null', () {
      for (final rule in rules()) {
        expect(rule['stylers'], isNotEmpty);
        expect(rule.values, isNot(contains(null)));
      }
    });
  });
}
