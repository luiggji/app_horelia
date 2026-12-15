import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/contact_horelia.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/code_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/human_check_view_model.dart';
import 'package:horelia_negocios/features/access/ui/view_models/shared_device_notice.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/sign_in_view_model.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';

class _MockSession extends Mock implements SessionRepository;

class _MockEstablishments extends Mock implements EstablishmentsRepository;

final EmailAddress _email = EmailAddress.parse('marina@bela.com').valueOrNull!;

// Spec 010, T070: the entry check, the salon computer, the invitation
// notice and the beta with the contact of Horélia (NGW-01).
void main() {
  setUpAll(() => registerFallbackValue(_email));

  group('HumanCheckViewModel', () {
    blocTest<HumanCheckViewModel, HumanCheckState>(
      'off without the key: nothing changes it',
      build: () => HumanCheckViewModel(enabled: false),
      act: (vm) => vm
        ..passed('t')
        ..needsChallenge()
        ..failed()
        ..again(),
      expect: () => <HumanCheckState>[],
    );

    blocTest<HumanCheckViewModel, HumanCheckState>(
      'checks, asks the challenge, passes, and runs again after a use',
      build: () => HumanCheckViewModel(enabled: true),
      act: (vm) => vm
        ..needsChallenge()
        ..passed('')
        ..passed('token-1')
        ..used()
        ..failed()
        ..again(),
      expect: () => const [
        HumanCheckState(HumanCheckStep.challenge),
        HumanCheckState(HumanCheckStep.ready, token: 'token-1'),
        HumanCheckState(HumanCheckStep.checking, round: 1),
        HumanCheckState(HumanCheckStep.failed, round: 1),
        HumanCheckState(HumanCheckStep.checking, round: 2),
      ],
      verify: (vm) {
        expect(vm.state.toString(), 'HumanCheckState(checking, 2)');
        expect(vm.state.hashCode, isNonZero);
      },
    );
  });

  group('SignInViewModel', () {
    late MockAuthRepository auth;
    late _MockSession session;

    setUp(() {
      auth = MockAuthRepository();
      session = _MockSession();
      when(() => session.useSharedDevice(shared: any(named: 'shared')))
          .thenAnswer((_) async {});
    });

    blocTest<SignInViewModel, SignInState>(
      'sends the token of the check and keeps the session in the tab',
      build: () {
        when(() => auth.requestEmailCode(any(), captchaToken: 'tok'))
            .thenAnswer((_) async => const Success(null));
        return SignInViewModel(auth, session: session);
      },
      act: (vm) =>
          vm.submit('marina@bela.com', captchaToken: 'tok', sharedDevice: true),
      expect: () => [const SignInState.sending(), SignInState.sent(_email)],
      verify: (_) {
        verify(() => session.useSharedDevice(shared: true)).called(1);
        verify(() => auth.requestEmailCode(_email, captchaToken: 'tok'))
            .called(1);
      },
    );

    blocTest<SignInViewModel, SignInState>(
      'without the check, asks as before',
      build: () {
        when(() => auth.requestEmailCode(any()))
            .thenAnswer((_) async => const Success(null));
        return SignInViewModel(auth, session: session);
      },
      act: (vm) => vm.submit('marina@bela.com'),
      expect: () => [const SignInState.sending(), SignInState.sent(_email)],
      verify: (_) =>
          verify(() => session.useSharedDevice(shared: false)).called(1),
    );
  });

  group('CodeViewModel', () {
    blocTest<CodeViewModel, CodeState>(
      'a right code marks the salon computer before moving on',
      build: () {
        final auth = MockAuthRepository();
        when(() => auth.verifyEmailCode(any(), '123456'))
            .thenAnswer((_) async => const Success(SignInOutcome.signedIn));
        return CodeViewModel(
          auth,
          email: _email,
          afterSignIn: () async => marks++,
        );
      },
      act: (vm) => vm.verify('123456'),
      skip: 1,
      expect: () => [const CodeState.success(secondsToResend: 60)],
      verify: (_) => expect(marks, 1),
    );

    group('the salon computer (FR-028)', () {
      late MockAuthRepository auth;
      late _MockSession session;
      late _MockEstablishments salons;
      late SharedDeviceNotice notice;

      setUp(() {
        auth = MockAuthRepository();
        session = _MockSession();
        salons = _MockEstablishments();
        notice = SharedDeviceNotice();
        when(() => auth.verifyEmailCode(any(), '123456'))
            .thenAnswer((_) async => const Success(SignInOutcome.signedIn));
        when(() => auth.signOut()).thenAnswer((_) async => const Success(null));
        when(() => session.sharedDevice).thenReturn(true);
      });

      CodeViewModel build() => CodeViewModel(
        auth,
        email: _email,
        session: session,
        salons: salons,
        deviceNotice: notice,
      );

      void answers(List<Result<DateTime>> results) =>
          when(salons.markSharedDevice)
              .thenAnswer((_) async => results.removeAt(0));

      blocTest<CodeViewModel, CodeState>(
        'marked at once: she goes on',
        build: () {
          answers([Success(DateTime.utc(2026))]);
          return build();
        },
        act: (vm) => vm.verify('123456'),
        expect: () => const [
          CodeState.loading(secondsToResend: 60),
          CodeState.success(secondsToResend: 60),
        ],
        verify: (_) {
          verify(salons.markSharedDevice).called(1);
          verifyNever(() => auth.signOut());
          expect(notice.take(), isFalse);
        },
      );

      blocTest<CodeViewModel, CodeState>(
        'the first try fails, the second marks it: she goes on',
        build: () {
          answers([
            const Failure(NetworkFailure()),
            Success(DateTime.utc(2026)),
          ]);
          return build();
        },
        act: (vm) => vm.verify('123456'),
        expect: () => const [
          CodeState.loading(secondsToResend: 60),
          CodeState.success(secondsToResend: 60),
        ],
        verify: (_) {
          verify(salons.markSharedDevice).called(2);
          verifyNever(() => auth.signOut());
          expect(notice.take(), isFalse);
        },
      );

      blocTest<CodeViewModel, CodeState>(
        'both tries fail: signed out, and the sign-in will say why',
        build: () {
          answers([
            const Failure(NetworkFailure()),
            const Failure(NetworkFailure()),
          ]);
          return build();
        },
        act: (vm) => vm.verify('123456'),
        expect: () => const [
          CodeState.loading(secondsToResend: 60),
          CodeState.failure(failure: NetworkFailure(), secondsToResend: 60),
        ],
        verify: (_) {
          verify(salons.markSharedDevice).called(2);
          verify(() => auth.signOut()).called(1);
          expect(notice.take(), isTrue);
          expect(notice.take(), isFalse);
        },
      );

      blocTest<CodeViewModel, CodeState>(
        'not the salon computer: nothing is marked',
        build: () {
          when(() => session.sharedDevice).thenReturn(false);
          return build();
        },
        act: (vm) => vm.verify('123456'),
        expect: () => const [
          CodeState.loading(secondsToResend: 60),
          CodeState.success(secondsToResend: 60),
        ],
        verify: (_) => verifyNever(salons.markSharedDevice),
      );

      blocTest<CodeViewModel, CodeState>(
        'a second code while it marks does nothing (rule 13)',
        build: () {
          answers([
            const Failure(NetworkFailure()),
            Success(DateTime.utc(2026)),
          ]);
          return build();
        },
        act: (vm) async {
          final first = vm.verify('123456');
          await vm.verify('123456');
          await first;
        },
        expect: () => const [
          CodeState.loading(secondsToResend: 60),
          CodeState.success(secondsToResend: 60),
        ],
        verify: (_) {
          verify(() => auth.verifyEmailCode(any(), '123456')).called(1);
          verify(salons.markSharedDevice).called(2);
        },
      );
    });

    test('the panel wires the salon computer into the code step', () async {
      await setUpApp();
      final vm = getIt<CodeViewModel>(param1: _email);
      expect(vm.afterSignIn, isNotNull);
      expect(getIt<SharedDeviceNotice>(), same(getIt<SharedDeviceNotice>()));
      await vm.close();
    });
  });

  group('NGW-01', () {
    setUp(setUpApp);

    Future<void> pump(
      WidgetTester tester, {
      String? from,
      HumanCheckStep? step,
      NegociosConfig config = const NegociosConfig(),
    }) async {
      getIt
        ..unregister<NegociosConfig>()
        ..registerSingleton<NegociosConfig>(config);
      useScreen(tester, wideScreen);
      await tester.pumpApp(SignInView(from: from));
      await tester.pump();
      if (step != null) {
        final check = tester
            .element(find.byType(SharedDeviceToggle))
            .read<HumanCheckViewModel>();
        switch (step) {
          case HumanCheckStep.ready:
            check.passed('tok');
          case HumanCheckStep.challenge:
            check.needsChallenge();
          case HumanCheckStep.failed:
            check.failed();
          case HumanCheckStep.checking || HumanCheckStep.off:
            break;
        }
        await tester.pump();
      }
    }

    testWidgets('the salon computer not marked: told once (FR-028)', (
      tester,
    ) async {
      getIt<SharedDeviceNotice>().markFailed();
      await pump(tester);
      expect(find.text(l10n.signInSharedDeviceFailed), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pump(tester);
      expect(find.text(l10n.signInSharedDeviceFailed), findsNothing);
    });

    testWidgets('coming from an invitation says she comes back to it', (
      tester,
    ) async {
      await pump(tester, from: '/invite/i1');
      expect(find.text(l10n.signInFromInvite), findsOneWidget);
      expect(find.text(l10n.signInBeta), findsOneWidget);
      expect(find.byType(ContactHorelia), findsOneWidget);
      expect(find.text(l10n.contactHoreliaWhatsapp), findsNothing);
    });

    testWidgets('the salon computer is a box with its explanation', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text(l10n.signInFromInvite), findsNothing);
      expect(find.text(l10n.signInSharedDeviceHint), findsOneWidget);
      await tester.tap(find.text(l10n.signInSharedDevice));
      await tester.pump();
      expect(
        tester
            .widget<SharedDeviceToggle>(find.byType(SharedDeviceToggle))
            .value,
        isTrue,
      );
    });

    testWidgets('with the check on, the button waits for it', (tester) async {
      await pump(tester, config: const NegociosConfig(turnstileSiteKey: 'k'));
      expect(find.text(l10n.humanCheckRunning), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'marina@bela.com');
      await tester.tap(find.text(l10n.signInSubmit));
      await tester.pump();
      expect(find.text(l10n.signInSubmit), findsOneWidget);
    });

    testWidgets('checked, the code goes with the token', (tester) async {
      await pump(
        tester,
        config: const NegociosConfig(turnstileSiteKey: 'k'),
        step: HumanCheckStep.ready,
      );
      expect(find.text(l10n.humanCheckDone), findsOneWidget);
    });

    testWidgets('the challenge takes the place of the button', (tester) async {
      await pump(
        tester,
        config: const NegociosConfig(turnstileSiteKey: 'k'),
        step: HumanCheckStep.challenge,
      );
      expect(find.text(l10n.humanCheckChallenge), findsOneWidget);
      expect(find.text(l10n.signInSubmit), findsNothing);
    });

    testWidgets('a check that failed asks to try again', (tester) async {
      await pump(
        tester,
        config: const NegociosConfig(turnstileSiteKey: 'k'),
        step: HumanCheckStep.failed,
      );
      expect(
        find.textContaining(l10n.humanCheckFailedLead, findRichText: true),
        findsWidgets,
      );
      await tester.tap(find.text(l10n.bannerRetry));
      await tester.pump();
      expect(find.text(l10n.humanCheckRunning), findsOneWidget);
    });

    testWidgets('the contact of Horélia opens WhatsApp and the e-mail', (
      tester,
    ) async {
      final opened = <Uri>[];
      await tester.pumpApp(
        ContactHorelia(
          config: const NegociosConfig(
            contactWhatsapp: '5543999990000',
            contactEmail: 'oi@horelia.com.br',
          ),
          open: (uri) async => opened.add(uri),
        ),
      );
      await tester.tap(find.text(l10n.contactHoreliaWhatsapp));
      await tester.tap(find.text(l10n.contactHoreliaEmail));
      expect(opened.map((uri) => uri.scheme), ['https', 'mailto']);
    });

    testWidgets('a large text keeps the screen whole', (tester) async {
      getIt
        ..unregister<NegociosConfig>()
        ..registerSingleton<NegociosConfig>(
          const NegociosConfig(turnstileSiteKey: 'k'),
        );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const SignInView(from: '/join'), textScale: 2);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}

int marks = 0;
