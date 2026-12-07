import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/ui/views/service_form_page.dart';
import 'package:horelia_negocios/features/services/ui/views/services_page.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../services_fixtures.dart';

class _MockRepository extends Mock implements SalonServicesRepository;

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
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

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is HTextField && widget.label == label,
);

Finder _input(String label) =>
    find.descendant(of: _field(label).first, matching: find.byType(TextField));

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(_input(label), text);
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // In the middle of the screen, away from the bars.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
  await tester.tap(finder);
  await tester.settle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text(l10n.serviceSave));
  await tester.settle();
}

void main() {
  setUpAll(() => registerFallbackValue(const ServiceDraft()));

  setUp(() => setUpApp(salonSettings: true));

  test('prices are read as typed', () {
    expect(parsePrice('80'), const Money.fromCents(8000));
    expect(parsePrice('80,5'), const Money.fromCents(8050));
    expect(parsePrice(r'R$ 1.234,56'), const Money.fromCents(123456));
    expect(parsePrice('abc'), isNull);
    expect(parsePrice(''), isNull);
    expect(priceText(const Money.fromCents(8000)), '80,00');
    expect(priceText(null), '');
    expect(parseMinutes('45'), const Duration(minutes: 45));
    expect(parseMinutes('x'), isNull);
  });

  testWidgets('a saved service opens with everything filled', (tester) async {
    await _open(tester, '$_salon/services/${DemoIds.escova}');
    expect(find.text('Escova modelada'), findsWidgets);
    expect(find.text(l10n.serviceStatusActive), findsOneWidget);
    expect(find.text('Cabelo'), findsOneWidget);
    expect(find.text('Escova'), findsOneWidget);
    expect(find.text('70,00'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text(l10n.serviceSamePriceNote), findsOneWidget);
    expect(find.text('Ana Paula'), findsOneWidget);
    expect(find.text('Bianca'), findsOneWidget);
    expect(find.text(l10n.servicePauseButton), findsOneWidget);
    expect(find.text(l10n.serviceDeleteButton), findsOneWidget);
    // Nothing changed yet: "Salvar" waits.
    expect(find.text(l10n.serviceUnsaved), findsNothing);
  });

  testWidgets('the photo of the service opens NGW-15', (tester) async {
    final router = await _open(tester, '$_salon/services/${DemoIds.escova}');
    await _tap(tester, find.text(l10n.servicePhotoOpen));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/photos');
    expect(router.state.uri.queryParameters, {
      'kind': 'service',
      'service': DemoIds.escova,
    });
  });

  testWidgets('a new service has no photo yet', (tester) async {
    await _open(tester, '$_salon/services/new');
    expect(find.text(l10n.servicePhotoOpen), findsNothing);
  });

  testWidgets('a new price passes by the preview, then saves', (tester) async {
    final router = await _open(tester, '$_salon/services/${DemoIds.escova}');
    await _type(tester, l10n.servicePrice, '80,00');
    expect(find.text(l10n.serviceUnsaved), findsOneWidget);
    await _save(tester);
    expect(find.text(l10n.servicePriceChangePreview(4)), findsOneWidget);
    await tester.tap(find.text(l10n.servicePriceSaveConfirm).last);
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services',
    );
    expect(find.byType(ServicesPage), findsOneWidget);
    expect(find.text(l10n.serviceSavedToast), findsOneWidget);
    expect(find.textContaining('80,00'), findsWidgets);
  });

  testWidgets('a new service: niche, kind, name, price, who does it', (
    tester,
  ) async {
    final router = await _open(tester, '$_salon/services/new');
    expect(find.text(l10n.serviceNewTitle), findsOneWidget);
    expect(find.text(l10n.serviceTypeChooseNiche), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.serviceNiche));
    await tester.settle();
    await tester.tap(find.text('Unhas').last);
    await tester.settle();
    await tester.tap(find.bySemanticsLabel(l10n.serviceType));
    await tester.settle();
    await tester.tap(find.text('Manicure').last);
    await tester.settle();
    await _type(tester, l10n.serviceName, 'Pé e mão');
    await _type(tester, l10n.servicePrice, '60');
    await _type(tester, l10n.serviceDuration, '70');
    await _tap(tester, find.bySemanticsLabel('Bianca'));
    await _save(tester);
    expect(find.text(l10n.serviceCreatedToast('Pé e mão')), findsOneWidget);
    // Saved: back to the list without asking "Sair sem salvar?".
    expect(find.byType(UnsavedChangesDialog), findsNothing);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services',
    );
    expect(find.byType(ServicesPage), findsOneWidget);
    final saved = await getIt<SalonServicesRepository>().load(DemoIds.belaFlor);
    final created = saved.valueOrNull!.all.firstWhere(
      (service) => service.name == 'Pé e mão',
    );
    expect(created.nicheId, DemoIds.nicheNails);
    expect(created.price, const Money.fromCents(6000));
    expect(created.duration, const Duration(minutes: 70));
    expect(created.staff.single.displayName, 'Bianca');
  });

  testWidgets('changing the niche clears the kind (rule 14)', (tester) async {
    await _open(tester, '$_salon/services/${DemoIds.escova}');
    await tester.tap(find.bySemanticsLabel(l10n.serviceNiche));
    await tester.settle();
    await tester.tap(find.text('Unhas').last);
    await tester.settle();
    expect(find.text('Escova'), findsNothing);
    expect(find.text(l10n.serviceChoose), findsOneWidget);
  });

  testWidgets('a refusal points at its field and keeps the rest', (
    tester,
  ) async {
    await _open(tester, '$_salon/services/${DemoIds.escova}');
    await _type(tester, l10n.serviceName, 'Corte feminino');
    await _type(tester, l10n.serviceDescription, 'Com finalização');
    await _save(tester);
    expect(find.text(l10n.refusalServiceNameTaken), findsOneWidget);
    expect(find.text('Corte feminino'), findsWidgets);
    expect(find.text('Com finalização'), findsOneWidget);
  });

  testWidgets('options and add-ons are added and removed', (tester) async {
    await _open(tester, '$_salon/services/${DemoIds.coloracao}');
    await tester.ensureVisible(find.text(l10n.serviceAddOption));
    await tester.tap(find.text(l10n.serviceAddOption));
    await tester.pump();
    expect(_field(l10n.serviceOptionsTitle), findsOneWidget);
    expect(find.text(l10n.serviceWithOptionsNote), findsOneWidget);
    await _type(tester, l10n.serviceOptionName, 'Curto');
    await tester.ensureVisible(find.text(l10n.serviceAddAddon));
    await tester.tap(find.text(l10n.serviceAddAddon));
    await tester.pump();
    await _type(tester, l10n.serviceAddonName, 'Tonalizante');
    await _tap(tester, find.bySemanticsLabel(l10n.serviceRemoveItem('Curto')));
    expect(_field(l10n.serviceOptionsTitle), findsNothing);
    // Discarding brings back what is saved.
    await _tap(tester, find.text(l10n.serviceDiscard));
    expect(find.text('Tonalizante'), findsNothing);
    expect(find.text(l10n.serviceUnsaved), findsNothing);
  });

  testWidgets('every field of the form', (tester) async {
    await _open(tester, '$_salon/services/${DemoIds.corte}');
    await _tap(tester, find.text(l10n.priceModeFrom));
    await _type(tester, l10n.serviceDescription, 'Corte com lavagem');
    await _type(tester, l10n.servicePreparation, 'Venha de cabelo limpo');
    await _type(tester, l10n.serviceBuffer, '10');
    await _type(tester, l10n.serviceCycle, '40');
    await _tap(tester, find.text(l10n.priceModeOnEvaluation));
    expect(_field(l10n.servicePrice), findsNothing);
    await _save(tester);
    expect(find.text(l10n.serviceSavedToast), findsOneWidget);
  });

  testWidgets('leaving with changes asks first', (tester) async {
    final router = await _open(tester, '$_salon/services/${DemoIds.escova}');
    await _type(tester, l10n.serviceName, 'Escova nova');
    await tester.tap(find.bySemanticsLabel(l10n.serviceBackSemantic));
    await tester.settle();
    expect(find.text(l10n.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(l10n.unsavedChangesStay));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services/${DemoIds.escova}',
    );
    await tester.tap(find.text(l10n.salonPartTeam));
    await tester.settle();
    await tester.tap(find.text(l10n.unsavedChangesLeave));
    await tester.settle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '$_salon/team');
  });

  testWidgets('pausing and reactivating from the form', (tester) async {
    await _open(tester, '$_salon/services/${DemoIds.corte}');
    await tester.ensureVisible(find.text(l10n.servicePauseButton));
    await tester.tap(find.text(l10n.servicePauseButton));
    await tester.settle();
    expect(find.text(l10n.servicesPaused), findsOneWidget);
    expect(find.text(l10n.servicePausedHint), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.serviceReactivateButton));
    await tester.tap(find.text(l10n.serviceReactivateButton));
    await tester.settle();
    expect(
      find.text(l10n.serviceReactivatedToast('Corte feminino')),
      findsOneWidget,
    );
    expect(find.text(l10n.serviceStatusActive), findsOneWidget);
  });

  testWidgets('deleting from the form goes back to the list', (tester) async {
    final router = await _open(tester, '$_salon/services/${DemoIds.corte}');
    await tester.ensureVisible(find.text(l10n.serviceDeleteButton));
    await tester.tap(find.text(l10n.serviceDeleteButton));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services',
    );
    expect(find.text('Corte feminino'), findsNothing);
  });

  testWidgets('taken down: the reason, never "Reativar" nor "Pausar"', (
    tester,
  ) async {
    await _open(tester, '$_salon/services/${DemoIds.alongamento}');
    expect(find.text(l10n.servicesTakenDown), findsOneWidget);
    expect(find.text(l10n.servicePauseButton), findsNothing);
    expect(find.text(l10n.serviceReactivateButton), findsNothing);
    expect(find.text(l10n.serviceDeleteButton), findsOneWidget);
  });

  testWidgets('a service that does not exist, opened by a link', (
    tester,
  ) async {
    final router = await _open(tester, '$_salon/services/${DemoIds.anaPaula}');
    expect(find.text(l10n.serviceNotFoundTitle), findsOneWidget);
    await tester.tap(find.text(l10n.serviceBackToList));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$_salon/services',
    );
  });

  testWidgets('only to consult: fields locked, no bar, no status', (
    tester,
  ) async {
    await _open(tester, '/e/${DemoIds.dalia}/services/${DemoIds.manicure}');
    expect(find.text(l10n.readOnlyBadge), findsOneWidget);
    expect(find.text(l10n.serviceSave), findsNothing);
    expect(find.text(l10n.servicePauseButton), findsNothing);
    expect(find.text(l10n.servicesReadOnlyHint), findsOneWidget);
  });

  testWidgets('a new service without can_edit goes back with the reason', (
    tester,
  ) async {
    final router = await _open(tester, '/e/${DemoIds.dalia}/services/new');
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/e/${DemoIds.dalia}/services',
    );
    expect(find.text(l10n.serviceOnlyOwner), findsOneWidget);
  });

  testWidgets('saving locks the form; offline keeps what she typed', (
    tester,
  ) async {
    final repository = _MockRepository();
    getIt
      ..unregister<SalonServicesRepository>()
      ..registerSingleton<SalonServicesRepository>(repository);
    final services = salon(
      categories: [
        ServiceCategory(
          niche: hair,
          services: [service(DemoIds.escova, name: 'Escova')],
        ),
      ],
    );
    when(() => repository.loadService(DemoIds.belaFlor, DemoIds.escova))
        .thenAnswer((_) async => Success(services));
    when(repository.niches).thenAnswer((_) async => const Success([hair]));
    when(() => repository.team(DemoIds.belaFlor))
        .thenAnswer((_) async => const Success([ana]));
    when(() => repository.serviceTypes('n1')).thenAnswer(
      (_) async => const Success([ServiceType(id: 't1', name: 'Escova')]),
    );
    final saving = Completer<Result<String>>();
    var calls = 0;
    when(() => repository.save(any(), any())).thenAnswer((_) {
      calls++;
      return saving.future;
    });
    await _open(tester, '$_salon/services/${DemoIds.escova}');
    await _type(tester, l10n.serviceName, 'Escova nova');
    await tester.tap(find.text(l10n.serviceSave));
    await tester.pump();
    await tester.tap(find.text(l10n.serviceSave), warnIfMissed: false);
    await tester.pump();
    expect(calls, 1);
    expect(
      tester.widget<HTextField>(_field(l10n.serviceName)).enabled,
      isFalse,
    );
    saving.complete(const Failure(NetworkFailure()));
    await tester.settle();
    expect(find.text(l10n.errorOfflineMessage), findsOneWidget);
    expect(find.text('Escova nova'), findsOneWidget);
    expect(tester.widget<HTextField>(_field(l10n.serviceName)).enabled, isTrue);
  });

  testWidgets('phone and font 2.0', (tester) async {
    await _open(
      tester,
      '$_salon/services/${DemoIds.escova}',
      size: phoneScreen,
      textScale: 2,
    );
    expect(find.text(l10n.serviceSave), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('offline when opening, then retry', (tester) async {
    final repository = _MockRepository();
    getIt
      ..unregister<SalonServicesRepository>()
      ..registerSingleton<SalonServicesRepository>(repository);
    when(() => repository.loadService(any(), any()))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    when(repository.niches).thenAnswer((_) async => const Success([]));
    when(() => repository.team(any()))
        .thenAnswer((_) async => const Success([]));
    await _open(tester, '$_salon/services/${DemoIds.escova}');
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    when(() => repository.loadService(any(), any()))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
  });
}
