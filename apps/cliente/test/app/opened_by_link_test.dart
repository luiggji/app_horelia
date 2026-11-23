import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/shell/coming_soon_view.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/portfolio_photo_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notification_preferences_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/reminder_lead_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/pump_app.dart';

/// A screen opened by a link is the only one in the app: there is nothing
/// below it to go back to. Each one still has to lead somewhere, and none
/// may close itself (a phone without a back key would be stuck, and popping
/// the last page breaks the navigation).
void main() {
  setUp(
    () => configureDependencies(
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

  Future<GoRouter> openAt(
    WidgetTester tester,
    String location, {
    DemoSession session = DemoSession.signedIn,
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
    return router;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('back on a place opened by a link goes to Descobrir', (
    tester,
  ) async {
    await openAt(tester, const PlaceRoute(slug: 'studio-bela-flor').location);
    expect(find.byType(PlaceView), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.back).first);

    expect(find.byType(DiscoverView), findsOneWidget);
    expect(find.byType(PlaceView), findsNothing);
  });

  testWidgets('back on a place that does not exist goes to Descobrir too', (
    tester,
  ) async {
    await openAt(tester, const PlaceRoute(slug: 'salao-fantasma').location);
    expect(find.text(l10n.placeNotFoundTitle), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(DiscoverView), findsOneWidget);
  });

  testWidgets('back on a service opened by a link goes to its place', (
    tester,
  ) async {
    await openAt(
      tester,
      const ServiceRoute(
        slug: 'studio-bela-flor',
        serviceId: 'bela-flor-progressiva',
      ).location,
    );
    expect(find.byType(ServiceDetailView), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(PlaceView), findsOneWidget);
    expect(find.byType(ServiceDetailView), findsNothing);
    expect(find.text('Beleza com calma, do seu jeito.'), findsOneWidget);
  });

  testWidgets(
    '"Adicionar" on a service opened by a link takes the choice to the place',
    (tester) async {
      await openAt(
        tester,
        const ServiceRoute(
          slug: 'studio-bela-flor',
          serviceId: 'bela-flor-progressiva',
        ).location,
      );
      await tap(tester, find.text('Médio'));

      await tap(
        tester,
        find.text(
          l10n.serviceAddToBooking(const Money.fromReais(220).format()),
        ),
      );

      // Popping the only page would leave the app with nothing on screen.
      expect(tester.takeException(), isNull);
      expect(find.byType(PlaceView), findsOneWidget);
      expect(find.text('1 serviço · 2h30'), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.serviceRemove('Progressiva')),
        findsOneWidget,
      );
    },
  );

  testWidgets('back on a professional opened by a link goes to the team', (
    tester,
  ) async {
    await openAt(
      tester,
      const ProfessionalRoute(
        slug: 'studio-bela-flor',
        professionalId: 'pro-ana-paula',
      ).location,
    );
    expect(find.byType(ProfessionalView), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(PlaceView), findsOneWidget);
    expect(find.text('Bianca'), findsOneWidget);
  });

  testWidgets('closing a photo opened by a link goes to who made it', (
    tester,
  ) async {
    await openAt(
      tester,
      const PortfolioRoute(
        slug: 'studio-bela-flor',
        professionalId: 'pro-ana-paula',
        itemId: 'ana-3',
      ).location,
    );
    expect(find.byType(PortfolioPhotoView), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.portfolioClose));

    expect(find.byType(ProfessionalView), findsOneWidget);
    expect(find.byType(PortfolioPhotoView), findsNothing);
  });

  testWidgets('a visit already rated opened by a link shows no form', (
    tester,
  ) async {
    await openAt(
      tester,
      const ReviewRoute(id: DemoAppointments.pastStraighteningId).location,
    );

    expect(find.byType(ReviewView), findsOneWidget);
    expect(find.text(l10n.reviewAlreadyTitle), findsOneWidget);
    expect(find.text(l10n.reviewSend), findsNothing);

    await tap(tester, find.text(l10n.reviewSeeAppointments));
    expect(find.byType(AppointmentsView), findsOneWidget);
  });

  testWidgets('back on a screen that is not built yet goes to Início', (
    tester,
  ) async {
    await openAt(
      tester,
      const ProfileTopicRoute(topic: ProfileTopic.help).location,
    );
    expect(find.byType(ComingSoonScreen), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.back));

    expect(find.byType(HomeView), findsOneWidget);
  });

  testWidgets('"Salvar" on the reminder opened by a link goes to preferences', (
    tester,
  ) async {
    await openAt(tester, const ReminderLeadRoute().location);
    expect(find.byType(ReminderLeadView), findsOneWidget);

    await tap(tester, find.text(l10n.save));

    expect(tester.takeException(), isNull);
    expect(find.byType(NotificationPreferencesView), findsOneWidget);
  });
}
