import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/security/ui/views/account_security_page.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/ui/view_models/leave_salon_view_model.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

class _MockTeam extends Mock implements TeamAccessRepository;

const SalonAccess _ok = SalonAccess(
  role: MembershipRole.professional,
  establishmentStatus: EstablishmentStatus.approved,
);

// Spec 010, T084: losing access with the panel open, in two tabs, and
// "Sair deste salão" (FR-019, FR-020).
void main() {
  group('losing access with two tabs open', () {
    test('each tab that had the salon tells it lost; a salon never had '
        'does not', () async {
      final establishments = _MockEstablishments();
      Result<SalonAccess> answer = const Success(_ok);
      when(() => establishments.getAccess(any()))
          .thenAnswer((_) async => answer);
      final first = AccessGate(establishments);
      final second = AccessGate(establishments);
      final lost = <String>[];
      final subs = [
        first.lost.listen((id) => lost.add('first $id')),
        second.lost.listen((id) => lost.add('second $id')),
      ];
      final watchFirst = AccessWatch(gate: first, currentSalon: () => 's1');
      final watchSecond = AccessWatch(gate: second, currentSalon: () => 's1');
      await watchFirst.check();
      await watchSecond.check();
      answer = const Failure(PermissionFailure());
      await watchFirst.check();
      await watchSecond.check();
      await first.refresh('other');
      await Future<void>.delayed(Duration.zero);
      expect(lost, ['first s1', 'second s1']);
      for (final sub in subs) {
        await sub.cancel();
      }
      watchFirst.dispose();
      watchSecond.dispose();
      first.dispose();
      second.dispose();
    });
  });

  group('LeaveSalonViewModel', () {
    late _MockTeam team;
    setUp(() => team = _MockTeam());

    blocTest<LeaveSalonViewModel, LeaveSalonState>(
      'the only owner is refused; once left, a second tap does nothing',
      build: () {
        final answers = <Result<void>>[
          const Failure(ConflictFailure(code: 'last_owner')),
          const Success(null),
        ];
        when(() => team.leave('s1'))
            .thenAnswer((_) async => answers.removeAt(0));
        return LeaveSalonViewModel(team, establishmentId: 's1');
      },
      act: (vm) async {
        await vm.leave();
        unawaited(vm.leave());
        await vm.leave();
        await vm.leave();
      },
      expect: () => [
        (step: LeaveStep.leaving, refusal: null),
        (
          step: LeaveStep.idle,
          refusal: const ConflictFailure(code: 'last_owner'),
        ),
        (step: LeaveStep.leaving, refusal: null),
        (step: LeaveStep.left, refusal: null),
      ],
    );
  });

  group('"Sair deste salão" on NGW-39', () {
    setUp(setUpApp);

    Future<void> open(WidgetTester tester, String salon) async {
      useScreen(tester, wideScreen);
      final router = GoRouter(
        initialLocation: '/account/security',
        routes: [
          GoRoute(
            path: '/account/security',
            builder: (_, _) => AccountSecurityPage(salon: salon),
          ),
          GoRoute(
            path: '/establishments',
            builder: (_, _) => const Text('escolha'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
    }

    testWidgets('a professional leaves after confirming', (tester) async {
      await open(tester, DemoIds.dalia);
      await tester.ensureVisible(find.text(l10n.leaveSalonButton));
      await tester.tap(find.text(l10n.leaveSalonButton));
      await tester.settle();
      expect(find.text(l10n.leaveSalonConfirmMessage), findsOneWidget);
      // The same box and title as the other confirmations of NGW-39.
      final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(
        dialog.shape,
        const RoundedRectangleBorder(borderRadius: HoreliaRadii.cardLgRadius),
      );
      expect(
        tester.widget<Text>(find.text(l10n.leaveSalonConfirmTitle)).style,
        HoreliaTextStyles.titleMd.copyWith(color: HoreliaColors.light.plum),
      );
      await tester.tap(find.text(l10n.leaveSalonStay));
      await tester.settle();
      await tester.tap(find.text(l10n.leaveSalonButton));
      await tester.settle();
      await tester.tap(find.text(l10n.leaveSalonButton).last);
      await tester.settle();
      expect(find.text('escolha'), findsOneWidget);
    });

    testWidgets('the only owner sees why she cannot', (tester) async {
      await open(tester, DemoIds.belaFlor);
      await tester.ensureVisible(find.text(l10n.leaveSalonButton));
      await tester.tap(find.text(l10n.leaveSalonButton));
      await tester.settle();
      await tester.tap(find.text(l10n.leaveSalonButton).last);
      await tester.settle();
      expect(find.text(l10n.refusalLastOwner), findsOneWidget);
    });
  });
}
