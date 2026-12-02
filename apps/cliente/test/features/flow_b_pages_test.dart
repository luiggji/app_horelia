import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/features/discover/data/repositories/demo_search_repository.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/discover_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/filters_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/views/discover_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/filters_view.dart';
import 'package:horelia_cliente/features/discover/ui/views/search_view.dart';
import 'package:horelia_cliente/features/home/data/repositories/demo_home_repository.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';
import 'package:horelia_cliente/features/home/ui/views/home_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';
import '../helpers/pump_app.dart';

class _Home extends MockCubit<HomeState> implements HomeViewModel;

class _Discover extends MockCubit<DiscoverState> implements DiscoverViewModel;

class _Search extends MockCubit<SearchState> implements SearchViewModel;

class _Filters extends MockCubit<FiltersState> implements FiltersViewModel;

/// 10:00 of a Friday in Santo Antônio da Platina.
final Clock _clock = FixedClock(DateTime.utc(2026, 11, 20, 13));

C _showing<C extends MockCubit<Object?>>(C cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit;
}

Widget _provide<C extends Cubit<Object?>>(Object cubit, Widget child) =>
    BlocProvider<C>.value(value: cubit as C, child: child);

/// [child] above the bottom bar, as a tab of the app.
Widget _tab(AppTab tab, Widget child) => Scaffold(
  body: child,
  bottomNavigationBar: HBottomNavBar(
    items: [
      for (final item in AppTab.values)
        HNavItem(icon: item.icon, label: item.label(l10n)),
    ],
    currentIndex: tab.index,
    onSelected: (_) {},
  ),
);

T _value<T>(Result<T> result) => (result as Success<T>).value;

/// The pages of flow B (CLI-10 to CLI-16), compared side by side with
/// `node tools/design/render_v2.cjs V2-CLI-1` (spec 002, T034).
void main() {
  late HomeFeed feed;
  late HomeFeed guestFeed;
  late SearchResults results;
  late SearchResults noResults;
  late SearchSuggestions suggestions;
  const today = SearchFilters(when: SearchWhen.today);

  setUpAll(() async {
    final demo = DemoController(latency: Duration.zero, clock: _clock);
    final home = DemoHomeRepository(demo);
    final search = DemoSearchRepository(demo);
    demo.session.value = DemoSession.guest;
    guestFeed = _value(await home.getHome());
    demo.session.value = DemoSession.signedIn;
    feed = _value(await home.getHome());
    results = _value(await search.search('manicure', today));
    suggestions = _value(await search.suggestions('es'));
    demo.scenario.value = DemoScenario.empty;
    noResults = _value(await search.search('manicure', today));
  });

  Widget home(HomeFeed shown, {double scrolled = 0}) => _tab(
    AppTab.home,
    _provide<HomeViewModel>(
      _showing(_Home(), HomeState.success(shown)),
      HomeContent(clock: _clock, initialScrollOffset: scrolled),
    ),
  );

  Widget discover(DiscoverState state) => _tab(
    AppTab.discover,
    _provide<DiscoverViewModel>(
      _showing(_Discover(), state),
      DiscoverContent(clock: _clock, searchOnOpen: false),
    ),
  );

  group('flow B pages', () {
    pageGolden('cli_10_home', page: () => home(feed));
    pageGolden('cli_10_home_scrolled', page: () => home(feed, scrolled: 610));
    pageGolden('cli_11_home_guest', page: () => home(guestFeed));

    pageGolden(
      'cli_12_discover',
      // Also on small and large Android phones, with 1.3× text.
      devices: true,
      page: () => discover(
        DiscoverState.success(
          query: 'manicure',
          filters: today,
          layout: DiscoverLayout.list,
          results: results,
        ),
      ),
    );

    pageGolden(
      'cli_13_filters',
      page: () => Scaffold(
        backgroundColor: HoreliaColors.light.scrim,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: _provide<FiltersViewModel>(
            _showing(
              _Filters(),
              const FiltersState.success(
                filters: SearchFilters(
                  when: SearchWhen.today,
                  minRating: 4,
                  maxDistanceKm: 5,
                  minPrice: Money.fromReais(40),
                  maxPrice: Money.fromReais(150),
                  wheelchairAccessible: true,
                ),
                total: 8,
              ),
            ),
            const FiltersContent(),
          ),
        ),
      ),
    );

    pageGolden(
      'cli_14_search',
      // Also on small and large Android phones, with 1.3× text.
      devices: true,
      page: () => _provide<SearchViewModel>(
        _showing(
          _Search(),
          SearchState.success(query: 'es', suggestions: suggestions),
        ),
        const SearchContent(query: 'es', autofocus: false),
      ),
    );

    pageGolden(
      'cli_15a_discover_loading',
      page: () => discover(
        const DiscoverState.loading(
          query: 'manicure',
          filters: today,
          layout: DiscoverLayout.list,
        ),
      ),
    );

    pageGolden(
      'cli_15b_discover_empty',
      page: () => discover(
        DiscoverState.empty(
          query: 'manicure',
          filters: today,
          layout: DiscoverLayout.list,
          results: noResults,
        ),
      ),
    );

    for (final (name, failure) in <(String, AppFailure)>[
      ('cli_15c_discover_offline', const NetworkFailure()),
      ('cli_15d_discover_error', const ServerFailure()),
    ]) {
      pageGolden(
        name,
        page: () => discover(
          DiscoverState.failure(
            query: 'manicure',
            filters: today,
            layout: DiscoverLayout.list,
            failure: failure,
          ),
        ),
      );
    }

    pageGolden(
      'cli_16_discover_map',
      page: () => discover(
        DiscoverState.success(
          query: 'manicure',
          filters: today,
          layout: DiscoverLayout.map,
          results: results,
          selectedPlaceId: results.places.first.id,
        ),
      ),
    );
  });

  // The same screens on Android phones, for what sits at the bottom: the
  // tab bar, the card over the map and the actions of the filters.
  group('flow B pages on Android', () {
    pageGolden(
      'cli_10_home_android',
      insets: androidInsets,
      page: () => home(feed),
    );

    pageGolden(
      'cli_16_discover_map_android_gesture',
      insets: androidGestureInsets,
      page: () => discover(
        DiscoverState.success(
          query: 'manicure',
          filters: today,
          layout: DiscoverLayout.map,
          results: results,
          selectedPlaceId: results.places.first.id,
        ),
      ),
    );

    pageGolden(
      'cli_13_filters_android',
      insets: androidInsets,
      page: () => Scaffold(
        backgroundColor: HoreliaColors.light.scrim,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: _provide<FiltersViewModel>(
            _showing(
              _Filters(),
              const FiltersState.success(
                filters: SearchFilters(when: SearchWhen.today),
                total: 8,
              ),
            ),
            const FiltersContent(),
          ),
        ),
      ),
    );
  });
}
