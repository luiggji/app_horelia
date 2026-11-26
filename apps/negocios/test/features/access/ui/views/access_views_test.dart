import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/ui/views/code_view.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/access/ui/views/sign_in_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

final EmailAddress _email = EmailAddress.parse('marina@bela.com').valueOrNull!;

void main() {
  setUpAll(() => registerFallbackValue(_email));

  group('NGW-01 e-mail', () {
    testWidgets('a wide screen shows the photo; an invalid e-mail says so', (
      tester,
    ) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(const SignInView());
      await tester.settle();
      expect(find.text(l10n.signInPhotoMessage), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'marina@');
      await tester.tap(find.text(l10n.signInSubmit));
      await tester.settle();
      expect(find.text(l10n.signInEmailInvalid), findsOneWidget);
    });

    testWidgets('on a phone only the form; sending locks the field', (
      tester,
    ) async {
      final auth = await setUpApp();
      when(() => auth.requestEmailCode(any())).thenAnswer(
        (_) => Future.delayed(
          const Duration(seconds: 1),
          () => const Failure(NetworkFailure()),
        ),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const SignInView());
      await tester.settle();
      expect(find.text(l10n.signInPhotoMessage), findsNothing);
      await tester.enterText(find.byType(TextField), 'marina@bela.com');
      await tester.tap(find.text(l10n.signInSubmit));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      await tester.pump(const Duration(seconds: 1));
      await tester.settle();
      // The failure keeps what she typed.
      expect(find.text('marina@bela.com'), findsOneWidget);
      expect(find.text(l10n.errorOfflineMessage), findsOneWidget);
    });

    testWidgets('with large text nothing overflows', (tester) async {
      await setUpApp();
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const SignInView(), textScale: 2);
      await tester.settle();
      expect(tester.takeException(), isNull);
    });
  });

  group('NGW-01 code', () {
    testWidgets('a wrong code says so', (tester) async {
      final auth = await setUpApp();
      when(() => auth.verifyEmailCode(any(), any())).thenAnswer(
        (_) async => const Failure(
          ValidationFailure(
            field: 'code',
            reason: ValidationReason.invalidFormat,
          ),
        ),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(CodeView(email: _email));
      await tester.settle();
      expect(find.text(l10n.codeMessage('marina@bela.com')), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '123456');
      await tester.settle();
      expect(find.text(l10n.codeWrong), findsOneWidget);
      expect(find.text(l10n.codeResendIn(59)), findsOneWidget);
    });

    testWidgets('checking shows the ring and accepted keeps it', (
      tester,
    ) async {
      final auth = await setUpApp();
      when(() => auth.verifyEmailCode(any(), any()))
          .thenAnswer((_) async => const Success(SignInOutcome.signedIn));
      useScreen(tester, phoneScreen);
      await tester.pumpApp(CodeView(email: _email));
      await tester.settle();
      await tester.enterText(find.byType(EditableText), '123456');
      await tester.pump();
      expect(find.byType(HRing), findsOneWidget);
    });
  });

  group('NGW-02', () {
    late _MockEstablishments repository;

    Future<void> setUpWith(
      Future<Result<MyEstablishments>> Function() list,
    ) async {
      await setUpApp();
      repository = _MockEstablishments();
      when(repository.list).thenAnswer((_) => list());
      getIt
        ..unregister<EstablishmentsRepository>()
        ..registerSingleton<EstablishmentsRepository>(repository);
    }

    testWidgets('lists the salons with the role, the closed one read-only, '
        'and the invitation', (tester) async {
      await setUpApp();
      useScreen(tester, wideScreen);
      await tester.pumpApp(const EstablishmentsView(autoOpen: false));
      await tester.settle();
      expect(find.text(l10n.establishmentsTitle), findsOneWidget);
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.text(l10n.roleOwner), findsOneWidget);
      expect(find.text(l10n.establishmentClosed), findsOneWidget);
      expect(find.text(l10n.establishmentReadOnly), findsOneWidget);
      expect(find.text(l10n.invitationsTitle), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          l10n.establishmentOpenSemantic('Studio Bela Flor', l10n.roleOwner),
        ),
        findsOneWidget,
      );
    });

    testWidgets('accepting the invitation opens the salon joined', (
      tester,
    ) async {
      await setUpApp();
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: '/establishments?list=true',
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      await tester.tap(find.text(l10n.invitationAccept));
      await tester.settle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/e/${DemoIds.irisInvitation}/agenda',
      );
    });

    testWidgets('loading shows the skeleton', (tester) async {
      await setUpWith(
        () => Future.delayed(
          const Duration(seconds: 1),
          () => const Success(MyEstablishments()),
        ),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const EstablishmentsView());
      await tester.pump();
      expect(find.byType(HSkeleton), findsWidgets);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('no salon yet is the empty state', (tester) async {
      await setUpWith(() async => const Success(MyEstablishments()));
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const EstablishmentsView());
      await tester.settle();
      expect(find.text(l10n.establishmentsEmptyTitle), findsOneWidget);
    });

    testWidgets('no connection and other errors, with retry', (tester) async {
      var calls = 0;
      await setUpWith(
        () async => calls++ == 0
            ? const Failure(NetworkFailure())
            : const Failure(ServerFailure(code: '500')),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const EstablishmentsView());
      await tester.settle();
      expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
      await tester.tap(find.text(l10n.retry));
      await tester.settle();
      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
    });

    testWidgets('with large text nothing overflows', (tester) async {
      await setUpApp();
      useScreen(tester, phoneScreen);
      await tester.pumpApp(
        const EstablishmentsView(autoOpen: false),
        textScale: 2,
      );
      await tester.settle();
      expect(tester.takeException(), isNull);
    });
  });
}
