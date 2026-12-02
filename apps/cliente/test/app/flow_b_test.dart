import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/search_view.dart';
import 'package:horelia_cliente/features/discover/ui/widgets/discover_map.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notifications_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// Início and Descobrir of spec 002 (US-008), with the demonstration data
/// (quickstart, flow B). "Now" is 10:00 of a Friday in the city of the demo.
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

  Finder placeCard(String name) => find.widgetWithText(HPlaceCard, name);

  testWidgets('a guest finds a place by type, filters and looks at the map', (
    tester,
  ) async {
    await openApp(tester, DemoSession.guest);
    expect(find.text(l10n.homeGreetingGuest), findsOneWidget);
    expect(placeCard('Studio Bela Flor'), findsOneWidget);

    // A type of service opens Descobrir with it searched.
    await tap(tester, find.text('Massagem'));
    expect(find.byType(DiscoverView), findsOneWidget);
    expect(find.text(l10n.placesCount(1)), findsOneWidget);
    expect(placeCard('Espaço Dália'), findsOneWidget);
    expect(placeCard('Studio Bela Flor'), findsNothing);

    // Clearing the words brings every place back.
    await tap(tester, find.bySemanticsLabel(l10n.searchClear));
    expect(find.text(l10n.placesCount(3)), findsOneWidget);

    // A quick filter: only places with a free time today.
    await tap(tester, find.text(l10n.quickToday));
    expect(find.text(l10n.placesCount(2)), findsOneWidget);
    expect(placeCard('Ateliê Íris'), findsNothing);

    // The sheet narrows it further and shows how many match.
    await tap(tester, find.bySemanticsLabel(l10n.filtersLabel));
    expect(find.byType(FiltersView), findsOneWidget);
    expect(find.text(l10n.filtersApplyCount(2)), findsOneWidget);
    await tap(tester, find.widgetWithText(HChip, l10n.distanceInKm('1')));
    await tap(tester, find.text(l10n.filtersApplyCount(1)));
    expect(find.byType(FiltersView), findsNothing);
    expect(find.text(l10n.placesCount(1)), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.filtersActive(1)), findsOneWidget);

    // The same result on the map.
    await tap(tester, find.text(l10n.viewMap));
    expect(find.byType(DiscoverMap), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.mapSelected('Studio Bela Flor')),
      findsOneWidget,
    );

    // The card opens the profile of the place (flow C).
    await tap(tester, find.widgetWithText(HPlaceCard, 'Studio Bela Flor'));
    expect(find.byType(PlaceView), findsOneWidget);
    expect(find.text(l10n.placeTabServices), findsOneWidget);
  });

  testWidgets('searches by typing and picks a suggestion', (tester) async {
    await openApp(tester, DemoSession.guest);

    await tap(tester, find.text(l10n.searchHint));
    expect(find.byType(SearchView), findsOneWidget);
    expect(find.text(l10n.searchRecent), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'es');
    await settle(tester);
    expect(find.text(l10n.searchServices), findsOneWidget);
    expect(find.text('Espaço Dália', findRichText: true), findsOneWidget);

    await tap(tester, find.text('Esmaltação em gel', findRichText: true));
    expect(find.byType(DiscoverView), findsOneWidget);
    expect(find.text('Esmaltação em gel'), findsOneWidget);
    expect(placeCard('Studio Bela Flor'), findsOneWidget);
    expect(find.text(l10n.placesCount(1)), findsOneWidget);

    // The search is remembered.
    await tap(tester, find.text('Esmaltação em gel'));
    expect(find.byType(SearchView), findsOneWidget);
    expect(find.widgetWithText(HChip, 'Esmaltação em gel'), findsOneWidget);
  });

  testWidgets('a heart sends a guest to the sign-in; an account saves', (
    tester,
  ) async {
    await openApp(tester, DemoSession.guest);

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    expect(find.byType(SignInView), findsOneWidget);

    // Signing in (here, from the demonstration panel) reloads Início.
    demo().session.value = DemoSession.signedIn;
    await settle(tester);
    await tester.tap(find.bySemanticsLabel(l10n.back));
    await settle(tester);
    expect(find.byType(HomeView), findsOneWidget);
    // Início is now the one of an account (it was scrolled to the places).
    expect(find.text(l10n.appointmentBookAgain), findsOneWidget);
    expect(find.text(l10n.homeGuestTitle), findsNothing);
    // Back signed in, the place she tapped is saved (spec 007, FR-007).
    expect(
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
      findsOneWidget,
    );

    // An account takes it out and saves it again in one tap each.
    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
    );
    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    expect(
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
      findsOneWidget,
    );
  });

  testWidgets('a guest who closes the invitation saves nothing', (
    tester,
  ) async {
    await openApp(tester, DemoSession.guest);

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );
    expect(find.byType(SignInView), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.back));
    await settle(tester);

    expect(find.byType(HomeView), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
      findsOneWidget,
    );
    expect(
      demo().memory(DemoFavorites.new).placeIds,
      isNot(contains(DemoPlaces.studioBelaFlor.id)),
    );
  });

  testWidgets('"ver no mapa" opens Descobrir on the map', (tester) async {
    await openApp(tester, DemoSession.signedIn);

    await tap(tester, find.text(l10n.seeOnMap));
    expect(find.byType(DiscoverMap), findsOneWidget);
    expect(find.byType(HMapPin), findsNWidgets(3));

    await tap(tester, find.bySemanticsLabel('Ateliê Íris'));
    expect(
      find.bySemanticsLabel(l10n.mapSelected('Ateliê Íris')),
      findsOneWidget,
    );
  });

  testWidgets('the panel scenarios reach the screens', (tester) async {
    await openApp(tester, DemoSession.guest);

    demo().scenario.value = DemoScenario.empty;
    await tap(tester, find.text('Unhas'));
    expect(find.text(l10n.emptySearchTitle), findsOneWidget);

    demo().scenario.value = DemoScenario.offline;
    await tap(tester, find.text(l10n.quickToday));
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);

    demo().scenario.value = DemoScenario.normal;
    await tap(tester, find.text(l10n.tryAgain));
    expect(placeCard('Studio Bela Flor'), findsOneWidget);
  });

  testWidgets('the bell opens the notifications', (tester) async {
    await openApp(tester, DemoSession.signedIn);

    await tap(tester, find.bySemanticsLabel(l10n.notificationsUnread(2)));
    expect(find.byType(NotificationsView), findsOneWidget);
    expect(find.text(l10n.notificationsLabel), findsOneWidget);

    await tester.tap(find.byType(HIconButton).first);
    await settle(tester);
    expect(find.byType(HomeView), findsOneWidget);
  });
}
