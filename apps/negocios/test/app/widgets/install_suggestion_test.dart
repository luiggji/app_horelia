import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/install_prompt.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/web/install.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

// Spec 010, T086: the suggestion to install shows once, with "Agora não",
// the steps of Safari on the iPhone, and installed marks the `install`
// item of the salon once (FR-039), with a fake `beforeinstallprompt`.
void main() {
  group('InstallPrompt', () {
    late FakeInstallBridge bridge;
    late MemoryBrowser browser;
    late List<String> marked;
    late int installs;

    InstallPrompt build() {
      final prompt = InstallPrompt(
        bridge: bridge,
        browser: browser,
        mark: (id) async => marked.add(id),
        onInstalled: () => installs++,
      );
      addTearDown(prompt.close);
      return prompt..start();
    }

    setUp(() {
      bridge = FakeInstallBridge();
      browser = MemoryBrowser();
      marked = [];
      installs = 0;
    });

    test('nothing until the browser offers; "Agora não" is for good', () async {
      final prompt = build();
      expect(prompt.state, const InstallState());
      bridge.offer();
      await Future<void>.delayed(Duration.zero);
      expect(prompt.state.offer, InstallOffer.prompt);
      prompt.answer();
      expect(prompt.state.offer, InstallOffer.none);
      expect(browser.readDevice(InstallPrompt.answeredKey), isNotNull);
      // Another visit: the browser offers again, the panel does not.
      final again = build();
      bridge.offer();
      await Future<void>.delayed(Duration.zero);
      expect(again.state.offer, InstallOffer.none);
    });

    test('"Instalar" opens the browser question; a no there counts', () async {
      final prompt = build();
      bridge
        ..accepts = false
        ..offer();
      await Future<void>.delayed(Duration.zero);
      await prompt.install();
      expect(bridge.prompts, 1);
      expect(prompt.state.offer, InstallOffer.none);
      expect(browser.readDevice(InstallPrompt.answeredKey), isNotNull);
    });

    test('installed: marks each salon once, and only installed', () async {
      final prompt = build();
      await prompt.markFor('a');
      expect(marked, isEmpty);
      bridge
        ..offer()
        ..install();
      await Future<void>.delayed(Duration.zero);
      expect(installs, 1);
      expect(prompt.state, const InstallState(installed: true));
      await prompt.markFor('a');
      await prompt.markFor('a');
      await prompt.markFor('b');
      expect(marked, ['a', 'b']);
      expect(const InstallState().hashCode, isNot(prompt.state.hashCode));
    });

    test('the iPhone gets the steps; on its own screen, nothing', () {
      bridge.apple = true;
      expect(build().state.offer, InstallOffer.appleSteps);
      bridge.standalone = true;
      expect(build().state, const InstallState(installed: true));
    });
  });

  group('InstallSuggestion in the banners', () {
    late FakeInstallBridge bridge;
    late MemoryBrowser browser;
    late List<String> marked;
    late _MockEstablishments establishments;

    setUp(() async {
      await setUpApp();
      bridge = FakeInstallBridge();
      browser = MemoryBrowser();
      marked = [];
      establishments = _MockEstablishments();
      when(() => establishments.getAccess('s1')).thenAnswer(
        (_) async => const Success(
          SalonAccess(
            role: MembershipRole.owner,
            establishmentStatus: EstablishmentStatus.approved,
          ),
        ),
      );
      final prompt = InstallPrompt(
        bridge: bridge,
        browser: browser,
        mark: (id) async => marked.add(id),
      )..start();
      await getIt.unregister<InstallPrompt>();
      await getIt.unregister<AccessGate>();
      getIt
        ..registerSingleton<InstallPrompt>(
          prompt,
          dispose: (prompt) => prompt.close(),
        )
        ..registerSingleton<AccessGate>(AccessGate(establishments));
      await getIt<AccessGate>().refresh('s1');
    });

    Future<void> pump(WidgetTester tester) async {
      useScreen(tester, phoneScreen);
      final router = GoRouter(
        initialLocation: '/e/s1/agenda',
        routes: [
          GoRoute(
            path: '/e/:id/agenda',
            builder: (_, _) =>
                const Scaffold(body: PanelBanners(establishmentId: 's1')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.pumpAndSettle();
    }

    bool shows(String text) =>
        find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

    // The prompt was made outside the test's clock: let its stream speak.
    Future<void> settle(WidgetTester tester) async {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }

    testWidgets('Chrome: "Instalar" and "Agora não"', (tester) async {
      await pump(tester);
      expect(shows('Instalar na tela inicial'), isFalse);
      bridge.offer();
      await settle(tester);
      expect(shows('Instalar na tela inicial'), isTrue);
      await tester.tap(find.text('Instalar'));
      await settle(tester);
      expect(bridge.prompts, 1);
      // Accepted: the browser installs it, and the item is marked.
      bridge.install();
      await settle(tester);
      expect(shows('Instalar na tela inicial'), isFalse);
      expect(marked, ['s1']);
    });

    testWidgets('Chrome: "Agora não" closes it', (tester) async {
      await pump(tester);
      bridge.offer();
      await settle(tester);
      await tester.tap(find.text('Agora não'));
      await settle(tester);
      expect(shows('Instalar na tela inicial'), isFalse);
    });

    testWidgets('iPhone: the steps of Safari, "Entendi" for good', (
      tester,
    ) async {
      bridge.apple = true;
      getIt<InstallPrompt>().answer();
      browser.removeDevice(InstallPrompt.answeredKey);
      bridge.offer();
      await pump(tester);
      expect(shows('Adicionar à Tela de Início'), isTrue);
      await tester.tap(find.text('Ver como'));
      await tester.pumpAndSettle();
      expect(find.text('Toque em Compartilhar'), findsOneWidget);
      expect(find.text('Escolha "Adicionar à Tela de Início"'), findsOneWidget);
      expect(find.text('Toque em Adicionar'), findsOneWidget);
      await tester.ensureVisible(find.text('Entendi'));
      await tester.tap(find.text('Entendi'));
      await settle(tester);
      expect(shows('Adicionar à Tela de Início'), isFalse);
    });

    testWidgets('a banner of the panel wins the room', (tester) async {
      final watch = ConnectivityWatch(MemoryBrowser(online: false));
      await getIt.unregister<ConnectivityWatch>();
      getIt.registerSingleton<ConnectivityWatch>(watch);
      bridge.offer();
      await pump(tester);
      expect(shows('Instalar na tela inicial'), isFalse);
    });
  });
}
