import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/demo/demo_panel.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  late DemoController demo;
  late int sessionChanges;
  late int restarts;
  final navigatorKey = GlobalKey<NavigatorState>();

  setUp(() {
    demo = DemoController(latency: Duration.zero);
    sessionChanges = 0;
    restarts = 0;
  });
  tearDown(() => demo.dispose());

  Future<void> pumpPanel(WidgetTester tester) => tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(390, 844), disableAnimations: true),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        theme: HoreliaTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => DemoPanelHost(
          controller: demo,
          navigatorKey: navigatorKey,
          onSessionChanged: () => sessionChanges++,
          onRestart: () => restarts++,
          child: child!,
        ),
        home: const Scaffold(body: Text('tela')),
      ),
    ),
  );

  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(l10n.demoPanelButton));
    await tester.pumpAndSettle();
  }

  testWidgets('opens with the scenarios and the session', (tester) async {
    await pumpPanel(tester);
    await openPanel(tester);

    expect(find.text(l10n.demoPanelTitle), findsOneWidget);
    expect(find.text(l10n.demoScenarioOffline), findsOneWidget);
    expect(find.text(l10n.demoSessionGuest), findsOneWidget);
  });

  testWidgets('changes the scenario', (tester) async {
    await pumpPanel(tester);
    await openPanel(tester);

    await tester.tap(find.text(l10n.demoScenarioOffline));
    await tester.pump();

    expect(demo.scenario.value, DemoScenario.offline);
  });

  testWidgets('changes the session and closes', (tester) async {
    await pumpPanel(tester);
    await openPanel(tester);

    await tester.tap(find.text(l10n.demoSessionSignedIn));
    await tester.pumpAndSettle();

    expect(demo.session.value, DemoSession.signedIn);
    expect(sessionChanges, 1);
    expect(find.text(l10n.demoPanelTitle), findsNothing);
  });

  testWidgets('restarts from the beginning', (tester) async {
    await pumpPanel(tester);
    demo.scenario.value = DemoScenario.error;
    await openPanel(tester);

    await tester.tap(find.text(l10n.demoRestart));
    await tester.pumpAndSettle();

    expect(demo.scenario.value, DemoScenario.normal);
    expect(restarts, 1);
  });

  testWidgets('the button can be dragged out of the way', (tester) async {
    await pumpPanel(tester);
    final button = find.bySemanticsLabel(l10n.demoPanelButton);
    final before = tester.getCenter(button);

    await tester.drag(button, const Offset(-100, -200));
    await tester.pump();

    expect(tester.getCenter(button), isNot(before));
  });
}
