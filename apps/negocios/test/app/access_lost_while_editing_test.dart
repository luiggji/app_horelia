import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/app.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

class _MockServices extends Mock implements SalonServicesRepository;

Finder _input(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is HTextField && w.label == label).first,
  matching: find.byType(TextField),
);

/// Spec 009, T081 (US-096, scenario 4): a person whose link to the salon
/// was taken away while a form was open tries to save; the database
/// refuses, and she is taken out of the salon with the notice, without the
/// question "Sair sem salvar?" in the way.
void main() {
  setUpAll(() => registerFallbackValue(const ServiceDraft()));

  setUp(() => setUpApp(salonSettings: true));

  group('a link taken away while editing (US-096, scenario 4)', () {
    testWidgets('saving is refused and she leaves the salon with the notice', (
      tester,
    ) async {
      final establishments = getIt<EstablishmentsRepository>();
      final access = _MockEstablishments();
      var lost = false;
      when(access.list).thenAnswer((_) => establishments.list());
      when(() => access.getAccess(any())).thenAnswer(
        (invocation) async => lost
            ? const Failure(NotFoundFailure())
            : await establishments.getAccess(
                invocation.positionalArguments.single as String,
              ),
      );
      final services = getIt<SalonServicesRepository>();
      final refusing = _MockServices();
      when(() => refusing.load(any())).thenAnswer(
        (i) => services.load(i.positionalArguments.single as String),
      );
      when(() => refusing.loadService(any(), any())).thenAnswer(
        (i) => services.loadService(
          i.positionalArguments.first as String,
          i.positionalArguments.last as String,
        ),
      );
      when(refusing.niches).thenAnswer((_) => services.niches());
      when(() => refusing.team(any())).thenAnswer(
        (i) => services.team(i.positionalArguments.single as String),
      );
      when(() => refusing.serviceTypes(any())).thenAnswer(
        (i) => services.serviceTypes(i.positionalArguments.single as String),
      );
      // The database takes its time to answer, as over the network.
      when(() => refusing.save(any(), any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        lost = true;
        return const Failure(PermissionFailure());
      });
      getIt
        ..unregister<EstablishmentsRepository>()
        ..registerSingleton<EstablishmentsRepository>(access)
        ..unregister<SalonServicesRepository>()
        ..registerSingleton<SalonServicesRepository>(refusing)
        ..unregister<AccessGate>()
        ..registerSingleton<AccessGate>(AccessGate(access));
      useScreen(tester, wideScreen);
      await getIt<SessionListenable>().start();
      final router = createRouter(
        session: getIt<SessionListenable>(),
        gate: getIt<AccessGate>(),
        initialLocation: '/e/${DemoIds.belaFlor}/services/${DemoIds.escova}',
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        HoreliaNegociosApp(flavor: AppFlavor.dev, router: router),
      );
      await tester.settle();
      await tester.enterText(_input(l10n.serviceName), 'Escova da casa');
      await tester.pump();
      await tester.tap(find.text(l10n.serviceSave));
      await tester.settle();
      await tester.settle();

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        EstablishmentsRoute.path,
      );
      expect(find.text(l10n.agendaAccessLost), findsOneWidget);
      expect(find.text(l10n.unsavedChangesTitle), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
