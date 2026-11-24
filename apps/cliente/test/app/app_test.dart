import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
    ),
  );
  tearDown(getIt.reset);

  /// Waits for a demonstration answer and the screen that follows.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(getIt<DemoController>().latency);
    await tester.pumpAndSettle();
  }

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
    await settle(tester);
  }

  /// The screen of each tab.
  Finder tabScreen(AppTab tab) => switch (tab) {
    AppTab.home => find.byType(HomeView),
    AppTab.discover => find.byType(DiscoverView),
    AppTab.favorites => find.byType(FavoritesView),
    AppTab.profile => find.byType(ProfileView),
    AppTab.appointments => find.byType(AppointmentsView),
  };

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
    // The entry screen reads the last way in, as the demo answers do.
    await settle(tester);
  });

  testWidgets('the first time, goes on to the entry screen', (tester) async {
    await openApp(tester, session: DemoSession.none);

    expect(find.byType(SignInView), findsOneWidget);
    expect(find.byType(HBottomNavBar), findsNothing);
  });

  testWidgets('"recomeçar do início" restarts the data from the splash and '
      'keeps the real session', (tester) async {
    await openApp(tester, session: DemoSession.signedIn);
    expect(find.byType(HomeView), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.demoPanelButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.demoRestartHint), findsOneWidget);
    await tester.tap(find.text(l10n.demoRestart));
    await tester.pump();
    await tester.pump();

    expect(find.byType(HSplash), findsOneWidget);
    // The session is real since spec 003: "recomeçar" does not touch it.
    expect(getIt<DemoController>().session.value, DemoSession.signedIn);
    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await settle(tester);
    expect(find.byType(HomeView), findsOneWidget);
    expect(find.byType(SignInView), findsNothing);
  });

  testWidgets('the first screen fades in over the splash', (tester) async {
    getIt<DemoController>().session.value = DemoSession.none;
    await tester.pumpWidget(const HoreliaClienteApp(flavor: AppFlavor.dev));
    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await tester.pump();
    await tester.pump(HoreliaMotion.screenFade ~/ 2);

    // Halfway: the entry screen is coming in over the splash.
    expect(find.byType(HSplash), findsOneWidget);
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(SignInView),
            matching: find.byType(FadeTransition),
          )
          .last,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));

    await tester.pump(HoreliaMotion.screenFade);
    await tester.pump();
    expect(find.byType(HSplash), findsNothing);
    expect(find.byType(SignInView), findsOneWidget);
  });

  testWidgets('then shows the Início tab with the five tabs below', (
    tester,
  ) async {
    await openApp(tester);

    expect(find.byType(HSplash), findsNothing);
    expect(tabScreen(AppTab.home), findsOneWidget);
    expect(find.text(l10n.homeGreetingGuest), findsOneWidget);
    for (final tab in AppTab.values) {
      expect(bottomBarTab(tab), findsOneWidget, reason: tab.name);
    }
  });

  testWidgets('moves between the tabs from the bottom bar', (tester) async {
    await openApp(tester);

    for (final tab in AppTab.values.reversed) {
      await tester.tap(bottomBarTab(tab));
      await settle(tester);

      expect(tabScreen(tab), findsOneWidget, reason: tab.name);
    }
  });

  testWidgets('tapping the open tab again keeps it open', (tester) async {
    await openApp(tester);

    await tester.tap(bottomBarTab(AppTab.favorites));
    await settle(tester);
    await tester.tap(bottomBarTab(AppTab.favorites));
    await settle(tester);

    expect(tabScreen(AppTab.favorites), findsOneWidget);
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
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.prod,
    );
    await openApp(tester, flavor: AppFlavor.prod);
    expect(find.byType(Banner), findsNothing);
  });

  testWidgets('names the app in Portuguese', (tester) async {
    await openApp(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.locale, const Locale('pt', 'BR'));
    expect(
      app.onGenerateTitle!(tester.element(find.byType(HomeView))),
      'Horélia',
    );
  });
}
