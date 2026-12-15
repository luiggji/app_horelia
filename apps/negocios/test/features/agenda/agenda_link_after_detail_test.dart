import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';

import '../../helpers/test_app.dart';

// Spec 008, T126 (found in E62): the agenda opened by its link right after
// the detail of a time opened by its own link kept the day it showed
// before. A link names the day it shows (rule 15).
void main() {
  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    Size size = wideScreen,
  }) async {
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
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

  Future<String> idOf(String client) async {
    final agenda = (await getIt<SalonAgendaRepository>().agenda(
      establishmentId: DemoIds.belaFlor,
      from: const SalonDate(2026, 11, 27),
      view: AgendaView.day,
    )).valueOrNull!;
    return agenda.appointments
        .firstWhere((entry) => entry.client.name == client)
        .appointmentId;
  }

  AgendaQuery? shown(WidgetTester tester) {
    final viewModel = BlocProvider.of<AgendaViewModel>(
      tester.element(find.byType(NegociosTopBar).first),
    );
    return switch (viewModel.state) {
      AgendaSuccess(:final query) || AgendaEmpty(:final query) => query,
      _ => null,
    };
  }

  const salon = '/e/${DemoIds.belaFlor}';

  for (final (name, size) in [('wide', wideScreen), ('phone', phoneScreen)]) {
    testWidgets('$name: the agenda link after a detail link shows its day', (
      tester,
    ) async {
      await setUpApp();
      final id = await idOf('Beatriz Costa');
      final router = await open(tester, '$salon/appointments/$id', size: size);
      expect(shown(tester)?.date, const SalonDate(2026, 11, 27));
      expect(find.text(l10n.detailTitle), findsOneWidget);

      router.go('$salon/agenda?date=2026-12-02');
      await tester.settle();
      expect(router.state.uri.toString(), '$salon/agenda?date=2026-12-02');
      expect(shown(tester)?.date, const SalonDate(2026, 12, 2));
      // The address no longer names the detail: it closes, on that day.
      expect(find.text(l10n.detailTitle), findsNothing);
      expect(router.state.uri.toString(), '$salon/agenda?date=2026-12-02');

      // And the day before it, as typed in the address bar.
      router.go('$salon/agenda?date=2026-12-01&view=week');
      await tester.settle();
      expect(shown(tester)?.date, const SalonDate(2026, 12, 1));
      expect(shown(tester)?.view, AgendaView.week);
      await end(tester);
    });
  }

  testWidgets('closing a detail opened by its link keeps its own day', (
    tester,
  ) async {
    await setUpApp();
    final id = await idOf('Beatriz Costa');
    final router = await open(tester, '$salon/appointments/$id');
    await tester.tap(find.bySemanticsLabel(l10n.detailClose));
    await tester.settle();
    expect(router.state.uri.toString(), '$salon/agenda?date=2026-11-27');
    expect(shown(tester)?.date, const SalonDate(2026, 11, 27));
    await end(tester);
  });
}
