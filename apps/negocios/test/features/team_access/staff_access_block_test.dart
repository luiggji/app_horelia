import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/team_access/ui/widgets/staff_access_block.dart';

import '../../helpers/test_app.dart';

// Spec 010, T083: "Acesso ao Negócios" in the record of a professional of
// spec 009, in its situations (FR-059, FR-061, FR-062).
void main() {
  setUp(setUpApp);

  Future<GoRouter> show(
    WidgetTester tester, {
    required String salon,
    required String staff,
  }) async {
    useScreen(tester, wideScreen);
    await tester.pumpWidget(const SizedBox());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(
              child: StaffAccessBlock(
                establishmentId: salon,
                staffMemberId: staff,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/e/:id/access',
          builder: (_, _) => const Text('acesso da equipe'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router);
    await tester.settle();
    return router;
  }

  testWidgets('with access: take it away and give it back', (tester) async {
    await show(tester, salon: DemoIds.belaFlor, staff: DemoIds.carla);
    expect(find.text(l10n.staffAccessActiveMessage), findsOneWidget);
    await tester.tap(find.text(l10n.teamAccessRemove));
    await tester.settle();
    expect(find.text(l10n.staffAccessInactiveMessage), findsOneWidget);
    await tester.tap(find.text(l10n.teamAccessRestore));
    await tester.settle();
    expect(find.text(l10n.staffAccessActiveMessage), findsOneWidget);
  });

  testWidgets('without access: "Dar acesso" opens the invitation', (
    tester,
  ) async {
    await show(tester, salon: DemoIds.belaFlor, staff: DemoIds.anaPaula);
    expect(find.text(l10n.staffAccessNoneMessage), findsOneWidget);
    await tester.tap(find.text(l10n.teamAccessGiveAccess));
    await tester.settle();
    expect(find.text(l10n.inviteDialogTitleNoName), findsOneWidget);
  });

  testWidgets('invited and waiting lead to the team access', (tester) async {
    await show(tester, salon: DemoIds.belaFlor, staff: DemoIds.juliana);
    expect(find.textContaining('ju•••@email.com'), findsOneWidget);
    await tester.tap(find.text(l10n.salonAreaTeamAccess));
    await tester.settle();
    expect(find.text('acesso da equipe'), findsOneWidget);
    await show(tester, salon: DemoIds.belaFlor, staff: DemoIds.bianca);
    expect(find.text(l10n.staffAccessAwaitingMessage), findsOneWidget);
  });

  testWidgets('a new record without a line yet, and hidden for the team', (
    tester,
  ) async {
    await show(tester, salon: DemoIds.belaFlor, staff: 'novo');
    expect(find.text(l10n.staffAccessNoneMessage), findsOneWidget);
    await show(tester, salon: DemoIds.primavera, staff: DemoIds.carla);
    expect(find.text(l10n.staffAccessTitle), findsNothing);
  });
}
