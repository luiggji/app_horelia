import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockFiltersViewModel extends MockCubit<FiltersState>
    implements FiltersViewModel;

void main() {
  late _MockFiltersViewModel viewModel;
  String? askedQuery;
  SearchFilters? askedFilters;
  Object? poppedWith;
  const none = SearchFilters();
  const today = SearchFilters(when: SearchWhen.today);
  const missing = Object();

  setUpAll(() => registerFallbackValue(const SearchFilters()));

  setUp(() {
    viewModel = _MockFiltersViewModel();
    poppedWith = missing;
    when(() => viewModel.state)
        .thenReturn(const FiltersState.success(filters: none, total: 8));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.change(any())).thenAnswer((_) async {});
    when(() => viewModel.clear()).thenAnswer((_) async {});
    when(() => viewModel.chooseMinRating(any())).thenAnswer((_) async {});
    getIt.registerFactoryParam<FiltersViewModel, String, SearchFilters>((
      query,
      filters,
    ) {
      askedQuery = query;
      askedFilters = filters;
      return viewModel;
    });
  });

  tearDown(getIt.reset);

  /// Opens the sheet from a screen that keeps what it closes with.
  Future<void> open(
    WidgetTester tester, {
    FiltersArgs args = const FiltersArgs(),
  }) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  poppedWith = await context.push<SearchFilters>('/filters'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/filters',
          builder: (_, _) => Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: FiltersView(args: args),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(
          theme: HoreliaTheme.light(),
          routerConfig: router,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: appLocalizationsDelegates,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.widgetWithText(HChip, label));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(HChip, label));
  }

  bool selected(WidgetTester tester, String label) =>
      tester.widget<HChip>(find.widgetWithText(HChip, label)).selected;

  testWidgets('starts from the search in use and counts the places', (
    tester,
  ) async {
    await open(
      tester,
      args: const FiltersArgs(query: 'manicure', filters: today),
    );

    expect(askedQuery, 'manicure');
    expect(askedFilters, today);
    verify(() => viewModel.load()).called(1);
    expect(find.text(l10n.filtersApplyCount(8)), findsOneWidget);
  });

  testWidgets('shows what is chosen', (tester) async {
    when(() => viewModel.state).thenReturn(
      const FiltersState.success(
        filters: SearchFilters(
          sort: SearchSort.bestRated,
          when: SearchWhen.today,
          maxDistanceKm: 5,
          minPrice: Money.fromReais(40),
          maxPrice: Money.fromReais(150),
          wheelchairAccessible: true,
        ),
        total: 1,
      ),
    );
    await open(tester);

    expect(selected(tester, l10n.quickBestRated), isTrue);
    expect(selected(tester, l10n.sortRelevance), isFalse);
    expect(selected(tester, l10n.whenToday), isTrue);
    expect(selected(tester, l10n.distanceInKm('5')), isTrue);
    expect(
      find.text(
        l10n.priceRange(
          const Money.fromReais(40).format(),
          const Money.fromReais(150).format(),
        ),
      ),
      findsOneWidget,
    );
    final switches = tester
        .widgetList<HSwitchRow>(find.byType(HSwitchRow))
        .map((row) => row.value);
    expect(switches, [false, true]);
    expect(find.text(l10n.filtersApplyCount(1)), findsOneWidget);
  });

  testWidgets('each choice goes to the view model', (tester) async {
    await open(tester);

    await tapChip(tester, l10n.sortLowestPrice);
    verify(() => viewModel.change(none.copyWith(sort: SearchSort.lowestPrice)))
        .called(1);

    await tapChip(tester, l10n.whenTomorrow);
    verify(() => viewModel.change(none.copyWith(when: SearchWhen.tomorrow)))
        .called(1);

    await tapChip(tester, l10n.distanceInKm('3'));
    verify(() => viewModel.change(none.copyWith(maxDistanceKm: 3))).called(1);

    await tester.ensureVisible(find.text(l10n.filterHomeService));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.filterHomeService));
    verify(() => viewModel.change(none.copyWith(homeService: true))).called(1);

    await tester.tap(find.text(l10n.filterWheelchair));
    verify(() => viewModel.change(none.copyWith(wheelchairAccessible: true)))
        .called(1);
  });

  group('the line "Nota" (spec 007, P1)', () {
    testWidgets('offers "4 ou mais" and "4,5 ou mais", none chosen', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(l10n.filtersRatingTitle), findsOneWidget);
      expect(selected(tester, l10n.filtersRating4), isFalse);
      expect(selected(tester, l10n.filtersRating45), isFalse);
    });

    testWidgets('choosing and changing go to the view model', (tester) async {
      await open(tester);

      await tapChip(tester, l10n.filtersRating4);
      verify(() => viewModel.chooseMinRating(4)).called(1);
      await tapChip(tester, l10n.filtersRating45);
      verify(() => viewModel.chooseMinRating(4.5)).called(1);
    });

    testWidgets('shows the one chosen, one at a time', (tester) async {
      when(() => viewModel.state).thenReturn(
        const FiltersState.success(
          filters: SearchFilters(minRating: 4.5),
          total: 3,
        ),
      );
      await open(tester);

      expect(selected(tester, l10n.filtersRating4), isFalse);
      expect(selected(tester, l10n.filtersRating45), isTrue);

      // A second tap on the chosen one asks to take it off.
      await tapChip(tester, l10n.filtersRating45);
      verify(() => viewModel.chooseMinRating(4.5)).called(1);
    });

    testWidgets('fits with the bigger font (2.0)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);

      expect(tester.takeException(), isNull);
      await tapChip(tester, l10n.filtersRating45);
      verify(() => viewModel.chooseMinRating(4.5)).called(1);
    });
  });

  testWidgets('a second tap on the day or the distance turns it off', (
    tester,
  ) async {
    const chosen = SearchFilters(when: SearchWhen.today, maxDistanceKm: 5);
    when(() => viewModel.state)
        .thenReturn(const FiltersState.success(filters: chosen, total: 2));
    await open(tester);

    await tapChip(tester, l10n.whenToday);
    verify(() => viewModel.change(chosen.copyWith(when: SearchWhen.any)))
        .called(1);

    await tapChip(tester, l10n.distanceInKm('5'));
    verify(() => viewModel.change(chosen.copyWith(maxDistanceKm: null)))
        .called(1);
  });

  testWidgets('the price slider sets the range, and its ends mean no limit', (
    tester,
  ) async {
    await open(tester);
    await tester.ensureVisible(find.byType(RangeSlider));
    await tester.pumpAndSettle();

    final slider = tester.widget<RangeSlider>(find.byType(RangeSlider));
    slider.onChanged!(const RangeValues(4000, 15000));
    verify(
      () => viewModel.change(
        none.copyWith(
          minPrice: const Money.fromReais(40),
          maxPrice: const Money.fromReais(150),
        ),
      ),
    ).called(1);

    slider.onChanged!(RangeValues(slider.min, slider.max));
    verify(() => viewModel.change(none)).called(1);
    expect(
      slider.semanticFormatterCallback!(4000),
      const Money.fromReais(40).format(),
    );
  });

  testWidgets('"limpar" asks for no filter', (tester) async {
    await open(tester);

    await tester.tap(find.text(l10n.filtersClear));
    verify(() => viewModel.clear()).called(1);
  });

  testWidgets('applying closes with the chosen filters', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const FiltersState.success(filters: today, total: 2));
    await open(tester);

    await tester.tap(find.text(l10n.filtersApplyCount(2)));
    await tester.pumpAndSettle();
    expect(poppedWith, today);
  });

  testWidgets('closing keeps the search as it was', (tester) async {
    await open(tester);

    await tester.tap(find.bySemanticsLabel(l10n.filtersClose));
    await tester.pumpAndSettle();
    expect(poppedWith, isNull);
  });

  testWidgets('waits while it counts', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const FiltersState.loading(filters: none));
    await open(tester);

    final apply = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.filtersApply),
    );
    expect(apply.loading, isTrue);
    expect(apply.onPressed, isNull);
  });

  testWidgets('cannot apply filters that match nothing', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const FiltersState.empty(filters: today));
    await open(tester);

    final apply = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.filtersApplyNone),
    );
    expect(apply.onPressed, isNull);
  });

  testWidgets('can still apply when the count failed', (tester) async {
    when(() => viewModel.state).thenReturn(
      const FiltersState.failure(filters: today, failure: NetworkFailure()),
    );
    await open(tester);

    await tester.tap(find.text(l10n.filtersApply));
    await tester.pumpAndSettle();
    expect(poppedWith, today);
  });

  group('opened by a link, with no screen below', () {
    for (final (name, label, carried) in [
      ('closed', l10n.filtersClose, null),
      ('applied', l10n.filtersApplyCount(8), today),
    ]) {
      testWidgets('goes to Descobrir when $name', (tester) async {
        when(() => viewModel.state)
            .thenReturn(const FiltersState.success(filters: today, total: 8));
        final router = await tester.pumpRouted(
          const Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: FiltersView(args: FiltersArgs(query: 'escova')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.bySemanticsLabel(label).last);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(routeShown('discover'), findsOneWidget);
        expect(router.uri.queryParameters['q'], 'escova');
        // Applied, Descobrir searches with the filters she chose.
        expect(router.routerDelegate.currentConfiguration.extra, carried);
      });
    }
  });

  group('with the real catalog (spec 004)', () {
    testWidgets('has no "Quando" before spec 005 (P2)', (tester) async {
      when(() => viewModel.state).thenReturn(
        const FiltersState.success(filters: none, total: 8, freeTime: false),
      );
      await open(tester);

      expect(find.text(l10n.filterWhen), findsNothing);
      expect(find.widgetWithText(HChip, l10n.whenToday), findsNothing);
      expect(find.text(l10n.filterDistance), findsOneWidget);
    });

    testWidgets('without the location, "Mais perto" and the distance are '
        'off, with the invitation (Q10a)', (tester) async {
      when(() => viewModel.state).thenReturn(
        const FiltersState.success(
          filters: none,
          total: 8,
          freeTime: false,
          locationKnown: false,
        ),
      );
      await open(tester);

      HChip chip(String label) =>
          tester.widget<HChip>(find.widgetWithText(HChip, label));
      expect(chip(l10n.quickNearest).onPressed, isNull);
      expect(chip(l10n.distanceInKm('3')).onPressed, isNull);
      expect(chip(l10n.quickBestRated).onPressed, isNotNull);
      expect(find.text(l10n.filtersLocationOff), findsOneWidget);

      await tester.tap(
        find.widgetWithText(HChip, l10n.quickNearest),
        warnIfMissed: false,
      );
      verifyNever(() => viewModel.change(any()));
    });
  });
}
