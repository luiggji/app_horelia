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

  // Spec 010: every piece is born off while its key is empty (plan, "Cada
  // peça nasce desligada").
  group('NegociosConfig keys of spec 010', () {
    test('are off by default', () {
      final config = NegociosConfig.fromEnvironment();
      expect(config.turnstileSiteKey, isNull);
      expect(config.webPushVapidPublicKey, isNull);
      expect(config.establishmentTermsUrl, isNull);
      expect(config.hasContact, isFalse);
      expect(config.build, 0);
    });

    for (final flavor in AppFlavor.values) {
      test('config/${flavor.name}.example.json keeps them empty', () {
        final file = File('config/${flavor.name}.example.json');
        final values = jsonDecode(file.readAsStringSync()) as Map;
        for (final key in [
          NegociosConfig.turnstileSiteKeyKey,
          NegociosConfig.webPushVapidPublicKeyKey,
          NegociosConfig.establishmentTermsUrlKey,
          NegociosConfig.contactWhatsappKey,
          NegociosConfig.contactEmailKey,
        ]) {
          expect(values[key], '', reason: key);
        }
      });
    }

    test('reads the build number', () {
      expect(NegociosConfig.buildOf('42'), 42);
      expect(NegociosConfig.buildOf(' 7 '), 7);
      expect(NegociosConfig.buildOf(''), 0);
      expect(NegociosConfig.buildOf('-3'), 0);
      expect(NegociosConfig.buildOf('abc'), 0);
    });

    test('reads the contact of Horélia', () {
      expect(NegociosConfig.whatsappOf('+55 (43) 99999-0000'), '5543999990000');
      expect(NegociosConfig.whatsappOf('123'), isNull);
      expect(
        NegociosConfig.emailOf(' oi@horelia.com.br '),
        'oi@horelia.com.br',
      );
      expect(NegociosConfig.emailOf('sem-arroba'), isNull);
      expect(NegociosConfig.textOf('  '), isNull);
      const config = NegociosConfig(
        contactWhatsapp: '5543999990000',
        contactEmail: 'oi@horelia.com.br',
      );
      expect(config.hasContact, isTrue);
      expect(
        config.contactWhatsappUri.toString(),
        'https://wa.me/5543999990000',
      );
      expect(config.contactEmailUri.toString(), 'mailto:oi@horelia.com.br');
      expect(const NegociosConfig().contactWhatsappUri, isNull);
      expect(const NegociosConfig().contactEmailUri, isNull);
    });
  });
}
