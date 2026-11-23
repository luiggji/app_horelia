import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_results.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_state.dart';
import 'package:horelia_cliente/features/discover/ui/view_models/search_view_model.dart';
import 'package:horelia_cliente/features/discover/ui/views/search_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_b_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockSearchViewModel extends MockCubit<SearchState>
    implements SearchViewModel;

void main() {
  late _MockSearchViewModel viewModel;
  final forEs = SearchSuggestions(
    services: const [
      ServiceSuggestion(
        name: 'Escova modelada',
        nicheName: 'Cabelo',
        placeCount: 8,
      ),
      ServiceSuggestion(
        name: 'Design de sobrancelhas',
        nicheName: 'Sobrancelhas',
        placeCount: 1,
      ),
    ],
    places: [dalia],
    recent: const ['manicure'],
  );

  setUp(() {
    viewModel = _MockSearchViewModel();
    when(() => viewModel.state)
        .thenReturn(SearchState.success(query: 'es', suggestions: forEs));
    when(() => viewModel.queryChanged(any())).thenAnswer((_) async {});
    when(() => viewModel.clearRecent()).thenAnswer((_) async {});
    getIt.registerFactory<SearchViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Finder field() => find.descendant(
    of: find.byType(HSearchField),
    matching: find.byType(EditableText),
  );

  testWidgets('opens with what was searched and asks for suggestions', (
    tester,
  ) async {
    await tester.pumpRouted(const SearchView(query: 'es'));

    verify(() => viewModel.queryChanged('es')).called(1);
    expect(tester.widget<EditableText>(field()).controller.text, 'es');
  });

  testWidgets('asks again as the client types', (tester) async {
    await tester.pumpRouted(const SearchView());
    clearInteractions(viewModel);

    await tester.enterText(field(), 'esm');
    await tester.pump();
    verify(() => viewModel.queryChanged('esm')).called(1);

    await tester.tap(find.bySemanticsLabel(l10n.searchClear));
    verify(() => viewModel.queryChanged('')).called(1);
  });

  testWidgets('lists services, places and recent searches', (tester) async {
    await tester.pumpRouted(const SearchView(query: 'es'));

    expect(find.text(l10n.searchServices), findsOneWidget);
    expect(find.text(l10n.searchPlaces), findsOneWidget);
    expect(find.text(l10n.searchRecent), findsOneWidget);
    expect(find.text(l10n.serviceSuggestionInfo('Cabelo', 8)), findsOneWidget);
    expect(
      find.text(l10n.serviceSuggestionInfo('Sobrancelhas', 1)),
      findsOneWidget,
    );
    expect(find.text('Unhas · Estética · 1,2 km'), findsOneWidget);

    final rows = tester.widgetList<HListRow>(find.byType(HListRow)).toList();
    // "Es" is bold where the name starts with it.
    expect([for (final row in rows) row.highlight], [2, 0, 2]);
  });

  testWidgets('a service or a recent search goes to Descobrir', (tester) async {
    final router = await tester.pumpRouted(const SearchView(query: 'es'));

    await tester.tap(find.text('Escova modelada', findRichText: true));
    await tester.pumpAndSettle();
    expect(router.uri.toString(), '/discover?q=Escova+modelada');

    router.go('/start');
    await tester.pumpAndSettle();
    await tester.tap(find.text('manicure'));
    await tester.pumpAndSettle();
    expect(router.uri.toString(), '/discover?q=manicure');
  });

  testWidgets('a place opens its profile', (tester) async {
    await tester.pumpRouted(const SearchView(query: 'es'));

    await tester.tap(find.text(dalia.name, findRichText: true));
    await tester.pumpAndSettle();
    expect(routeShown('place espaco-dalia'), findsOneWidget);
  });

  testWidgets('the keyboard search goes to Descobrir with the words', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const SearchView());

    await tester.enterText(field(), '  corte  ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(router.uri.toString(), '/discover?q=corte');
  });

  testWidgets('an empty search stays where it is', (tester) async {
    final router = await tester.pumpRouted(const SearchView());

    await tester.enterText(field(), '   ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(router.uri.path, '/start');
  });

  testWidgets('"limpar" forgets the recent searches', (tester) async {
    await tester.pumpRouted(const SearchView(query: 'es'));

    await tester.tap(find.text(l10n.searchClearRecent));
    verify(() => viewModel.clearRecent()).called(1);
  });

  testWidgets('shows a placeholder on the first load only', (tester) async {
    whenListen(
      viewModel,
      Stream.fromIterable([
        SearchState.success(query: 'es', suggestions: forEs),
        const SearchState.loading(query: 'esc'),
      ]),
      initialState: const SearchState.loading(query: 'es'),
    );
    await tester.pumpRouted(const SearchView(query: 'es'));
    await tester.pumpAndSettle();
    expect(find.byType(HSkeleton), findsNothing);
    // The list of "es" stays while "esc" loads.
    expect(find.text('Escova modelada', findRichText: true), findsOneWidget);
  });

  testWidgets('waits with a placeholder before the first answer', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SearchState.loading(query: ''));
    await tester.pumpRouted(const SearchView());

    expect(find.byType(HSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  testWidgets('with nothing to suggest, offers to search anyway', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const SearchState.empty(query: 'xyz'));
    final router = await tester.pumpRouted(const SearchView(query: 'xyz'));

    expect(find.text(l10n.searchNothing('xyz')), findsOneWidget);
    await tester.tap(find.text(l10n.searchFor('xyz'), findRichText: true));
    await tester.pumpAndSettle();
    expect(router.uri.toString(), '/discover?q=xyz');
  });

  testWidgets('offers a retry when the suggestions fail', (tester) async {
    when(() => viewModel.state).thenReturn(
      const SearchState.failure(query: 'es', failure: NetworkFailure()),
    );
    await tester.pumpRouted(const SearchView(query: 'es'));
    clearInteractions(viewModel);

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.queryChanged('es')).called(1);
  });

  testWidgets('back returns to Início when there is nowhere to pop', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const SearchView());

    await tester.tap(find.bySemanticsLabel(l10n.back));
    await tester.pumpAndSettle();
    expect(router.uri.path, '/home');
  });
}
