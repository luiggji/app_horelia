import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

/// The list of her salons as the demonstration has it, with [salon] in
/// [role] and [status] instead.
Future<void> _salonAs(
  String salon, {
  MembershipRole? role,
  EstablishmentStatus? status,
}) async {
  final real = getIt<EstablishmentsRepository>();
  final changed = _MockEstablishments();
  when(changed.list).thenAnswer((_) async {
    final result = await real.list();
    final mine = result.valueOrNull;
    if (mine == null) return result;
    return Success(
      MyEstablishments(
        invitations: mine.invitations,
        establishments: [
          for (final item in mine.establishments)
            if (item.id == salon)
              MyEstablishment(
                id: item.id,
                name: item.name,
                status: status ?? item.status,
                role: role ?? item.role,
                staffMemberId: item.staffMemberId,
                accentColor: item.accentColor,
              )
            else
              item,
        ],
      ),
    );
  });
  when(() => changed.getAccess(any())).thenAnswer(
    (invocation) =>
        real.getAccess(invocation.positionalArguments.single as String),
  );
  await getIt.unregister<EstablishmentsRepository>();
  getIt.registerSingleton<EstablishmentsRepository>(changed);
}

Future<GoRouter> _open(WidgetTester tester, String location) async {
  useScreen(tester, wideScreen);
  await getIt<SessionListenable>().start();
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router);
  await tester.settle();
  return router;
}

Finder _input(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is HTextField && w.label == label).first,
  matching: find.byType(TextField),
);

String _path(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

/// The parts of the group "Salão" and what each would let her change.
final Map<String, List<String>> _partActions = {
  'services': [l10n.servicesCreate],
  'team': [l10n.teamAdd, l10n.teamAddMe],
  'hours': [l10n.hoursSave],
  'rules': [l10n.rulesSave],
  'identity': [l10n.identitySave],
};

/// Spec 009, T081 (US-096): the roles and the situations of a salon across
/// the screens of the group "Salão". The screens never decide: what they
/// hide comes from `can_edit` and `can_manage_time_off` of their own read,
/// and the situation from the list of her salons.
void main() {
  setUpAll(() => registerFallbackValue(const ServiceDraft()));

  setUp(() => setUpApp(salonSettings: true));

  group('the management only consults (FR-008)', () {
    // Espaço Dália read with can_edit false, as the database answers the
    // management and the support with access (US-096, scenarios 2 and 5):
    // the app tells them apart only by what the database sends.
    setUp(() => _salonAs(DemoIds.dalia, role: MembershipRole.manager));

    for (final MapEntry(key: part, value: actions) in _partActions.entries) {
      testWidgets('$part: "Só consulta", and nothing to change', (
        tester,
      ) async {
        await _open(tester, '/e/${DemoIds.dalia}/$part');
        expect(find.byType(ReadOnlyBadge), findsWidgets, reason: part);
        for (final action in actions) {
          expect(find.text(action), findsNothing, reason: '$part: $action');
        }
        expect(find.text(l10n.navToDecide), findsWidgets);
      });
    }

    testWidgets('time off: she launches it (owner choice 1)', (tester) async {
      await _open(tester, '/e/${DemoIds.dalia}/time-off');
      expect(find.text(l10n.timeOffAdd), findsWidgets);
    });

    testWidgets('a new service by its address goes back to the list', (
      tester,
    ) async {
      final router = await _open(tester, '/e/${DemoIds.dalia}/services/new');
      expect(_path(router), '/e/${DemoIds.dalia}/services');
      expect(find.text(l10n.serviceSave), findsNothing);
    });
  });

  group('a suspended salon', () {
    setUp(
      () => _salonAs(DemoIds.belaFlor, status: EstablishmentStatus.suspended),
    );

    testWidgets('she keeps editing, with the notice', (tester) async {
      await _open(tester, '/e/${DemoIds.belaFlor}/services');
      expect(
        find.textContaining(l10n.salonSuspendedBanner, findRichText: true),
        findsWidgets,
      );
      expect(find.text(l10n.servicesCreate), findsWidgets);
      expect(find.byType(ReadOnlyBadge), findsNothing);
      await _open(tester, '/e/${DemoIds.belaFlor}/rules');
      expect(find.text(l10n.rulesSave), findsWidgets);
    });
  });

  group('a closed salon only reads', () {
    for (final part in [..._partActions.keys, 'time-off']) {
      testWidgets(part, (tester) async {
        await _open(tester, '/e/${DemoIds.primavera}/$part');
        expect(
          find.textContaining(l10n.salonClosedBanner, findRichText: true),
          findsWidgets,
          reason: part,
        );
        for (final action in [...?_partActions[part], l10n.timeOffAdd]) {
          expect(find.text(action), findsNothing, reason: '$part: $action');
        }
      });
    }
  });

  group('switching salons with a form open', () {
    testWidgets('asks first; staying keeps what she typed', (tester) async {
      final router = await _open(
        tester,
        '/e/${DemoIds.belaFlor}/services/${DemoIds.escova}',
      );
      await tester.enterText(_input(l10n.serviceName), 'Escova da casa');
      await tester.pump();
      router.go('/e/${DemoIds.dalia}/services');
      await tester.settle();
      expect(find.text(l10n.unsavedChangesTitle), findsOneWidget);
      await tester.tap(find.text(l10n.unsavedChangesStay));
      await tester.settle();
      expect(
        _path(router),
        '/e/${DemoIds.belaFlor}/services/${DemoIds.escova}',
      );
      expect(find.text('Escova da casa'), findsOneWidget);
    });

    testWidgets('leaving reads everything of the other salon', (tester) async {
      final router = await _open(
        tester,
        '/e/${DemoIds.belaFlor}/services/${DemoIds.escova}',
      );
      await tester.enterText(_input(l10n.serviceName), 'Escova da casa');
      await tester.pump();
      router.go('/e/${DemoIds.dalia}/services');
      await tester.settle();
      await tester.tap(find.text(l10n.unsavedChangesLeave));
      await tester.settle();
      expect(_path(router), '/e/${DemoIds.dalia}/services');
      expect(find.text('Escova da casa'), findsNothing);
      // Dália has no "Escova modelada"; its own list is on screen, read only.
      expect(find.text('Escova modelada'), findsNothing);
      expect(find.byType(ReadOnlyBadge), findsOneWidget);
      expect(find.text('Espaço Dália'), findsWidgets);
    });
  });
}
