import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/ui/views/service_form_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../services_fixtures.dart';

class _MockRepository extends Mock implements SalonServicesRepository;

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = '$_salon/services',
  Size size = wideScreen,
  double textScale = 1,
}) async {
  useScreen(tester, size);
  await getIt<SessionListenable>().start();
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

Future<_MockRepository> _mock() async {
  final repository = _MockRepository();
  await getIt.unregister<SalonServicesRepository>();
  getIt.registerSingleton<SalonServicesRepository>(repository);
  return repository;
}

Future<void> _openMenu(WidgetTester tester, String name) async {
  await tester.tap(find.byTooltip(l10n.servicesActions(name)));
  await tester.settle();
}

void main() {
  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the services by category, with situations and warnings', (
    tester,
  ) async {
    await _open(tester);
    // The title and the part of the menu.
    expect(find.text(l10n.servicesTitle), findsNWidgets(2));
    expect(find.text('Cabelo'), findsOneWidget);
    expect(find.text('Unhas'), findsOneWidget);
    expect(find.text(l10n.servicesCategoryCount(5)), findsOneWidget);
    expect(find.text('Escova modelada'), findsOneWidget);
    expect(
      find.text('R\$\u00A070,00 · 50 min · Ana Paula, Carla'),
      findsOneWidget,
    );
    expect(
      find.text('a partir de R\$\u00A0180,00 · 2h · Ana Paula'),
      findsOneWidget,
    );
    expect(find.text('Sob avaliação · 3h'), findsOneWidget);
    expect(find.text(l10n.servicesNoStaffWarning), findsOneWidget);
    expect(find.text(l10n.servicesPaused), findsOneWidget);
    expect(find.text(l10n.servicesTakenDown), findsOneWidget);
    expect(
      find.textContaining(
        l10n.servicesTakenDownReason(
          'procedimento fora do que a Horélia atende',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.servicesHowClientSees), findsOneWidget);
    expect(find.text(l10n.servicesVisible(4)), findsOneWidget);
    expect(find.text(l10n.servicesCreate), findsOneWidget);
    expect(find.text(l10n.servicesReorder), findsOneWidget);
  });

  testWidgets('loading shows the skeleton', (tester) async {
    final repository = await _mock();
    final completer = Completer<Result<SalonServices>>();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) => completer.future);
    await _open(tester);
    expect(find.bySemanticsLabel(l10n.servicesLoading), findsOneWidget);
    completer.complete(Success(salon()));
    await tester.settle();
    expect(find.text('Escova'), findsOneWidget);
  });

  testWidgets('offline, then an error, then the list on retry', (tester) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await _open(tester);
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.servicesOfflineMessage), findsOneWidget);
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(salon()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text('Manicure'), findsOneWidget);
  });

  testWidgets('empty: "Criar serviço" opens the form', (tester) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(salon(categories: const [])));
    when(repository.niches).thenAnswer((_) async => const Success([]));
    when(() => repository.team(DemoIds.belaFlor))
        .thenAnswer((_) async => const Success([]));
    final router = await _open(tester);
    expect(find.text(l10n.servicesEmptyTitle), findsOneWidget);
    expect(find.text(l10n.servicesEmptyMessage), findsOneWidget);
    await tester.tap(find.text(l10n.servicesCreate));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services/new',
    );
    expect(find.byType(ServiceFormPage), findsOneWidget);
  });

  testWidgets('empty and only to consult: no button', (tester) async {
    await _open(tester, location: '/e/${DemoIds.primavera}/services');
    expect(find.text(l10n.servicesEmptyTitle), findsOneWidget);
    expect(find.text(l10n.servicesEmptyReadOnly), findsOneWidget);
    expect(find.text(l10n.servicesCreate), findsNothing);
    expect(find.text(l10n.readOnlyBadge), findsOneWidget);
  });

  testWidgets('only to consult: no actions, "Só consulta"', (tester) async {
    await _open(tester, location: '/e/${DemoIds.dalia}/services');
    expect(find.text('Manicure em gel'), findsOneWidget);
    expect(find.text(l10n.readOnlyBadge), findsOneWidget);
    expect(find.text(l10n.servicesReadOnlyHint), findsOneWidget);
    expect(find.text(l10n.servicesCreate), findsNothing);
    expect(find.text(l10n.servicesReorder), findsNothing);
    expect(
      find.byTooltip(l10n.servicesActions('Manicure em gel')),
      findsNothing,
    );
  });

  testWidgets('pausing with appointments shows them, then pauses', (
    tester,
  ) async {
    await _open(tester);
    await _openMenu(tester, 'Escova modelada');
    await tester.tap(find.text(l10n.servicesPause));
    await tester.settle();
    expect(
      find.text(l10n.servicePauseTitle('Escova modelada')),
      findsOneWidget,
    );
    expect(find.text('Fernanda Lima'), findsOneWidget);
    await tester.tap(find.text(l10n.servicePauseConfirm));
    await tester.settle();
    expect(
      find.text(l10n.servicePausedTitle('Escova modelada')),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.previewClose));
    await tester.settle();
    expect(find.text(l10n.servicesPaused), findsNWidgets(2));
  });

  testWidgets('pausing without appointments is made directly', (tester) async {
    await _open(tester);
    await _openMenu(tester, 'Corte feminino');
    await tester.tap(find.text(l10n.servicesPause));
    await tester.settle();
    expect(
      find.text(l10n.servicePausedToast('Corte feminino')),
      findsOneWidget,
    );
    expect(find.text(l10n.servicesPaused), findsNWidgets(2));
  });

  testWidgets('reactivating a paused service', (tester) async {
    await _open(tester);
    await _openMenu(tester, 'Hidratação profunda');
    await tester.tap(find.text(l10n.servicesReactivate));
    await tester.settle();
    expect(
      find.text(l10n.serviceReactivatedToast('Hidratação profunda')),
      findsOneWidget,
    );
    expect(find.text(l10n.servicesPaused), findsNothing);
  });

  testWidgets('a service taken down has no "Pausar" nor "Reativar"', (
    tester,
  ) async {
    await _open(tester);
    await _openMenu(tester, 'Alongamento em gel');
    expect(find.text(l10n.servicesPause), findsNothing);
    expect(find.text(l10n.servicesReactivate), findsNothing);
    expect(find.text(l10n.servicesEdit), findsOneWidget);
  });

  testWidgets('deleting asks, then the service leaves the list', (
    tester,
  ) async {
    await _open(tester);
    await _openMenu(tester, 'Corte feminino');
    await tester.tap(find.text(l10n.servicesDelete));
    await tester.settle();
    expect(find.text('Corte feminino'), findsNothing);
    expect(
      find.text(l10n.serviceDeletedToast('Corte feminino')),
      findsOneWidget,
    );
  });

  testWidgets('"Mover para baixo" by the menu changes the order', (
    tester,
  ) async {
    await _open(tester);
    await _openMenu(tester, 'Escova modelada');
    await tester.tap(find.text(l10n.servicesMoveDown));
    await tester.settle();
    final escova = tester.getTopLeft(find.text('Escova modelada')).dy;
    final corte = tester.getTopLeft(find.text('Corte feminino')).dy;
    expect(corte, lessThan(escova));
  });

  testWidgets('"Mudar ordem": arrows on services and categories', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text(l10n.servicesReorder));
    await tester.settle();
    expect(find.text(l10n.servicesReorderDone), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel(l10n.servicesMoveUpOf('Corte feminino')),
    );
    await tester.settle();
    expect(
      tester.getTopLeft(find.text('Corte feminino')).dy,
      lessThan(tester.getTopLeft(find.text('Escova modelada')).dy),
    );
    await tester.tap(find.bySemanticsLabel(l10n.servicesCategoryUp('Unhas')));
    await tester.settle();
    expect(
      tester.getTopLeft(find.text('Unhas')).dy,
      lessThan(tester.getTopLeft(find.text('Cabelo')).dy),
    );
    await tester.tap(find.text(l10n.servicesReorderDone));
    await tester.settle();
    expect(find.text(l10n.servicesReorder), findsOneWidget);
  });

  testWidgets('a refused order says so and reads the list again', (
    tester,
  ) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(salon()));
    when(() => repository.reorder(any(), any(), any())).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: ConflictCodes.invalidOrder)),
    );
    await _open(tester);
    await _openMenu(tester, 'Escova');
    await tester.tap(find.text(l10n.servicesMoveDown));
    await tester.settle();
    expect(find.text(l10n.refusalInvalidOrder), findsOneWidget);
  });

  testWidgets('a row opens its service', (tester) async {
    final router = await _open(tester);
    await tester.tap(find.text('Coloração'));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services/${DemoIds.coloracao}',
    );
  });

  testWidgets('phone: the list and "Criar serviço" at the bottom', (
    tester,
  ) async {
    await _open(tester, size: phoneScreen);
    expect(find.text(l10n.servicesHowClientSees), findsNothing);
    expect(find.text(l10n.servicesCreate), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('640 px and font 2.0 keep everything readable', (tester) async {
    await _open(tester, size: const Size(640, 900), textScale: 2);
    expect(find.text(l10n.servicesTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('fixtures', () => expect(salon().canEdit, isTrue));

  testWidgets('a salon out of her reach, by its link: "não encontrada"', (
    tester,
  ) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => const Failure(NotFoundFailure()));
    final router = await _open(tester);
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
    expect(find.text(l10n.notFoundMessage), findsOneWidget);
    expect(find.text(l10n.errorGenericTitle), findsNothing);
    await tester.tap(find.text(l10n.notFoundAction));
    await tester.settle();
    expect(router.state.uri.path, '/establishments');
  });
}
