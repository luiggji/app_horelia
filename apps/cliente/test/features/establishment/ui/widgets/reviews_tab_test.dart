import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_review_card.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/reviews_summary_card.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/reviews_tab.dart';
import 'package:horelia_cliente/features/reviews/data/services/supabase_review_images.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/place_reviews_page.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_filter.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/place_reviews_fixtures.dart';
import '../../../../helpers/pump_app.dart';

class _MockReviewsViewModel extends MockCubit<ReviewsState>
    implements ReviewsViewModel;

/// The "Avaliações" tab (CLI-24, spec 007, T082), on each state of the
/// boards.
void main() {
  late _MockReviewsViewModel viewModel;

  setUpAll(() => registerFallbackValue(ReviewFilter.all));

  setUp(() {
    viewModel = _MockReviewsViewModel();
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.retry()).thenAnswer((_) async {});
    when(() => viewModel.selectFilter(any())).thenAnswer((_) async {});
    when(() => viewModel.showAll()).thenAnswer((_) async {});
    when(() => viewModel.loadMore()).thenAnswer((_) async {});
    when(() => viewModel.retryMore()).thenAnswer((_) async {});
  });

  void shows(ReviewsState state) =>
      when(() => viewModel.state).thenReturn(state);

  ReviewsState loaded(
    PlaceReviewsPage page, {
    ReviewFilter filter = ReviewFilter.all,
    ReviewsListStatus status = ReviewsListStatus.ready,
    AppFailure? listFailure,
    AppFailure? moreFailure,
    bool keepReviews = true,
  }) => ReviewsState.success(
    page: page,
    reviews: keepReviews ? page.reviews : const [],
    filter: filter,
    status: status,
    listFailure: listFailure,
    moreFailure: moreFailure,
  );

  Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
    await tester.binding.setSurfaceSize(
      const Size(HoreliaSizes.screenWidth, HoreliaSizes.screenHeight),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpApp(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: SingleChildScrollView(
              child: BlocProvider<ReviewsViewModel>.value(
                value: viewModel,
                child: ReviewsTab(
                  place: belaFlor,
                  images: SupabaseReviewImages(
                    storageUrl: 'https://storage.test',
                    publishableKey: 'publishable',
                    accessToken: () => null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('3 or more reviews (CLI-24)', () {
    setUp(() => shows(loaded(boardPage)));

    testWidgets('the average, the count, the bars and the highlights', (
      tester,
    ) async {
      await pump(tester);

      expect(find.byType(ReviewsSummaryCard), findsOneWidget);
      expect(find.text('4,9'), findsOneWidget);
      expect(find.text('128 avaliações'), findsOneWidget);
      // The bars are read with their counts (FR-022).
      expect(
        find.bySemanticsLabel(
          'Nota 4,9 de 5, com 128 avaliações. 5 estrelas: 110; '
          '4 estrelas: 13; 3 estrelas: 4; 2 estrelas: 1; 1 estrela: 0',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'As clientes destacam: Pontualidade (32) · Resultado (28) · '
          'Atendimento (25)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('each review as on the board, with no professional', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Juliana M.'), findsOneWidget);
      expect(find.text('JM'), findsOneWidget);
      // The date in the time zone of the place.
      expect(find.text('2 de nov. · Manicure em gel'), findsOneWidget);
      expect(find.widgetWithText(HTag, 'Resultado'), findsNWidgets(2));
      expect(find.widgetWithText(HTag, 'Pontualidade'), findsOneWidget);
      expect(
        find.textContaining('A Bianca é muito caprichosa'),
        findsOneWidget,
      );
      expect(find.text('Resposta do Studio Bela Flor'), findsOneWidget);
      // A review with no text shows no empty line.
      expect(find.text('Renata A.'), findsOneWidget);
      expect(find.text('28 de out. · Esmaltação'), findsOneWidget);
      // The stars are of the place: one row per review, none per person.
      expect(find.byType(HStars), findsNWidgets(3));
    });

    testWidgets('a photo taken down never shows', (tester) async {
      final page = boardPage.copyWith(
        reviews: [
          juliana.copyWith(
            photos: [
              juliana.photos[0],
              juliana.photos[1].copyWith(takenDown: true),
            ],
          ),
        ],
      );
      shows(loaded(page));
      await pump(tester);

      expect(
        find.bySemanticsLabel('Foto 1 de 1 da avaliação de Juliana M.'),
        findsOneWidget,
      );
      final urls = tester
          .widgetList<Image>(find.byType(Image))
          .map((image) => image.image)
          .whereType<NetworkImage>()
          .map((image) => image.url);
      expect(urls, [juliana.photos[0].smallUrl]);
    });

    testWidgets('the photos are small, described, and open with the key', (
      tester,
    ) async {
      await pump(tester);

      expect(
        find.bySemanticsLabel('Foto 1 de 2 da avaliação de Juliana M.'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Foto 2 de 2 da avaliação de Juliana M.'),
        findsOneWidget,
      );
      final images = tester
          .widgetList<Image>(find.byType(Image))
          .map((image) => image.image)
          .whereType<NetworkImage>()
          .toList();
      expect(images.map((image) => image.url), [
        juliana.photos[0].smallUrl,
        juliana.photos[1].smallUrl,
      ]);
      expect(images.first.headers, {
        'apikey': 'publishable',
        'Authorization': 'Bearer publishable',
      });
      final size = tester.getSize(find.byType(Image).first);
      expect(size, const Size.square(PlaceReviewCard.photoSize));
    });

    testWidgets('the reply is bordered in the color of the salon', (
      tester,
    ) async {
      await pump(tester);

      final border = tester
          .widgetList<Container>(find.byType(Container))
          .map((container) => container.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.border)
          .whereType<BorderDirectional>()
          .single;
      const colors = HoreliaColors.light;
      expect(
        border.start.color,
        HSalonAccent.readable(Color(boardPage.accentColor!), colors.offWhite),
      );
    });

    testWidgets('the filters are the ones the database offers', (tester) async {
      await pump(tester);

      final chips = tester
          .widgetList<HChip>(find.byType(HChip))
          .map((chip) => (chip.label, chip.selected));
      expect(chips, [
        ('Todas', true),
        ('Com fotos', false),
        ('Cabelo', false),
        ('Unhas', false),
      ]);

      await tester.tap(find.widgetWithText(HChip, 'Unhas'));
      verify(() => viewModel.selectFilter(const ReviewFilter('unhas')))
          .called(1);
      await tester.tap(find.widgetWithText(HChip, 'Com fotos'));
      verify(() => viewModel.selectFilter(ReviewFilter.photos)).called(1);
    });

    testWidgets('a bigger font still fits (2.0)', (tester) async {
      await pump(tester, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(find.text('Juliana M.'), findsOneWidget);
    });

    testWidgets('a screen reader reads the stars and the summary', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);

      expect(
        find.bySemanticsLabel(
          RegExp('Juliana M.*5 de 5 estrelas', dotAll: true),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          RegExp('Renata A.*4 de 5 estrelas', dotAll: true),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Filtrar avaliações'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('1 or 2 reviews (CLI-24 poucas)', () {
    setUp(() => shows(loaded(fewPage)));

    testWidgets('how many, without average, bars or highlights', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('2 avaliações'), findsOneWidget);
      expect(
        find.text('A nota do lugar aparece a partir de 3 avaliações.'),
        findsOneWidget,
      );
      expect(find.byType(ReviewsSummaryCard), findsNothing);
      expect(find.textContaining('As clientes destacam'), findsNothing);
      expect(find.text('Juliana M.'), findsOneWidget);
      final chips = tester
          .widgetList<HChip>(find.byType(HChip))
          .map((chip) => chip.label);
      expect(chips, ['Todas', 'Com fotos', 'Unhas']);
    });
  });

  testWidgets('no review yet (CLI-24 vazio)', (tester) async {
    shows(const ReviewsState.empty());
    await pump(tester);

    expect(find.text('Ainda sem avaliações'), findsOneWidget);
    expect(find.byType(HChip), findsNothing);
  });

  group('a filter with no review (CLI-24 filtro vazio)', () {
    testWidgets('says so and offers "Ver todas"', (tester) async {
      shows(
        loaded(
          boardPage,
          filter: const ReviewFilter('cabelo'),
          keepReviews: false,
        ),
      );
      await pump(tester);

      expect(find.byType(ReviewsSummaryCard), findsOneWidget);
      expect(find.text('Nenhuma avaliação com este filtro.'), findsOneWidget);
      final cabelo = tester.widget<HChip>(find.widgetWithText(HChip, 'Cabelo'));
      expect(cabelo.selected, isTrue);

      await tester.tap(find.widgetWithText(HButton, 'Ver todas'));
      verify(() => viewModel.showAll()).called(1);
    });

    testWidgets('a chosen filter the answer no longer offers stays', (
      tester,
    ) async {
      shows(
        (loaded(
          boardPage,
          filter: const ReviewFilter('tranca'),
          keepReviews: false,
        ) as ReviewsSuccess).copyWith(filterName: 'Tranças'),
      );
      await pump(tester);

      // With the name it had when she chose it, never the raw code.
      final chip = tester.widget<HChip>(find.widgetWithText(HChip, 'Tranças'));
      expect(chip.selected, isTrue);
      expect(find.widgetWithText(HChip, 'tranca'), findsNothing);
    });
  });

  testWidgets('while a filter loads, lines in the shape of reviews', (
    tester,
  ) async {
    shows(
      loaded(
        boardPage,
        filter: const ReviewFilter('unhas'),
        status: ReviewsListStatus.filtering,
        keepReviews: false,
      ),
    );
    await pump(tester);
    await tester.pump(HoreliaMotion.loadingDelay);

    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    expect(find.text('Juliana M.'), findsNothing);
    expect(find.byType(ReviewsSummaryCard), findsOneWidget);
  });

  testWidgets('a filter that failed offers to try again', (tester) async {
    shows(
      loaded(
        boardPage,
        filter: const ReviewFilter('unhas'),
        listFailure: const NetworkFailure(),
        keepReviews: false,
      ),
    );
    await pump(tester);

    await tester.ensureVisible(find.text('Tentar de novo'));
    await tester.tap(find.text('Tentar de novo'));
    verify(() => viewModel.retry()).called(1);
  });

  group('more pages', () {
    testWidgets('the end of the scroll asks for the next page', (tester) async {
      final long = boardPage.copyWith(
        reviews: [for (var i = 0; i < 12; i++) reviewNumber(i)],
      );
      shows(loaded(long));
      await pump(tester);
      clearInteractions(viewModel);

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -4000),
      );
      await tester.pump();

      verify(() => viewModel.loadMore()).called(greaterThanOrEqualTo(1));
    });

    testWidgets('a short first page asks for the next one by itself', (
      tester,
    ) async {
      final states = StreamController<ReviewsState>();
      addTearDown(states.close);
      shows(const ReviewsState.loading());
      whenListen(
        viewModel,
        states.stream,
        initialState: const ReviewsState.loading(),
      );
      await pump(tester);

      states.add(loaded(boardPage));
      when(() => viewModel.state).thenReturn(loaded(boardPage));
      await tester.pump();
      await tester.pump();

      verify(() => viewModel.loadMore()).called(greaterThanOrEqualTo(1));
    });

    testWidgets('the next page loads under the reviews', (tester) async {
      shows(loaded(boardPage, status: ReviewsListStatus.loadingMore));
      await pump(tester);

      expect(find.text('Juliana M.'), findsOneWidget);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    });

    testWidgets('a page that failed can be asked again', (tester) async {
      shows(loaded(boardPage, moreFailure: const NetworkFailure()));
      await pump(tester);

      await tester.ensureVisible(find.text('Tentar de novo'));
      await tester.tap(find.text('Tentar de novo'));
      verify(() => viewModel.retryMore()).called(1);
    });
  });

  testWidgets('the first page loading', (tester) async {
    shows(const ReviewsState.loading());
    await pump(tester);
    await tester.pump(HoreliaMotion.loadingDelay);

    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
  });

  testWidgets('the first page failing offers to try again', (tester) async {
    shows(const ReviewsState.failure(ServerFailure()));
    await pump(tester);

    await tester.tap(find.text('Tentar de novo'));
    verify(() => viewModel.retry()).called(1);
  });
}
