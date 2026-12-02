import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockHomeViewModel extends MockCubit<HomeState> implements HomeViewModel;

void main() {
  late _MockHomeViewModel viewModel;

  setUp(() {
    viewModel = _MockHomeViewModel();
    when(() => viewModel.state).thenReturn(HomeState.success(guestFeed));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.tapFavorite(any()))
        .thenAnswer((_) async => FavoriteTap.done);
    when(() => viewModel.resumeFavorite())
        .thenAnswer((_) async => FavoriteTap.done);
    getIt
      ..registerFactory<HomeViewModel>(() => viewModel)
      ..registerSingleton<Clock>(fixedClock);
  });

  tearDown(getIt.reset);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const HomeState.loading());
    await tester.pumpRouted(const HomeView());

    verify(() => viewModel.load()).called(1);
    expect(find.byType(HPlaceCardSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const HomeState.failure(NetworkFailure()));
    await tester.pumpRouted(const HomeView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  group('a guest', () {
    testWidgets('is greeted and invited to sign in', (tester) async {
      await tester.pumpRouted(const HomeView());

      expect(find.text(l10n.homeGreetingGuest), findsOneWidget);
      expect(find.text(l10n.homeSubtitle), findsNothing);
      expect(find.text(l10n.homeGuestTitle), findsOneWidget);
      expect(find.byType(HHeroBanner), findsNothing);
      expect(find.text(l10n.homeNextAppointment), findsNothing);
    });

    testWidgets('opens the sign-in from the top or from the invitation', (
      tester,
    ) async {
      final router = await tester.pumpRouted(const HomeView());

      await tester.tap(find.widgetWithText(HLink, l10n.signInShort));
      await tester.pumpAndSettle();
      expect(routeShown('sign-in'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(HButton, l10n.signInShort));
      await tester.pumpAndSettle();
      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('is sent to the sign-in when she taps a heart', (tester) async {
      when(() => viewModel.tapFavorite('studio'))
          .thenAnswer((_) async => FavoriteTap.needsSignIn);
      final router = await tester.pumpRouted(const HomeView());

      final heart = find.bySemanticsLabel(l10n.favoriteAdd(studio.name));
      await tester.ensureVisible(heart);
      await tester.pumpAndSettle();
      await tester.tap(heart);
      await tester.pumpAndSettle();

      expect(routeShown('sign-in'), findsOneWidget);
      verifyNever(() => viewModel.resumeFavorite());

      // Back on Início from the entry flow: the place she wanted is saved.
      router.pop();
      await tester.pumpAndSettle();
      verify(() => viewModel.resumeFavorite()).called(1);
      expect(routeShown('sign-in'), findsNothing);
    });

    testWidgets('an account with the sign-up open goes to finish it', (
      tester,
    ) async {
      when(() => viewModel.tapFavorite('studio'))
          .thenAnswer((_) async => FavoriteTap.needsProfile);
      when(() => viewModel.resumeFavorite())
          .thenAnswer((_) async => FavoriteTap.failed);
      final router = await tester.pumpRouted(
        // In the app, the shell gives the Scaffold the notice rises in.
        const Scaffold(body: HomeView()),
      );

      final heart = find.bySemanticsLabel(l10n.favoriteAdd(studio.name));
      await tester.ensureVisible(heart);
      await tester.pumpAndSettle();
      await tester.tap(heart);
      await tester.pumpAndSettle();
      expect(routeShown('sign-up'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(l10n.favoriteSaveFailed), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  group('with an account', () {
    setUp(
      () =>
          when(() => viewModel.state)
              .thenReturn(HomeState.success(accountFeed)),
    );

    testWidgets('shows her name, her next time and what to repeat', (
      tester,
    ) async {
      await tester.pumpRouted(const HomeView());

      expect(find.text(l10n.homeGreeting('Marina')), findsOneWidget);
      expect(find.text(l10n.homeSubtitle), findsOneWidget);
      expect(find.text(l10n.homeGuestTitle), findsNothing);
      expect(find.byType(HHeroBanner), findsOneWidget);
      expect(find.text('Manicure em gel'), findsOneWidget);
      expect(find.text('Hoje, às 16:00'), findsOneWidget);
      expect(
        find.text(l10n.appointmentWith('Studio Bela Flor', 'Bianca')),
        findsOneWidget,
      );
      expect(find.text(l10n.statusConfirmed), findsOneWidget);
    });

    testWidgets('the bell says how many are unread and opens them', (
      tester,
    ) async {
      await tester.pumpRouted(const HomeView());

      await tester.tap(find.bySemanticsLabel(l10n.notificationsUnread(2)));
      await tester.pumpAndSettle();
      expect(routeShown('notifications'), findsOneWidget);
    });

    testWidgets('the photo opens the profile', (tester) async {
      final router = await tester.pumpRouted(const HomeView());

      await tester.tap(find.bySemanticsLabel(l10n.myProfile));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/profile');
    });

    testWidgets('without a photo, an icon opens the profile', (tester) async {
      when(() => viewModel.state).thenReturn(
        HomeState.success(
          accountFeed.copyWith(avatarRef: null, unreadNotifications: 0),
        ),
      );
      final router = await tester.pumpRouted(const HomeView());

      expect(find.bySemanticsLabel(l10n.notificationsLabel), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l10n.myProfile));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/profile');
    });

    testWidgets('the banner opens Descobrir', (tester) async {
      final router = await tester.pumpRouted(const HomeView());

      await tester.tap(find.byType(HHeroBanner));
      await tester.pumpAndSettle();
      expect(router.uri.toString(), '/discover');
    });

    testWidgets('"ver todos" opens Agendamentos; the next time, its details', (
      tester,
    ) async {
      final router = await tester.pumpRouted(const HomeView());

      await tapText(tester, l10n.seeAll);
      expect(router.uri.path, '/appointments');

      router.go('/start');
      await tester.pumpAndSettle();
      await tapText(tester, 'Manicure em gel');
      // The card is of one appointment: it opens that one, over Início.
      expect(routeShown('appointment a1'), findsOneWidget);
    });

    testWidgets('"repetir" and the reminder open the place', (tester) async {
      final router = await tester.pumpRouted(const HomeView());

      await tapText(tester, l10n.repeat);
      expect(routeShown('place espaco-dalia'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tapText(tester, l10n.homeReminderAction);
      expect(routeShown('place atelie-iris'), findsOneWidget);
    });

    testWidgets('with no preference of professional it names only the '
        'place', (tester) async {
      when(() => viewModel.state).thenReturn(
        HomeState.success(
          accountFeed.copyWith(
            nextAppointment: accountFeed.nextAppointment!.copyWith(
              professionalName: null,
            ),
          ),
        ),
      );
      await tester.pumpRouted(const HomeView());

      expect(find.text(l10n.statusConfirmed), findsOneWidget);
      expect(find.text('Studio Bela Flor'), findsWidgets);
    });

    testWidgets('a confirmed presence reads as it does in Agendamentos', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        HomeState.success(
          accountFeed.copyWith(
            nextAppointment: accountFeed.nextAppointment!.copyWith(
              status: AppointmentStatus.attendanceConfirmed,
            ),
          ),
        ),
      );
      await tester.pumpRouted(const HomeView());

      expect(find.text(l10n.appointmentStatusAttendance), findsOneWidget);
    });
  });

  testWidgets('the search and the types of service lead to Descobrir', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const HomeView());

    await tester.tap(find.text(l10n.searchHint));
    await tester.pumpAndSettle();
    expect(routeShown('search'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unhas'));
    await tester.pumpAndSettle();
    expect(router.uri.toString(), '/discover?q=Unhas');
  });

  testWidgets('lists the places nearby, each opening its profile', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const HomeView());

    await tapText(tester, l10n.seeOnMap);
    expect(router.uri.toString(), '/discover?map=true');

    router.go('/start');
    await tester.pumpAndSettle();
    await tapText(tester, studio.name);
    expect(routeShown('place studio-bela-flor'), findsOneWidget);
  });

  testWidgets('a heart asks the view model', (tester) async {
    await tester.pumpRouted(const HomeView());

    final heart = find.bySemanticsLabel(l10n.favoriteRemove(dalia.name));
    await tester.ensureVisible(heart);
    await tester.pumpAndSettle();
    await tester.tap(heart);
    await tester.pumpAndSettle();

    verify(() => viewModel.tapFavorite('dalia')).called(1);
    expect(routeShown('sign-in'), findsNothing);
  });

  testWidgets('a heart that could not be saved says so (FR-003)', (
    tester,
  ) async {
    when(() => viewModel.tapFavorite('dalia'))
        .thenAnswer((_) async => FavoriteTap.failed);
    await tester.pumpRouted(
      // In the app, the shell gives the Scaffold the notice rises in.
      const Scaffold(body: HomeView()),
    );

    final heart = find.bySemanticsLabel(l10n.favoriteRemove(dalia.name));
    await tester.ensureVisible(heart);
    await tester.pumpAndSettle();
    await tester.tap(heart);
    await tester.pumpAndSettle();
    expect(find.text(l10n.favoriteSaveFailed), findsOneWidget);

    when(() => viewModel.tapFavorite('dalia'))
        .thenAnswer((_) async => FavoriteTap.limitReached);
    await tester.tap(heart);
    await tester.pumpAndSettle();
    expect(find.text(l10n.favoritesLimitReached), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('says so when there is no place nearby yet', (tester) async {
    when(() => viewModel.state)
        .thenReturn(HomeState.empty(guestFeed.copyWith(nearby: const [])));
    await tester.pumpRouted(const HomeView());

    expect(find.textContaining(l10n.homeNoPlacesTitle), findsOneWidget);
    expect(find.text(l10n.seeOnMap), findsNothing);
    expect(find.byType(HPlaceCard), findsNothing);
  });

  testWidgets('draws the line under the top once it scrolls', (tester) async {
    when(() => viewModel.state).thenReturn(HomeState.success(accountFeed));
    await tester.pumpRouted(const HomeView());
    expect(tester.widget<HBrandBar>(find.byType(HBrandBar)).divider, isFalse);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    expect(tester.widget<HBrandBar>(find.byType(HBrandBar)).divider, isTrue);
  });
}
