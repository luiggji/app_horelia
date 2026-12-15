import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/team_access/domain/repositories/team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/ui/views/team_access_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';

class _MockRepository extends Mock implements TeamAccessRepository;

class _MockEstablishments extends Mock implements EstablishmentsRepository;

// Spec 010, T082: NGW-35 with the four situations, inviting by e-mail and
// by link, confirming, changing the role, taking away and the refusals.
void main() {
  setUpAll(() => registerFallbackValue(MembershipRole.manager));

  setUp(() async {
    await setUpApp();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

  Future<GoRouter> open(
    WidgetTester tester,
    String salon, {
    Size size = wideScreen,
    double textScale = 1,
  }) async {
    await getIt<SessionListenable>().start();
    useScreen(tester, size);
    final router = createRouter(
      session: getIt<SessionListenable>(),
      initialLocation: '/e/$salon/access',
    );
    addTearDown(router.dispose);
    await tester.pumpRouter(router, textScale: textScale);
    await tester.settle();
    return router;
  }

  testWidgets('the four situations of the team', (tester) async {
    await open(tester, DemoIds.belaFlor);
    expect(find.text('Marina Alves · ${l10n.teamAccessYou}'), findsOneWidget);
    expect(find.text(l10n.teamAccessWithAccess), findsNWidgets(3));
    expect(find.text(l10n.teamAccessAwaiting), findsOneWidget);
    // Who accepted by the link, next to the record (US-103 scenario 5).
    expect(
      find.text(
        l10n.teamAccessAwaitingFrom(
          l10n.teamAccessAcceptor('Bianca Reis', 'bianca.reis@email.com'),
        ),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Convite enviado'), findsOneWidget);
    expect(find.text(l10n.teamAccessNone), findsOneWidget);
    expect(find.text(l10n.teamAccessGiveAccess), findsOneWidget);
  });

  testWidgets('her own line by her record; actions on every owner line', (
    tester,
  ) async {
    final establishments = _MockEstablishments();
    when(() => establishments.getAccess(DemoIds.belaFlor)).thenAnswer(
      (_) async => const Success(
        SalonAccess(
          role: MembershipRole.owner,
          establishmentStatus: EstablishmentStatus.approved,
          staffMemberId: 'st-joana',
        ),
      ),
    );
    final repository = _MockRepository();
    // list_team_access sends no is_me (migration M2).
    when(() => repository.list(any())).thenAnswer(
      (_) async => const Success([
        TeamAccessEntry(
          displayName: 'Joana',
          access: TeamAccessStatus.active,
          role: MembershipRole.owner,
          membershipId: 'm-joana',
          staffMemberId: 'st-joana',
        ),
        TeamAccessEntry(
          displayName: 'Sócia',
          access: TeamAccessStatus.active,
          role: MembershipRole.owner,
          membershipId: 'm-socia',
        ),
      ]),
    );
    await getIt.unregister<AccessGate>();
    await getIt.unregister<TeamAccessRepository>();
    getIt
      ..registerSingleton<AccessGate>(AccessGate(establishments))
      ..registerSingleton<TeamAccessRepository>(repository);
    await getIt<AccessGate>().refresh(DemoIds.belaFlor);
    await open(tester, DemoIds.belaFlor);
    expect(find.text('Joana · ${l10n.teamAccessYou}'), findsOneWidget);
    expect(find.text('Sócia'), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsNWidgets(2));
  });

  testWidgets('inviting the management by link shows the link to copy', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessInvite));
    await tester.settle();
    await tester.tap(find.text(l10n.inviteDialogByLink));
    await tester.pump();
    await tester.tap(find.text(l10n.inviteDialogCreateLink));
    await tester.settle();
    expect(find.text(l10n.inviteLinkTitle), findsOneWidget);
    expect(find.textContaining('/join?token=link-'), findsOneWidget);
    await tester.tap(find.text(l10n.inviteLinkCopy));
    await tester.pump();
    expect(find.text(l10n.inviteLinkCopied), findsOneWidget);
    await tester.settle();
  });

  testWidgets('"Dar acesso" invites the professional by e-mail, linked', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessGiveAccess));
    await tester.settle();
    // The record is already chosen; only the e-mail is missing.
    final send = find.text(l10n.inviteDialogSend);
    await tester.enterText(find.byType(EditableText).last, 'ana@email.com');
    await tester.pump();
    await tester.tap(send);
    await tester.pump();
    expect(find.text(l10n.inviteSentEmail), findsOneWidget);
    await tester.settle();
    expect(find.text(l10n.teamAccessNone), findsNothing);
  });

  testWidgets('a new professional: switching the role clears the record', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessInvite));
    await tester.settle();
    final dialog = find.byType(AlertDialog);
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.text(l10n.inviteDialogRoleProfessional),
      ),
    );
    await tester.pump();
    await tester.tap(find.text(l10n.inviteDialogNewRecord));
    await tester.pump();
    expect(find.text(l10n.inviteDialogNewRecordName), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.text(l10n.inviteDialogRoleManager),
      ),
    );
    await tester.pump();
    expect(find.text(l10n.inviteDialogNewRecordName), findsNothing);
    await tester.tap(find.text(l10n.inviteDialogCancel));
    await tester.settle();
  });

  testWidgets('confirming who accepted by the link', (tester) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessConfirm));
    await tester.settle();
    expect(find.text(l10n.confirmDialogTitle('Bianca Reis')), findsOneWidget);
    // The role shows in the confirmation, right under the title.
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(teamRoleLabel(l10n, MembershipRole.professional)),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        l10n.confirmDialogMessage(
          l10n.teamAccessAcceptor('Bianca Reis', 'bianca.reis@email.com'),
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.confirmDialogConfirm));
    await tester.settle();
    expect(find.text(l10n.teamAccessAwaiting), findsNothing);
    expect(find.text(l10n.teamAccessWithAccess), findsNWidgets(4));
  });

  testWidgets('refusing who accepted by the link when it is not her', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessConfirm));
    await tester.settle();
    await tester.tap(find.text(l10n.confirmDialogDecline));
    await tester.settle();
    expect(find.text(l10n.teamAccessAwaiting), findsNothing);
    expect(find.textContaining('bianca.reis@email.com'), findsNothing);
    expect(find.text(l10n.teamAccessWithAccess), findsNWidgets(3));
  });

  testWidgets('taking away and giving back access', (tester) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.byTooltip(l10n.teamAccessActions('Carla Souza')));
    await tester.settle();
    await tester.tap(find.text(l10n.teamAccessRemove));
    await tester.settle();
    expect(find.text(l10n.removeDialogTitle('Carla Souza')), findsOneWidget);
    await tester.tap(find.text(l10n.teamAccessRemove).last);
    await tester.settle();
    expect(find.text(l10n.teamAccessInactive), findsOneWidget);
    await tester.tap(find.text(l10n.teamAccessRestore));
    await tester.settle();
    expect(find.text(l10n.teamAccessInactive), findsNothing);
  });

  testWidgets('changing the role, and resending and cancelling', (
    tester,
  ) async {
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.byTooltip(l10n.teamAccessActions('Renata Lopes')));
    await tester.settle();
    await tester.tap(find.text(l10n.teamAccessChangeRole));
    await tester.settle();
    await tester.tap(find.text(l10n.roleOwner).last);
    await tester.pump();
    expect(find.text(l10n.roleOwnerHint), findsOneWidget);
    await tester.tap(find.text(l10n.roleDialogSave));
    await tester.settle();
    await tester.tap(find.text(l10n.teamAccessResend));
    await tester.settle();
    expect(find.text(l10n.inviteLinkTitle), findsOneWidget);
    await tester.ensureVisible(
      find.byTooltip(l10n.teamAccessActions('Juliana Martins')),
    );
    await tester.settle();
    await tester.tap(find.byTooltip(l10n.teamAccessActions('Juliana Martins')));
    await tester.settle();
    await tester.tap(find.text(l10n.teamAccessCancel));
    await tester.settle();
    expect(find.textContaining('Convite enviado'), findsNothing);
  });

  // Audit A3: the pace per e-mail and the ceiling of the day, in the dialog
  // (what was typed stays, rule 13) and on sending again.
  testWidgets('a refusal of the pace keeps the dialog and the e-mail', (
    tester,
  ) async {
    final repository = _MockRepository();
    when(() => repository.list(any()))
        .thenAnswer((_) async => const Success([]));
    when(
      () => repository.invite(
        any(),
        role: any(named: 'role'),
        email: any(named: 'email'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: 'invitation_sent_recently')),
    );
    getIt
      ..unregister<TeamAccessRepository>()
      ..registerSingleton<TeamAccessRepository>(repository);
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessInvite));
    await tester.settle();
    await tester.enterText(find.byType(EditableText).last, 'julia@email.com');
    await tester.pump();
    await tester.tap(find.text(l10n.inviteDialogSend));
    await tester.settle();
    expect(find.text(l10n.refusalInvitationSentRecently), findsWidgets);
    expect(find.text(l10n.inviteDialogSend), findsOneWidget);
    expect(find.text('julia@email.com'), findsOneWidget);
  });

  testWidgets('sending again past the limit of the day says so', (
    tester,
  ) async {
    final repository = _MockRepository();
    when(() => repository.list(any())).thenAnswer(
      (_) async => const Success([
        TeamAccessEntry(
          displayName: 'Bianca Reis',
          access: TeamAccessStatus.invited,
          role: MembershipRole.manager,
          invitation: TeamInvitation(id: 'i9', emailMasked: 'b***@email.com'),
        ),
      ]),
    );
    when(() => repository.resend('i9')).thenAnswer(
      (_) async =>
          const Failure(ConflictFailure(code: 'invitation_daily_limit')),
    );
    getIt
      ..unregister<TeamAccessRepository>()
      ..registerSingleton<TeamAccessRepository>(repository);
    await open(tester, DemoIds.belaFlor);
    await tester.tap(find.text(l10n.teamAccessResend));
    await tester.settle();
    expect(find.text(l10n.refusalInvitationDailyLimit), findsOneWidget);
    verify(() => repository.resend('i9')).called(1);
  });

  testWidgets("the management sees that the team is the owner's", (
    tester,
  ) async {
    await open(tester, DemoIds.primavera);
    expect(find.text(l10n.teamAccessOwnerOnlyTitle), findsOneWidget);
  });

  testWidgets('refusals in simple words, and a failure to read', (
    tester,
  ) async {
    final repository = _MockRepository();
    var reads = 0;
    when(() => repository.list(any())).thenAnswer(
      (_) async =>
          reads++ == 0 ? const Failure(NetworkFailure()) : const Success([]),
    );
    getIt
      ..unregister<TeamAccessRepository>()
      ..registerSingleton<TeamAccessRepository>(repository);
    await open(tester, DemoIds.belaFlor, size: phoneScreen, textScale: 2);
    expect(find.text(l10n.teamAccessLoadFailed), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.bannerRetry));
    await tester.tap(find.text(l10n.bannerRetry));
    await tester.settle();
    expect(find.text(l10n.teamAccessEmpty), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final (code, line) in [
      ('staff_limit_reached', l10n.refusalStaffLimitNoNumber),
      ('last_owner', l10n.refusalLastOwner),
      ('already_invited', l10n.refusalAlreadyInvited),
      ('already_member', l10n.refusalAlreadyMember),
      ('invitation_sent_recently', l10n.refusalInvitationSentRecently),
      ('invitation_daily_limit', l10n.refusalInvitationDailyLimit),
      ('establishment_suspended', l10n.refusalSuspended),
      ('staff_member_already_linked', l10n.refusalStaffLinked),
      ('staff_member_required', l10n.refusalStaffRequired),
      ('invalid_email', l10n.refusalInvalidEmail),
    ]) {
      expect(teamRefusalLine(l10n, ConflictFailure(code: code)), line);
    }
    expect(
      teamRefusalLine(
        l10n,
        const ConflictFailure(code: 'staff_limit_reached', detail: '3'),
      ),
      l10n.refusalStaffLimit(3),
    );
  });

  test('the link of an invitation is on this site', () {
    expect(
      invitationLink(
        'abc',
        base: Uri.parse('https://negocios.horelia.com.br/'),
      ),
      'https://negocios.horelia.com.br/#/join?token=abc',
    );
  });
}
