import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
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

/// [page] pushed over a first page, so that back has somewhere to go.
Future<void> _openOverHome(WidgetTester tester, Widget page) async {
  await tester.pumpApp(
    Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => page)),
          child: const Text('home'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('home'));
  await tester.settle();
}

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

    testWidgets('back waits while the code is on its way (rule 13)', (
      tester,
    ) async {
      final auth = await setUpApp();
      final answer = Completer<Result<void>>();
      when(() => auth.requestEmailCode(any())).thenAnswer((_) => answer.future);
      useScreen(tester, phoneScreen);
      await _openOverHome(tester, const SignInView());
      await tester.enterText(find.byType(TextField), 'marina@bela.com');
      await tester.tap(find.text(l10n.signInSubmit));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(find.text(l10n.signInTitle), findsOneWidget);
      expect(find.text('home'), findsNothing);

      answer.complete(const Failure(NetworkFailure()));
      await tester.settle();
      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(find.text('home'), findsOneWidget);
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

    testWidgets('back and the arrow wait while the code is checked (rule 13)', (
      tester,
    ) async {
      final auth = await setUpApp();
      final answer = Completer<Result<SignInOutcome>>();
      when(() => auth.verifyEmailCode(any(), any()))
          .thenAnswer((_) => answer.future);
      useScreen(tester, phoneScreen);
      await _openOverHome(tester, CodeView(email: _email));
      await tester.enterText(find.byType(EditableText), '123456');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(find.text(l10n.codeTitle), findsOneWidget);
      expect(find.text('home'), findsNothing);
      expect(
        tester
            .widget<HIconButton>(
              find.widgetWithIcon(HIconButton, HoreliaIcons.back),
            )
            .onPressed,
        isNull,
      );

      answer.complete(const Failure(NetworkFailure()));
      await tester.settle();
      expect(find.text(l10n.errorOfflineMessage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(find.text('home'), findsOneWidget);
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

    testWidgets('accepting locks back, the salons, the other invitation and '
        'leaving the account (rule 13)', (tester) async {
      await setUpWith(
        () async => Success(
          MyEstablishments(
            establishments: const [
              MyEstablishment(
                id: 'salon-1',
                name: 'Studio Bela Flor',
                status: EstablishmentStatus.approved,
                role: MembershipRole.owner,
              ),
            ],
            invitations: [
              PendingInvitation(
                id: 'inv-1',
                establishmentName: 'Espaço Íris',
                role: MembershipRole.professional,
                expiresAt: DateTime.utc(2026, 12, 4),
              ),
              PendingInvitation(
                id: 'inv-2',
                establishmentName: 'Casa Dália',
                role: MembershipRole.manager,
                expiresAt: DateTime.utc(2026, 12, 4),
              ),
            ],
          ),
        ),
      );
      final answer = Completer<Result<String>>();
      when(() => repository.acceptInvitation('inv-1'))
          .thenAnswer((_) => answer.future);
      useScreen(tester, wideScreen);
      await _openOverHome(tester, const EstablishmentsView(autoOpen: false));
      await tester.tap(find.text(l10n.invitationAccept).first);
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(find.text(l10n.invitationsTitle), findsOneWidget);
      expect(find.text('home'), findsNothing);
      expect(
        tester
            .widget<HPressable>(
              find.ancestor(
                of: find.text('Studio Bela Flor'),
                matching: find.byType(HPressable),
              ),
            )
            .onPressed,
        isNull,
      );
      for (final accept in tester.widgetList<HButton>(
        find.widgetWithText(HButton, l10n.invitationAccept),
      )) {
        expect(accept.onPressed, isNull);
      }
      expect(
        tester
            .widget<HLink>(find.widgetWithText(HLink, l10n.signOut))
            .onPressed,
        isNull,
      );

      answer.complete(const Failure(ServerFailure(code: '500')));
      await tester.settle();
      expect(find.text(l10n.invitationFailed), findsOneWidget);
      expect(
        tester
            .widget<HLink>(find.widgetWithText(HLink, l10n.signOut))
            .onPressed,
        isNotNull,
      );
      // A failure turns everything back on (rule 13, T150).
      expect(
        tester
            .widget<HPressable>(
              find.ancestor(
                of: find.text('Studio Bela Flor'),
                matching: find.byType(HPressable),
              ),
            )
            .onPressed,
        isNotNull,
      );
      for (final accept in tester.widgetList<HButton>(
        find.widgetWithText(HButton, l10n.invitationAccept),
      )) {
        expect(accept.onPressed, isNotNull);
      }
      await tester.binding.handlePopRoute();
      await tester.settle();
      expect(find.text('home'), findsOneWidget);
      verify(() => repository.acceptInvitation('inv-1')).called(1);
    });

    // Each refusal of accept_invitation says what happened (T148, FR-068).
    final refusals = <String, (AppFailure, String Function())>{
      'invitation_expired': (
        const ConflictFailure(code: NegociosConflictCodes.invitationExpired),
        () => l10n.invitationExpired,
      ),
      'invitation_not_pending': (
        const ConflictFailure(code: NegociosConflictCodes.invitationNotPending),
        () => l10n.invitationGone,
      ),
      'invitation_revoked': (
        const ConflictFailure(code: NegociosConflictCodes.invitationRevoked),
        () => l10n.invitationGone,
      ),
      'not_found': (const NotFoundFailure(), () => l10n.invitationGone),
      'establishment_closed': (
        const ConflictFailure(code: NegociosConflictCodes.establishmentClosed),
        () => l10n.invitationEstablishmentClosed,
      ),
      'no connection': (const NetworkFailure(), () => l10n.errorOfflineMessage),
      'anything else': (
        const ServerFailure(code: '500'),
        () => l10n.invitationFailed,
      ),
    };
    for (final MapEntry(key: name, value: (failure, text))
        in refusals.entries) {
      testWidgets('an invitation refused with $name says so', (tester) async {
        await setUpWith(
          () async => Success(
            MyEstablishments(
              invitations: [
                PendingInvitation(
                  id: 'inv-1',
                  establishmentName: 'Espaço Íris',
                  role: MembershipRole.professional,
                  expiresAt: DateTime.utc(2026, 12, 4),
                ),
              ],
            ),
          ),
        );
        when(() => repository.acceptInvitation('inv-1'))
            .thenAnswer((_) async => Failure(failure));
        useScreen(tester, wideScreen);
        await tester.pumpApp(const EstablishmentsView(autoOpen: false));
        await tester.settle();
        await tester.tap(find.text(l10n.invitationAccept));
        await tester.settle();
        expect(find.text(text()), findsOneWidget);
        expect(find.text('Espaço Íris'), findsOneWidget);
      });
    }

    testWidgets('on a phone, an expired invitation says so and stays, '
        'with "Aceitar" back on (T149)', (tester) async {
      await setUpWith(
        () async => Success(
          MyEstablishments(
            invitations: [
              PendingInvitation(
                id: 'inv-1',
                establishmentName: 'Espaço Íris',
                role: MembershipRole.professional,
                expiresAt: DateTime.utc(2026, 12, 4),
              ),
            ],
          ),
        ),
      );
      when(() => repository.acceptInvitation('inv-1')).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: NegociosConflictCodes.invitationExpired),
        ),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(const EstablishmentsView(autoOpen: false));
      await tester.settle();
      await tester.tap(find.text(l10n.invitationAccept));
      await tester.settle();
      expect(find.text(l10n.invitationExpired), findsOneWidget);
      expect(find.text('Espaço Íris'), findsOneWidget);
      expect(
        tester
            .widget<HButton>(
              find.ancestor(
                of: find.text(l10n.invitationAccept),
                matching: find.byType(HButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
      verify(() => repository.acceptInvitation('inv-1')).called(1);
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
