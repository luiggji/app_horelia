import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_service.dart';
import 'package:horelia_negocios/features/web_notifications/ui/widgets/web_push_invite.dart';

import '../../helpers/test_app.dart';

// Spec 010, T087: NGW-37 in each state, the menu item only with the key,
// and the invitation on the agenda before the browser asks (FR-043).
void main() {
  late FakeWebPushBridge bridge;

  Future<void> setUpNotices({bool key = true}) async {
    await setUpApp();
    bridge = FakeWebPushBridge();
    await getIt.unregister<NegociosConfig>();
    getIt
      ..registerSingleton<NegociosConfig>(
        NegociosConfig(webPushVapidPublicKey: key ? 'BKeyForTests' : null),
      )
      ..registerSingleton<WebPushBridge>(bridge);
  }

  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    Size size = wideScreen,
  }) async {
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      gate: getIt<AccessGate>(),
      initialLocation: location,
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    return router;
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  }

  String notices(String id) => '/e/$id/notifications';

  Finder rich(String text) => find.textContaining(text, findRichText: true);

  testWidgets('never asked: the invitation, then "Ligar"', (tester) async {
    await setUpNotices();
    final router = await open(tester, notices(DemoIds.belaFlor));
    expect(find.text('Avisos neste navegador'), findsOneWidget);
    expect(
      find.text('Saiba na hora quando uma cliente marcar ou cancelar'),
      findsOneWidget,
    );
    expect(find.text('Novo horário'), findsOneWidget);
    expect(find.text('Horário cancelado pela cliente'), findsOneWidget);
    expect(find.text('Onde funciona'), findsOneWidget);
    // The menu has the item.
    expect(find.text('Avisos'), findsWidgets);
    expect(bridge.asked, 0, reason: 'the browser never asks alone');
    await tester.tap(find.text('Ligar'));
    await tester.settle();
    expect(bridge.asked, 1);
    final service = getIt<WebPushService>() as DemoWebPushService;
    expect(service.registered, hasLength(1));
    expect(find.text('Este navegador recebe os avisos.'), findsOneWidget);
    expect(
      find.text(
        'Você recebe os do salão todo. A profissional recebe só os dela.',
      ),
      findsOneWidget,
    );
    // Off with the switch.
    await tester.tap(find.text('Novo horário e cancelamento pela cliente'));
    await tester.settle();
    expect(service.registered, isEmpty);
    expect(
      find.text(
        'Avisos desligados. Este navegador não recebe mais nada do salão.',
      ),
      findsOneWidget,
    );
    expect(router.state.uri.path, notices(DemoIds.belaFlor));
    await end(tester);
  });

  testWidgets('"Agora não" goes back to the salon', (tester) async {
    await setUpNotices();
    final router = await open(tester, notices(DemoIds.belaFlor));
    await tester.tap(find.text('Agora não'));
    await tester.settle();
    expect(router.state.uri.path, '/e/${DemoIds.belaFlor}/agenda');
    await end(tester);
  });

  testWidgets('refused, unsupported, iPhone and a failure', (tester) async {
    await setUpNotices();
    bridge.permission = PushPermission.denied;
    await open(tester, notices(DemoIds.belaFlor));
    expect(rich('Os avisos estão bloqueados'), findsOneWidget);
    expect(find.text('Ligar'), findsNothing);
    await end(tester);

    await setUpNotices();
    bridge.supported = false;
    await open(tester, notices(DemoIds.belaFlor));
    expect(rich('Este navegador não manda avisos'), findsOneWidget);
    await end(tester);

    await setUpNotices();
    bridge
      ..apple = true
      ..supported = false;
    await open(tester, notices(DemoIds.belaFlor), size: phoneScreen);
    expect(rich('No iPhone, instale primeiro'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver o passo a passo'));
    await tester.tap(find.text('Ver o passo a passo'));
    await tester.settle();
    expect(find.text('Toque em Compartilhar'), findsOneWidget);
    await tester.tap(find.text('Entendi'));
    await tester.settle();
    expect(find.text('Toque em Compartilhar'), findsNothing);
    await end(tester);

    await setUpNotices();
    bridge.fails = true;
    await open(tester, notices(DemoIds.belaFlor));
    await tester.tap(find.text('Ligar'));
    await tester.settle();
    expect(rich('Não deu para ligar os avisos.'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);
    await end(tester);
  });

  testWidgets('a professional hears about her own appointments', (
    tester,
  ) async {
    await setUpNotices();
    bridge.permission = PushPermission.granted;
    await bridge.subscribe('k');
    await open(tester, notices(DemoIds.dalia));
    expect(find.text('Você recebe só os seus horários.'), findsOneWidget);
    await end(tester);
  });

  testWidgets('without the key: no item and the address opens the salon', (
    tester,
  ) async {
    await setUpNotices(key: false);
    final router = await open(tester, notices(DemoIds.belaFlor));
    expect(router.state.uri.path, '/e/${DemoIds.belaFlor}/agenda');
    expect(find.text('Avisos neste navegador'), findsNothing);
    expect(
      find.text('Saiba na hora quando uma cliente marcar ou cancelar'),
      findsNothing,
    );
    await end(tester);
  });

  testWidgets('the invitation on the agenda, once', (tester) async {
    await setUpNotices();
    getIt<Browser>().removeDevice(WebPushInvite.answeredKey);
    await open(tester, '/e/${DemoIds.belaFlor}/agenda');
    final invite = find.textContaining(
      'Saiba na hora quando uma cliente marcar ou cancelar',
      findRichText: true,
    );
    expect(invite, findsOneWidget);
    await tester.tap(find.text('Agora não'));
    await tester.settle();
    expect(invite, findsNothing);
    expect(getIt<Browser>().readDevice(WebPushInvite.answeredKey), isNotNull);
    await end(tester);

    await setUpNotices();
    getIt<Browser>().removeDevice(WebPushInvite.answeredKey);
    await open(tester, '/e/${DemoIds.belaFlor}/agenda');
    await tester.tap(find.text('Ligar'));
    await tester.settle();
    expect(bridge.asked, 1);
    expect(invite, findsNothing);
    await end(tester);
  });
}
