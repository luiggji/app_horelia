import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';

import '../../helpers/test_app.dart';

// Spec 010, T088: tapping a notice opens /e/:id/appointments/:id with the
// state of now; another salon's or a missing appointment is "não
// encontrado"; opened alone it has its ways out (rule 15).
void main() {
  Future<GoRouter> open(WidgetTester tester, String location) async {
    await getIt<SessionListenable>().start();
    useScreen(tester, wideScreen);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      gate: getIt<AccessGate>(),
      initialLocation: location,
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    return router;
  }

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  }

  Future<String> idOf(String establishmentId, String client) async {
    final agenda = (await getIt<SalonAgendaRepository>().agenda(
      establishmentId: establishmentId,
      from: const SalonDate(2026, 11, 27),
      view: AgendaView.day,
    )).valueOrNull!;
    return agenda.appointments
        .firstWhere((entry) => entry.client.name == client)
        .appointmentId;
  }

  String path(String salon, String id) => '/e/$salon/appointments/$id';

  testWidgets('a cancelled appointment opens as it is now', (tester) async {
    await setUpApp();
    final id = await idOf(DemoIds.belaFlor, 'Júlia Prado');
    await open(tester, path(DemoIds.belaFlor, id));
    expect(find.text('Detalhe do horário'), findsOneWidget);
    expect(find.text('Cancelado pela cliente'), findsWidgets);
    await end(tester);
  });

  testWidgets('a notice tapped with the agenda open opens its detail', (
    tester,
  ) async {
    await setUpApp();
    final id = await idOf(DemoIds.belaFlor, 'Beatriz Costa');
    final router = await open(tester, '/e/${DemoIds.belaFlor}/agenda');
    expect(find.text('Detalhe do horário'), findsNothing);
    // push-sw.js moves only the "#" of the open window.
    router.go(path(DemoIds.belaFlor, id));
    await tester.settle();
    expect(find.text('Detalhe do horário'), findsOneWidget);
    expect(find.text('Beatriz Costa'), findsWidgets);
    await end(tester);
  });

  testWidgets('another salon or a missing one: not found', (tester) async {
    await setUpApp();
    await open(
      tester,
      path(DemoIds.belaFlor, 'a0000000-0000-4000-8000-999999999999'),
    );
    expect(find.text('Horário não encontrado'), findsOneWidget);
    await end(tester);
  });

  testWidgets('a salon of nobody: the way back to the salons', (tester) async {
    await setUpApp();
    final router = await open(
      tester,
      path(
        '7b1e0c62-4f0a-4c39-9a51-0000000000ff',
        'a0000000-0000-4000-8000-000000000010',
      ),
    );
    expect(find.text('Não encontramos esta página'), findsOneWidget);
    await tester.tap(find.text('Escolher o salão'));
    await tester.settle();
    expect(router.state.uri.path, '/establishments');
    await end(tester);
  });
}
