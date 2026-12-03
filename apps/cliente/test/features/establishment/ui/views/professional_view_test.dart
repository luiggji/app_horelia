import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/professional_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/views/portfolio_photo_view.dart';
import 'package:horelia_cliente/features/establishment/ui/views/professional_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/pump_routed.dart';

class _MockProfessionalViewModel extends MockCubit<ProfessionalState>
    implements ProfessionalViewModel;

/// The page of a professional and of one photo of her work (CLI-23).
/// [value] reais as the app writes them, with the space that never breaks.
String _reais(int value) => Money.fromReais(value).format();

void main() {
  late _MockProfessionalViewModel viewModel;

  ProfessionalState showing(Professional professional) =>
      ProfessionalState.success(
        place: belaFlor,
        professional: professional,
        services: studioServices,
      );

  setUp(() {
    viewModel = _MockProfessionalViewModel();
    when(() => viewModel.state).thenReturn(showing(anaPaula));
    when(() => viewModel.load()).thenAnswer((_) async {});
  });

  Widget provided(Widget child) =>
      BlocProvider<ProfessionalViewModel>.value(value: viewModel, child: child);

  group('ProfessionalView', () {
    Future<GoRouter> pump(WidgetTester tester) => tester.pumpRouted(
      provided(
        ProfessionalContent(
          slug: 'studio-bela-flor',
          clock: placeClock,
          loadOnOpen: false,
        ),
      ),
    );

    group('opening', () {
      tearDown(getIt.reset);

      testWidgets('asks for her by the place and her id', (tester) async {
        (String, String)? asked;
        getIt
          ..registerFactoryParam<ProfessionalViewModel, String, String>((
            slug,
            professionalId,
          ) {
            asked = (slug, professionalId);
            return viewModel;
          })
          ..registerSingleton<Clock>(placeClock);

        await tester.pumpRouted(
          const ProfessionalView(
            slug: 'studio-bela-flor',
            professionalId: 'ana',
          ),
        );

        expect(asked, ('studio-bela-flor', 'ana'));
        verify(() => viewModel.load()).called(1);
      });
    });

    testWidgets('what she left empty is not shown (spec 004)', (tester) async {
      when(() => viewModel.state).thenReturn(
        showing(
          anaPaula.copyWith(
            role: '',
            fullRole: null,
            bio: '',
            nextFreeSlot: null,
          ),
        ),
      );
      await pump(tester);

      expect(find.text('Ana Paula'), findsOneWidget);
      expect(find.text('Cabeleireira · cor, mechas e cachos'), findsNothing);
      expect(find.text('Há 8 anos cuidando de cor e de cachos.'), findsNothing);
      expect(find.text('Portfólio'), findsOneWidget);
    });

    testWidgets('shows who she is, her next time and her work, without stars', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Ana Paula'), findsOneWidget);
      expect(find.text('Cabeleireira · cor, mechas e cachos'), findsOneWidget);
      expect(
        find.text('Há 8 anos cuidando de cor e de cachos.'),
        findsOneWidget,
      );
      expect(find.text('Próximo horário: hoje às 15:00'), findsOneWidget);
      expect(find.text('Portfólio'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Fotos de trabalhos de Ana Paula'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Penteado meio preso. Toque para ver e agendar'),
        findsOneWidget,
      );
      expect(find.byType(HStars), findsNothing);
      // The ring around her photo is in the color of the salon.
      final photo = tester.widget<HPersonPhoto>(find.byType(HPersonPhoto));
      expect(photo.ringColor, const Color(0xFF5E7A64));
    });

    testWidgets('without a photo or a portfolio, the initials and the rest', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(showing(carol.copyWith(nextFreeSlot: null)));
      await pump(tester);

      expect(find.text('CD'), findsOneWidget);
      // Without a longer one, the short role.
      expect(find.text('Designer de sobrancelhas'), findsOneWidget);
      expect(find.text('Portfólio'), findsNothing);
      expect(find.textContaining('Próximo horário'), findsNothing);
      expect(find.text('Agendar com Carol Dias'), findsOneWidget);
    });

    testWidgets('a photo opens large', (tester) async {
      await pump(tester);

      await tester.tap(
        find.bySemanticsLabel('Mechas cor de mel. Toque para ver e agendar'),
      );
      await tester.pumpAndSettle();

      expect(routeShown('photo ana-2'), findsOneWidget);
    });

    testWidgets('the button books with her', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Agendar com Ana Paula'));
      await tester.pumpAndSettle();

      expect(routeShown('book professional=ana'), findsOneWidget);
    });

    testWidgets('the name of the place leads to its profile', (tester) async {
      final router = await pump(tester);

      await tester.tap(find.bySemanticsLabel('Ir para Studio Bela Flor'));
      await tester.pumpAndSettle();

      // Nothing below in the test, as when a link opened her page.
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
      expect(router.uri.path, '/places/studio-bela-flor');
    });

    testWidgets('opened from the place, the same name goes back to it', (
      tester,
    ) async {
      final router = await tester.pumpRouted(const Text('the place'));
      router.routerDelegate.navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => provided(
            ProfessionalContent(
              slug: 'studio-bela-flor',
              clock: placeClock,
              loadOnOpen: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Ir para Studio Bela Flor'));
      await tester.pumpAndSettle();

      expect(find.text('the place'), findsOneWidget);
    });

    testWidgets('while it loads, shows the blocks and the way back', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(const ProfessionalState.loading());
      await pump(tester);

      expect(find.byType(HSkeleton), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pump();
    });

    testWidgets('a failure offers to try again; someone gone says so', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(const ProfessionalState.failure(NetworkFailure()));
      await pump(tester);
      await tester.tap(find.text('Tentar de novo'));
      verify(() => viewModel.load()).called(1);

      when(() => viewModel.state)
          .thenReturn(const ProfessionalState.failure(NotFoundFailure()));
      await pump(tester);
      expect(find.text('Não encontramos esta profissional'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
    });

    testWidgets('with no screen below, back goes to the team of her place', (
      tester,
    ) async {
      final router = await pump(tester);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      expect(routeShown('place studio-bela-flor'), findsOneWidget);
      expect(router.state.uri.queryParameters['tab'], 'team');
    });
  });

  group('PortfolioPhotoView', () {
    Future<GoRouter> pump(WidgetTester tester, {String item = 'ana-1'}) =>
        tester.pumpRouted(
          provided(
            PortfolioPhotoContent(
              slug: 'studio-bela-flor',
              itemId: item,
              loadOnOpen: false,
            ),
          ),
        );

    group('opening', () {
      tearDown(getIt.reset);

      testWidgets('asks for her by the place and her id', (tester) async {
        getIt.registerFactoryParam<ProfessionalViewModel, String, String>(
          (slug, professionalId) => viewModel,
        );

        await tester.pumpRouted(
          const PortfolioPhotoView(
            slug: 'studio-bela-flor',
            professionalId: 'ana',
            itemId: 'ana-1',
          ),
        );

        verify(() => viewModel.load()).called(1);
        expect(find.text('Penteado meio preso'), findsOneWidget);
      });
    });

    testWidgets('shows the work, who did it and the service it is', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Penteado meio preso'), findsOneWidget);
      expect(
        find.textContaining(
          'Feito por Ana Paula · Studio Bela Flor',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Serviço desta foto'), findsOneWidget);
      expect(find.text('Escova modelada'), findsOneWidget);
      expect(
        find.textContaining('45 min · ${_reais(60)}', findRichText: true),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Foto 1 de 2'), findsOneWidget);
      expect(find.textContaining('Ana Paula combina'), findsOneWidget);
    });

    testWidgets('books the service of the photo with who did it', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Agendar este serviço'));
      await tester.pumpAndSettle();

      expect(
        routeShown('book services=escova&professional=ana'),
        findsOneWidget,
      );
    });

    testWidgets('a photo without a service books with her', (tester) async {
      await pump(tester, item: 'ana-2');

      expect(find.text('Mechas cor de mel'), findsOneWidget);
      expect(find.text('Serviço desta foto'), findsNothing);
      expect(find.bySemanticsLabel('Foto 2 de 2'), findsOneWidget);

      await tester.tap(find.text('Agendar com Ana Paula'));
      await tester.pumpAndSettle();
      expect(routeShown('book professional=ana'), findsOneWidget);
    });

    testWidgets('swiping shows the next photo and what it is', (tester) async {
      await pump(tester);

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();

      expect(find.text('Mechas cor de mel'), findsOneWidget);
      expect(find.bySemanticsLabel('Foto 2 de 2'), findsOneWidget);
    });

    testWidgets('a photo taken down or not hers says it is gone and leads to '
        'her page', (tester) async {
      await pump(tester, item: 'de-outra');

      // Never another photo in its place (FR-062).
      expect(find.byType(PageView), findsNothing);
      expect(find.text('Penteado meio preso'), findsNothing);
      expect(find.text('Esta foto não está mais disponível'), findsOneWidget);
      expect(
        find.text(
          'Ela pode ter saído do portfólio de Ana Paula. '
          'Veja os outros trabalhos dela.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Ver a página de Ana Paula'));
      await tester.pumpAndSettle();
      expect(routeShown('professional ana'), findsOneWidget);
    });

    testWidgets('a photo that is gone still has a way back', (tester) async {
      final router = await pump(tester, item: 'de-outra');

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      expect(routeShown('place studio-bela-flor'), findsOneWidget);
      expect(router.state.uri.queryParameters['tab'], 'team');
    });

    testWidgets(
      'the service opens on its screen; choosing it goes on to book',
      (tester) async {
        final router = await pump(tester);

        await tester.tap(find.text('Escova modelada'));
        await tester.pumpAndSettle();
        expect(routeShown('service escova'), findsOneWidget);

        // Leaving it books nothing.
        router.pop();
        await tester.pumpAndSettle();
        expect(find.text('Penteado meio preso'), findsOneWidget);

        await tester.tap(find.text('Escova modelada'));
        await tester.pumpAndSettle();
        await tester.tap(routeShown('service escova'));
        await tester.pumpAndSettle();
        expect(
          routeShown('book services=progressiva~medio&professional=ana'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a service that varies says "a partir de"', (tester) async {
      when(() => viewModel.state).thenReturn(
        showing(
          anaPaula.copyWith(
            portfolio: [penteado.copyWith(serviceId: 'progressiva')],
          ),
        ),
      );
      await pump(tester);

      expect(
        find.textContaining('a partir de ${_reais(180)}', findRichText: true),
        findsOneWidget,
      );
      // One photo needs no counter.
      expect(find.byType(HPhotoCounter), findsNothing);
    });

    testWidgets('without her photo, her initials', (tester) async {
      when(() => viewModel.state)
          .thenReturn(showing(carol.copyWith(portfolio: const [mechas])));
      await pump(tester, item: 'ana-2');

      expect(find.text('CD'), findsOneWidget);
    });

    testWidgets('someone without photos gets a plain screen', (tester) async {
      when(() => viewModel.state).thenReturn(showing(carol));
      await pump(tester);

      expect(find.text('Carol Dias'), findsOneWidget);
      expect(find.byType(PageView), findsNothing);
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pump();
    });

    testWidgets('with no screen below, closing goes to the team', (
      tester,
    ) async {
      final router = await pump(tester);

      await tester.tap(find.bySemanticsLabel('Fechar'));
      await tester.pumpAndSettle();

      expect(routeShown('place studio-bela-flor'), findsOneWidget);
      expect(router.state.uri.queryParameters['tab'], 'team');
    });

    testWidgets('with no screen below, closing goes to who made the photo', (
      tester,
    ) async {
      await tester.pumpRouted(
        provided(
          const PortfolioPhotoContent(
            slug: 'studio-bela-flor',
            professionalId: 'pro-ana-paula',
            itemId: 'ana-1',
            loadOnOpen: false,
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Fechar'));
      await tester.pumpAndSettle();

      expect(routeShown('professional pro-ana-paula'), findsOneWidget);
    });

    testWidgets('loading and failure each say what is going on', (
      tester,
    ) async {
      when(() => viewModel.state).thenReturn(const ProfessionalState.loading());
      await pump(tester);
      expect(find.byType(HSkeleton), findsWidgets);
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pump();

      when(() => viewModel.state)
          .thenReturn(const ProfessionalState.failure(ServerFailure()));
      await pump(tester);
      await tester.tap(find.text('Tentar de novo'));
      verify(() => viewModel.load()).called(1);
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pump();
    });
  });
}
