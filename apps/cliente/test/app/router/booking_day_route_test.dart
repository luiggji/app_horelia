import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../helpers/fake_account.dart';

/// `BookingRoute` with `day` (spec 005, "Quero a vaga"; flow rule 15): a day
/// in UTC or with its offset opens the calendar on it; anything else opens
/// the booking with no day.
void main() {
  setUp(
    () => configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      clock: FixedClock(DateTime.utc(2026, 11, 20, 13)),
    ),
  );
  tearDown(getIt.reset);

  Future<BookingView> openAt(WidgetTester tester, String location) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    getIt<DemoController>().session.value = DemoSession.signedIn;
    final router = createRouter(initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev, router: router),
      ),
    );
    await tester.pump();
    final view = tester.widget<BookingView>(find.byType(BookingView));
    // Lets the demonstration answer, so no timer is left behind.
    for (var i = 0; i < 3; i++) {
      await tester.pump(getIt<DemoController>().latency);
      await tester.pumpAndSettle();
    }
    return view;
  }

  BookingRoute route(String? day) => BookingRoute(
    slug: 'studio-bela-flor',
    services: const ['escova'],
    day: day,
  );

  testWidgets('a day in UTC opens the calendar on it', (tester) async {
    final view = await openAt(
      tester,
      route('2026-11-21T03:00:00.000Z').location,
    );

    expect(view.dayUtc, DateTime.utc(2026, 11, 21, 3));
    expect(view.services, ['escova']);
  });

  testWidgets('a day with its offset is read in UTC', (tester) async {
    final view = await openAt(
      tester,
      route('2026-11-21T00:00:00-03:00').location,
    );

    expect(view.dayUtc, DateTime.utc(2026, 11, 21, 3));
  });

  for (final day in ['2026-11-21T00:00:00', 'amanhã', '', null]) {
    testWidgets('"$day" opens the booking with no day', (tester) async {
      final view = await openAt(tester, route(day).location);

      expect(view.dayUtc, isNull);
    });
  }
}
