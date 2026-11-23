import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_state.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorites_view_model.dart';
import 'package:horelia_cliente/features/favorites/ui/views/favorites_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/flow_f_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockFavoritesViewModel extends MockCubit<FavoritesState>
    implements FavoritesViewModel;

void main() {
  late _MockFavoritesViewModel viewModel;

  setUp(() {
    viewModel = _MockFavoritesViewModel();
    when(() => viewModel.state).thenReturn(FavoritesState.success(savedPlaces));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.remove(any())).thenAnswer((_) async => true);
    when(() => viewModel.undoRemove()).thenAnswer((_) async {});
    getIt
      ..registerFactory<FavoritesViewModel>(() => viewModel)
      ..registerSingleton<Clock>(fixedClock);
  });

  tearDown(getIt.reset);

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const FavoritesState.loading());
    await tester.pumpRouted(const FavoritesView());

    verify(() => viewModel.load()).called(1);
    expect(find.text(l10n.tabFavorites), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HPlaceCard), findsNothing);
  });

  testWidgets('lists the saved places with their next free time', (
    tester,
  ) async {
    await tester.pumpRouted(const FavoritesView());

    expect(find.text(l10n.placesCount(3)), findsOneWidget);
    expect(find.byType(HPlaceCard), findsNWidgets(3));
    expect(find.text('Cabelo · Unhas · Sobrancelhas'), findsOneWidget);
    expect(find.text('Hoje às 16:30', findRichText: true), findsOneWidget);
    expect(find.text('Amanhã às 09:00', findRichText: true), findsOneWidget);
    // Only a time of today is green.
    final slots = tester
        .widgetList<HPlaceCard>(find.byType(HPlaceCard))
        .map((card) => card.nextSlotToday);
    expect(slots, [true, true, false]);
    expect(
      tester.widget<HPlaceCard>(find.byType(HPlaceCard).first).ratingLabel,
      '${l10n.placeRatingLabel('4,9', 128)}, 450 m',
    );
  });

  testWidgets('a place without rating or free time shows neither', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      FavoritesState.success([
        savedPlaces.first.copyWith(rating: null, nextFreeSlot: null),
      ]),
    );
    await tester.pumpRouted(const FavoritesView());

    expect(find.text(l10n.placesCount(1)), findsOneWidget);
    expect(find.byIcon(HoreliaIcons.rating), findsNothing);
    expect(find.byIcon(HoreliaIcons.time), findsNothing);
  });

  testWidgets('a card opens the place', (tester) async {
    await tester.pumpRouted(const FavoritesView());

    await tester.tap(find.text('Espaço Dália'));
    await tester.pumpAndSettle();

    expect(routeShown('place espaco-dalia'), findsOneWidget);
  });

  testWidgets('the heart takes the place out and offers to undo', (
    tester,
  ) async {
    await tester.pumpRouted(const FavoritesView());

    await tester.tap(
      find.bySemanticsLabel(l10n.favoriteRemove('Espaço Dália')),
    );
    await tester.pumpAndSettle();

    verify(() => viewModel.remove('dalia')).called(1);
    expect(find.text(l10n.favoriteRemoved), findsOneWidget);

    await tester.tap(find.text(l10n.undo));
    await tester.pumpAndSettle();

    verify(() => viewModel.undoRemove()).called(1);
    expect(find.text(l10n.favoriteRemoved), findsNothing);
  });

  testWidgets('says when the place could not be taken out', (tester) async {
    when(() => viewModel.remove(any())).thenAnswer((_) async => false);
    await tester.pumpRouted(const FavoritesView());

    await tester.tap(
      find.bySemanticsLabel(l10n.favoriteRemove('Studio Bela Flor')),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.favoriteRemoveFailed), findsOneWidget);
    expect(find.text(l10n.undo), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('empty, it sends her to Descobrir', (tester) async {
    when(() => viewModel.state).thenReturn(const FavoritesState.empty());
    final router = await tester.pumpRouted(const FavoritesView());

    expect(find.text(l10n.favoritesEmptyTitle), findsOneWidget);
    expect(find.text(l10n.favoritesEmptyMessage), findsOneWidget);
    expect(find.text(l10n.placesCount(0)), findsNothing);

    await tester.tap(find.text(l10n.favoritesEmptyAction));
    await tester.pumpAndSettle();
    expect(router.uri.path, '/discover');
  });

  testWidgets('a guest is invited to sign in', (tester) async {
    when(() => viewModel.state).thenReturn(const FavoritesState.guest());
    await tester.pumpRouted(const FavoritesView());

    expect(find.text(l10n.favoritesGuestTitle), findsOneWidget);
    expect(find.text(l10n.favoritesGuestMessage), findsOneWidget);

    await tester.tap(find.text(l10n.signInOrCreate));
    await tester.pumpAndSettle();
    expect(routeShown('sign-in'), findsOneWidget);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const FavoritesState.failure(NetworkFailure()));
    await tester.pumpRouted(const FavoritesView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  testWidgets('the list scrolls with the text of the phone at 2×', (
    tester,
  ) async {
    await tester.pumpRouted(
      const MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(2),
          disableAnimations: true,
        ),
        child: FavoritesView(),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Studio Bela Flor'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ateliê Íris'), 200);
    expect(find.text('Ateliê Íris'), findsOneWidget);
  });
}
