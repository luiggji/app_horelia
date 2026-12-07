import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/salon/salon_shell_view_model.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

const _salon = MyEstablishment(
  id: DemoIds.belaFlor,
  name: 'Studio Bela Flor',
  status: EstablishmentStatus.approved,
  role: MembershipRole.owner,
);

Future<void> _pumpShell(
  WidgetTester tester, {
  Size size = wideScreen,
  bool? canEdit,
  int? toDecide,
  SalonPart? part = SalonPart.services,
  String establishmentId = DemoIds.belaFlor,
  double textScale = 1,
}) async {
  useScreen(tester, size);
  await tester.pumpApp(
    SalonShell(
      establishmentId: establishmentId,
      part: part,
      canEdit: canEdit,
      toDecide: toDecide,
      child: const Center(child: Text('conteúdo')),
    ),
    textScale: textScale,
  );
  await tester.settle();
}

void main() {
  group('SalonShellViewModel', () {
    late _MockEstablishments establishments;

    setUp(() => establishments = _MockEstablishments());

    blocTest<SalonShellViewModel, MyEstablishment?>(
      'finds the salon among hers',
      setUp: () => when(establishments.list).thenAnswer(
        (_) async => const Success(MyEstablishments(establishments: [_salon])),
      ),
      build: () => SalonShellViewModel(
        establishments,
        establishmentId: DemoIds.belaFlor,
      ),
      act: (viewModel) => viewModel.load(),
      expect: () => [_salon],
    );

    blocTest<SalonShellViewModel, MyEstablishment?>(
      'stays empty when the list cannot be read or the salon is not hers',
      setUp: () =>
          when(establishments.list)
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () =>
          SalonShellViewModel(establishments, establishmentId: DemoIds.dalia),
      act: (viewModel) => viewModel.load(),
      expect: () => const <MyEstablishment?>[null],
    );
  });

  group('SalonShell', () {
    setUp(() => setUpApp(salonSettings: true));

    testWidgets('wide: the salon, the menu with "Salão" and the six parts', (
      tester,
    ) async {
      await _pumpShell(tester, toDecide: 7);
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.text(l10n.navSalon), findsOneWidget);
      expect(find.text(l10n.navToDecide), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.navToDecideCount(7)), findsOneWidget);
      for (final part in SalonPart.values) {
        expect(find.text(salonPartLabel(l10n, part)), findsOneWidget);
      }
      expect(find.text('conteúdo'), findsOneWidget);
      expect(find.text(l10n.readOnlyBadge), findsNothing);
      // Approved: no notice.
      expect(find.byType(SalonSituationNotice), findsOneWidget);
      expect(find.text(l10n.salonSuspendedLead), findsNothing);
    });

    testWidgets('the current part is selected for the screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpShell(tester, part: SalonPart.team);
      expect(
        tester.getSemantics(find.bySemanticsLabel(l10n.salonPartTeam).first),
        isSemantics(isButton: true, isSelected: true),
      );
      semantics.dispose();
    });

    testWidgets('"Só consulta" when she cannot change the screen', (
      tester,
    ) async {
      await _pumpShell(tester, canEdit: false);
      expect(find.text(l10n.readOnlyBadge), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.readOnlyBadgeSemantic), findsOneWidget);
    });

    testWidgets('a professional has no "Para decidir"', (tester) async {
      await _pumpShell(tester, establishmentId: DemoIds.dalia, toDecide: 3);
      expect(find.text('Espaço Dália'), findsOneWidget);
      expect(find.text(l10n.navToDecide), findsNothing);
      expect(find.text(l10n.navSalon), findsOneWidget);
    });

    testWidgets('a closed salon says so', (tester) async {
      await _pumpShell(tester, establishmentId: DemoIds.primavera);
      expect(find.textContaining(l10n.salonClosedLead), findsOneWidget);
      // The management sees "Para decidir".
      expect(find.text(l10n.navToDecide), findsOneWidget);
    });

    testWidgets('a part of the menu goes to its address', (tester) async {
      useScreen(tester, wideScreen);
      await getIt<SessionListenable>().start();
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '/e/${DemoIds.belaFlor}/team',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      await tester.tap(find.text(l10n.salonPartRules));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.belaFlor}/rules',
      );
      await tester.tap(find.text(l10n.navToDecide));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.belaFlor}/to-decide',
      );
      await tester.tap(find.text(l10n.navSalon));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.belaFlor}/services',
      );
    });

    testWidgets('the parts are reached by the keyboard', (tester) async {
      await _pumpShell(tester);
      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused != null &&
            find
                .ancestor(
                  of: find.byWidget(focused.widget),
                  matching: find.byType(SalonMenu),
                )
                .evaluate()
                .isNotEmpty) {
          return;
        }
      }
      fail('no part of the menu took the focus');
    });

    testWidgets('phone: tabs with "Salão" and the badge on top', (
      tester,
    ) async {
      await _pumpShell(tester, size: phoneScreen, canEdit: false);
      expect(find.byType(NegociosTabs), findsOneWidget);
      expect(find.byType(SalonMenu), findsNothing);
      expect(find.text(l10n.navSalon), findsOneWidget);
      expect(find.text(l10n.readOnlyBadge), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('640 px wide (zoom of 200%) and font 2.0 still fit', (
      tester,
    ) async {
      await _pumpShell(tester, size: const Size(640, 800), textScale: 2);
      expect(find.byType(NegociosTabs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SalonSituationNotice', () {
    Future<void> pump(WidgetTester tester, EstablishmentStatus status) async {
      useScreen(tester, wideScreen);
      await tester.pumpApp(Scaffold(body: SalonSituationNotice(status)));
    }

    testWidgets('suspended: she keeps editing', (tester) async {
      await pump(tester, EstablishmentStatus.suspended);
      expect(find.textContaining(l10n.salonSuspendedLead), findsOneWidget);
      expect(find.textContaining(l10n.salonSuspendedBanner), findsOneWidget);
    });

    testWidgets('in review and in draft: nothing is public', (tester) async {
      await pump(tester, EstablishmentStatus.pendingReview);
      expect(find.textContaining(l10n.salonReviewLead), findsOneWidget);
      expect(find.textContaining(l10n.salonNotPublicBanner), findsOneWidget);
      await pump(tester, EstablishmentStatus.draft);
      expect(find.textContaining(l10n.salonDraftLead), findsOneWidget);
    });

    testWidgets('closed: only to consult', (tester) async {
      await pump(tester, EstablishmentStatus.closed);
      expect(find.textContaining(l10n.salonClosedLead), findsOneWidget);
    });

    testWidgets('approved: nothing', (tester) async {
      await pump(tester, EstablishmentStatus.approved);
      expect(find.byType(Text), findsNothing);
    });
  });

  group('SalonHubView', () {
    setUp(() => setUpApp(salonSettings: true));

    testWidgets('lists the six parts and opens one', (tester) async {
      useScreen(tester, phoneScreen);
      await getIt<SessionListenable>().start();
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '/e/${DemoIds.belaFlor}/salon',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text(l10n.salonHubIntro), findsOneWidget);
      expect(find.text(l10n.salonHubTeam), findsOneWidget);
      await tester.tap(find.text(l10n.salonHubTeam));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.belaFlor}/team',
      );
      // On a phone, "Salão" goes back to the list. With "Clientes" (spec
      // 008) the tabs scroll sideways and "Salão" may start out of view.
      await tester.ensureVisible(find.text(l10n.navSalon));
      await tester.settle();
      await tester.tap(find.text(l10n.navSalon));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.belaFlor}/salon',
      );
    });
  });
}
