import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/data/services/demo_establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockRepository extends Mock implements SummaryRepository;

// Spec 010, T085: NGW-36 for the owner (trial, plan, limit and the numbers
// of a month), the team kept out, and the trial banner (FR-031 to FR-035).
void main() {
  setUpAll(() => registerFallbackValue(const SummaryMonth(2026, 1)));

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

  final trialBanner = find.textContaining(
    'Faltam 4 dias do teste grátis (até 31/12)',
    findRichText: true,
  );

  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  }

  Future<void> useSummary(SalonSummary summary) async {
    final repository = _MockRepository();
    when(() => repository.get(any(), any()))
        .thenAnswer((_) async => Success(summary));
    await getIt.unregister<SummaryRepository>();
    getIt.registerSingleton<SummaryRepository>(repository);
  }

  testWidgets('the owner sees the trial and the numbers; no price', (
    tester,
  ) async {
    await setUpApp();
    await open(tester, '/e/${DemoIds.belaFlor}/summary');
    expect(find.text('Teste grátis'), findsOneWidget);
    expect(find.text('faltam 34 dias'), findsOneWidget);
    expect(find.text('Até 31/12. Nenhum cartão foi pedido.'), findsOneWidget);
    expect(find.text('4 profissionais ativas'), findsOneWidget);
    expect(find.text('Sem limite de profissionais.'), findsOneWidget);
    expect(find.text('Novembro de 2026'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.text('8%'), findsOneWidget);
    expect(
      find.text('2 faltas em 24 atendimentos que terminaram'),
      findsOneWidget,
    );
    expect(find.textContaining(r'R$'), findsNothing);
    expect(find.textContaining('Pagar'), findsNothing);
    // The menu of the owner has it.
    expect(find.text('Resumo'), findsWidgets);

    // No month after this one.
    final next = find.widgetWithIcon(IconButton, HoreliaIcons.forward);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.settle();
    expect(find.text('Outubro de 2026'), findsOneWidget);
    expect(find.text('ainda sem atendimentos'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Mês seguinte'));
    await tester.settle();
    expect(find.text('Novembro de 2026'), findsOneWidget);
    await end(tester);
  });

  testWidgets('the month in the address; a bad one is the current month', (
    tester,
  ) async {
    await setUpApp();
    await open(tester, '/e/${DemoIds.belaFlor}/summary?month=2026-10');
    expect(find.text('Outubro de 2026'), findsOneWidget);
    await end(tester);

    await setUpApp();
    await open(tester, '/e/${DemoIds.belaFlor}/summary?month=hoje');
    expect(find.text('Novembro de 2026'), findsOneWidget);
    await end(tester);

    await setUpApp();
    await open(tester, '/e/${DemoIds.belaFlor}/summary?month=2025-03');
    expect(find.text('Novembro de 2026'), findsOneWidget);
    await end(tester);
  });

  testWidgets("the team hears the summary is the owner's", (tester) async {
    await setUpApp();
    await open(tester, '/e/${DemoIds.primavera}/summary');
    expect(find.text('O resumo é da dona'), findsOneWidget);
    expect(find.text('Teste grátis'), findsNothing);
    await end(tester);
  });

  testWidgets('before the approval: no summary yet, the way to the steps', (
    tester,
  ) async {
    await setUpApp();
    (getIt<EstablishmentsService>() as DemoEstablishmentsService)
      ..joinAsOwner()
      ..acceptTerms();
    final router = await open(tester, '/e/${DemoIds.lirio}/summary');
    expect(
      find.text('O resumo aparece quando a Horélia aprovar o salão'),
      findsOneWidget,
    );
    expect(find.text('Teste grátis'), findsNothing);
    // The menu of a draft salon has no "Resumo".
    expect(find.text('Resumo'), findsNothing);
    await tester.tap(find.text('Ver os primeiros passos'));
    await tester.settle();
    expect(router.state.uri.path, '/e/${DemoIds.lirio}/start');
    await end(tester);
  });

  testWidgets('a plan with a limit, over it', (tester) async {
    await setUpApp();
    await useSummary(
      SalonSummary(
        plan: SummaryPlan(
          name: 'Flor',
          staffLimit: 3,
          activatedAt: DateTime.utc(2026, 11, 2, 13),
        ),
        activeStaff: 4,
        overLimit: true,
        numbers: const MonthNumbers(),
      ),
    );
    await open(tester, '/e/${DemoIds.belaFlor}/summary');
    expect(find.text('Plano Flor'), findsOneWidget);
    expect(find.text('Ativado pela Horélia em 02/11.'), findsOneWidget);
    expect(find.text('4 de 3 profissionais ativas'), findsOneWidget);
    expect(
      find.text(
        'O salão está acima do limite do plano. A Horélia vai falar com você.',
      ),
      findsOneWidget,
    );
    await end(tester);
  });

  testWidgets('the trial ending and ended', (tester) async {
    await setUpApp();
    await useSummary(
      SalonSummary(
        trial: SummaryTrial(
          daysLeft: 3,
          endsOn: DateTime.utc(2026, 11, 30),
          endingSoon: true,
        ),
        activeStaff: 1,
        numbers: const MonthNumbers(),
      ),
    );
    await open(tester, '/e/${DemoIds.belaFlor}/summary');
    expect(find.text('faltam 3 dias'), findsOneWidget);
    expect(
      find.text('Até 30/11. A Horélia vai combinar o plano com você.'),
      findsOneWidget,
    );
    expect(find.text('1 profissional ativa'), findsOneWidget);
    await end(tester);

    await setUpApp();
    await useSummary(
      SalonSummary(
        trial: SummaryTrial(
          daysLeft: 0,
          endsOn: DateTime.utc(2026, 11, 20),
          ended: true,
        ),
        activeStaff: 1,
        numbers: const MonthNumbers(),
      ),
    );
    await open(tester, '/e/${DemoIds.belaFlor}/summary');
    expect(find.textContaining('O teste acabou.'), findsOneWidget);
    await end(tester);
  });

  testWidgets('a failure offers to try again', (tester) async {
    await setUpApp();
    final repository = _MockRepository();
    var calls = 0;
    when(() => repository.get(any(), any())).thenAnswer(
      (_) async => calls++ == 0
          ? const Failure(NetworkFailure())
          : const Success(
              SalonSummary(activeStaff: 1, numbers: MonthNumbers()),
            ),
    );
    getIt
      ..unregister<SummaryRepository>()
      ..registerSingleton<SummaryRepository>(repository);
    await open(tester, '/e/${DemoIds.belaFlor}/summary');
    expect(
      find.text('Não deu para carregar o resumo. Tente de novo em instantes.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Tentar de novo'));
    await tester.settle();
    expect(find.text('1 profissional ativa'), findsOneWidget);
    await end(tester);
  });

  testWidgets('the trial banner: 7 days or less, closed for today', (
    tester,
  ) async {
    await setUpApp(now: DateTime.utc(2026, 12, 27, 15));
    final router = await open(tester, '/e/${DemoIds.belaFlor}/agenda');
    expect(trialBanner, findsOneWidget);
    await tester.tap(find.text('Ver o resumo'));
    await tester.settle();
    expect(router.state.uri.path, '/e/${DemoIds.belaFlor}/summary');
    expect(trialBanner, findsNothing);
    router.go('/e/${DemoIds.belaFlor}/agenda');
    await tester.settle();
    await tester.tap(find.text('Fechar por hoje'));
    await tester.settle();
    expect(trialBanner, findsNothing);
    await end(tester);
  });
}
