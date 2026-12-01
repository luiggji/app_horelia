import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/ui/views/code_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// The first entry of spec 002 (US-007), from the splash to Início, with the
/// demonstration data (quickstart, flow A).
void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
    ),
  );
  tearDown(getIt.reset);

  /// The phone of the V2 screens.
  Future<void> phoneScreen(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  /// Waits for a demonstration answer and the screen that follows.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump(getIt<DemoController>().latency);
    await tester.pumpAndSettle();
  }

  Future<void> openApp(WidgetTester tester) async {
    await phoneScreen(tester);
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev),
      ),
    );
    await tester.pump(SplashContent.maxPreparation);
    await tester.pump(SplashViewModel.defaultMinimumDisplay);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(HTextField, label),
    matching: find.byType(EditableText),
  );

  Finder codeField() => find.descendant(
    of: find.byType(HCodeField),
    matching: find.byType(EditableText),
  );

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Finder homeTitle() => find.byType(HomeView);

  testWidgets('signs in with the code, fills the sign-up and the permissions', (
    tester,
  ) async {
    await openApp(tester);
    // Straight from the splash to the entry screen, with no welcome screens.
    expect(find.byType(SignInView), findsOneWidget);
    expect(find.text(l10n.entryTitle), findsOneWidget);

    await tapText(tester, l10n.signInEmail);
    expect(find.byType(EmailSignInView), findsOneWidget);

    await tester.enterText(field(l10n.emailLabel), 'marina');
    await tapText(tester, l10n.signInSendCode);
    expect(find.text(l10n.emailErrorInvalid), findsOneWidget);

    await tester.enterText(field(l10n.emailLabel), DemoData.email);
    await tapText(tester, l10n.signInSendCode);
    await settle(tester);
    expect(find.byType(CodeView), findsOneWidget);
    expect(
      find.textContaining(DemoData.email, findRichText: true),
      findsOneWidget,
    );

    await tester.enterText(codeField(), '111111');
    await settle(tester);
    expect(find.text(l10n.codeError), findsOneWidget);

    await tester.enterText(codeField(), '');
    await tester.pump();
    await tester.enterText(codeField(), DemoData.signInCode);
    await settle(tester);
    expect(find.byType(SignUpView), findsOneWidget);

    await tapText(tester, l10n.signUpSubmit);
    expect(find.text(l10n.nameErrorRequired), findsOneWidget);
    expect(find.text(l10n.phoneErrorRequired), findsOneWidget);

    await tester.enterText(field(l10n.nameLabel), DemoData.fullName);
    await tester.enterText(field(l10n.phoneLabel), DemoData.phone);
    await tester.pump();
    await tapText(tester, l10n.signUpSubmit);
    await settle(tester);
    expect(find.byType(PermissionView), findsOneWidget);
    expect(find.text(l10n.locationTitle), findsOneWidget);

    await tapText(tester, l10n.locationAllow);
    await settle(tester);
    // The offer of notifications checks first whether it should show
    // (spec 006, FR-013).
    await settle(tester);
    expect(find.text(l10n.notificationsTitle), findsOneWidget);

    await tapText(tester, l10n.notNow);
    await settle(tester);
    expect(homeTitle(), findsOneWidget);
    expect(find.text(l10n.homeGreeting('Marina')), findsOneWidget);
    expect(getIt<DemoController>().session.value, DemoSession.signedIn);
  });

  testWidgets('goes on as a guest from the entry screen', (tester) async {
    await openApp(tester);

    await tapText(tester, l10n.continueAsGuest);
    await settle(tester);
    await settle(tester);

    expect(homeTitle(), findsOneWidget);
    expect(find.text(l10n.homeGreetingGuest), findsOneWidget);
    expect(getIt<DemoController>().session.value, DemoSession.guest);
  });

  testWidgets('goes back from the e-mail step to the entry screen', (
    tester,
  ) async {
    await openApp(tester);
    // Opened by the app itself: nothing under it, so no back button.
    expect(find.bySemanticsLabel(l10n.back), findsNothing);

    await tapText(tester, l10n.signInEmail);
    await tester.tap(find.bySemanticsLabel(l10n.back));
    await settle(tester);

    expect(find.byType(EmailSignInView), findsNothing);
    expect(find.byType(SignInView), findsOneWidget);
  });
}
