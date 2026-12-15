import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/widgets/external_links.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_tab.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/place_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/reviews_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/views/place_view.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/place_reviews_fixtures.dart';
import '../../../../helpers/pump_routed.dart';

class _MockPlaceViewModel extends MockCubit<PlaceState>
    implements PlaceViewModel;

class _MockServicesViewModel extends MockCubit<ServicesState>
    implements ServicesViewModel;

class _MockTeamViewModel extends MockCubit<TeamState> implements TeamViewModel;

class _MockReviewsViewModel extends MockCubit<ReviewsState>
    implements ReviewsViewModel;

/// [value] reais as the app writes them, with the space that never breaks.
String _reais(int value) => Money.fromReais(value).format();

void main() {
  late _MockPlaceViewModel viewModel;
  late _MockServicesViewModel services;
  late _MockTeamViewModel team;
  late _MockReviewsViewModel reviews;

  const escovaChosen = ServiceChoice(service: escova);
  const manicureChosen = ServiceChoice(service: manicure);

  setUpAll(() {
    registerFallbackValue(escova);
    registerFallbackValue(escovaChosen);
  });

  setUp(() {
    viewModel = _MockPlaceViewModel();
    services = _MockServicesViewModel();
    team = _MockTeamViewModel();
    reviews = _MockReviewsViewModel();
    when(() => viewModel.state).thenReturn(PlaceState.success(place: belaFlor));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.tapFavorite())
        .thenAnswer((_) async => FavoriteTap.done);
    when(() => viewModel.resumeFavorite())
        .thenAnswer((_) async => FavoriteTap.done);
    when(() => viewModel.toggleService(any())).thenReturn(ServiceToggle.added);
    when(() => services.state)
        .thenReturn(const ServicesState.success(services: studioServices));
    when(() => services.load()).thenAnswer((_) async {});
    when(() => team.state).thenReturn(TeamState.success(studioTeam));
    when(() => team.load()).thenAnswer((_) async {});
    when(() => reviews.state).thenReturn(
      ReviewsState.success(page: boardPage, reviews: boardPage.reviews),
    );
    when(() => reviews.loadMore()).thenAnswer((_) async {});
    when(() => reviews.load()).thenAnswer((_) async {});
  });

  /// The profile over stand-ins of the app's routes, with the ViewModels of
  /// the test.
  Future<GoRouter> pump(
    WidgetTester tester, {
    PlaceTab tab = PlaceTab.services,
    Clock? clock,
    bool collapsed = false,
    double textScale = 1,
  }) => tester.pumpRouted(
    MultiBlocProvider(
      providers: [
        BlocProvider<PlaceViewModel>.value(value: viewModel),
        BlocProvider<ServicesViewModel>.value(value: services),
        BlocProvider<TeamViewModel>.value(value: team),
        BlocProvider<ReviewsViewModel>.value(value: reviews),
      ],
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: PlaceContent(
            clock: clock ?? placeClock,
            initialTab: tab,
            loadOnOpen: false,
            ownsTabViewModels: false,
            startCollapsed: collapsed,
          ),
        ),
      ),
    ),
  );

  void selected(List<ServiceChoice> selection) => when(() => viewModel.state)
      .thenReturn(PlaceState.success(place: belaFlor, selection: selection));

  group('opening', () {
    setUp(() {
      getIt
        ..registerFactoryParam<PlaceViewModel, String, void>(
          (slug, _) => viewModel,
        )
        ..registerFactoryParam<ServicesViewModel, String, void>(
          (placeId, _) => services,
        )
        ..registerFactoryParam<TeamViewModel, String, void>(
          (placeId, _) => team,
        )
        ..registerFactoryParam<ReviewsViewModel, String, void>(
          (placeId, _) => reviews,
        )
        ..registerSingleton<Clock>(placeClock);
    });
    tearDown(getIt.reset);

    testWidgets('asks for the place, and for each tab when it shows', (
      tester,
    ) async {
      await tester.pumpRouted(const PlaceView(slug: 'studio-bela-flor'));

      verify(() => viewModel.load()).called(1);
      verify(() => services.load()).called(1);
      verifyNever(() => team.load());

      await tester.tap(find.text('Equipe'));
      await tester.pump();
      verify(() => team.load()).called(1);
      expect(find.text('Ana Paula'), findsOneWidget);

      await tester.tap(find.text('Avaliações'));
      await tester.pump();
      verify(() => reviews.load()).called(1);
    });

    testWidgets('opens on the tab the address asks for', (tester) async {
      await tester.pumpRouted(
        const PlaceView(slug: 'studio-bela-flor', tab: PlaceTab.about),
      );

      expect(find.text('Horário de funcionamento'), findsOneWidget);
      verifyNever(() => services.load());
    });
  });

  group('the place', () {
    testWidgets('shows the cover, the identity and whether it is open', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.text('Beleza com calma, do seu jeito.'), findsOneWidget);
      expect(find.text('Cabelo · Unhas'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Nota 4,9 de 5, 128 avaliações, a 450 m de você'),
        findsOneWidget,
      );
      expect(find.textContaining('fecha às 19:00'), findsOneWidget);
      expect(find.bySemanticsLabel('Foto 1 de 2'), findsOneWidget);
      // The color of the salon is on the ring of the logo, never on what is
      // tapped.
      final logo = tester.widget<HSalonLogo>(find.byType(HSalonLogo));
      expect(logo.accent, const Color(0xFF5E7A64));
      expect(logo.initials, 'BF');
    });

    testWidgets('a long name and phrase show whole, never cut (5f)', (
      tester,
    ) async {
      const name =
          'Teste · Studio de Beleza e Bem-Estar Bela Flor do Centro da '
          'Cidade';
      const phrase =
          'Beleza com calma, do seu jeito, no seu tempo, com carinho e '
          'cuidado.';
      when(() => viewModel.state).thenReturn(
        PlaceState.success(
          place: belaFlor.copyWith(
            name: name,
            identity: belaFlor.identity.copyWith(tagline: phrase),
          ),
        ),
      );
      await pump(tester, textScale: 2);

      expect(find.text(name), findsWidgets);
      expect(find.text(phrase), findsOneWidget);
      for (final shown in [name, phrase]) {
        final text = tester.widget<Text>(find.text(shown).first);
        expect(text.maxLines, isNull);
        expect(text.overflow, isNot(TextOverflow.ellipsis));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('closed, it tells when it opens', (tester) async {
      // 21:00 of the same Friday.
      await pump(tester, clock: FixedClock(DateTime.utc(2026, 11, 21)));

      expect(find.textContaining('Fechado'), findsOneWidget);
      expect(find.textContaining('abre amanhã às 09:00'), findsOneWidget);
    });

    testWidgets('without reviews it shows only the distance', (tester) async {
      when(() => viewModel.state).thenReturn(
        PlaceState.success(
          place: belaFlor.copyWith(rating: null, reviewCount: 0),
        ),
      );
      await pump(tester);

      expect(find.bySemanticsLabel('a 450 m de você'), findsOneWidget);
      expect(find.textContaining('avaliações'), findsNothing);
    });

    testWidgets(
      'one photo needs no counter; a logo image replaces the letters',
      (tester) async {
        when(() => viewModel.state).thenReturn(
          PlaceState.success(
            place: belaFlor.copyWith(
              photos: [belaFlor.photos.first],
              identity: belaFlor.identity.copyWith(
                logoRef: 'assets/demo/nicho-cabelo.jpg',
              ),
            ),
          ),
        );
        await pump(tester);

        expect(find.byType(HPhotoCounter), findsNothing);
        expect(find.text('BF'), findsNothing);
      },
    );

    testWidgets('swiping the cover tells which photo it is', (tester) async {
      await pump(tester);

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Foto 2 de 2'), findsOneWidget);
    });

    testWidgets('while it loads, says so', (tester) async {
      when(() => viewModel.state).thenReturn(const PlaceState.loading());
      await pump(tester);

      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel('Abrindo o lugar'), findsOneWidget);
      expect(find.byType(HSkeleton), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pump();
    });

    testWidgets('a failure offers to try again', (tester) async {
      when(() => viewModel.state)
          .thenReturn(const PlaceState.failure(NetworkFailure()));
      await pump(tester);

      expect(find.text('Você está sem conexão'), findsOneWidget);
      await tester.tap(find.text('Tentar de novo'));
      verify(() => viewModel.load()).called(1);
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pump();
    });

    testWidgets('a place that is gone says so, with nothing to retry', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(const PlaceState.failure(NotFoundFailure()));
      await pump(tester);

      expect(find.text('Não encontramos este lugar'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
    });
  });

  group('the top', () {
    testWidgets('the heart saves; a guest goes to sign in', (tester) async {
      final router = await pump(tester);

      await tester.tap(find.bySemanticsLabel('Favoritar Studio Bela Flor'));
      await tester.pump();
      verify(() => viewModel.tapFavorite()).called(1);
      expect(routeShown('sign-in'), findsNothing);

      when(() => viewModel.tapFavorite())
          .thenAnswer((_) async => FavoriteTap.needsSignIn);
      await tester.tap(find.bySemanticsLabel('Favoritar Studio Bela Flor'));
      await tester.pumpAndSettle();
      expect(routeShown('sign-in'), findsOneWidget);

      // Back on the place, with nothing of the entry flow left (rule 16).
      router.pop();
      await tester.pumpAndSettle();
      verify(() => viewModel.resumeFavorite()).called(1);
      expect(routeShown('sign-in'), findsNothing);
    });

    testWidgets('a heart that could not be saved says so (FR-003)', (
      tester,
    ) async {
      when(() => viewModel.tapFavorite())
          .thenAnswer((_) async => FavoriteTap.limitReached);
      await pump(tester);

      await tester.tap(find.bySemanticsLabel('Favoritar Studio Bela Flor'));
      await tester.pumpAndSettle();
      expect(
        find.text('Você chegou ao limite de 500 favoritos.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('a saved place offers to take it out', (tester) async {
      when(() => viewModel.state).thenReturn(
        PlaceState.success(place: belaFlor.copyWith(isFavorite: true)),
      );
      await pump(tester);

      expect(
        find.bySemanticsLabel('Tirar Studio Bela Flor dos favoritos'),
        findsOneWidget,
      );
      expect(find.byIcon(HoreliaIcons.favoriteOn), findsOneWidget);
    });

    testWidgets('sharing and the way there are off in the demonstration', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.bySemanticsLabel('Compartilhar'));
      await tester.pump();
      expect(find.textContaining('ainda não abre'), findsOneWidget);

      await tester.tap(find.text('Como chegar'));
      await tester.pump();
      expect(find.textContaining('ainda não abre'), findsOneWidget);
    });

    testWidgets('scrolled, the cover shrinks into a bar with the name', (
      tester,
    ) async {
      await pump(tester, collapsed: true);
      await tester.pump();

      // Plain icons instead of the circles over the photo.
      expect(find.byType(HPhotoButton), findsNothing);
      expect(find.byType(HIconButton), findsNWidgets(2));
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.byType(HTabs), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Compartilhar'));
      await tester.pump();
      expect(find.textContaining('ainda não abre'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Favoritar Studio Bela Flor'));
      await tester.pump();
      verify(() => viewModel.tapFavorite()).called(1);
    });

    testWidgets('another tab starts from its top, under the bar', (
      tester,
    ) async {
      // Enough services for the list to scroll past the bar.
      when(() => services.state).thenReturn(
        ServicesState.success(
          services: [
            for (var i = 0; i < 8; i++)
              manicure.copyWith(id: 'manicure-$i', name: 'Manicure $i'),
          ],
        ),
      );
      await pump(tester, collapsed: true);
      await tester.pump();
      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      final collapsed = scrollable.position.pixels;
      await tester.drag(find.text('Manicure 2'), const Offset(0, -200));
      await tester.pump();
      expect(scrollable.position.pixels, greaterThan(collapsed));

      await tester.tap(find.text('Sobre'));
      await tester.pump();

      expect(scrollable.position.pixels, collapsed);
      expect(find.byType(HPhotoButton), findsNothing);
    });

    testWidgets('a service chosen before the profile opened goes in', (
      tester,
    ) async {
      const choice = ServiceChoice(service: progressiva, optionId: 'medio');
      when(() => viewModel.choose(choice)).thenReturn(null);
      await tester.pumpRouted(
        MultiBlocProvider(
          providers: [
            BlocProvider<PlaceViewModel>.value(value: viewModel),
            BlocProvider<ServicesViewModel>.value(value: services),
            BlocProvider<TeamViewModel>.value(value: team),
            BlocProvider<ReviewsViewModel>.value(value: reviews),
          ],
          child: PlaceContent(
            clock: placeClock,
            initialChoice: choice,
            ownsTabViewModels: false,
          ),
        ),
      );
      await tester.pump();

      verifyInOrder([() => viewModel.load(), () => viewModel.choose(choice)]);
    });

    testWidgets('with no screen below, back goes to Descobrir', (tester) async {
      await pump(tester);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      // A link opened the place: staying would leave her with no way out.
      expect(routeShown('discover'), findsOneWidget);
    });
  });

  group('Serviços', () {
    testWidgets('lists the services by category, with time and price', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Cabelo'), findsNWidgets(2));
      expect(find.text('Escova modelada'), findsOneWidget);
      expect(find.text('45 min'), findsOneWidget);
      expect(find.text('2h30'), findsOneWidget);
      expect(find.textContaining('a partir de'), findsOneWidget);
      // No bar below while nothing is chosen: the list is the way to book.
      expect(find.byType(HActionBar), findsNothing);
    });

    testWidgets('the chips choose a category', (tester) async {
      await pump(tester);

      await tester.tap(find.widgetWithText(HChip, 'Unhas'));
      verify(() => services.selectCategory('Unhas')).called(1);
      await tester.tap(find.widgetWithText(HChip, 'Todos'));
      verify(() => services.selectCategory(null)).called(1);
    });

    testWidgets('only the chosen category shows', (tester) async {
      when(() => services.state).thenReturn(
        const ServicesState.success(
          services: studioServices,
          category: 'Unhas',
        ),
      );
      await pump(tester);

      expect(find.text('Manicure em gel'), findsOneWidget);
      expect(find.text('Escova modelada'), findsNothing);
    });

    testWidgets('the round button adds the service to the booking', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.bySemanticsLabel('Adicionar Escova modelada'));

      verify(() => viewModel.toggleService(escova)).called(1);
      expect(routeShown('service escova'), findsNothing);
    });

    testWidgets(
      'a service with options opens its screen and takes the answer',
      (tester) async {
        when(() => viewModel.toggleService(progressiva))
            .thenReturn(ServiceToggle.needsOptions);
        await pump(tester);

        await tester.tap(find.bySemanticsLabel('Adicionar Progressiva'));
        await tester.pumpAndSettle();
        expect(routeShown('service progressiva'), findsOneWidget);

        await tester.tap(routeShown('service progressiva'));
        await tester.pumpAndSettle();
        verify(() => viewModel.choose(serviceFromScreen)).called(1);
      },
    );

    testWidgets('the card opens the service; leaving it chooses nothing', (
      tester,
    ) async {
      final router = await pump(tester);

      await tester.tap(find.text('Escova modelada'));
      await tester.pumpAndSettle();
      expect(routeShown('service escova'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      verifyNever(() => viewModel.choose(any()));
    });

    testWidgets('what is chosen shows the check, its price and the summary', (
      tester,
    ) async {
      selected(const [
        ServiceChoice(
          service: progressiva,
          optionId: 'medio',
          addOnIds: ['hidratacao'],
        ),
        manicureChosen,
      ]);
      await pump(tester);

      expect(find.bySemanticsLabel('Tirar Progressiva'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Adicionar Escova modelada'),
        findsOneWidget,
      );
      // 2h30 + 20 min, R$ 220 + R$ 40, and no "a partir de" anymore.
      expect(find.text('2h50'), findsOneWidget);
      expect(find.textContaining('a partir de'), findsNothing);
      expect(find.text('2 serviços · 4h05'), findsOneWidget);
      expect(find.text(_reais(345)), findsOneWidget);
    });

    testWidgets('"Continuar" goes on to book what was chosen', (tester) async {
      selected(const [
        escovaChosen,
        ServiceChoice(service: progressiva, optionId: 'medio'),
      ]);
      await pump(tester);

      expect(find.text('2 serviços · 3h15'), findsOneWidget);
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(
        routeShown('book services=escova&services=progressiva~medio'),
        findsOneWidget,
      );
    });

    testWidgets('one service is written in the singular', (tester) async {
      selected(const [escovaChosen]);
      await pump(tester);

      expect(find.text('1 serviço · 45 min'), findsOneWidget);
    });

    testWidgets('with large text the summary goes over the button', (
      tester,
    ) async {
      selected(const [escovaChosen, manicureChosen]);
      await pump(tester, textScale: 2);

      final summary = tester.getRect(find.text('2 serviços · 2h'));
      final button = tester.getRect(find.widgetWithText(HButton, 'Continuar'));
      expect(summary.bottom, lessThanOrEqualTo(button.top));
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading, empty and failure each say what is going on', (
      tester,
    ) async {
      when(() => services.state).thenReturn(const ServicesState.loading());
      await pump(tester);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);

      when(() => services.state).thenReturn(const ServicesState.empty());
      await pump(tester);
      expect(find.text('Ainda sem serviços'), findsOneWidget);

      when(() => services.state)
          .thenReturn(const ServicesState.failure(ServerFailure()));
      await pump(tester);
      await tester.ensureVisible(find.text('Tentar de novo'));
      await tester.pump();
      await tester.tap(find.text('Tentar de novo'));
      verify(() => services.load()).called(1);
    });
  });

  group('Equipe', () {
    testWidgets('shows who attends, without stars', (tester) async {
      await pump(tester, tab: PlaceTab.team);

      expect(find.text('Ana Paula'), findsOneWidget);
      expect(find.text('Cabeleireira · cor e cachos'), findsOneWidget);
      expect(find.text('Hoje às 15:00'), findsOneWidget);
      expect(find.text('Amanhã às 15:00'), findsOneWidget);
      expect(find.byType(HStars), findsNothing);
      // Without a photo, her initials; without a portfolio, a shorter link.
      expect(find.text('CD'), findsOneWidget);
      expect(find.text('Ver perfil'), findsOneWidget);
      // Each card has its own way to book: no bar below.
      expect(find.byType(HActionBar), findsNothing);
    });

    testWidgets('the card leads to her page', (tester) async {
      await pump(tester, tab: PlaceTab.team);

      await tester.tap(find.text('Ver perfil e portfólio'));
      await tester.pumpAndSettle();

      expect(routeShown('professional ana'), findsOneWidget);
    });

    testWidgets('"Agendar" books with her and with what was chosen', (
      tester,
    ) async {
      selected(const [escovaChosen]);
      await pump(tester, tab: PlaceTab.team);

      await tester.tap(find.bySemanticsLabel('Agendar com Ana Paula'));
      await tester.pumpAndSettle();

      expect(
        routeShown('book services=escova&professional=ana'),
        findsOneWidget,
      );
    });

    testWidgets('loading, empty and failure each say what is going on', (
      tester,
    ) async {
      when(() => team.state).thenReturn(const TeamState.loading());
      await pump(tester, tab: PlaceTab.team);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);

      when(() => team.state).thenReturn(const TeamState.empty());
      await pump(tester, tab: PlaceTab.team);
      expect(find.text('Equipe ainda não publicada'), findsOneWidget);

      when(() => team.state)
          .thenReturn(const TeamState.failure(NetworkFailure()));
      await pump(tester, tab: PlaceTab.team);
      await tester.ensureVisible(find.text('Tentar de novo'));
      await tester.pump();
      await tester.tap(find.text('Tentar de novo'));
      verify(() => team.load()).called(1);
    });
  });

  group('Avaliações', () {
    testWidgets('shows the summary and what each client wrote', (tester) async {
      await pump(tester, tab: PlaceTab.reviews);

      expect(
        find.bySemanticsLabel(RegExp('^Nota 4,9 de 5, com 128 avaliações')),
        findsOneWidget,
      );
      expect(find.text('Juliana M.'), findsOneWidget);
      expect(find.text('Resposta do Studio Bela Flor'), findsOneWidget);
    });

    testWidgets('"Agendar" leads to the services while nothing is chosen', (
      tester,
    ) async {
      await pump(tester, tab: PlaceTab.reviews);

      await tester.tap(find.widgetWithText(HButton, 'Agendar'));
      await tester.pump();

      expect(find.text('Escova modelada'), findsOneWidget);
      expect(routeShown('book '), findsNothing);
    });

    testWidgets('a place nobody reviewed says why', (tester) async {
      when(() => reviews.state).thenReturn(const ReviewsState.empty());
      await pump(tester, tab: PlaceTab.reviews);

      expect(find.text('Ainda sem avaliações'), findsOneWidget);
      expect(find.byIcon(HoreliaIcons.review), findsOneWidget);
    });

    testWidgets('loading and failure each say what is going on', (
      tester,
    ) async {
      when(() => reviews.state).thenReturn(const ReviewsState.loading());
      await pump(tester, tab: PlaceTab.reviews);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);

      when(() => reviews.state)
          .thenReturn(const ReviewsState.failure(ServerFailure()));
      when(() => reviews.retry()).thenAnswer((_) async {});
      await pump(tester, tab: PlaceTab.reviews);
      await tester.ensureVisible(find.text('Tentar de novo'));
      await tester.pump();
      await tester.tap(find.text('Tentar de novo'));
      verify(() => reviews.retry()).called(1);
    });
  });

  group('Sobre', () {
    testWidgets('tells the phrase, the hours and the address', (tester) async {
      await pump(tester, tab: PlaceTab.about);

      expect(find.text('Beleza com calma, do seu jeito.'), findsWidgets);
      expect(find.text('Um salão acolhedor no centro.'), findsOneWidget);
      expect(find.bySemanticsLabel('Mesa de manicure'), findsOneWidget);
      expect(find.text('Hoje, sexta'), findsOneWidget);
      expect(find.text('09:00 às 19:00'), findsOneWidget);
      expect(find.widgetWithText(HTag, 'Aberto'), findsOneWidget);
      expect(find.text('Rua das Flores, 120'), findsOneWidget);
      expect(find.text('Centro · a 450 m de você'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Mapa com a localização de Studio Bela Flor'),
        findsOneWidget,
      );
    });

    testWidgets('the week opens and closes on demand', (tester) async {
      await pump(tester, tab: PlaceTab.about);
      expect(find.text('Domingo'), findsNothing);

      await tester.tap(find.text('Ver todos os dias'));
      await tester.pump();
      expect(find.text('Domingo'), findsOneWidget);
      expect(find.text('Fechado'), findsOneWidget);
      expect(find.text('09:00 às 19:00'), findsNWidgets(7));

      await tester.ensureVisible(find.text('Mostrar só hoje'));
      await tester.pump();
      await tester.tap(find.text('Mostrar só hoje'));
      await tester.pump();
      expect(find.text('Domingo'), findsNothing);
    });

    testWidgets('on a closed day, today says only "Fechado"', (tester) async {
      // 12:00 of Sunday.
      await pump(
        tester,
        tab: PlaceTab.about,
        clock: FixedClock(DateTime.utc(2026, 11, 22, 15)),
      );

      expect(find.text('Hoje, domingo'), findsOneWidget);
      expect(find.widgetWithText(HTag, 'Fechado'), findsOneWidget);
      expect(find.text('09:00 às 19:00'), findsNothing);
    });

    group('with the shapes of the real catalog (spec 004)', () {
      void place(Place value) =>
          when(() => viewModel.state)
              .thenReturn(PlaceState.success(place: value));

      testWidgets('without her location, no distance anywhere (Q10a)', (
        tester,
      ) async {
        place(belaFlor.copyWith(distanceMeters: null, rating: null));
        await pump(tester, tab: PlaceTab.about);

        expect(find.textContaining('de você'), findsNothing);
        expect(find.byType(HRatingLine), findsNothing);
        expect(find.text('Centro'), findsOneWidget);
      });

      testWidgets('who only goes to the client has no street and no way '
          'there (FR-047)', (tester) async {
        place(
          belaFlor.copyWith(
            goesToClient: true,
            address: belaFlor.address.copyWith(
              street: null,
              city: 'Santo Antônio da Platina',
            ),
          ),
        );
        await pump(tester, tab: PlaceTab.about);

        expect(find.text('Rua das Flores, 120'), findsNothing);
        expect(find.text('Centro'), findsOneWidget);
        expect(
          find.text('Santo Antônio da Platina · a 450 m de você'),
          findsOneWidget,
        );
        expect(find.text('Também atende a domicílio'), findsOneWidget);
        expect(find.text('Como chegar'), findsNothing);
      });

      testWidgets('without a point on the map, the profile opens with the '
          'street and without the way there', (tester) async {
        place(
          belaFlor.copyWith(
            distanceMeters: null,
            address: belaFlor.address.copyWith(latitude: null, longitude: null),
          ),
        );
        await pump(tester, tab: PlaceTab.about);

        expect(find.text('Rua das Flores, 120'), findsOneWidget);
        expect(find.textContaining('de você'), findsNothing);
        expect(find.text('Como chegar'), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('without a phrase, the text of the salon stands alone', (
        tester,
      ) async {
        place(
          belaFlor.copyWith(
            identity: belaFlor.identity.copyWith(tagline: null),
          ),
        );
        await pump(tester, tab: PlaceTab.about);

        expect(find.text('Beleza com calma, do seu jeito.'), findsNothing);
        expect(find.byType(HSalonPhrase), findsNothing);
        expect(find.text('Um salão acolhedor no centro.'), findsOneWidget);
      });

      testWidgets('a lunch break shows both stretches, and lunch is closed', (
        tester,
      ) async {
        place(
          belaFlor.copyWith(
            weekHours: [
              for (var day = 1; day <= 7; day++)
                DayHours(
                  weekday: day,
                  ranges: const [
                    OpenRange(start: 9 * 60, end: 12 * 60),
                    OpenRange(start: 13 * 60, end: 18 * 60),
                  ],
                ),
            ],
          ),
        );
        // 12:30 of Friday 20/11 in São Paulo.
        await pump(
          tester,
          tab: PlaceTab.about,
          clock: FixedClock(DateTime.utc(2026, 11, 20, 15, 30)),
        );

        expect(find.text('09:00 às 12:00 e 13:00 às 18:00'), findsOneWidget);
        expect(find.widgetWithText(HTag, 'Fechado'), findsOneWidget);
        expect(find.textContaining('abre hoje às 13:00'), findsOneWidget);
      });

      testWidgets('a holiday closes today, whatever the week says', (
        tester,
      ) async {
        place(belaFlor.copyWith(closedDays: [DateTime.utc(2026, 11, 20)]));
        // 10:00 of Friday 20/11 in São Paulo.
        await pump(
          tester,
          tab: PlaceTab.about,
          clock: FixedClock(DateTime.utc(2026, 11, 20, 13)),
        );

        expect(find.widgetWithText(HTag, 'Fechado'), findsOneWidget);
        expect(find.text('09:00 às 19:00'), findsNothing);
        expect(find.textContaining('abre amanhã às 09:00'), findsOneWidget);
      });
    });

    testWidgets('the contact is a discreet link, off in the demonstration', (
      tester,
    ) async {
      await pump(tester, tab: PlaceTab.about);

      for (final link in [
        'Tirar uma dúvida pelo WhatsApp',
        '@studiobelaflor no Instagram',
      ]) {
        await tester.ensureVisible(
          find.textContaining(link, findRichText: true),
        );
        await tester.pump();
        await tester.tap(find.textContaining(link, findRichText: true));
        await tester.pump();
        expect(find.textContaining('ainda não abre'), findsOneWidget);
      }
      expect(find.text('Para agendar, use o app.'), findsOneWidget);
      // Contact never becomes a main button, and there is no "Ligar".
      expect(find.widgetWithText(HButton, 'Agendar'), findsOneWidget);
      expect(find.textContaining('Ligar'), findsNothing);

      await tester.ensureVisible(find.text('Como chegar').last);
      await tester.pump();
      await tester.tap(find.text('Como chegar').last);
      await tester.pump();
      expect(find.textContaining('ainda não abre'), findsOneWidget);
    });

    testWidgets('with the real data, the contact and the way there open '
        'outside the app', (tester) async {
      final opened = <Uri>[];
      getIt.registerSingleton<ExternalLinks>(
        ExternalLinks(
          realData: true,
          open: (url) async {
            opened.add(url);
            return true;
          },
        ),
      );
      addTearDown(getIt.unregister<ExternalLinks>);
      await pump(tester, tab: PlaceTab.about);

      for (final link in [
        'Tirar uma dúvida pelo WhatsApp',
        '@studiobelaflor no Instagram',
      ]) {
        await tester.ensureVisible(
          find.textContaining(link, findRichText: true),
        );
        await tester.pump();
        await tester.tap(find.textContaining(link, findRichText: true));
        await tester.pump();
      }
      await tester.ensureVisible(find.text('Como chegar').last);
      await tester.pump();
      await tester.tap(find.text('Como chegar').last);
      await tester.pump();

      expect(opened, [
        Uri.parse('https://wa.me/5543999990101'),
        Uri.parse('https://www.instagram.com/studiobelaflor/'),
        ExternalLinks.directions(latitude: -23.293, longitude: -50.0795),
      ]);
      expect(find.textContaining('ainda não abre'), findsNothing);
    });

    testWidgets('tells what it offers, how it is paid and what it asks', (
      tester,
    ) async {
      await pump(tester, tab: PlaceTab.about);

      expect(find.text('Wi-Fi'), findsOneWidget);
      expect(find.text('Acessível'), findsOneWidget);
      expect(
        find.text('Você paga no salão, depois do atendimento'),
        findsOneWidget,
      );
      expect(find.text('Aceita Pix, cartão e dinheiro.'), findsOneWidget);
      expect(find.text('Cancele ou remarque até 24 h antes'), findsOneWidget);
      expect(find.text('Tolerância de atraso: 15 min'), findsOneWidget);
    });

    testWidgets('leaves out what the place did not tell', (tester) async {
      when(() => viewModel.state).thenReturn(
        PlaceState.success(
          place: belaFlor.copyWith(
            photos: [belaFlor.photos.first],
            whatsapp: null,
            instagram: null,
            amenities: const [],
            paymentMethods: const [],
            freeCancelHours: null,
            lateToleranceMinutes: null,
          ),
        ),
      );
      await pump(tester, tab: PlaceTab.about);

      expect(find.text('Contato'), findsNothing);
      expect(find.text('Comodidades'), findsNothing);
      expect(find.text('Combinados do salão'), findsNothing);
      expect(find.textContaining('Aceita'), findsNothing);
      expect(find.bySemanticsLabel('Fotos do espaço'), findsNothing);
    });

    testWidgets('every amenity has its icon and name', (tester) async {
      when(() => viewModel.state).thenReturn(
        PlaceState.success(place: belaFlor.copyWith(amenities: Amenity.values)),
      );
      await pump(tester, tab: PlaceTab.about);

      for (final name in [
        'Wi-Fi',
        'Café',
        'Estacionamento',
        'Acessível',
        'Espaço para crianças',
        'Sala reservada',
      ]) {
        expect(find.widgetWithText(HInfoPill, name), findsOneWidget);
      }
    });

    testWidgets('with large text the rows stack instead of cutting', (
      tester,
    ) async {
      await pump(tester, tab: PlaceTab.about, textScale: 2);
      await tester.ensureVisible(find.text('Ver todos os dias'));
      await tester.pump();
      await tester.tap(find.text('Ver todos os dias'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Domingo'), findsOneWidget);
    });
  });
}
