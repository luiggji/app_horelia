import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/not_found_view.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/access/domain/repositories/invitations_repository.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_state.dart';
import 'package:horelia_negocios/features/access/ui/view_models/invitation_view_model.dart';
import 'package:horelia_negocios/features/access/ui/views/invitation_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';

class _MockInvitations extends Mock implements InvitationsRepository;

class _MockSalons extends Mock implements EstablishmentsRepository;

final InvitationView _pending = InvitationView(
  state: InvitationStatus.pending,
  establishmentName: 'Studio Bela Flor',
  role: MembershipRole.professional,
  expiresOnLocal: DateTime.utc(2026, 12, 10),
  invitedByName: 'Marina Alves',
  emailMasked: 'ca•••@email.com',
);

// Spec 010, T072: NGW-30 in every state, accepting locked (rule 13), and
// the routes opened by their address (rules 15 and 16).
void main() {
  group('InvitationViewModel', () {
    late _MockInvitations invitations;
    late _MockSalons salons;
    setUp(() {
      invitations = _MockInvitations();
      salons = _MockSalons();
    });

    blocTest<InvitationViewModel, InvitationState>(
      'reads the invitation by its id',
      build: () {
        when(() => invitations.get('i1'))
            .thenAnswer((_) async => Success(_pending));
        return InvitationViewModel(invitations, invitationId: 'i1');
      },
      act: (vm) => vm.load(),
      expect: () => [
        const InvitationState.loading(),
        InvitationState.shown(_pending),
      ],
    );

    blocTest<InvitationViewModel, InvitationState>(
      'not found and offline',
      build: () {
        when(() => invitations.getByToken('t'))
            .thenAnswer((_) async => const Failure(NotFoundFailure()));
        return InvitationViewModel(invitations, token: 't');
      },
      act: (vm) async {
        await vm.load();
        when(() => invitations.getByToken('t'))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
        await vm.load();
      },
      expect: () => [
        const InvitationState.loading(),
        const InvitationState.notFound(),
        const InvitationState.loading(),
        const InvitationState.failure(NetworkFailure()),
      ],
      verify: (vm) => expect(vm.byLink, isTrue),
    );

    blocTest<InvitationViewModel, InvitationState>(
      'accepting by e-mail opens the salon; a second tap does nothing',
      build: () {
        when(() => invitations.get('i1'))
            .thenAnswer((_) async => Success(_pending));
        when(() => invitations.accept('i1'))
            .thenAnswer((_) async => const Success(JoinedEstablishment('m1')));
        // The salon joined is the new one in the list read again.
        final lists = [
          const MyEstablishments(),
          const MyEstablishments(
            establishments: [
              MyEstablishment(
                id: 's1',
                name: 'Studio Bela Flor',
                status: EstablishmentStatus.approved,
                role: MembershipRole.professional,
              ),
            ],
          ),
        ];
        when(salons.list).thenAnswer((_) async => Success(lists.removeAt(0)));
        return InvitationViewModel(
          invitations,
          invitationId: 'i1',
          salons: salons,
        );
      },
      act: (vm) async {
        await vm.load();
        unawaited(vm.accept());
        await vm.accept();
      },
      skip: 2,
      expect: () => [
        InvitationState.accepting(_pending),
        const InvitationState.joined('s1'),
      ],
      verify: (_) => verify(() => invitations.accept('i1')).called(1),
    );

    blocTest<InvitationViewModel, InvitationState>(
      'without telling the salon apart: the list; already in the team',
      build: () {
        when(() => invitations.get('i1'))
            .thenAnswer((_) async => Success(_pending));
        final answers = <Result<InvitationAcceptance>>[
          const Success(JoinedEstablishment('m1')),
          const Failure(ConflictFailure(code: 'already_member')),
        ];
        when(() => invitations.accept('i1'))
            .thenAnswer((_) async => answers.removeAt(0));
        return InvitationViewModel(invitations, invitationId: 'i1');
      },
      act: (vm) async {
        await vm.load();
        await vm.accept();
        await vm.load();
        await vm.accept();
      },
      expect: () => [
        const InvitationState.loading(),
        InvitationState.shown(_pending),
        InvitationState.accepting(_pending),
        const InvitationState.joined(null),
        const InvitationState.loading(),
        InvitationState.shown(_pending),
        InvitationState.accepting(_pending),
        const InvitationState.shown(
          InvitationView(
            state: InvitationStatus.used,
            establishmentName: 'Studio Bela Flor',
            role: MembershipRole.professional,
            alreadyMember: true,
          ),
        ),
      ],
    );

    blocTest<InvitationViewModel, InvitationState>(
      'accepting by link waits for the owner',
      build: () {
        when(() => invitations.getByToken('t'))
            .thenAnswer((_) async => Success(_pending));
        when(
          () => invitations.acceptLink('t'),
        ).thenAnswer((_) async => const Success(AwaitingOwnerConfirmation()));
        return InvitationViewModel(invitations, token: 't');
      },
      act: (vm) async {
        await vm.load();
        await vm.accept();
      },
      skip: 2,
      expect: () => [
        InvitationState.accepting(_pending),
        InvitationState.awaiting(_pending),
      ],
    );

    blocTest<InvitationViewModel, InvitationState>(
      'a refusal reads it again and says why',
      build: () {
        var reads = 0;
        when(() => invitations.get('i1')).thenAnswer(
          (_) async => reads++ == 0
              ? Success(_pending)
              : const Success(
                  InvitationView(
                    state: InvitationStatus.expired,
                    establishmentName: 'Studio Bela Flor',
                  ),
                ),
        );
        when(() => invitations.accept('i1')).thenAnswer(
          (_) async =>
              const Failure(ConflictFailure(code: 'invitation_expired')),
        );
        return InvitationViewModel(invitations, invitationId: 'i1');
      },
      act: (vm) async {
        await vm.load();
        await vm.accept();
      },
      skip: 3,
      expect: () => [
        const InvitationState.shown(
          InvitationView(
            state: InvitationStatus.expired,
            establishmentName: 'Studio Bela Flor',
          ),
          acceptFailure: ConflictFailure(code: 'invitation_expired'),
        ),
      ],
    );

    blocTest<InvitationViewModel, InvitationState>(
      'an invitation that is not pending is not accepted',
      build: () => InvitationViewModel(invitations, invitationId: 'i1'),
      act: (vm) => vm.accept(),
      expect: () => <InvitationState>[],
    );
  });

  group('NGW-30', () {
    late _MockInvitations invitations;

    setUp(() async {
      await setUpApp();
      invitations = _MockInvitations();
      getIt
        ..unregister<InvitationsRepository>()
        ..registerSingleton<InvitationsRepository>(invitations);
    });

    Future<void> show(
      WidgetTester tester,
      Result<InvitationView> answer,
    ) async {
      when(() => invitations.get(any())).thenAnswer((_) async => answer);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpApp(const InvitationPage(invitationId: 'i1'));
      await tester.pumpAndSettle();
    }

    testWidgets('valid: the salon, who invited, the role, the validity and '
        'the e-mail', (tester) async {
      await show(tester, Success(_pending));
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(
        find.text(
          l10n.inviteTeamLead(
            'Marina Alves',
            'Studio Bela Flor',
            l10n.roleWordProfessional,
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.inviteProDoes1), findsOneWidget);
      expect(
        find.text(l10n.inviteValidUntil('10 de dezembro')),
        findsOneWidget,
      );
      expect(find.text(l10n.inviteOnlyFor('ca•••@email.com')), findsOneWidget);
      expect(find.text(l10n.inviteAccept), findsOneWidget);
    });

    testWidgets('the owner invitation of Horélia', (tester) async {
      await show(
        tester,
        const Success(
          InvitationView(
            state: InvitationStatus.pending,
            establishmentName: 'Clínica Lírio',
            role: MembershipRole.owner,
          ),
        ),
      );
      expect(find.text(l10n.inviteOwnerLead('Clínica Lírio')), findsOneWidget);
      expect(find.text(l10n.inviteOwnerDoes3), findsOneWidget);
    });

    testWidgets('a manager invitation without who invited', (tester) async {
      await show(
        tester,
        const Success(
          InvitationView(
            state: InvitationStatus.pending,
            establishmentName: 'Studio Bela Flor',
            role: MembershipRole.manager,
          ),
        ),
      );
      expect(
        find.text(
          l10n.inviteTeamLeadAnonymous(
            'Studio Bela Flor',
            l10n.roleWordManager,
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.inviteManagerDoes1), findsOneWidget);
    });

    testWidgets('accepting locks the screen', (tester) async {
      final done = Completer<Result<InvitationAcceptance>>();
      when(() => invitations.accept('i1')).thenAnswer((_) => done.future);
      await show(tester, Success(_pending));
      await tester.tap(find.text(l10n.inviteAccept));
      await tester.pump();
      expect(find.text(l10n.inviteAccepting), findsOneWidget);
      final notNow = tester.widget<HButton>(
        find.ancestor(
          of: find.text(l10n.inviteNotNow),
          matching: find.byType(HButton),
        ),
      );
      expect(notNow.onPressed, isNull);
      expect(
        tester
            .widgetList<PopScope<Object?>>(
              find.byWidgetPredicate((widget) => widget is PopScope),
            )
            .any((scope) => !scope.canPop),
        isTrue,
      );
      done.complete(const Success(AwaitingOwnerConfirmation()));
      await tester.pumpAndSettle();
      expect(find.text(l10n.inviteWaitingTitle), findsOneWidget);
    });

    for (final (status, title) in [
      (InvitationStatus.expired, () => l10n.inviteExpiredTitle),
      (InvitationStatus.cancelled, () => l10n.inviteCancelledTitle),
      (InvitationStatus.used, () => l10n.inviteUsedTitle),
      (InvitationStatus.otherEmail, () => l10n.inviteOtherEmailTitle),
      (InvitationStatus.establishmentClosed, () => l10n.inviteClosedTitle),
    ]) {
      testWidgets('${status.name}: only the name of the salon', (tester) async {
        await show(
          tester,
          Success(
            InvitationView(
              state: status,
              establishmentName: 'Studio Bela Flor',
              emailMasked: 'ma•••@studiobelaflor.com.br',
            ),
          ),
        );
        expect(find.text(title()), findsOneWidget);
        expect(find.text(l10n.inviteAccept), findsNothing);
      });
    }

    testWidgets('used and already of the team: "Ir para o salão"', (
      tester,
    ) async {
      await show(
        tester,
        const Success(
          InvitationView(
            state: InvitationStatus.used,
            establishmentName: 'Studio Bela Flor',
            establishmentId: 's1',
            alreadyMember: true,
          ),
        ),
      );
      expect(find.text(l10n.inviteGoToSalon), findsOneWidget);
      expect(
        find.text(l10n.inviteUsedMemberMessage('Studio Bela Flor')),
        findsOneWidget,
      );
    });

    testWidgets('of another e-mail: switching signs out', (tester) async {
      final auth = getIt<AuthRepository>() as MockAuthRepository;
      await show(
        tester,
        const Success(
          InvitationView(
            state: InvitationStatus.otherEmail,
            establishmentName: 'Studio Bela Flor',
            emailMasked: 'ma•••@studiobelaflor.com.br',
          ),
        ),
      );
      expect(
        find.text(l10n.inviteOtherEmailMessage('ma•••@studiobelaflor.com.br')),
        findsOneWidget,
      );
      await tester.tap(find.text(l10n.inviteSwitchEmailButton));
      verify(auth.signOut).called(1);
    });

    testWidgets('not found, offline and an error', (tester) async {
      await show(tester, const Failure(NotFoundFailure()));
      expect(find.text(l10n.inviteNotFoundTitle), findsOneWidget);
      await show(tester, const Failure(NetworkFailure()));
      expect(find.text(l10n.inviteOfflineTitle), findsOneWidget);
      await show(tester, const Failure(ServerFailure()));
      expect(find.text(l10n.errorGenericTitle), findsOneWidget);
      when(() => invitations.get(any()))
          .thenAnswer((_) async => Success(_pending));
      await tester.tap(find.text(l10n.bannerRetry));
      await tester.pumpAndSettle();
      expect(find.text(l10n.inviteAccept), findsOneWidget);
    });

    testWidgets('a large text keeps the invitation whole', (tester) async {
      when(() => invitations.get(any()))
          .thenAnswer((_) async => Success(_pending));
      useScreen(tester, phoneScreen);
      await tester.pumpApp(
        const InvitationPage(invitationId: 'i1'),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('routes', () {
    setUp(setUpApp);

    Future<String> open(WidgetTester tester, String location) async {
      await getIt<SessionListenable>().start();
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.pumpAndSettle();
      return router.routerDelegate.currentConfiguration.uri.toString();
    }

    testWidgets('an id that is not one shows "não encontrada"', (tester) async {
      await open(tester, '/invite/abc');
      expect(find.byType(NotFoundView), findsOneWidget);
    });

    testWidgets('a link without its token shows "não encontrada"', (
      tester,
    ) async {
      await open(tester, '/join');
      expect(find.byType(NotFoundView), findsOneWidget);
    });

    testWidgets('the demonstration link opens its invitation', (tester) async {
      await open(tester, '/join?token=${DemoIds.linkToken}');
      expect(find.text('Espaço Dália'), findsOneWidget);
    });

    testWidgets('without a session it goes to the sign-in and back', (
      tester,
    ) async {
      final auth = MockAuthRepository();
      when(auth.watchSession).thenAnswer((_) => const Stream.empty());
      when(auth.sessionEnded).thenAnswer((_) => const Stream.empty());
      when(auth.currentSession)
          .thenAnswer((_) async => const Success(AuthSession.none));
      await setUpApp(auth: auth);
      final location = await open(tester, '/invite/${DemoIds.lirioInvitation}');
      expect(
        location,
        const SignInRoute(from: '/invite/${DemoIds.lirioInvitation}').location,
      );
      expect(find.text(l10n.signInFromInvite), findsOneWidget);
    });

    testWidgets('the address of the salon alone opens its agenda', (
      tester,
    ) async {
      final location = await open(tester, '/e/${DemoIds.belaFlor}');
      expect(location, '/e/${DemoIds.belaFlor}/agenda');
    });
  });
}
