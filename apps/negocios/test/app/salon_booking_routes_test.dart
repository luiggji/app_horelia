import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';

import '../helpers/test_app.dart';

// Spec 008, T058: the four routes open alone by their address, check their
// ids, and "Clientes" is in the menu for the three roles.
void main() {
  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    Size size = wideScreen,
  }) async {
    await setUpApp();
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: location,
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    return router;
  }

  const salon = '/e/${DemoIds.belaFlor}';

  test('the locations of the four routes', () {
    expect(
      const BookRoute(
        establishmentId: 'e',
        client: 'c',
        date: '2026-12-08',
        staff: 's',
      ).location,
      '/e/e/book?client=c&date=2026-12-08&staff=s',
    );
    expect(
      const ClientsRoute(establishmentId: 'e', q: 'cida').location,
      '/e/e/clients?q=cida',
    );
    expect(
      const ClientRoute(establishmentId: 'e', clientId: 'c').location,
      '/e/e/clients/c',
    );
    expect(
      const RescheduleRoute(establishmentId: 'e', appointmentId: 'a').location,
      '/e/e/appointments/a/reschedule',
    );
  });

  for (final path in [
    'book',
    'book?date=2026-12-08',
    'book?date=not-a-date',
    'book?client=${DemoIds.anaPaula}&staff=${DemoIds.carla}',
    'clients',
    'clients?q=cida',
    'clients/${DemoIds.anaPaula}',
  ]) {
    testWidgets('$path opens alone, without the switch of spec 009', (
      tester,
    ) async {
      await open(tester, '$salon/$path');
      expect(find.byType(SalonShell), findsOneWidget);
      expect(find.text(l10n.notFoundTitle), findsNothing);
    });
  }

  testWidgets('reschedule opens the agenda with its panel', (tester) async {
    await open(tester, '$salon/appointments/${DemoIds.anaPaula}/reschedule');
    expect(find.byType(AgendaPage), findsOneWidget);
    expect(find.text(l10n.rescheduleTitle), findsOneWidget);
    expect(find.text(l10n.notFoundTitle), findsNothing);
  });

  for (final location in [
    '/e/not-an-id/clients',
    '$salon/clients/not-an-id',
    '$salon/book?client=x',
    '$salon/book?staff=x',
    '$salon/appointments/x/reschedule',
  ]) {
    testWidgets('$location shows "não encontrada" with a way out', (
      tester,
    ) async {
      await open(tester, location);
      expect(find.text(l10n.notFoundTitle), findsOneWidget);
      await tester.tap(find.text(l10n.notFoundAction));
      await tester.settle();
      expect(find.byType(EstablishmentsView), findsOneWidget);
    });
  }

  test('"Clientes" is in the menu for the three roles, after "Agenda"', () {
    for (final role in [...MembershipRole.values, null]) {
      final sections = visibleSections(role);
      expect(sections.indexOf(NegociosSection.clients), 1);
    }
  });

  testWidgets('the agenda opens "Clientes" from its menu', (tester) async {
    final router = await open(tester, '$salon/agenda');
    await tester.tap(find.text(l10n.navClients));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '$salon/clients',
    );
    expect(find.byType(SalonMenu), findsNothing);
  });

  testWidgets('on a phone "Clientes" is a tab', (tester) async {
    await open(tester, '$salon/clients', size: phoneScreen);
    expect(find.text(l10n.navClients), findsWidgets);
  });
}
