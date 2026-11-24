import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/portfolio_photo_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/features/splash/ui/views/splash_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// The profile of a place of spec 002 (US-009), with the demonstration data
/// (quickstart, flow C). "Now" is 10:00 of a Friday in the city of the demo.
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

  String reais(int value) => Money.fromReais(value).format();

  /// Waits for the screen that follows a tap and for the demonstration
  /// answers it asks for (a screen change and its data are two waits).
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(demo().latency);
      await tester.pumpAndSettle();
    }
  }

  /// Opens the app at [location], or on Início after the splash. Answers
  /// the router when the test gave the location, to go on to other links.
  Future<GoRouter?> openApp(
    WidgetTester tester,
    DemoSession session, {
    String? location,
  }) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    demo().session.value = session;
    final router = location == null
        ? null
        : createRouter(initialLocation: location);
    if (router != null) addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: HoreliaClienteApp(flavor: AppFlavor.dev, router: router),
      ),
    );
    if (location == null) {
      await tester.pump(SplashContent.maxPreparation);
      await tester.pump(SplashViewModel.defaultMinimumDisplay);
    }
    await settle(tester);
    return router;
  }

  /// Follows a link to [location] in the open app.
  Future<void> go(
    WidgetTester tester,
    GoRouter? router,
    String location,
  ) async {
    router!.go(location);
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('from Descobrir to a place: tabs, services and the booking', (
    tester,
  ) async {
    await openApp(tester, DemoSession.signedIn);
    await tap(tester, find.text(l10n.tabDiscover));
    expect(find.byType(DiscoverView), findsOneWidget);

    await tap(tester, find.widgetWithText(HPlaceCard, 'Studio Bela Flor'));
    expect(find.byType(PlaceView), findsOneWidget);
    expect(find.text('Beleza com calma, do seu jeito.'), findsOneWidget);
    expect(find.textContaining('fecha às 19:00'), findsOneWidget);
    expect(find.text('Escova modelada'), findsOneWidget);

    // A simple service goes straight into the booking.
    await tap(
      tester,
      find.bySemanticsLabel(l10n.serviceAdd('Escova modelada')),
    );
    expect(find.text('1 serviço · 45 min'), findsOneWidget);

    // One with options asks for them on its own screen.
    await tap(tester, find.bySemanticsLabel(l10n.serviceAdd('Progressiva')));
    expect(find.byType(ServiceDetailView), findsOneWidget);
    expect(find.text('Cabelo · Studio Bela Flor'), findsOneWidget);
    expect(
      tester.widget<HButton>(find.byType(HButton)).onPressed,
      isNull,
      reason: 'the length has to be chosen first',
    );
    await tap(tester, find.text('Médio'));
    await tap(tester, find.text('Hidratação'));
    await tap(tester, find.text(l10n.serviceAddToBooking(reais(260))));

    // Back on the profile, with both chosen and the total.
    expect(find.byType(ServiceDetailView), findsNothing);
    expect(find.text('2 serviços · 3h35'), findsOneWidget);
    expect(find.text(reais(320)), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.serviceRemove('Progressiva')),
      findsOneWidget,
    );

    // Opening it again shows what was chosen, to update.
    await tap(tester, find.text('Progressiva'));
    expect(find.text(l10n.serviceUpdateBooking(reais(260))), findsOneWidget);
    await tap(tester, find.text('Longo'));
    await tap(tester, find.text(l10n.serviceUpdateBooking(reais(320))));
    expect(find.text(reais(380)), findsOneWidget);

    // The other tabs keep the choice.
    await tap(tester, find.text(l10n.placeTabReviews));
    expect(find.text('Juliana M.'), findsOneWidget);
    expect(find.text('2 de nov. · Manicure em gel'), findsOneWidget);
    await tap(tester, find.widgetWithText(HChip, l10n.reviewsWithPhotos));
    expect(find.text('Camila T.'), findsNothing);
    expect(find.text('2 serviços · 4h05'), findsOneWidget);

    await tap(tester, find.text(l10n.placeTabAbout));
    expect(find.text('Rua das Flores, 120'), findsOneWidget);

    // "Continuar" goes on to the booking (flow D).
    await tap(tester, find.text(l10n.placeContinue));
    expect(find.byType(BookingView), findsOneWidget);
  });

  testWidgets('the team leads to a professional, her photos and the booking', (
    tester,
  ) async {
    await openApp(
      tester,
      DemoSession.signedIn,
      location: const PlaceRoute(
        slug: 'studio-bela-flor',
        tab: PlaceTab.team,
      ).location,
    );
    expect(find.text('Ana Paula'), findsOneWidget);
    // The next free time of each comes from her agenda: Ana Paula and
    // Bianca are taken this morning, Carol the whole day, and Bianca does
    // the manicure of the demonstration client at 16:00.
    expect(find.text('Hoje às 16:30'), findsOneWidget);
    expect(find.text('Amanhã às 09:00'), findsNWidgets(2));

    await tap(tester, find.text(l10n.teamProfileAndPortfolio).first);
    expect(find.byType(ProfessionalView), findsOneWidget);
    expect(find.text('Cabeleireira · cor, mechas e cachos'), findsOneWidget);
    expect(
      find.text(l10n.professionalNextSlot('hoje às 16:30')),
      findsOneWidget,
    );

    // A photo opens large, with the service it shows.
    await tap(
      tester,
      find.bySemanticsLabel(l10n.portfolioItemLabel('Penteado meio preso')),
    );
    expect(find.byType(PortfolioPhotoView), findsOneWidget);
    expect(find.text('Penteado para festa'), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.placePhotoLabel(3, 6)), findsOneWidget);

    // "Agendar este serviço" goes on with the service and who did it.
    await tap(tester, find.text(l10n.portfolioBookService));
    expect(find.byType(BookingView), findsOneWidget);

    // It opened on the calendar, since she is already chosen: back shows
    // "Com quem?", and back again leaves the booking.
    await tap(tester, find.bySemanticsLabel(l10n.back));
    expect(find.text(l10n.bookingWhoTitle), findsOneWidget);

    // Back to her page, and from her name to the place.
    await tap(tester, find.bySemanticsLabel(l10n.back));
    await tap(tester, find.bySemanticsLabel(l10n.portfolioClose));
    expect(find.byType(ProfessionalView), findsOneWidget);
    await tap(
      tester,
      find.bySemanticsLabel(l10n.professionalGoToPlace('Studio Bela Flor')),
    );
    expect(find.byType(ProfessionalView), findsNothing);
    expect(find.byType(PlaceView), findsOneWidget);
  });

  testWidgets('a guest sees everything and signs in to save the place', (
    tester,
  ) async {
    await openApp(
      tester,
      DemoSession.guest,
      location: const PlaceRoute(slug: 'espaco-dalia').location,
    );
    expect(find.text('Um respiro no meio do dia.'), findsOneWidget);
    expect(find.text('Limpeza de pele'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.favoriteAdd('Espaço Dália')));

    expect(find.byType(SignInView), findsOneWidget);
  });

  testWidgets('who has an account saves the place from its profile', (
    tester,
  ) async {
    await openApp(
      tester,
      DemoSession.signedIn,
      location: const PlaceRoute(slug: 'studio-bela-flor').location,
    );

    await tap(
      tester,
      find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
    );

    expect(
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
      findsOneWidget,
    );
    expect(find.byType(SignInView), findsNothing);
  });

  testWidgets('the demo panel scenarios reach every tab', (tester) async {
    demo().scenario.value = DemoScenario.empty;
    final router = await openApp(
      tester,
      DemoSession.guest,
      location: const PlaceRoute(slug: 'atelie-iris').location,
    );
    // A place that just arrived: no rating, no services, no reviews yet.
    expect(find.text('Seu olhar, sua assinatura.'), findsOneWidget);
    expect(find.textContaining('avaliações'), findsNothing);
    expect(find.text(l10n.servicesEmptyTitle), findsOneWidget);
    await tap(tester, find.text(l10n.placeTabTeam));
    expect(find.text(l10n.teamEmptyTitle), findsOneWidget);
    await tap(tester, find.text(l10n.placeTabReviews));
    expect(find.text(l10n.reviewsEmptyTitle), findsOneWidget);

    // The tabs already asked keep what they got; a new one fails offline
    // and comes back with "Tentar de novo".
    demo().scenario.value = DemoScenario.offline;
    await go(
      tester,
      router,
      const PlaceRoute(slug: 'studio-bela-flor').location,
    );
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    demo().scenario.value = DemoScenario.normal;
    await tap(tester, find.text(l10n.tryAgain));
    expect(find.text('Studio Bela Flor'), findsOneWidget);
    expect(find.text('Escova modelada'), findsOneWidget);
  });

  testWidgets(
    'a closed place tells when it opens, and shows who has no photo',
    (tester) async {
      await openApp(
        tester,
        DemoSession.guest,
        location: const PlaceRoute(
          slug: 'atelie-iris',
          tab: PlaceTab.team,
        ).location,
      );

      // It only opens after lunch.
      expect(find.textContaining('abre hoje às 13:00'), findsOneWidget);
      expect(find.text('Íris Nogueira'), findsOneWidget);
      expect(find.text('ÍN'), findsOneWidget);
      expect(find.text(l10n.teamProfile), findsOneWidget);
    },
  );

  testWidgets('links to what does not exist say so', (tester) async {
    final router = await openApp(
      tester,
      DemoSession.guest,
      location: const PlaceRoute(slug: 'salao-fantasma').location,
    );
    expect(find.text(l10n.placeNotFoundTitle), findsOneWidget);

    await go(
      tester,
      router,
      const ServiceRoute(
        slug: 'studio-bela-flor',
        serviceId: 'servico-fantasma',
      ).location,
    );
    expect(find.text(l10n.serviceNotFoundTitle), findsOneWidget);

    // A professional of another place is not shown under this one.
    await go(
      tester,
      router,
      const ProfessionalRoute(
        slug: 'espaco-dalia',
        professionalId: 'pro-ana-paula',
      ).location,
    );
    expect(find.text(l10n.professionalNotFoundTitle), findsOneWidget);
  });

  testWidgets('links open a service, a photo and the booking directly', (
    tester,
  ) async {
    final router = await openApp(
      tester,
      DemoSession.guest,
      location: const ServiceRoute(
        slug: 'studio-bela-flor',
        serviceId: 'bela-flor-progressiva',
      ).location,
    );
    expect(find.byType(ServiceDetailView), findsOneWidget);
    expect(find.text('Escolha o comprimento'), findsOneWidget);

    await go(
      tester,
      router,
      const PortfolioRoute(
        slug: 'studio-bela-flor',
        professionalId: 'pro-ana-paula',
        itemId: 'ana-3',
      ).location,
    );
    expect(find.byType(PortfolioPhotoView), findsOneWidget);
    expect(find.text('Penteado meio preso'), findsOneWidget);

    const booking = BookingRoute(
      slug: 'studio-bela-flor',
      services: ['bela-flor-progressiva~medio', 'bela-flor-manicure-gel'],
      professional: 'pro-ana-paula',
    );
    expect(Uri.parse(booking.location).queryParametersAll['services'], [
      'bela-flor-progressiva~medio',
      'bela-flor-manicure-gel',
    ]);
    await go(tester, router, booking.location);
    expect(find.byType(BookingView), findsOneWidget);
  });
}
