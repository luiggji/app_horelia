import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/shell/coming_soon_view.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notification_preferences_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/delete_account_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/privacy_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Favoritos, Notificações and Perfil of spec 002 (US-012), with the
/// demonstration data (quickstart, flow F). "Now" is 10:00 of a Friday in
/// the city of the demo.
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

  /// Waits for the screen that follows a tap and for the demonstration
  /// answers it asks for (a screen change and its data are two waits).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  Future<void> openApp(WidgetTester tester, DemoSession session) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = session;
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
    // Long lists only build what is near the screen: scroll down to it.
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        300,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(HBottomNavBar),
    matching: find.text(label),
  );

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(l10n.back).last);
    await settle(tester);
  }

  /// Lets a quick notice leave, so it does not cover what comes next.
  Future<void> letToastLeave(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  testWidgets('a guest is invited to sign in on Favoritos and Perfil', (
    tester,
  ) async {
    await openApp(tester, DemoSession.guest);

    await tap(tester, tab(l10n.tabFavorites));
    expect(find.byType(FavoritesView), findsOneWidget);
    expect(find.text(l10n.favoritesGuestTitle), findsOneWidget);

    await tap(tester, tab(l10n.tabProfile));
    expect(find.byType(ProfileView), findsOneWidget);
    expect(find.text(l10n.profileGuestTitle), findsOneWidget);
    expect(find.text(l10n.profileSignOut), findsNothing);

    // A row that is not built yet has its placeholder, never a dead end.
    await tap(tester, find.text(l10n.profileHelp));
    expect(find.byType(ComingSoonScreen), findsOneWidget);
    await tester.tap(find.byType(HIconButton).first);
    await settle(tester);

    await tap(tester, find.text(l10n.signInOrCreate));
    expect(find.byType(SignInView), findsOneWidget);

    // Signing in (here, from the demonstration panel) brings the account.
    demo().session.value = DemoSession.signedIn;
    await settle(tester);
    await back(tester);
    expect(find.text('Marina Alves'), findsOneWidget);
    expect(find.text(l10n.profileGuestTitle), findsNothing);
  });

  testWidgets('Favoritos follows the hearts of the other tabs, and back', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);

    await tap(tester, tab(l10n.tabFavorites));
    expect(find.text(l10n.placesCount(1)), findsOneWidget);
    expect(find.widgetWithText(HPlaceCard, 'Espaço Dália'), findsOneWidget);

    // A heart on Início reaches the list that is already open.
    await tap(tester, tab(l10n.tabHome));
    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    await tap(tester, tab(l10n.tabFavorites));
    expect(find.text(l10n.placesCount(2)), findsOneWidget);
    expect(find.widgetWithText(HPlaceCard, 'Studio Bela Flor'), findsOneWidget);

    // Taking one out here empties its heart on Início.
    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
    );
    expect(find.text(l10n.placesCount(1)), findsOneWidget);
    expect(find.text(l10n.favoriteRemoved), findsOneWidget);
    await tap(tester, tab(l10n.tabHome));
    expect(
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
      findsOneWidget,
    );

    // Taken out again, "Desfazer" saves it back on both.
    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    await tap(tester, tab(l10n.tabFavorites));
    await letToastLeave(tester);
    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
    );
    expect(find.text(l10n.placesCount(1)), findsOneWidget);
    await tester.tap(find.text(l10n.undo));
    await settle(tester);
    expect(find.text(l10n.placesCount(2)), findsOneWidget);
    expect(
      tester
          .widgetList<HPlaceCard>(find.byType(HPlaceCard))
          .map((card) => card.name),
      ['Studio Bela Flor', 'Espaço Dália'],
    );
    await tap(tester, tab(l10n.tabHome));
    expect(
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
      findsOneWidget,
    );
  });

  testWidgets('Favoritos empties, sends her to Descobrir and opens a place', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await tap(tester, tab(l10n.tabFavorites));

    await tap(tester, find.widgetWithText(HPlaceCard, 'Espaço Dália'));
    // The card opens the profile of the place (flow C).
    expect(find.byType(PlaceView), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.back));
    await settle(tester);
    expect(find.byType(FavoritesView), findsOneWidget);

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteRemove('Espaço Dália')),
    );
    expect(find.text(l10n.favoritesEmptyTitle), findsOneWidget);
    await letToastLeave(tester);

    await tap(tester, find.text(l10n.favoritesEmptyAction));
    expect(find.byType(DiscoverView), findsOneWidget);
  });

  testWidgets('reading the notifications takes the dot off the bell', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);

    await tap(tester, find.bySemanticsLabel(l10n.notificationsUnread(2)));
    expect(find.byType(NotificationsView), findsOneWidget);
    expect(find.text(l10n.notificationsToday), findsOneWidget);
    expect(find.text('Há 10 min'), findsOneWidget);
    expect(find.text(l10n.notificationWaitlistAction), findsOneWidget);

    await tap(tester, find.text(l10n.notificationsMarkAllRead));
    expect(find.text(l10n.notificationsMarkAllRead), findsNothing);

    await back(tester);
    expect(find.byType(HomeView), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.notificationsLabel), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.notificationsUnread(2)), findsNothing);

    // Opened again, they are still read.
    await tap(tester, find.bySemanticsLabel(l10n.notificationsLabel));
    expect(find.text(l10n.notificationsMarkAllRead), findsNothing);
    expect(find.text('Horário confirmado'), findsOneWidget);
  });

  testWidgets('changes her data, and Início greets her by the new name', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await tap(tester, tab(l10n.tabProfile));
    expect(find.text('Marina Alves'), findsOneWidget);

    await tap(tester, find.text(l10n.profileMyData));
    expect(find.byType(AccountView), findsOneWidget);

    // An invalid name stays on the form, with the reason.
    final name = find.descendant(
      of: find.widgetWithText(HTextField, l10n.nameLabel),
      matching: find.byType(EditableText),
    );
    await tester.enterText(name, 'Ana');
    await tap(tester, find.text(l10n.save));
    expect(find.text(l10n.nameErrorFull), findsOneWidget);

    await tester.enterText(name, 'Ana Clara Souza');
    await tap(tester, find.text(l10n.save));
    expect(find.byType(AccountView), findsNothing);
    expect(find.text(l10n.accountSaved), findsOneWidget);
    expect(find.text('Ana Clara Souza'), findsOneWidget);
    await letToastLeave(tester);

    await tap(tester, tab(l10n.tabHome));
    // Início is rebuilt by the session, not by the name: reopen it.
    demo().session.value = DemoSession.guest;
    demo().session.value = DemoSession.signedIn;
    await settle(tester);
    expect(find.text(l10n.homeGreeting('Ana')), findsOneWidget);
  });

  testWidgets('turns news and offers on, and Privacidade says so', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await tap(tester, tab(l10n.tabProfile));

    await tap(tester, find.text(l10n.profilePrivacy));
    expect(find.byType(PrivacyView), findsOneWidget);
    expect(
      find.text('Desligadas · você escolhe por onde receber'),
      findsOneWidget,
    );

    await tap(tester, find.text(l10n.preferencesMarketingTitle));
    expect(find.byType(NotificationPreferencesView), findsOneWidget);
    await tap(tester, find.text(l10n.preferencesMarketingTitle).last);
    expect(
      tester
          .widget<HSettingsRow>(
            find.widgetWithText(HSettingsRow, l10n.preferencesMarketingTitle),
          )
          .value,
      isTrue,
    );

    await back(tester);
    expect(
      find.text('Ligadas · você escolhe por onde receber'),
      findsOneWidget,
    );
  });

  testWidgets('excluir a conta stops at the confirmation in the demo', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await tap(tester, tab(l10n.tabProfile));
    await tap(tester, find.text(l10n.profilePrivacy));

    await tap(tester, find.text(l10n.deleteAccountAction));
    expect(find.byType(DeleteAccountView), findsOneWidget);
    expect(find.text(l10n.deleteAccountIntro('Marina')), findsOneWidget);

    await tap(tester, find.byType(HCheckbox));
    await tap(tester, find.widgetWithText(HButton, l10n.deleteAccountAction));
    // The final sheet asks for the code sent to her e-mail: a wrong one
    // deletes nothing; the one of the demonstration goes on.
    expect(find.text(l10n.deleteConfirmTitle), findsOneWidget);
    expect(
      find.text(
        '${l10n.deleteConfirmCodeSentTo} ${DemoData.email}.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(EditableText), '654321');
    await tap(tester, find.text(l10n.deleteConfirmAction));
    expect(find.text(l10n.codeError), findsOneWidget);
    await tester.enterText(find.byType(EditableText), DemoData.signInCode);
    await tap(tester, find.text(l10n.deleteConfirmAction));

    expect(find.text(l10n.deleteConfirmTitle), findsNothing);
    expect(find.byType(HAlert), findsOneWidget);
    expect(
      find.text(l10n.deleteAccountDemoMessage, findRichText: true),
      findsNothing,
    );
    expect(demo().session.value, DemoSession.signedIn);

    await tap(tester, find.text(l10n.deleteAccountKeep));
    expect(find.byType(PrivacyView), findsOneWidget);
  });

  testWidgets('sair da conta goes back to the sign-in', (tester) async {
    await openApp(tester, DemoSession.signedIn);
    await tap(tester, tab(l10n.tabProfile));

    await tap(tester, find.text(l10n.profileSignOut));

    expect(find.byType(SignInView), findsOneWidget);
    expect(find.byType(HBottomNavBar), findsNothing);
    expect(demo().session.value, DemoSession.none);
  });

  testWidgets('the panel scenarios reach Favoritos, Perfil and the bell', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);

    demo().scenario.value = DemoScenario.offline;
    await tap(tester, tab(l10n.tabFavorites));
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);

    demo().scenario.value = DemoScenario.empty;
    await tap(tester, find.text(l10n.tryAgain));
    expect(find.text(l10n.favoritesEmptyTitle), findsOneWidget);

    demo().scenario.value = DemoScenario.error;
    await tap(tester, tab(l10n.tabProfile));
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);

    demo().scenario.value = DemoScenario.normal;
    await tap(tester, find.text(l10n.tryAgain));
    expect(find.text('Marina Alves'), findsOneWidget);
  });
}
