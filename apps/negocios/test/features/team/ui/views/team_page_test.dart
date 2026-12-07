import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../team_fixtures.dart';

class _MockRepository extends Mock implements SalonTeamRepository;

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = '$_salon/team',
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
  await getIt.unregister<SalonTeamRepository>();
  getIt.registerSingleton<SalonTeamRepository>(repository);
  return repository;
}

Future<void> _openMenu(WidgetTester tester, String name) async {
  await tester.tap(find.byTooltip(l10n.teamActions(name)));
  await tester.settle();
}

void main() {
  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the team in its order, the plan and the deactivated ones', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text(l10n.teamTitle), findsNWidgets(2));
    expect(find.text('Ana Paula'), findsOneWidget);
    expect(find.text('Bianca'), findsOneWidget);
    expect(find.text('Carla'), findsOneWidget);
    expect(find.text('Juliana'), findsOneWidget);
    expect(find.text(l10n.staffPlanUsage(3, 3, 'Flor')), findsOneWidget);
    expect(find.text(l10n.teamPlanTitle('Flor')), findsOneWidget);
    expect(find.text(l10n.teamInactiveTitle), findsOneWidget);
    expect(find.text(l10n.teamStatusActive), findsNWidgets(3));
    expect(find.text(l10n.teamStatusInactive), findsOneWidget);
    // Carla's account no longer reaches the salon.
    expect(find.text(l10n.teamNoAccess), findsOneWidget);
    expect(find.text(l10n.teamNoAccessHint), findsOneWidget);
    expect(find.text(l10n.teamServicesCount(4)), findsOneWidget);
    expect(find.text(l10n.teamAddMeTitle), findsOneWidget);
    expect(find.text(l10n.teamHowTitle), findsOneWidget);
    expect(find.text(l10n.teamAdd), findsOneWidget);
    expect(find.text(l10n.teamReactivate), findsOneWidget);
  });

  testWidgets('loading shows the skeleton', (tester) async {
    final repository = await _mock();
    final completer = Completer<Result<SalonTeam>>();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) => completer.future);
    await _open(tester);
    expect(find.bySemanticsLabel(l10n.teamLoading), findsOneWidget);
    completer.complete(Success(team()));
    await tester.settle();
    expect(find.text('Ana Paula'), findsOneWidget);
  });

  testWidgets('offline, then an error, then the team on retry', (tester) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    await _open(tester);
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.teamOfflineMessage), findsOneWidget);
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(team()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text('Bianca'), findsOneWidget);
  });

  testWidgets('empty: "Ninguém na equipe ainda" with the two ways in', (
    tester,
  ) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(team(staff: const [])));
    await _open(tester);
    expect(find.text(l10n.teamEmptyTitle), findsOneWidget);
    expect(find.text(l10n.teamEmptyMessage), findsOneWidget);
    expect(find.text(l10n.teamAdd), findsOneWidget);
    expect(find.text(l10n.teamAddMe), findsOneWidget);
  });

  testWidgets('empty for a professional: nothing to add', (tester) async {
    final repository = await _mock();
    when(
      () => repository.load(DemoIds.belaFlor),
    ).thenAnswer((_) async => Success(team(canEdit: false, staff: const [])));
    await _open(tester);
    expect(find.text(l10n.teamEmptyReadOnly), findsOneWidget);
    expect(find.text(l10n.teamAdd), findsNothing);
  });

  testWidgets('at the limit, adding shows the plan notice, not the form', (
    tester,
  ) async {
    final router = await _open(tester);
    await tester.tap(find.text(l10n.teamAdd));
    await tester.settle();
    expect(find.text(l10n.teamLimitDismiss), findsOneWidget);
    expect(router.state.uri.path, '$_salon/team');
    await tester.tap(find.text(l10n.teamLimitDismiss));
    await tester.settle();
    expect(find.text(l10n.teamLimitDismiss), findsNothing);
    // Reactivating Juliana at the limit: the same notice.
    await tester.tap(find.text(l10n.teamReactivate));
    await tester.settle();
    expect(find.text(l10n.teamLimitDismiss), findsOneWidget);
  });

  testWidgets('with room, adding opens the form', (tester) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(team()));
    final router = await _open(tester);
    await tester.tap(find.text(l10n.teamAdd));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/team/new');
  });

  testWidgets('"4 de 3" after a smaller plan: nobody deactivated', (
    tester,
  ) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor)).thenAnswer(
      (_) async => Success(
        team(
          plan: const PlanUsage(
            code: 'flor',
            name: 'Flor',
            activeStaff: 4,
            maxActiveStaff: 3,
          ),
        ),
      ),
    );
    await _open(tester);
    expect(find.text(l10n.staffPlanUsage(4, 3, 'Flor')), findsOneWidget);
    expect(
      find.textContaining(l10n.teamOverPlanLead, findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('a professional only consults: no actions', (tester) async {
    await _open(tester, location: '/e/${DemoIds.dalia}/team');
    expect(find.text(l10n.teamReadOnlyHint), findsOneWidget);
    expect(find.text(l10n.teamAdd), findsNothing);
    expect(find.text(l10n.teamReorder), findsNothing);
    expect(find.byTooltip(l10n.teamActions('Ana Paula')), findsNothing);
    expect(find.text(l10n.teamReactivate), findsNothing);
  });

  testWidgets('deactivating passes by the sheet "O que muda"', (tester) async {
    await _open(tester);
    await _openMenu(tester, 'Bianca');
    await tester.tap(find.text(l10n.teamDeactivate).last);
    await tester.settle();
    // The demonstration preview reaches nothing: made directly.
    expect(find.text(l10n.teamDeactivatedToast('Bianca')), findsOneWidget);
    expect(find.text(l10n.teamStatusInactive), findsNWidgets(2));
  });

  testWidgets('moving up by the menu and by "Mudar ordem"', (tester) async {
    await _open(tester);
    await _openMenu(tester, 'Bianca');
    await tester.tap(find.text(l10n.teamMoveUp));
    await tester.settle();
    final bianca = tester.getTopLeft(find.text('Bianca')).dy;
    final ana = tester.getTopLeft(find.text('Ana Paula')).dy;
    expect(bianca, lessThan(ana));
    await tester.tap(find.text(l10n.teamReorder));
    await tester.settle();
    await tester.tap(find.bySemanticsLabel(l10n.teamMoveDownOf('Bianca')));
    await tester.settle();
    expect(
      tester.getTopLeft(find.text('Ana Paula')).dy,
      lessThan(tester.getTopLeft(find.text('Bianca')).dy),
    );
    await tester.tap(find.text(l10n.teamReorderDone));
    await tester.settle();
    expect(find.text(l10n.teamReorder), findsOneWidget);
  });

  testWidgets('opening a professional', (tester) async {
    final router = await _open(tester);
    await tester.tap(find.text('Carla'));
    await tester.settle();
    expect(router.state.uri.path, '$_salon/team/${DemoIds.carla}');
  });

  testWidgets('on the phone, at text size 2.0', (tester) async {
    await _open(tester, size: phoneScreen, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Ana Paula'), findsOneWidget);
    expect(find.text(l10n.teamAdd), findsOneWidget);
  });

  testWidgets('"Eu também atendo" with a full plan shows the notice', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text(l10n.teamAddMe));
    await tester.settle();
    expect(find.text(l10n.teamLimitDismiss), findsOneWidget);
  });

  testWidgets('a refusal of an action is told', (tester) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor))
        .thenAnswer((_) async => Success(team()));
    when(() => repository.reorder(DemoIds.belaFlor, any())).thenAnswer(
      (_) async => const Failure(ConflictFailure(code: 'invalid_order')),
    );
    await _open(tester);
    await _openMenu(tester, 'Bianca');
    await tester.tap(find.text(l10n.teamMoveUp));
    await tester.settle();
    expect(find.text(l10n.refusalInvalidOrder), findsOneWidget);
  });

  testWidgets('erased data is told in the list', (tester) async {
    final repository = await _mock();
    when(() => repository.load(DemoIds.belaFlor)).thenAnswer(
      (_) async => Success(
        team(
          staff: [
            StaffMember(
              id: 'st3',
              displayName: 'Juliana',
              active: false,
              dataErasedAt: DateTime.utc(2026, 1, 12, 15),
            ),
          ],
        ),
      ),
    );
    await _open(tester);
    expect(find.text(l10n.teamDataErased('12/01/2026')), findsOneWidget);
  });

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
