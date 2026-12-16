import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/session/ended_session_notice.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/security/data/services/demo_second_step.dart';
import 'package:horelia_negocios/features/security/domain/entities/second_step.dart';
import 'package:horelia_negocios/features/security/domain/repositories/second_factor_repository.dart';
import 'package:horelia_negocios/features/security/ui/view_models/enroll_view_model.dart';
import 'package:horelia_negocios/features/security/ui/view_models/second_step_state.dart';
import 'package:horelia_negocios/features/security/ui/view_models/verify_view_model.dart';
import 'package:horelia_negocios/features/security/ui/views/second_step_pages.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SecondFactorRepository;

class _MockEstablishments extends Mock implements EstablishmentsRepository;

const MfaEnrollment _enrollment = MfaEnrollment(
  factorId: 'f1',
  qrCode: 'data:image/svg+xml;utf8,<svg/>',
  secret: 'JBSWY3DPEHPK3PXP',
  uri: 'otpauth://totp/x',
);

const RecoveryCodes _codes = RecoveryCodes(DemoSecondStepService.codes);

final DateTime _until = DateTime.utc(2026, 12, 7, 13, 47);

ConflictFailure _locked() => ConflictFailure(
  code: ConflictCodes.secondStepLocked,
  detail: _until.toIso8601String(),
);

const ConflictFailure _wrong = ConflictFailure(
  code: ConflictCodes.secondStepInvalid,
);

