import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/features/onboarding/ui/views/welcome_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  setUp(() => configureDependencies(flavor: AppFlavor.dev));
  tearDown(getIt.reset);

  /// Opens the app as a guest who has been in before, unless [session]
  /// says otherwise.
  Future<void> openApp(
    WidgetTester tester, {
    AppFlavor flavor = AppFlavor.dev,
    DemoSession session = DemoSession.guest,
  }) async {
    getIt<DemoController>().session.value = session;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: flavor),
      ),
    );
    // The splash waits for its images (here, up to the limit, as images do
    // not load in widget tests), stays for its minimum time and opens the
    // destination.
    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await tester.pumpAndSettle();
  }

  /// The title of the open tab, in the top bar.
  Finder tabTitle(AppTab tab) => find.descendant(
    of: find.byType(HTopBar),
    matching: find.text(tab.label(l10n)),
  );

  Finder bottomBarTab(AppTab tab) => find.descendant(
    of: find.byType(HBottomNavBar),
    matching: find.text(tab.label(l10n)),
  );

  testWidgets('opens on the splash', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev),
      ),
    );
    await tester.pump();

    expect(find.byType(HSplash), findsOneWidget);
    expect(find.byType(HBottomNavBar), findsNothing);

    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await tester.pumpAndSettle();
  });

  testWidgets('the first time, goes on to the welcome screens', (tester) async {
    await openApp(tester, session: DemoSession.none);

    expect(find.byType(WelcomeView), findsOneWidget);
    expect(find.byType(HBottomNavBar), findsNothing);
  });

  testWidgets('then shows the Início tab with the five tabs below', (
    tester,
  ) async {
    await openApp(tester);

    expect(find.byType(HSplash), findsNothing);
    expect(tabTitle(AppTab.home), findsOneWidget);
    for (final tab in AppTab.values) {
      expect(bottomBarTab(tab), findsOneWidget, reason: tab.name);
    }
    expect(find.text(l10n.comingSoonTitle), findsOneWidget);
    expect(find.text(l10n.comingSoonHome), findsOneWidget);
  });

  testWidgets('moves between the tabs from the bottom bar', (tester) async {
    await openApp(tester);

    for (final tab in AppTab.values.reversed) {
      await tester.tap(bottomBarTab(tab));
      await tester.pumpAndSettle();

      expect(tabTitle(tab), findsOneWidget, reason: tab.name);
      expect(find.text(tab.comingSoon(l10n)), findsOneWidget);
    }
  });

  testWidgets('tapping the open tab again keeps it open', (tester) async {
    await openApp(tester);

    await tester.tap(bottomBarTab(AppTab.discover));
    await tester.pumpAndSettle();
    await tester.tap(bottomBarTab(AppTab.discover));
    await tester.pumpAndSettle();

    expect(tabTitle(AppTab.discover), findsOneWidget);
  });

  testWidgets('marks dev and stg builds, never production', (tester) async {
    await openApp(tester);
    expect(find.byType(Banner), findsOneWidget);
    expect(find.text('DEV'), findsNothing); // drawn, not a Text widget
    expect(
      tester.widget<Banner>(find.byType(Banner)).message,
      AppFlavor.dev.name.toUpperCase(),
    );

    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    configureDependencies(flavor: AppFlavor.prod);
    await openApp(tester, flavor: AppFlavor.prod);
    expect(find.byType(Banner), findsNothing);
  });

  testWidgets('names the app in Portuguese', (tester) async {
    await openApp(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('pt', 'BR'));
    expect(
      app.onGenerateTitle!(tester.element(find.byType(HTopBar))),
      'Horélia',
    );
  });
}
