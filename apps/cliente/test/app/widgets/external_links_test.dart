import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/widgets/external_links.dart';

import '../../helpers/pump_app.dart';

/// The links of a place that leave the app: WhatsApp, Instagram and the
/// way there (spec 004, contracts/app.md "Links do perfil").
void main() {
  group('the addresses', () {
    test('WhatsApp is wa.me with the digits of the number', () {
      expect(
        ExternalLinks.whatsapp('5543999990101').toString(),
        'https://wa.me/5543999990101',
      );
    });

    test('Instagram is the profile of the handle, without the @', () {
      expect(
        ExternalLinks.instagram('@studiobelaflor').toString(),
        'https://www.instagram.com/studiobelaflor/',
      );
      expect(
        ExternalLinks.instagram('atelie.iris').toString(),
        'https://www.instagram.com/atelie.iris/',
      );
    });

    test('the way there is the point of the place on the map', () {
      expect(
        ExternalLinks.directions(
          latitude: -23.293,
          longitude: -50.0795,
        ).toString(),
        'https://www.google.com/maps/search/?api=1&query=-23.293%2C-50.0795',
      );
    });
  });

  group('whether a place opens them', () {
    const demoSlugs = {'studio-bela-flor'};

    test('in the demonstration build, never', () {
      const links = ExternalLinks(realData: false, demoSlugs: demoSlugs);
      expect(links.opensFor('salao-de-verdade'), isFalse);
      expect(links.opensFor('studio-bela-flor'), isFalse);
    });

    test('with the real data, a real place does and a demonstration one '
        'does not', () {
      const links = ExternalLinks(realData: true, demoSlugs: demoSlugs);
      expect(links.opensFor('salao-de-verdade'), isTrue);
      expect(links.opensFor('studio-bela-flor'), isFalse);
    });
  });

  group('openPlaceLink', () {
    final url = ExternalLinks.whatsapp('5543999990101');
    late List<Uri> opened;

    setUp(() => opened = []);
    tearDown(getIt.reset);

    Future<void> tapLink(WidgetTester tester, String slug) async {
      await tester.pumpApp(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => openPlaceLink(context, slug: slug, url: url),
              child: const Text('link'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('link'));
      await tester.pump();
    }

    void register({bool realData = true, ExternalOpener? open}) =>
        getIt.registerSingleton<ExternalLinks>(
          ExternalLinks(
            realData: realData,
            demoSlugs: const {'studio-bela-flor'},
            open:
                open ??
                (url) async {
                  opened.add(url);
                  return true;
                },
          ),
        );

    testWidgets('a real place opens the link outside the app', (tester) async {
      register();
      await tapLink(tester, 'salao-de-verdade');

      expect(opened, [url]);
      expect(find.text(l10n.demoOutsideApp), findsNothing);
    });

    testWidgets('a demonstration place only says so', (tester) async {
      register();
      await tapLink(tester, 'studio-bela-flor');

      expect(opened, isEmpty);
      expect(find.text(l10n.demoOutsideApp), findsOneWidget);
    });

    testWidgets('without the links registered it is the demonstration', (
      tester,
    ) async {
      await tapLink(tester, 'salao-de-verdade');

      expect(find.text(l10n.demoOutsideApp), findsOneWidget);
    });

    testWidgets('when the phone does not open it, a notice says so', (
      tester,
    ) async {
      register(open: (_) async => false);
      await tapLink(tester, 'salao-de-verdade');
      expect(find.text(l10n.externalLinkFailed), findsOneWidget);
    });

    testWidgets('an error of the phone is the same notice', (tester) async {
      register(open: (_) async => throw Exception('no activity'));
      await tapLink(tester, 'salao-de-verdade');
      expect(find.text(l10n.externalLinkFailed), findsOneWidget);
    });
  });
}
