import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/reviews_tab.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../helpers/fake_account.dart';
import '../../helpers/pump_app.dart';

/// Where the two notices of spec 007 lead when she is not signed in
/// (contracts/avisos.md, T085): "Como foi?" invites her to sign in and
/// comes back to the review (rule 16); the reply of the salon opens the
/// reviews of the place, which are public.
void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      clock: FixedClock(DateTime.utc(2026, 11, 20, 13)),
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

  Future<GoRouter> openAsGuest(WidgetTester tester, String location) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = DemoSession.guest;
    final router = createRouter(initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev, router: router),
      ),
    );
    await settle(tester);
    return router;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(HTextField, label),
    matching: find.byType(EditableText),
  );

  testWidgets('"Como foi?" invites a guest to sign in and comes back', (
    tester,
  ) async {
    const review = ReviewRoute(id: DemoAppointments.pastManicureId);
    final router = await openAsGuest(tester, review.location);
    expect(find.byType(AccountOnlyView), findsOneWidget);

    await tap(tester, find.text(l10n.signInOrCreate));
    expect(find.byType(SignInView), findsOneWidget);
    await tap(tester, find.text(l10n.signInEmail));
    await tester.enterText(field(l10n.emailLabel), DemoData.email);
    await tap(tester, find.text(l10n.signInSendCode));
    await tester.enterText(
      find.descendant(
        of: find.byType(HCodeField),
        matching: find.byType(EditableText),
      ),
      DemoData.signInCode,
    );
    await settle(tester);
    if (find.byType(SignUpView).evaluate().isNotEmpty) {
      await tester.enterText(field(l10n.nameLabel), DemoData.fullName);
      await tester.enterText(field(l10n.phoneLabel), DemoData.phone);
      await tester.pump();
      await tap(tester, find.text(l10n.signUpSubmit));
    }

    expect(demo().session.value, DemoSession.signedIn);
    expect(find.byType(SignInView, skipOffstage: false), findsNothing);
    expect(find.byType(AccountOnlyView), findsNothing);
    // Back on the review, with no sign-in screen left below it.
    expect(router.state.uri.path, review.location);
  });

  testWidgets('the reply of the salon opens the reviews for a guest', (
    tester,
  ) async {
    await openAsGuest(
      tester,
      const PlaceRoute(
        slug: 'studio-bela-flor',
        tab: PlaceTab.reviews,
      ).location,
    );

    expect(find.byType(ReviewsTab), findsOneWidget);
    expect(find.byType(AccountOnlyView), findsNothing);
  });
}
