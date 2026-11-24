import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Início and Agendamentos show the same appointments: the tab of Início
/// stays alive under the others, so what changes there has to reach it.
/// "Now" is 10:00 of Wednesday, 11/11/2026, the "today" of the V2 screens.
void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      clock: FixedClock(DateTime.utc(2026, 11, 11, 13)),
    ),
  );
  tearDown(getIt.reset);

  DemoController demo() => getIt<DemoController>();

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  Future<void> openApp(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = DemoSession.signedIn;
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev),
      ),
    );
    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openTab(WidgetTester tester, AppTab tab) => tap(
    tester,
    find.descendant(
      of: find.byType(HBottomNavBar),
      matching: find.text(tab.label(l10n)),
    ),
  );

  Finder onHome(Finder finder) =>
      find.descendant(of: find.byType(HomeView), matching: finder);

  testWidgets('the card of Início opens that appointment', (tester) async {
    await openApp(tester);
    expect(onHome(find.text('Manicure em gel')), findsOneWidget);

    await tap(tester, onHome(find.text('Manicure em gel')));

    expect(find.byType(AppointmentDetailView), findsOneWidget);
    expect(find.text(l10n.appointmentNoticePassed(24)), findsOneWidget);
  });

  testWidgets('an appointment cancelled in Agendamentos leaves Início', (
    tester,
  ) async {
    await openApp(tester);
    expect(onHome(find.text('Manicure em gel')), findsOneWidget);
    expect(onHome(find.textContaining('16:00')), findsOneWidget);

    await openTab(tester, AppTab.appointments);
    await tap(tester, find.text('Manicure em gel'));
    await tap(tester, find.text(l10n.appointmentCancel));
    await tap(tester, find.text(l10n.cancelAnyway));

    await openTab(tester, AppTab.home);

    // The next one is now the one of Friday, at 15:00.
    expect(onHome(find.text('Manicure em gel')), findsNothing);
    expect(onHome(find.textContaining('16:00')), findsNothing);
    expect(
      onHome(find.text(l10n.appointmentWith('Studio Bela Flor', 'Ana Paula'))),
      findsOneWidget,
    );
    expect(onHome(find.textContaining('15:00')), findsOneWidget);
  });
}