// Spec 010, T075: NGW-31, creating and asking for the second step.
void main() {
  setUpAll(() => registerFallbackValue(_enrollment));

  group('EnrollViewModel', () {
    late _MockRepository repository;
    setUp(() => repository = _MockRepository());

    blocTest<EnrollViewModel, EnrollState>(
      'a wrong code, a lock, no connection, then the codes',
      build: () {
        final answers = <Result<void>>[
          const Failure(_wrong),
          Failure(_locked()),
          const Failure(NetworkFailure()),
          const Success(null),
        ];
        when(repository.enroll)
            .thenAnswer((_) async => const Success(_enrollment));
        when(() => repository.confirm(any(), any()))
            .thenAnswer((_) async => answers.removeAt(0));
        when(repository.createRecoveryCodes)
            .thenAnswer((_) async => const Success(_codes));
        return EnrollViewModel(repository);
      },
      act: (vm) async {
        await vm.start();
        await vm.confirm('12');
        await vm.confirm('000000');
        vm.edit();
        await vm.confirm('000000');
        await vm.confirm('000000');
        await vm.confirm('123456');
      },
      expect: () => [
        const EnrollState.loading(),
        const EnrollState.scanning(_enrollment),
        const EnrollState.confirming(_enrollment),
        const EnrollState.scanning(_enrollment, wrongCode: true),
        const EnrollState.scanning(_enrollment),
        const EnrollState.confirming(_enrollment),
        EnrollState.scanning(_enrollment, lockedUntil: _until),
        const EnrollState.confirming(_enrollment),
        const EnrollState.scanning(_enrollment, failure: NetworkFailure()),
        const EnrollState.confirming(_enrollment),
        const EnrollState.codes(_codes),
      ],
    );

    blocTest<EnrollViewModel, EnrollState>(
      'a start that fails, and codes that fail then come',
      build: () {
        var starts = 0;
        when(repository.enroll).thenAnswer(
          (_) async => starts++ == 0
              ? const Failure(NetworkFailure())
              : const Success(_enrollment),
        );
        when(() => repository.confirm(any(), any()))
            .thenAnswer((_) async => const Success(null));
        var codes = 0;
        when(repository.createRecoveryCodes).thenAnswer(
          (_) async => codes++ == 0
              ? const Failure(ServerFailure())
              : const Success(_codes),
        );
        return EnrollViewModel(repository);
      },
      act: (vm) async {
        await vm.start();
        await vm.retryCodes();
        await vm.start();
        await vm.confirm('123456');
        await vm.retryCodes();
      },
      expect: () => [
        const EnrollState.loading(),
        const EnrollState.failure(NetworkFailure()),
        const EnrollState.loading(),
        const EnrollState.scanning(_enrollment),
        const EnrollState.confirming(_enrollment),
        const EnrollState.codesFailed(ServerFailure()),
        const EnrollState.codes(_codes),
      ],
    );
  });

  group('VerifyViewModel', () {
    late _MockRepository repository;
    setUp(() => repository = _MockRepository());

    blocTest<VerifyViewModel, VerifyState>(
      'a wrong code clears only the code; five lock with the time',
      build: () {
        final answers = <Result<void>>[
          const Failure(_wrong),
          Failure(_locked()),
        ];
        when(() => repository.verify(any()))
            .thenAnswer((_) async => answers.removeAt(0));
        return VerifyViewModel(repository);
      },
      act: (vm) async {
        await vm.verify('1');
        await vm.verify('000000');
        vm.edit();
        await vm.verify('000000');
        vm.unlock();
      },
      expect: () => [
        const VerifyState.checking(VerifyMode.app),
        const VerifyState.ready(wrongCode: true),
        const VerifyState.ready(),
        const VerifyState.checking(VerifyMode.app),
        VerifyState.locked(_until),
        const VerifyState.ready(),
      ],
    );

    blocTest<VerifyViewModel, VerifyState>(
      'the right code lets her through',
      build: () {
        when(() => repository.verify('123456'))
            .thenAnswer((_) async => const Success(null));
        return VerifyViewModel(repository);
      },
      act: (vm) => vm.verify('123456'),
      expect: () => const [
        VerifyState.checking(VerifyMode.app),
        VerifyState.done(),
      ],
    );

    blocTest<VerifyViewModel, VerifyState>(
      'a recovery code: wrong, no connection, then spent',
      build: () {
        final answers = <Result<void>>[
          const Failure(_wrong),
          const Failure(NetworkFailure()),
          const Success(null),
        ];
        when(() => repository.recover(any()))
            .thenAnswer((_) async => answers.removeAt(0));
        return VerifyViewModel(repository);
      },
      act: (vm) async {
        vm.useMode(VerifyMode.recovery);
        await vm.recover(' ');
        await vm.recover('X');
        await vm.recover('X');
        await vm.recover('7KQ2-M9XD');
      },
      expect: () => const [
        VerifyState.ready(mode: VerifyMode.recovery),
        VerifyState.checking(VerifyMode.recovery),
        VerifyState.ready(mode: VerifyMode.recovery, wrongCode: true),
        VerifyState.checking(VerifyMode.recovery),
        VerifyState.ready(mode: VerifyMode.recovery, failure: NetworkFailure()),
        VerifyState.checking(VerifyMode.recovery),
        VerifyState.recovered(),
      ],
    );
  });

  group('after a recovery code (FR-023)', () {
    late _MockRepository repository;
    late int ended;

    setUp(() {
      repository = _MockRepository();
      ended = 0;
      when(() => repository.recover(any()))
          .thenAnswer((_) async => const Success(null));
    });

    VerifyViewModel build() =>
        VerifyViewModel(repository, endSession: () async => ended++);

    test('she enters again only once the code was used, once', () async {
      final vm = build();
      await vm.signInAgain();
      expect(ended, 0);
      await vm.recover('7KQ2-M9XD');
      await Future.wait([vm.signInAgain(), vm.signInAgain()]);
      expect(ended, 1);
      await vm.close();
    });
  });

  group('NGW-31 on the demonstration', () {
    late MemoryBrowser browser;

    setUp(() async {
      await setUpApp();
      browser = MemoryBrowser();
      await getIt.unregister<Browser>();
      getIt.registerSingleton<Browser>(browser);
    });

    Future<GoRouter> pump(WidgetTester tester, Widget page) async {
      useScreen(tester, wideScreen);
      final router = GoRouter(
        initialLocation: '/step',
        routes: [
          GoRoute(path: '/step', builder: (_, _) => page),
          GoRoute(
            path: '/e/:id/agenda',
            builder: (_, state) => Text('agenda ${state.pathParameters['id']}'),
          ),
          GoRoute(
            path: '/establishments',
            builder: (_, _) => const Text('escolha'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('create: the steps, a wrong code, then the codes to keep', (
      tester,
    ) async {
      await pump(tester, const SecondStepEnrollPage(from: '/e/s1/agenda'));
      expect(find.text(l10n.secondStepEnrollTitle), findsOneWidget);
      expect(find.text(l10n.secondStepWhy), findsOneWidget);
      expect(find.text('JBSW Y3DP EHPK 3PXP'), findsOneWidget);
      expect(find.text(l10n.secondStepRequiredNote), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, '000000');
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepWrongCode), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, '123456');
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepCodesTitle), findsOneWidget);
      expect(find.text('7KQ2-M9XD'), findsOneWidget);
      // "Abrir o salão" waits for "Guardei os códigos".
      await tester.tap(find.text(l10n.secondStepCodesDone));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepCodesTitle), findsOneWidget);
      await tester.tap(find.text(l10n.secondStepDownload));
      expect(browser.downloads.values.single, contains('7KQ2-M9XD'));
      await tester.tap(find.text(l10n.secondStepCopy));
      await tester.pump();
      await tester.tap(find.text(l10n.secondStepCodesSaved));
      await tester.pump();
      await tester.tap(find.text(l10n.secondStepCodesDone));
      await tester.pumpAndSettle();
      expect(find.text('agenda s1'), findsOneWidget);
    });

    testWidgets('create, for the professional by choice', (tester) async {
      await pump(tester, const SecondStepEnrollPage(optional: true));
      expect(find.text(l10n.secondStepWhyPro), findsOneWidget);
      expect(find.text(l10n.secondStepRequiredNote), findsNothing);
    });

    testWidgets('ask: the code of the app opens where she was going', (
      tester,
    ) async {
      final repository = _MockRepository();
      when(() => repository.verify('123456'))
          .thenAnswer((_) async => const Success(null));
      getIt
        ..unregister<SecondFactorRepository>()
        ..registerSingleton<SecondFactorRepository>(repository);
      await pump(tester, const SecondStepVerifyPage(from: '/e/s1/agenda'));
      expect(find.text(l10n.secondStepVerifyAgain), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '123456');
      await tester.pumpAndSettle();
      expect(find.text('agenda s1'), findsOneWidget);
    });

    testWidgets('ask: locked shows the time; a recovery code for the owner', (
      tester,
    ) async {
      final repository = _MockRepository();
      when(() => repository.verify(any()))
          .thenAnswer((_) async => Failure(_locked()));
      when(() => repository.recover(any()))
          .thenAnswer((_) async => const Success(null));
      getIt
        ..unregister<SecondFactorRepository>()
        ..registerSingleton<SecondFactorRepository>(repository);
      await pump(tester, const SecondStepVerifyPage());
      await tester.enterText(find.byType(EditableText), '000000');
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepLockedMessage('10:47')), findsOneWidget);
      expect(find.text(l10n.secondStepUseRecovery), findsNothing);
      await tester.tap(find.text(l10n.secondStepLostAll));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepLostMessage), findsOneWidget);
      await tester.tap(find.text(l10n.secondStepUseApp));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.secondStepUseRecovery));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepRecoveryTitle), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '7KQ2-M9XD');
      await tester.tap(find.text(l10n.secondStepRecoveryEnter));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepRecoveryUsedMessage), findsOneWidget);
      // The reset ended this session too: out, and the sign-in says why.
      await tester.tap(find.text(l10n.secondStepCreateAgain));
      await tester.tap(find.text(l10n.secondStepCreateAgain));
      await tester.pumpAndSettle();
      verify(() => getIt<AuthRepository>().signOut()).called(1);
      expect(getIt<EndedSessionNotice>().take(), isTrue);
    });

    testWidgets(
      'ask: a recovery code for the professional goes to the agenda',
      (tester) async {
        final repository = _MockRepository();
        when(() => repository.recover(any()))
            .thenAnswer((_) async => const Success(null));
        final establishments = _MockEstablishments();
        when(() => establishments.getAccess('s1')).thenAnswer(
          (_) async => const Success(
            SalonAccess(
              role: MembershipRole.professional,
              establishmentStatus: EstablishmentStatus.approved,
            ),
          ),
        );
        final gate = AccessGate(establishments);
        await gate.refresh('s1');
        getIt
          ..unregister<SecondFactorRepository>()
          ..registerSingleton<SecondFactorRepository>(repository)
          ..unregister<AccessGate>()
          ..registerSingleton<AccessGate>(gate);
        await pump(tester, const SecondStepVerifyPage(from: '/e/s1/agenda'));
        await tester.tap(find.text(l10n.secondStepUseRecovery));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), '7KQ2-M9XD');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.secondStepRecoveryUsedProMessage),
          findsOneWidget,
        );
        await tester.tap(find.text(l10n.secondStepGoToAgenda));
        await tester.pumpAndSettle();
        verify(() => getIt<AuthRepository>().signOut()).called(1);
        expect(getIt<EndedSessionNotice>().take(), isTrue);
      },
    );

    testWidgets('lost everything: the way to Horélia, and back', (
      tester,
    ) async {
      await pump(tester, const SecondStepVerifyPage());
      await tester.tap(find.text(l10n.secondStepLostAll));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepLostMessage), findsOneWidget);
      await tester.tap(find.text(l10n.secondStepUseApp));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepVerifyTitle), findsOneWidget);
    });

    testWidgets('checking locks the screen; no connection says so', (
      tester,
    ) async {
      final repository = _MockRepository();
      final answer = Completer<Result<void>>();
      when(() => repository.verify(any())).thenAnswer((_) => answer.future);
      getIt
        ..unregister<SecondFactorRepository>()
        ..registerSingleton<SecondFactorRepository>(repository);
      await pump(tester, const SecondStepVerifyPage());
      await tester.enterText(find.byType(EditableText), '123456');
      await tester.pump();
      expect(find.text(l10n.secondStepConfirming), findsOneWidget);
      answer.complete(const Failure(NetworkFailure()));
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepOfflineMessage), findsOneWidget);
    });

    testWidgets('a start without connection, and a large text', (tester) async {
      final repository = _MockRepository();
      when(repository.enroll)
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      getIt
        ..unregister<SecondFactorRepository>()
        ..registerSingleton<SecondFactorRepository>(repository);
      useScreen(tester, phoneScreen);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SecondStepEnrollPage()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router, textScale: 2);
      await tester.pumpAndSettle();
      expect(find.text(l10n.secondStepOfflineTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
