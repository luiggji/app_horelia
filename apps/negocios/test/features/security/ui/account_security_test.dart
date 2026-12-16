import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/features/security/data/services/demo_second_step.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/account_security_state.dart';
import 'package:horelia_negocios/features/security/ui/view_models/account_security_view_model.dart';
import 'package:horelia_negocios/features/security/ui/views/account_security_page.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';

class _MockSecondFactor extends Mock implements SecondFactorRepository;

class _MockSession extends Mock implements SessionRepository;

final SecondStepStatus _on = SecondStepStatus(
  enabled: true,
  since: DateTime.utc(2026, 12, 2, 15),
);

const SecondStepStatus _off = SecondStepStatus(enabled: false);

const RecoveryCodes _codes = RecoveryCodes(DemoSecondStepService.codes);

// Spec 010, T076: NGW-39 and the account menu (FR-024, FR-028, FR-029).
void main() {
  late _MockSecondFactor secondFactor;
  late _MockSession session;

  setUp(() {
    secondFactor = _MockSecondFactor();
    session = _MockSession();
    when(() => session.sharedDevice).thenReturn(false);
  });

  group('AccountSecurityViewModel', () {
    blocTest<AccountSecurityViewModel, AccountSecurityState>(
      'new codes once, then seen; a second action waits',
      build: () {
        when(secondFactor.status).thenAnswer((_) async => Success(_on));
        when(secondFactor.createRecoveryCodes)
            .thenAnswer((_) async => const Success(_codes));
        return AccountSecurityViewModel(secondFactor, session);
      },
      act: (vm) async {
        await vm.load();
        unawaited(vm.createCodes());
        await vm.signOutEverywhere();
        await Future<void>.delayed(Duration.zero);
        vm.codesSeen();
      },
      expect: () => [
        const AccountSecurityState.loading(),
        AccountSecurityState.ready(status: _on, sharedDevice: false),
        AccountSecurityState.ready(
          status: _on,
          sharedDevice: false,
          action: AccountSecurityAction.creatingCodes,
        ),
        AccountSecurityState.ready(
          status: _on,
          sharedDevice: false,
          codes: _codes,
        ),
        AccountSecurityState.ready(status: _on, sharedDevice: false),
      ],
    );

    blocTest<AccountSecurityViewModel, AccountSecurityState>(
      'signing out everywhere: nothing changed, then only here',
      build: () {
        when(secondFactor.status).thenAnswer((_) async => const Success(_off));
        final answers = <Result<void>>[
          const Failure(NetworkFailure()),
          const Failure(
            ConflictFailure(code: SessionRepository.signedOutHereOnly),
          ),
        ];
        when(session.signOutEverywhere)
            .thenAnswer((_) async => answers.removeAt(0));
        return AccountSecurityViewModel(secondFactor, session);
      },
      act: (vm) async {
        await vm.load();
        await vm.signOutEverywhere();
        await vm.signOutEverywhere();
      },
      skip: 2,
      expect: () => const [
        AccountSecurityState.ready(
          status: _off,
          sharedDevice: false,
          action: AccountSecurityAction.leaving,
        ),
        AccountSecurityState.ready(
          status: _off,
          sharedDevice: false,
          failure: NetworkFailure(),
        ),
        AccountSecurityState.ready(
          status: _off,
          sharedDevice: false,
          action: AccountSecurityAction.leaving,
        ),
        AccountSecurityState.ready(
          status: _off,
          sharedDevice: false,
          signedOutHereOnly: true,
        ),
      ],
    );

    blocTest<AccountSecurityViewModel, AccountSecurityState>(
      'a read that fails, and codes that fail',
      build: () {
        var reads = 0;
        when(secondFactor.status).thenAnswer(
          (_) async =>
              reads++ == 0 ? const Failure(NetworkFailure()) : Success(_on),
        );
        when(secondFactor.createRecoveryCodes)
            .thenAnswer((_) async => const Failure(ServerFailure()));
        when(session.signOutEverywhere)
            .thenAnswer((_) async => const Success(null));
        return AccountSecurityViewModel(secondFactor, session);
      },
      act: (vm) async {
        await vm.load();
        await vm.createCodes();
        await vm.load();
        await vm.createCodes();
        await vm.signOutEverywhere();
      },
      expect: () => [
        const AccountSecurityState.loading(),
        const AccountSecurityState.failure(NetworkFailure()),
        const AccountSecurityState.loading(),
        AccountSecurityState.ready(status: _on, sharedDevice: false),
        AccountSecurityState.ready(
          status: _on,
          sharedDevice: false,
          action: AccountSecurityAction.creatingCodes,
        ),
        AccountSecurityState.ready(
          status: _on,
          sharedDevice: false,
          failure: const ServerFailure(),
        ),
        AccountSecurityState.ready(
          status: _on,
          sharedDevice: false,
          action: AccountSecurityAction.leaving,
        ),
        AccountSecurityState.ready(status: _on, sharedDevice: false),
      ],
    );
  });

  group('NGW-39', () {
    setUp(() async {
      await setUpApp();
      getIt
        ..unregister<SecondFactorRepository>()
        ..registerSingleton<SecondFactorRepository>(secondFactor)
        ..unregister<SessionRepository>()
        ..registerSingleton<SessionRepository>(session);
    });

    Future<GoRouter> pump(WidgetTester tester, {double textScale = 1}) async {
      useScreen(tester, wideScreen);
      final router = GoRouter(
        initialLocation: '/account/security',
        routes: [
          GoRoute(
            path: '/account/security',
            builder: (_, _) => const AccountSecurityPage(),
          ),
          GoRoute(
            path: '/second-step/enroll',
            builder: (_, state) => Text('criar ${state.uri.query}'),
          ),
          GoRoute(
            path: '/establishments',
            builder: (_, _) => const Text('escolha'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router, textScale: textScale);
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('with the second step: since when, and new codes', (
      tester,
    ) async {
      when(secondFactor.status).thenAnswer((_) async => Success(_on));
      when(secondFactor.createRecoveryCodes)
          .thenAnswer((_) async => const Success(_codes));
      await pump(tester);
      expect(find.text(l10n.accountSecurityTag), findsOneWidget);
      expect(
        find.textContaining(l10n.accountSecurityOnSince('2 de dezembro')),
        findsOneWidget,
      );
      expect(find.text(l10n.accountSecuritySharedOff), findsOneWidget);
      // NGW-39: the card titles in the headline, and who must have it on a
      // caption of its own under since when.
      expect(
        tester.widget<Text>(find.text(l10n.accountSecuritySecondStep)).style,
        HoreliaTextStyles.headline.copyWith(color: HoreliaColors.light.plum),
      );
      expect(
        tester.widget<Text>(find.text(l10n.accountSecurityRequired)).style,
        HoreliaTextStyles.caption.copyWith(color: HoreliaColors.light.muted),
      );
      await tester.tap(find.text(l10n.accountSecurityNewCodes));
      await tester.pumpAndSettle();
      expect(find.text(l10n.accountSecurityNewCodesTitle), findsOneWidget);
      await tester.tap(find.text(l10n.accountSecurityNewCodes).last);
      await tester.pumpAndSettle();
      expect(find.text('7KQ2-M9XD'), findsOneWidget);
      await tester.tap(find.text(l10n.secondStepCopy));
      await tester.tap(find.text(l10n.secondStepCodesSaved));
      await tester.pumpAndSettle();
      expect(find.text('7KQ2-M9XD'), findsNothing);
    });

    testWidgets('without it: optional, and "Ligar" creates it', (tester) async {
      when(secondFactor.status).thenAnswer((_) async => const Success(_off));
      when(() => session.sharedDevice).thenReturn(true);
      await pump(tester);
      expect(find.text(l10n.accountSecurityOptional), findsOneWidget);
      expect(find.text(l10n.accountSecuritySharedOn), findsOneWidget);
      await tester.tap(find.text(l10n.accountSecurityTurnOn));
      await tester.pumpAndSettle();
      expect(find.textContaining('optional=true'), findsOneWidget);
    });

    testWidgets('"Sair de todos os lugares" asks first; cancel keeps all', (
      tester,
    ) async {
      when(secondFactor.status).thenAnswer((_) async => const Success(_off));
      when(session.signOutEverywhere)
          .thenAnswer((_) async => const Failure(ServerFailure()));
      await pump(tester);
      await tester.tap(find.text(l10n.accountSecurityEverywhere));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.accountSecurityEverywhereConfirmMessage),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.accountSecurityCancel));
      await tester.pumpAndSettle();
      verifyNever(session.signOutEverywhere);
      await tester.tap(find.text(l10n.accountSecurityEverywhere));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.accountSecurityEverywhereConfirm));
      await tester.pumpAndSettle();
      expect(find.text(l10n.accountSecurityEverywhereFailed), findsOneWidget);
    });

    testWidgets('signed out only here says so', (tester) async {
      when(secondFactor.status).thenAnswer((_) async => const Success(_off));
      when(session.signOutEverywhere).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: SessionRepository.signedOutHereOnly),
        ),
      );
      await pump(tester);
      await tester.tap(find.text(l10n.accountSecurityEverywhere));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.accountSecurityEverywhereConfirm));
      await tester.pumpAndSettle();
      expect(find.text(l10n.accountSecurityEverywherePartial), findsOneWidget);
    });

    testWidgets('a read that fails, back, and a large text', (tester) async {
      when(secondFactor.status)
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      await pump(tester, textScale: 2);
      expect(find.text(l10n.accountSecurityLoadFailed), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(l10n.inviteChooseSalon));
      await tester.pumpAndSettle();
      expect(find.text('escolha'), findsOneWidget);
    });
  });

  group('the account menu', () {
    setUp(() async {
      await setUpApp();
      getIt
        ..unregister<SessionRepository>()
        ..registerSingleton<SessionRepository>(session);
      when(session.switchPerson).thenAnswer((_) async => const Success(null));
    });

    Future<void> openMenu(WidgetTester tester) async {
      useScreen(tester, wideScreen);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: NegociosTopBar()),
          ),
          GoRoute(
            path: '/account/security',
            builder: (_, _) => const Text('conta'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<void>));
      await tester.pumpAndSettle();
    }

    testWidgets('"Conta e segurança" opens NGW-39', (tester) async {
      await openMenu(tester);
      expect(find.text(l10n.accountMenuSwitchPerson), findsNothing);
      await tester.tap(find.text(l10n.accountMenuSecurity));
      await tester.pumpAndSettle();
      expect(find.text('conta'), findsOneWidget);
    });

    testWidgets('on the salon computer, "Trocar de pessoa"', (tester) async {
      when(() => session.sharedDevice).thenReturn(true);
      await openMenu(tester);
      await tester.tap(find.text(l10n.accountMenuSwitchPerson));
      await tester.pumpAndSettle();
      verify(session.switchPerson).called(1);
    });
  });
}
