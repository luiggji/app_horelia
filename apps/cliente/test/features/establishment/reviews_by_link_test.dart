import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/reviews_tab.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../helpers/fake_account.dart';
import '../../helpers/pump_app.dart';

/// The "Avaliações" tab opened by a link (`/places/<slug>?tab=reviews`,
/// spec 007): it reads by itself, a guest reads it too, and back leads
/// somewhere (rules 15 and 16).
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

  Future<void> openAt(
    WidgetTester tester,
    String location, {
    required DemoSession session,
  }) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = session;
    final router = createRouter(initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev, router: router),
      ),
    );
    await settle(tester);
  }

  final reviewsLink = const PlaceRoute(
    slug: 'studio-bela-flor',
    tab: PlaceTab.reviews,
  ).location;

  test('the link names the tab', () {
    expect(reviewsLink, '/places/studio-bela-flor?tab=reviews');
  });

  for (final session in [DemoSession.guest, DemoSession.signedIn]) {
    testWidgets('opens on the reviews for ${session.name}', (tester) async {
      await openAt(tester, reviewsLink, session: session);

      expect(find.byType(ReviewsTab), findsOneWidget);
      expect(find.text('Juliana M.'), findsOneWidget);
      expect(find.text(l10n.accountOnlyTitle), findsNothing);
    });
  }

  testWidgets('back from the tab opened by a link goes to Descobrir', (
    tester,
  ) async {
    await openAt(tester, reviewsLink, session: DemoSession.guest);

    final back = find.bySemanticsLabel(l10n.back).first;
    await tester.ensureVisible(back);
    await tester.pumpAndSettle();
    await tester.tap(back);
    await settle(tester);

    expect(find.byType(DiscoverView), findsOneWidget);
  });

  testWidgets('a place with no review says so by the link too', (tester) async {
    await openAt(
      tester,
      const PlaceRoute(slug: 'atelie-iris', tab: PlaceTab.reviews).location,
      session: DemoSession.guest,
    );

    expect(find.byType(ReviewsTab), findsOneWidget);
  });
}
