import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/domain/repositories/place_repository.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/pump_routed.dart';

class _MockServiceDetailViewModel extends MockCubit<ServiceDetailState>
    implements ServiceDetailViewModel;

class _MockPlaceRepository extends Mock implements PlaceRepository;

/// [value] reais as the app writes them, with the space that never breaks.
String _reais(int value) => Money.fromReais(value).format();

void main() {
  late _MockServiceDetailViewModel viewModel;

  const untouched = ServiceChoice(service: progressiva);
  const medium = ServiceChoice(service: progressiva, optionId: 'medio');

  setUp(() {
    viewModel = _MockServiceDetailViewModel();
    when(() => viewModel.state)
        .thenReturn(const ServiceDetailState.success(choice: untouched));
    when(() => viewModel.load()).thenAnswer((_) async {});
  });

  /// The screen pushed over a page that keeps what it pops with.
  Future<ValueGetter<Object?>> pump(
    WidgetTester tester, {
    String? placeName = 'Studio Bela Flor',
  }) async {
    Object? result = 'nothing';
    await tester.pumpRouted(
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<ServiceChoice>(
                MaterialPageRoute(
                  builder: (_) => BlocProvider<ServiceDetailViewModel>.value(
                    value: viewModel,
                    child: ServiceDetailContent(
                      placeName: placeName,
                      loadOnOpen: false,
                    ),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  group('opening', () {
    tearDown(getIt.reset);

    testWidgets('asks for the service, as it is in the booking', (
      tester,
    ) async {
      ServiceChoice? given;
      ServiceDetailKey? asked;
      getIt.registerFactoryParam<
        ServiceDetailViewModel,
        ServiceDetailKey,
        ServiceChoice?
      >((key, chosen) {
        asked = key;
        given = chosen;
        return viewModel;
      });

      await tester.pumpRouted(
        const ServiceDetailView(
          serviceId: 'progressiva',
          slug: 'studio-bela-flor',
          args: ServiceDetailArgs(
            placeName: 'Studio Bela Flor',
            chosen: medium,
          ),
        ),
      );

      expect(asked, (serviceId: 'progressiva', slug: 'studio-bela-flor'));
      expect(given, medium);
      verify(() => viewModel.load()).called(1);
      expect(find.text('Cabelo · Studio Bela Flor'), findsOneWidget);
    });

    testWidgets('a link opens it without anything chosen', (tester) async {
      getIt.registerFactoryParam<
        ServiceDetailViewModel,
        ServiceDetailKey,
        ServiceChoice?
      >((key, chosen) => viewModel);

      await tester.pumpRouted(
        const ServiceDetailView(serviceId: 'progressiva'),
      );

      // Without the name of the place, only the type of service.
      expect(find.text('Cabelo'), findsOneWidget);
    });

    testWidgets('a link to a service under the address of another place '
        'says it is not there, with a way out (rule 15)', (tester) async {
      final places = _MockPlaceRepository();
      when(() => places.getService('progressiva'))
          .thenAnswer((_) async => const Success(progressiva));
      when(() => places.getPlace('espaco-dalia')).thenAnswer(
        (_) async =>
            Success(belaFlor.copyWith(id: 'dalia', slug: 'espaco-dalia')),
      );
      getIt.registerFactoryParam<
        ServiceDetailViewModel,
        ServiceDetailKey,
        ServiceChoice?
      >(
        (key, chosen) => ServiceDetailViewModel(
          places,
          serviceId: key.serviceId,
          slug: key.slug,
          chosen: chosen,
        ),
      );

      await tester.pumpRouted(
        const ServiceDetailView(serviceId: 'progressiva', slug: 'espaco-dalia'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Progressiva'), findsNothing);
      expect(find.text('Não encontramos este serviço'), findsOneWidget);
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
    });
  });

  testWidgets('shows what the service is, its options and its extras', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Progressiva'), findsOneWidget);
    expect(find.text('Alisa e reduz o volume.'), findsOneWidget);
    expect(find.bySemanticsLabel('Cabelo liso e brilhante'), findsOneWidget);
    expect(find.text('Escolha o comprimento'), findsOneWidget);
    expect(find.text('Obrigatório'), findsOneWidget);
    expect(find.text('Curto'), findsOneWidget);
    expect(find.text('2h'), findsOneWidget);
    expect(find.text(_reais(220)), findsOneWidget);
    expect(find.text('Adicionais'), findsOneWidget);
    expect(find.text('Opcional'), findsOneWidget);
    expect(find.text('+ ${_reais(40)}'), findsOneWidget);
    expect(
      find.textContaining('venha com o cabelo lavado.', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the button waits for the option that has to be chosen', (
    tester,
  ) async {
    final result = await pump(tester);

    final button = tester.widget<HButton>(find.byType(HButton));
    expect(button.label, 'Adicionar');
    expect(button.onPressed, isNull);

    await tester.tap(find.text('Médio'));
    verify(() => viewModel.selectOption('medio')).called(1);
    await tester.tap(find.text('Hidratação'));
    verify(() => viewModel.toggleAddOn('hidratacao')).called(1);
    expect(result(), 'nothing');
  });

  testWidgets('with everything chosen it adds and goes back with the choice', (
    tester,
  ) async {
    const chosen = ServiceChoice(
      service: progressiva,
      optionId: 'medio',
      addOnIds: ['hidratacao'],
    );
    when(() => viewModel.state)
        .thenReturn(const ServiceDetailState.success(choice: chosen));
    final result = await pump(tester);

    await tester.tap(find.text('Adicionar · ${_reais(260)}'));
    await tester.pumpAndSettle();

    expect(result(), chosen);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a service already in the booking is updated, not added', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      const ServiceDetailState.success(choice: medium, alreadyChosen: true),
    );
    await pump(tester);

    expect(find.text('Atualizar · ${_reais(220)}'), findsOneWidget);
  });

  testWidgets('a simple service shows only what it is, ready to add', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      const ServiceDetailState.success(choice: ServiceChoice(service: escova)),
    );
    await pump(tester, placeName: null);

    expect(find.text('Obrigatório'), findsNothing);
    expect(find.text('Adicionais'), findsNothing);
    expect(find.byType(HAlert), findsNothing);
    expect(find.text('Adicionar · ${_reais(60)}'), findsOneWidget);
  });

  testWidgets('the back button leaves without choosing', (tester) async {
    final result = await pump(tester);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();

    expect(result(), isNull);
  });

  group('opened by a link, with no screen below', () {
    Future<void> alone(WidgetTester tester, {String? slug}) =>
        tester.pumpRouted(
          BlocProvider<ServiceDetailViewModel>.value(
            value: viewModel,
            child: ServiceDetailContent(slug: slug, loadOnOpen: false),
          ),
        );

    testWidgets('back goes to the profile of the place', (tester) async {
      await alone(tester, slug: 'studio-bela-flor');

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('adding goes to the profile instead of closing the app', (
      tester,
    ) async {
      when(() => viewModel.state)
          .thenReturn(const ServiceDetailState.success(choice: medium));
      await alone(tester, slug: 'studio-bela-flor');

      await tester.tap(find.text('Adicionar · ${_reais(220)}'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(routeShown('place studio-bela-flor'), findsOneWidget);
    });

    testWidgets('without knowing the place, back goes to Descobrir', (
      tester,
    ) async {
      await alone(tester);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await tester.pumpAndSettle();

      expect(routeShown('discover'), findsOneWidget);
    });
  });

  testWidgets('while it loads, shows the blocks and the way back', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const ServiceDetailState.loading());
    final result = await pump(tester);

    expect(find.byType(HSkeleton), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();
    expect(result(), isNull);
  });

  testWidgets('a failure offers to try again', (tester) async {
    when(() => viewModel.state)
        .thenReturn(const ServiceDetailState.failure(ServerFailure()));
    await pump(tester);

    await tester.tap(find.text('Tentar de novo'));

    verify(() => viewModel.load()).called(1);
  });

  testWidgets('a service that is gone says so, with nothing to retry', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const ServiceDetailState.failure(NotFoundFailure()));
    await pump(tester);

    expect(find.text('Não encontramos este serviço'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });
}
