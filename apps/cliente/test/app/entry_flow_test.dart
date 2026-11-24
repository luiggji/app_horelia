import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Where the entry flow ends (`app/router/entry_flow.dart`): a guest who is
/// sent to sign in from a screen comes back to that screen, kept under the
/// flow; the entry from the first opening of the app is in `flow_a_test`.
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
    for (var i = 0; i < 4; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  Future<GoRouter> openApp(WidgetTester tester, String location) async {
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

  /// Signs in with the code and fills the sign-up.
  Future<void> createAccount(WidgetTester tester) async {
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
    expect(find.byType(SignUpView), findsOneWidget);
    await tester.enterText(field(l10n.nameLabel), DemoData.fullName);
    await tester.enterText(field(l10n.phoneLabel), DemoData.phone);
    await tester.pump();
    await tap(tester, find.text(l10n.signUpSubmit));
  }

  /// Nothing of the entry flow is left on screen or under it.
  void expectNoEntryLeft() {
    expect(find.byType(PermissionView, skipOffstage: false), findsNothing);
    expect(find.byType(SignInView, skipOffstage: false), findsNothing);
    expect(find.byType(CodeView, skipOffstage: false), findsNothing);
    expect(find.byType(SignUpView, skipOffstage: false), findsNothing);
    expect(find.byType(EmailSignInView, skipOffstage: false), findsNothing);
  }

  testWidgets('a guest who taps the heart of a place comes back to the place', (
    tester,
  ) async {
    final router = await openApp(tester, '/places/studio-bela-flor');

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    await createAccount(tester);

    // Straight back, with no permission screens and nothing under it.
    expectNoEntryLeft();
    expect(find.byType(PlaceView), findsOneWidget);
    expect(find.byType(HomeView), findsNothing);
    expect(demo().session.value, DemoSession.signedIn);
    expect(router.canPop(), isFalse);
  });

  testWidgets('a guest who signs in from a tab comes back to the tab', (
    tester,
  ) async {
    await openApp(tester, '/favorites');
    expect(find.byType(FavoritesView), findsOneWidget);

    await tap(tester, find.text(l10n.signInOrCreate));
    await createAccount(tester);

    expectNoEntryLeft();
    expect(find.byType(FavoritesView), findsOneWidget);
    expect(find.byType(HomeView), findsNothing);
    expect(demo().session.value, DemoSession.signedIn);
  });

  testWidgets('a guest who gives up signing in is back where she was', (
    tester,
  ) async {
    await openApp(tester, '/places/studio-bela-flor');

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    expect(find.byType(SignInView), findsOneWidget);
    // Already a guest: the back button, not "continuar como convidada".
    expect(find.text(l10n.continueAsGuest), findsNothing);
    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(PlaceView), findsOneWidget);
    expect(demo().session.value, DemoSession.guest);
    expect(find.byType(SignInView, skipOffstage: false), findsNothing);
  });

  testWidgets('a guest who changes her mind on the e-mail step is back on '
      'the entry screen, with the place under it', (tester) async {
    await openApp(tester, '/places/studio-bela-flor');

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    await tap(tester, find.text(l10n.signInEmail));
    expect(find.byType(EmailSignInView), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(l10n.back));
    expect(find.byType(SignInView), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(PlaceView), findsOneWidget);
  });

  testWidgets('reopening with the sign-up open goes back to the sign-up, '
      'and leaving it ends the session (FR-019)', (tester) async {
    // An account signed in before the app closed, without the sign-up done.
    demo().memory(FakeAccountMemory.new).signUpOpen = true;
    final router = createRouter();
    addTearDown(router.dispose);
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev, router: router),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(find.byType(SignUpView), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await settle(tester);

    expect(find.byType(SignInView), findsOneWidget);
    expect(demo().memory(FakeAccountMemory.new).signUpOpen, isFalse);
  });
}
