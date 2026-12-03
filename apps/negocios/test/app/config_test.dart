import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/flavor.dart';

// A published build never shows the demonstration to a salon (spec 005,
// T147).
void main() {
  group('NegociosConfig.ensureFitFor', () {
    test('dev runs on the demonstration', () {
      expect(
        () => const NegociosConfig().ensureFitFor(AppFlavor.dev),
        returnsNormally,
      );
    });

    for (final flavor in [AppFlavor.stg, AppFlavor.prod]) {
      test('${flavor.name} without the real data stops the start', () {
        expect(
          () => const NegociosConfig().ensureFitFor(flavor),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              allOf(
                contains(NegociosConfig.realDataKey),
                contains('config/${flavor.name}.json'),
              ),
            ),
          ),
        );
      });

      test('${flavor.name} with the real data starts', () {
        expect(
          () => const NegociosConfig(realData: true).ensureFitFor(flavor),
          returnsNormally,
        );
      });

      test('config/${flavor.name}.example.json turns the real data on', () {
        final file = File('config/${flavor.name}.example.json');
        final values = jsonDecode(file.readAsStringSync()) as Map;
        expect(values[NegociosConfig.realDataKey], isTrue);
      });
    }
  });

  group('NegociosConfig.salonSettings', () {
    test('is off by default', () {
      expect(const NegociosConfig().salonSettings, isFalse);
      expect(NegociosConfig.fromEnvironment().salonSettings, isFalse);
    });

    for (final flavor in AppFlavor.values) {
      test('config/${flavor.name}.example.json keeps the menu off', () {
        final file = File('config/${flavor.name}.example.json');
        final values = jsonDecode(file.readAsStringSync()) as Map;
        expect(values[NegociosConfig.salonSettingsKey], isFalse);
      });
    }
  });
}
