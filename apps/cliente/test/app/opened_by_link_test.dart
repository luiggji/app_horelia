import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/app.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/shell/coming_soon_view.dart';
import 'package:horelia_cliente/app/shell/not_found_view.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/email_sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_in_view.dart';
import 'package:horelia_cliente/features/auth/ui/views/sign_up_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/portfolio_photo_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/features/favorites/data/repositories/demo_favorites_repository.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notification_preferences_view.dart';
import 'package:horelia_cliente/features/notifications/ui/views/reminder_lead_view.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/fake_account.dart';
import '../helpers/pump_app.dart';

/// A screen opened by a link is the only one in the app: there is nothing
/// below it to go back to. Each one still has to lead somewhere, and none
/// may close itself (a phone without a back key would be stuck, and popping
/// the last page breaks the navigation).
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
    // Her review, with the way to delete it (spec 007, CLI-44).
    expect(find.text(l10n.reviewReviewedTitle), findsOneWidget);
    expect(find.text(l10n.reviewDelete), findsOneWidget);
    expect(find.text(l10n.reviewSend), findsNothing);

    // Nothing behind it: the X leads to "Anteriores".
    await tap(tester, find.bySemanticsLabel(l10n.portfolioClose));
    expect(find.byType(AppointmentsView), findsOneWidget);
  });

  group('an address that leads nowhere', () {
    for (final location in [
      '/uma-pagina-que-nao-existe',
      '/places',
      // The last part is one of a fixed list; anything else used to break.
      '/profile/topics/assunto-que-nao-existe',
      '/permissions/camera',
    ]) {
      testWidgets('$location shows a page that says so and leads to Início', (
        tester,
      ) async {
        await openAt(tester, location);

        expect(tester.takeException(), isNull);
        expect(find.byType(NotFoundView), findsOneWidget);
        expect(find.text(l10n.notFoundTitle), findsOneWidget);
        expect(find.text(l10n.notFoundMessage), findsOneWidget);

        await tap(tester, find.text(l10n.notFoundAction));
        expect(find.byType(HomeView), findsOneWidget);
      });
    }

    testWidgets('the known topics and permissions still open', (tester) async {
      final router = await openAt(
        tester,
        const ProfileTopicRoute(topic: ProfileTopic.changePhoto).location,
      );
      expect(find.byType(NotFoundView), findsNothing);
      expect(find.byType(ComingSoonScreen), findsOneWidget);

      router.go(
        const PermissionRoute(kind: PermissionKind.notifications).location,
      );
      await settle(tester);
      expect(find.byType(NotFoundView), findsNothing);
      expect(find.byType(PermissionView), findsOneWidget);
    });
  });

  group('a screen of the account opened by a guest', () {
    Finder field(String label) => find.descendant(
      of: find.widgetWithText(HTextField, label),
      matching: find.byType(EditableText),
    );

    /// Signs in with the code, and fills the sign-up of a new account.
    Future<void> signIn(WidgetTester tester) async {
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
    }

    /// Back from the entry flow, the screen loaded again with the account.
    void expectLoadedSignedIn() {
      expect(demo().session.value, DemoSession.signedIn);
      expect(find.byType(SignInView, skipOffstage: false), findsNothing);
      expect(find.byType(EmailSignInView, skipOffstage: false), findsNothing);
      expect(find.byType(AccountOnlyView), findsNothing);
      expect(find.text(l10n.accountOnlyTitle), findsNothing);
    }

    for (final (name, location) in [
      ('Meus dados', const AccountRoute().location),
      ('Excluir a conta', const DeleteAccountRoute().location),
      (
        'Preferências de notificação',
        const NotificationPreferencesRoute().location,
      ),
      (
        'Remarcar',
        const RescheduleRoute(id: DemoAppointments.blowDryId).location,
      ),
      (
        'Avaliar',
        const ReviewRoute(id: DemoAppointments.pastManicureId).location,
      ),
    ]) {
      testWidgets('$name invites her to sign in, with no useless retry', (
        tester,
      ) async {
        await openAt(tester, location, session: DemoSession.guest);

        expect(find.byType(AccountOnlyView), findsOneWidget);
        expect(find.text(l10n.accountOnlyTitle), findsOneWidget);
        expect(find.text(l10n.tryAgain), findsNothing);

        await tap(tester, find.text(l10n.signInOrCreate));
        expect(find.byType(SignInView), findsOneWidget);
        await signIn(tester);
        expectLoadedSignedIn();
      });
    }

    testWidgets('the appointment invites her to sign in and then shows it', (
      tester,
    ) async {
      await openAt(
        tester,
        const AppointmentRoute(id: DemoAppointments.blowDryId).location,
        session: DemoSession.guest,
      );
      expect(find.text(l10n.appointmentsGuestTitle), findsOneWidget);

      await tap(tester, find.text(l10n.signInOrCreate));
      await signIn(tester);

      expectLoadedSignedIn();
      expect(find.text(l10n.appointmentsGuestTitle), findsNothing);
    });

    for (final (name, location) in [
      ('Cancelar', const CancelRoute(id: DemoAppointments.blowDryId).location),
      (
        'Lembrete',
        const ReminderRoute(id: DemoAppointments.blowDryId).location,
      ),
    ]) {
      testWidgets('the sheet of $name invites her to sign in', (tester) async {
        await openAt(tester, location, session: DemoSession.guest);

        expect(find.text(l10n.accountOnlyTitle), findsOneWidget);
        expect(find.text(l10n.accountOnlyMessage), findsOneWidget);
        expect(find.text(l10n.tryAgain), findsNothing);

        await tap(tester, find.text(l10n.signInOrCreate));
        expect(find.byType(SignInView), findsOneWidget);
        await signIn(tester);
        expectLoadedSignedIn();
      });
    }
    for (final (name, location, shown) in [
      (
        'Cancelar',
        const CancelRoute(id: DemoAppointments.blowDryId).location,
        l10n.cancelKeep,
      ),
      (
        'Remarcar',
        const RescheduleRoute(id: DemoAppointments.blowDryId).location,
        l10n.rescheduleConfirm,
      ),
      (
        'Lembrete',
        const ReminderRoute(id: DemoAppointments.blowDryId).location,
        l10n.reminderTitle,
      ),
    ]) {
      testWidgets('$name comes back to itself once she signs in (rule 16)', (
        tester,
      ) async {
        await openAt(tester, location, session: DemoSession.guest);

        await tap(tester, find.text(l10n.signInOrCreate));
        await signIn(tester);

        expectLoadedSignedIn();
        expect(find.text(shown), findsOneWidget);
      });
    }

    testWidgets('Favoritos invites her, and lists hers once she signs in', (
      tester,
    ) async {
      await openAt(
        tester,
        const FavoritesRoute().location,
        session: DemoSession.guest,
      );
      expect(find.text(l10n.favoritesGuestTitle), findsOneWidget);
      // A tab of the app: the bar is the way out.
      expect(find.text(l10n.tabHome), findsOneWidget);

      await tap(tester, find.text(l10n.signInOrCreate));
      await signIn(tester);

      expectLoadedSignedIn();
      expect(find.byType(FavoritesView), findsOneWidget);
      expect(find.byType(HPlaceCard), findsWidgets);
    });

    testWidgets('a heart tapped on a place by a guest is saved once she '
        'signs in, back on the place (rule 16)', (tester) async {
      await openAt(
        tester,
        const PlaceRoute(slug: 'studio-bela-flor').location,
        session: DemoSession.guest,
      );
      await tap(
        tester,
        find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
      );
      expect(find.byType(SignInView), findsOneWidget);
      expect(
        demo().memory(DemoFavorites.new).placeIds,
        isNot(contains(DemoPlaces.studioBelaFlor.id)),
      );

      await signIn(tester);

      expectLoadedSignedIn();
      expect(find.byType(SignUpView, skipOffstage: false), findsNothing);
      expect(find.byType(PlaceView), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
        findsOneWidget,
      );
      expect(
        demo().memory(DemoFavorites.new).placeIds,
        contains(DemoPlaces.studioBelaFlor.id),
      );
    });

    testWidgets('closing the invitation keeps the heart of the place empty', (
      tester,
    ) async {
      await openAt(
        tester,
        const PlaceRoute(slug: 'studio-bela-flor').location,
        session: DemoSession.guest,
      );
      await tap(
        tester,
        find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
      );
      await tap(tester, find.bySemanticsLabel(l10n.back));

      expect(find.byType(PlaceView), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.favoriteAdd('Studio Bela Flor')),
        findsOneWidget,
      );
      expect(
        demo().memory(DemoFavorites.new).placeIds,
        isNot(contains(DemoPlaces.studioBelaFlor.id)),
      );
    });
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

  testWidgets('closing the filters opened by a link goes to Descobrir', (
    tester,
  ) async {
    await openAt(tester, const FiltersRoute().location);
    expect(find.text(l10n.filtersLabel), findsOneWidget);

    await tap(tester, find.bySemanticsLabel(l10n.filtersClose).last);

    expect(tester.takeException(), isNull);
    expect(find.byType(DiscoverView), findsOneWidget);
  });

  group('the waitlist opened by a link', () {
    const slug = 'studio-bela-flor';
    const escova = ['bela-flor-escova-modelada'];

    testWidgets('takes a day with no zone as no day: the booking opens', (
      tester,
    ) async {
      // Read in the zone of the phone, it could be the day before.
      await openAt(
        tester,
        const WaitlistRoute(
          slug: slug,
          day: '2026-11-25',
          services: escova,
        ).location,
      );

      expect(find.byType(WaitlistView), findsNothing);
      expect(find.byType(BookingView), findsOneWidget);
    });

    for (final day in ['2026-11-25T03:00:00Z', '2026-11-25T00:00:00-03:00']) {
      testWidgets('reads $day as the 25th in the zone of the place', (
        tester,
      ) async {
        await openAt(
          tester,
          WaitlistRoute(slug: slug, day: day, services: escova).location,
        );

        expect(find.byType(WaitlistView), findsOneWidget);
        expect(
          tester.widget<HChip>(find.widgetWithText(HChip, 'Qua, 25')).selected,
          isTrue,
        );
      });
    }

    testWidgets('a day that is gone leads to the calendar instead', (
      tester,
    ) async {
      await openAt(
        tester,
        const WaitlistRoute(
          slug: slug,
          day: '2026-11-10T15:00:00Z',
          services: escova,
        ).location,
      );

      expect(find.text(l10n.waitlistDayUnavailableTitle), findsOneWidget);
      expect(find.text(l10n.waitlistJoin), findsNothing);
      await tap(tester, find.text(l10n.bookingSeeAllTimes));
      expect(find.byType(BookingView), findsOneWidget);
    });

    testWidgets('a service that does not exist asks for one', (tester) async {
      await openAt(
        tester,
        const WaitlistRoute(
          slug: slug,
          day: '2026-11-25T15:00:00Z',
          services: ['nothing-like-it'],
        ).location,
      );

      expect(find.text(l10n.bookingNoServicesTitle), findsOneWidget);
      expect(find.text(l10n.bookingPlaceMissingTitle), findsNothing);
    });
  });

  testWidgets('the result of a visit already done opens the visit itself', (
    tester,
  ) async {
    await openAt(
      tester,
      const BookingDoneRoute(id: DemoAppointments.pastManicureId).location,
    );

    expect(find.text(l10n.bookingDoneTitle), findsNothing);
    expect(find.byType(AppointmentDetailView), findsOneWidget);
  });

  for (final (name, location) in [
    (
      'Remarcar',
      const RescheduleRoute(id: DemoAppointments.pastManicureId).location,
    ),
    (
      'Cancelar',
      const CancelRoute(id: DemoAppointments.pastManicureId).location,
    ),
  ]) {
    testWidgets('$name of a visit already done opens the visit itself', (
      tester,
    ) async {
      final router = await openAt(tester, location);

      expect(find.byType(AppointmentDetailView), findsOneWidget);
      expect(find.text(l10n.rescheduleConfirm), findsNothing);
      expect(find.text(l10n.cancelConfirm), findsNothing);
      expect(router.canPop(), isFalse);
    });
  }
}
