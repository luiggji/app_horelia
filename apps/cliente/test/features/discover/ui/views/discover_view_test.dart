import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/discover/ui/widgets/discover_map.dart';
import 'package:horelia_cliente/features/discover/ui/widgets/google_discover_map.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_google_maps.dart';
import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockDiscoverViewModel extends MockCubit<DiscoverState>
    implements DiscoverViewModel;

void main() {
  late _MockDiscoverViewModel viewModel;
  const none = SearchFilters();
  const today = SearchFilters(when: SearchWhen.today);

  DiscoverState found({
    String query = 'manicure',
    SearchFilters filters = none,
    DiscoverLayout layout = DiscoverLayout.list,
    String selected = 'studio',
  }) => DiscoverState.success(
    query: query,
    filters: filters,
    layout: layout,
    results: twoPlaces,
    selectedPlaceId: selected,
  );

  setUpAll(() {
    registerFallbackValue(const SearchFilters());
    registerFallbackValue(DiscoverLayout.list);
    registerFallbackValue(QuickFilter.openNow);
    registerFallbackValue(
      const SearchArea(latitude: 0, longitude: 0, radiusMeters: 1),
    );
  });

  setUp(() {
    viewModel = _MockDiscoverViewModel();
    when(() => viewModel.state).thenReturn(found());
    when(
      () => viewModel.search(
        query: any(named: 'query'),
        filters: any(named: 'filters'),
        layout: any(named: 'layout'),
      ),
    ).thenAnswer((_) async {});
    when(() => viewModel.retry()).thenAnswer((_) async {});
    when(() => viewModel.toggleQuick(any())).thenAnswer((_) async {});
    when(() => viewModel.clearFilters()).thenAnswer((_) async {});
    when(() => viewModel.showNextDays()).thenAnswer((_) async {});
    when(() => viewModel.tapFavorite(any()))
        .thenAnswer((_) async => FavoriteTap.done);
    when(() => viewModel.resumeFavorite())
        .thenAnswer((_) async => FavoriteTap.done);
    getIt
      ..registerFactory<DiscoverViewModel>(() => viewModel)
      ..registerSingleton<Clock>(fixedClock);
  });

  tearDown(getIt.reset);

  testWidgets('searches what the route asks for, on the list or the map', (
    tester,
  ) async {
    await tester.pumpRouted(const DiscoverView(query: 'unhas', map: true));

    verify(() => viewModel.search(query: 'unhas', layout: DiscoverLayout.map))
        .called(1);
  });

  testWidgets('searches with the filters a sheet opened by a link chose', (
    tester,
  ) async {
    const chosen = SearchFilters(maxDistanceKm: 3, homeService: true);
    await tester.pumpRouted(
      const DiscoverView(query: 'escova', filters: chosen),
    );

    verify(
      () => viewModel.search(
        query: 'escova',
        filters: chosen,
        layout: DiscoverLayout.list,
      ),
    ).called(1);
  });

  testWidgets('searches again when another screen sends a new search', (
    tester,
  ) async {
    Widget content(String? query) => MaterialApp(
      theme: HoreliaTheme.light(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: BlocProvider<DiscoverViewModel>.value(
          value: viewModel,
          child: DiscoverContent(clock: fixedClock, query: query),
        ),
      ),
    );
    await tester.pumpWidget(content(null));
    verify(() => viewModel.search(query: '', layout: DiscoverLayout.list))
        .called(1);

    await tester.pumpWidget(content('cabelo'));
    verify(() => viewModel.search(query: 'cabelo', layout: DiscoverLayout.list))
        .called(1);

    await tester.pumpWidget(content('cabelo'));
    verifyNever(
      () => viewModel.search(
        query: any(named: 'query'),
        layout: any(named: 'layout'),
      ),
    );
  });

  testWidgets('shows the skeleton while it searches', (tester) async {
    when(() => viewModel.state).thenReturn(
      const DiscoverState.loading(
        query: 'manicure',
        filters: none,
        layout: DiscoverLayout.list,
      ),
    );
    await tester.pumpRouted(const DiscoverView());

    expect(find.byType(HPlaceCardSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.discoverSearching), findsOneWidget);
    expect(find.byType(HPlaceCard), findsNothing);
  });

  group('the list', () {
    testWidgets('shows the city, how many places and each card', (
      tester,
    ) async {
      await tester.pumpRouted(const DiscoverView());

      expect(find.text(twoPlaces.cityName), findsOneWidget);
      expect(find.text(l10n.placesCount(2)), findsOneWidget);
      expect(find.text(studio.name), findsOneWidget);
      expect(find.text('Cabelo · Unhas · 450 m'), findsOneWidget);
      expect(
        find.textContaining('hoje às 16:30', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a place opens its profile', (tester) async {
      await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.text(studio.name));
      await tester.pumpAndSettle();
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('a heart asks the view model; a guest goes to the sign-in', (
      tester,
    ) async {
      when(() => viewModel.tapFavorite('studio'))
          .thenAnswer((_) async => FavoriteTap.needsSignIn);
      final router = await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.bySemanticsLabel(l10n.favoriteAdd(studio.name)));
      await tester.pumpAndSettle();

      verify(() => viewModel.tapFavorite('studio')).called(1);
      expect(routeShown('sign-in'), findsOneWidget);

      // Back from the entry flow, on the same results (rule 16).
      router.pop();
      await tester.pumpAndSettle();
      verify(() => viewModel.resumeFavorite()).called(1);
    });

    testWidgets('a heart that could not be saved says so (FR-003)', (
      tester,
    ) async {
      when(() => viewModel.tapFavorite('studio'))
          .thenAnswer((_) async => FavoriteTap.failed);
      await tester.pumpRouted(
        // In the app, the shell gives the Scaffold the notice rises in.
        const Scaffold(body: DiscoverView()),
      );

      await tester.tap(find.bySemanticsLabel(l10n.favoriteAdd(studio.name)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.favoriteSaveFailed), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  });

  group('the search bar', () {
    testWidgets('opens the search screen and clears the words', (tester) async {
      final router = await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.bySemanticsLabel(l10n.searchClear));
      verify(() => viewModel.search(query: '')).called(1);

      await tester.tap(find.text('manicure'));
      await tester.pumpAndSettle();
      expect(routeShown('search'), findsOneWidget);
      router.pop();
    });

    testWidgets('the toggle changes between list and map', (tester) async {
      await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.text(l10n.viewMap));
      verify(() => viewModel.setLayout(DiscoverLayout.map)).called(1);
    });

    testWidgets('a quick filter asks the view model', (tester) async {
      when(() => viewModel.state).thenReturn(found(filters: today));
      await tester.pumpRouted(const DiscoverView());

      final chip = tester.widget<HChip>(
        find.widgetWithText(HChip, l10n.quickToday),
      );
      expect(chip.selected, isTrue);
      await tester.tap(find.text(l10n.quickNearest));
      verify(() => viewModel.toggleQuick(QuickFilter.nearest)).called(1);
    });

    testWidgets('the filters sheet sends its choice to the search', (
      tester,
    ) async {
      await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.bySemanticsLabel(l10n.filtersLabel));
      await tester.pumpAndSettle();
      await tester.tap(routeShown('filters'));
      await tester.pumpAndSettle();

      verify(() => viewModel.search(filters: filtersFromSheet)).called(1);
    });

    testWidgets('the filters button says how many are in use', (tester) async {
      when(() => viewModel.state).thenReturn(
        found(
          filters: const SearchFilters(maxDistanceKm: 5, homeService: true),
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(find.bySemanticsLabel(l10n.filtersActive(2)), findsOneWidget);
    });
  });

  group('nothing found', () {
    testWidgets('today: offers the next days and other searches', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        const DiscoverState.empty(
          query: 'manicure',
          filters: today,
          layout: DiscoverLayout.list,
          results: noPlaces,
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(find.text(l10n.emptyTodayTitle), findsOneWidget);
      expect(
        find.text(l10n.emptyTodayMessage('manicure', noPlaces.cityName)),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.emptyTodayAction));
      verify(() => viewModel.showNextDays()).called(1);
      await tester.tap(find.text(l10n.clearFilters));
      verify(() => viewModel.clearFilters()).called(1);
      await tester.tap(find.text('Pedicure'));
      verify(() => viewModel.search(query: 'Pedicure', filters: none))
          .called(1);
    });

    testWidgets('today, without words', (tester) async {
      when(() => viewModel.state).thenReturn(
        const DiscoverState.empty(
          query: '',
          filters: today,
          layout: DiscoverLayout.list,
          results: noPlaces,
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(
        find.text(l10n.emptyTodayMessageNoQuery(noPlaces.cityName)),
        findsOneWidget,
      );
    });

    testWidgets('any day: says what was searched, with nothing to clear', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        DiscoverState.empty(
          query: 'tatuagem',
          filters: none,
          layout: DiscoverLayout.list,
          results: noPlaces.copyWith(alternatives: const []),
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(find.text(l10n.emptySearchTitle), findsOneWidget);
      expect(
        find.text(l10n.emptySearchMessage('tatuagem', noPlaces.cityName)),
        findsOneWidget,
      );
      expect(find.text(l10n.emptyTodayAction), findsNothing);
      expect(find.text(l10n.clearFilters), findsNothing);
      expect(find.text(l10n.emptyAlternatives), findsNothing);
    });

    testWidgets('any day, only filters', (tester) async {
      when(() => viewModel.state).thenReturn(
        const DiscoverState.empty(
          query: '',
          filters: SearchFilters(maxDistanceKm: 1),
          layout: DiscoverLayout.list,
          results: noPlaces,
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(
        find.text(l10n.emptySearchMessageNoQuery(noPlaces.cityName)),
        findsOneWidget,
      );
      expect(find.text(l10n.clearFilters), findsOneWidget);
    });
  });

  group('when it fails', () {
    DiscoverState failed(AppFailure failure) => DiscoverState.failure(
      query: 'manicure',
      filters: none,
      layout: DiscoverLayout.list,
      failure: failure,
    );

    testWidgets('without connection: only "tentar de novo"', (tester) async {
      when(() => viewModel.state).thenReturn(failed(const NetworkFailure()));
      await tester.pumpRouted(const DiscoverView());

      expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
      expect(find.text(l10n.backToHome), findsNothing);
      await tester.tap(find.text(l10n.tryAgain));
      verify(() => viewModel.retry()).called(1);
    });

    testWidgets('on our side: also the way back to Início', (tester) async {
      when(() => viewModel.state).thenReturn(failed(const ServerFailure()));
      final router = await tester.pumpRouted(const DiscoverView());

      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
      await tester.tap(find.text(l10n.backToHome));
      await tester.pumpAndSettle();
      expect(router.uri.path, '/home');
    });
  });

  group('the map', () {
    setUp(
      () =>
          when(() => viewModel.state)
              .thenReturn(found(layout: DiscoverLayout.map)),
    );

    testWidgets('marks each place and where the client is', (tester) async {
      await tester.pumpRouted(const DiscoverView());

      expect(find.byType(DiscoverMap), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.mapLabel(twoPlaces.cityName, 2)),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(l10n.mapYouAreHere), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.mapSelected(studio.name)),
        findsOneWidget,
      );
      expect(find.byType(HMapPin), findsNWidgets(2));
      // The card of the chosen place, not the list.
      expect(find.text('(128) · 450 m', findRichText: true), findsNothing);
      expect(find.text(twoPlaces.cityName), findsNothing);
    });

    testWidgets('a place without a point is only on the list', (tester) async {
      final noPoint = twoPlaces.copyWith(
        places: [studio, dalia.copyWith(latitude: null, longitude: null)],
      );
      when(() => viewModel.state).thenReturn(
        DiscoverState.success(
          query: 'manicure',
          filters: none,
          layout: DiscoverLayout.map,
          results: noPoint,
          selectedPlaceId: 'dalia',
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(find.byType(HMapPin), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.mapLabel(twoPlaces.cityName, 1)),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(l10n.mapSelected(studio.name)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('another pin chooses that place', (tester) async {
      await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.bySemanticsLabel(dalia.name));
      verify(() => viewModel.selectPlace('dalia')).called(1);
    });

    testWidgets('the chosen pin and its card open the place', (tester) async {
      final router = await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.bySemanticsLabel(l10n.mapSelected(studio.name)));
      await tester.pumpAndSettle();
      expect(routeShown('place studio-bela-flor'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(studio.name));
      await tester.pumpAndSettle();
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('searches the area, centers and saves from the card', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(found(layout: DiscoverLayout.map, selected: 'dalia'));
      await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.text(l10n.mapSearchArea));
      verify(() => viewModel.retry()).called(1);

      await tester.tap(find.bySemanticsLabel(l10n.mapLocate));
      verify(() => viewModel.selectPlace('studio')).called(1);

      await tester.tap(find.bySemanticsLabel(l10n.favoriteRemove(dalia.name)));
      verify(() => viewModel.tapFavorite('dalia')).called(1);
    });
  });

  group('with the real catalog (spec 004)', () {
    const real = DiscoverOptions(freeTime: false, map: false);

    DiscoverState realFound({
      DiscoverLayout layout = DiscoverLayout.list,
      bool locationKnown = false,
    }) => DiscoverState.success(
      query: 'manicure',
      filters: none,
      layout: layout,
      results: twoPlaces.copyWith(locationKnown: locationKnown),
      selectedPlaceId: 'studio',
      options: real,
      locationKnown: locationKnown,
    );

    testWidgets('no map switch and no "Horário hoje" (Q11, P2)', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(realFound(locationKnown: true));
      await tester.pumpRouted(const DiscoverView());

      expect(find.byType(HSegmentedControl<DiscoverLayout>), findsNothing);
      expect(find.widgetWithText(HChip, l10n.quickToday), findsNothing);
      expect(find.widgetWithText(HChip, l10n.quickOpenNow), findsOneWidget);
    });

    testWidgets('without the location "Mais perto" is off (Q10a)', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(realFound());
      await tester.pumpRouted(const DiscoverView());

      final nearest = tester.widget<HChip>(
        find.widgetWithText(HChip, l10n.quickNearest),
      );
      expect(nearest.onPressed, isNull);
      await tester.tap(
        find.widgetWithText(HChip, l10n.quickNearest),
        warnIfMissed: false,
      );
      verifyNever(() => viewModel.toggleQuick(QuickFilter.nearest));
    });

    testWidgets('opened on the map by a link, a calm way back to the list', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(realFound(layout: DiscoverLayout.map));
      when(() => viewModel.setLayout(any())).thenReturn(null);
      await tester.pumpRouted(const DiscoverView());

      expect(find.byType(DiscoverMap), findsNothing);
      expect(find.text(l10n.discoverMapUnavailableTitle), findsOneWidget);
      await tester.tap(find.text(l10n.discoverMapUnavailableAction));
      verify(() => viewModel.setLayout(DiscoverLayout.list)).called(1);
    });

    testWidgets('a place without a cover shows the neutral surface', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        DiscoverState.success(
          query: '',
          filters: none,
          layout: DiscoverLayout.list,
          results: twoPlaces.copyWith(
            places: [twoPlaces.places.first.copyWith(coverRef: '')],
          ),
          selectedPlaceId: 'studio',
          options: real,
        ),
      );
      await tester.pumpRouted(const DiscoverView());
      await tester.pump();

      final images = tester.widgetList<Image>(find.byType(Image));
      expect(
        images.map((image) => image.image),
        contains(HNeutralImage.surface),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('cards without distance show the types of service', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(
        DiscoverState.success(
          query: 'manicure',
          filters: none,
          layout: DiscoverLayout.list,
          results: twoPlaces.copyWith(
            locationKnown: false,
            places: [
              for (final place in twoPlaces.places)
                place.copyWith(distanceMeters: null, rating: null),
            ],
          ),
          selectedPlaceId: 'studio',
          options: real,
          locationKnown: false,
        ),
      );
      await tester.pumpRouted(const DiscoverView());

      expect(find.textContaining(' m'), findsNothing);
      expect(find.textContaining('km'), findsNothing);
    });
  });

  group('with the real map (US-030)', () {
    const withMap = DiscoverOptions(freeTime: false, realMap: true);
    const area = SearchArea(
      latitude: -23.18,
      longitude: -50.08,
      radiusMeters: 2400,
    );
    late FakeGoogleMaps maps;

    setUp(() {
      maps = FakeGoogleMaps.install(addTearDown);
      when(() => viewModel.searchArea(any())).thenAnswer((_) async {});
    });

    DiscoverState onMap({
      SearchFilters filters = none,
      SearchResults? results,
    }) => DiscoverState.success(
      query: 'manicure',
      filters: filters,
      layout: DiscoverLayout.map,
      results: results ?? twoPlaces,
      selectedPlaceId: 'studio',
      options: withMap,
    );

    testWidgets('the switch is back, and the map is the real one', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(onMap());
      await tester.pumpRouted(const DiscoverView());

      expect(find.byType(HSegmentedControl<DiscoverLayout>), findsOneWidget);
      expect(find.byType(GoogleDiscoverMap), findsOneWidget);
      expect(find.byType(DiscoverMap), findsNothing);
      expect(find.text(l10n.discoverMapUnavailableTitle), findsNothing);
      expect(maps.mapId, isNotNull);
    });

    testWidgets('"Buscar nesta área" searches the part on screen', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(onMap());
      await tester.pumpRouted(const DiscoverView());

      await tester.tap(find.text(l10n.mapSearchArea));
      await tester.pump();

      verify(
        () => viewModel.searchArea(
          SearchArea.covering(
            south: -23.20,
            west: -50.10,
            north: -23.16,
            east: -50.06,
          ),
        ),
      ).called(1);
    });

    testWidgets('while the area loads, the same map stays, waiting', (
      tester,
    ) async {
      final inArea = twoPlaces.copyWith(places: [dalia], total: 1);
      final states = StreamController<DiscoverState>();
      addTearDown(states.close);
      whenListen(viewModel, states.stream, initialState: onMap());
      await tester.pumpRouted(const DiscoverView());
      final firstMap = maps.mapId;

      states.add(
        const DiscoverState.loading(
          query: 'manicure',
          filters: SearchFilters(area: area),
          layout: DiscoverLayout.map,
          options: withMap,
        ),
      );
      await tester.pump();
      await tester.pump();

      final waiting = tester.widget<GoogleDiscoverMap>(
        find.byType(GoogleDiscoverMap),
      );
      expect(waiting.searching, isTrue);
      expect(waiting.followResults, isFalse);
      expect(waiting.results, twoPlaces);
      expect(find.byType(HPlaceCardSkeleton), findsNothing);

      states.add(
        onMap(
          filters: const SearchFilters(area: area),
          results: inArea,
        ),
      );
      await tester.pump();

      final found = tester.widget<GoogleDiscoverMap>(
        find.byType(GoogleDiscoverMap),
      );
      expect(found.searching, isFalse);
      expect(found.results, inArea);
      // The same native map, not a new one.
      expect(maps.mapId, firstMap);
    });

    testWidgets('a search from the list loads as usual', (tester) async {
      when(() => viewModel.state).thenReturn(
        const DiscoverState.loading(
          query: 'manicure',
          filters: none,
          layout: DiscoverLayout.map,
          options: withMap,
        ),
      );
      await tester.pumpRouted(const DiscoverView());
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(GoogleDiscoverMap), findsNothing);
    });
  });
}
