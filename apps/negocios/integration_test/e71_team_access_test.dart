// Spec 010, E71 (US-103; FR-014 to FR-020, FR-062, SC-005), in Chrome with
// `flutter drive`, against the local stack only. Salão Jasmim of the seed;
// fresh addresses and a fresh record each run, so the stack may run it
// again.
//
//   1. The owner invites the management by e-mail (the e-mail is queued for
//      the address) and a new professional by link (the link shows once).
//   2. The manager signs in from the invitation and joins as "Gerência".
//   3. The professional opens the link: she waits for the owner.
//   4. The owner sees who took the link (her name and e-mail, next to the
//      record), confirms her, changes her role to the management and then
//      takes her access away, each told on the screen and kept by the
//      database.
//   5. "With the other tab open": the manager has the agenda of Jasmim on
//      screen when the owner takes her access (in the owner's own session,
//      through the bridge: one page holds one session). When the tab comes
//      back to the front, the panel leaves the salon with the notice
//      (FR-019) and nothing of Jasmim stays on screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/features/team_access/ui/views/team_access_page.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/access.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

const String _salonName = 'Salão Jasmim';

/// Opens the team access of Jasmim, through the terms when the gate asks.
Future<void> _openAccess(WidgetTester tester) async {
  go(tester, '/e/$jasmim/access');
  await waitFor(
    tester,
    find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          (widget.data == l10n.teamAccessTitle ||
              widget.data == l10n.termsAccept),
    ),
  );
  if (find.text(l10n.termsAccept).evaluate().isNotEmpty) {
    await acceptTerms(tester, salon: _salonName);
    go(tester, '/e/$jasmim/access');
  }
  await waitFor(tester, find.text(l10n.teamAccessTitle));
  await waitFor(tester, find.text(l10n.teamAccessWithAccess));
}

/// Leaves the session from the menu of the account, on the list of salons.
Future<void> _leave(WidgetTester tester) async {
  go(tester, '/establishments');
  await signOut(tester);
}

/// The menu of the row of [name], then [item].
Future<void> _rowAction(WidgetTester tester, String name, String item) async {
  await tap(tester, find.byTooltip(l10n.teamAccessActions(name)));
  await tap(tester, find.text(item).last);
}

Future<Map<String, Object?>> _membershipOf(String email) async =>
    (await Bridge.rows('''
  select m.id::text as id, m.role::text as role, m.status::text as status
  from public.memberships m join auth.users u on u.id = m.profile_id
  where m.establishment_id = '$jasmim' and u.email = '$email'
''')).single;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E71: the team by e-mail and by link, the role and taking access',
    timeout: const Timeout(Duration(minutes: 20)),
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      final mark = runMark();
      final managerEmail = 'gerente.e71.$mark@horelia.test';
      final proEmail = 'pro.e71.$mark@horelia.test';
      final proName = 'Rita E71 $mark';

      await bootstrap(AppFlavor.dev);
      await waitFor(tester, find.text(l10n.signInSubmit));

      // 1. The owner invites.
      await enter(tester, jasmimOwnerEmail);
      await _openAccess(tester);
      await tap(tester, button(l10n.teamAccessInvite));
      await tap(tester, find.text(l10n.inviteDialogRoleManager).last);
      await type(tester, input(l10n.inviteDialogEmail), managerEmail);
      await tap(tester, button(l10n.inviteDialogSend));
      await waitFor(tester, find.text(l10n.inviteSentEmail));
      final managerInvitation = await openInvitationOf(jasmim, managerEmail);
      expect(
        await Bridge.value('''
          select private.delivery_address(n, 'email') from public.notifications n
          where n.kind = 'invitation_sent'
            and n.payload ->> 'invitation_id' = '$managerInvitation'
        '''),
        managerEmail,
      );

      await tap(tester, button(l10n.teamAccessInvite));
      await tap(tester, find.text(l10n.inviteDialogRoleProfessional).last);
      await tap(tester, find.text(l10n.inviteDialogNewRecord).last);
      await type(tester, input(l10n.inviteDialogNewRecordName), proName);
      await tap(tester, find.text(l10n.inviteDialogByLink).last);
      await tap(tester, button(l10n.inviteDialogCreateLink));
      await waitFor(tester, find.byType(InvitationLinkCard));
      final link = tester
          .widget<InvitationLinkCard>(find.byType(InvitationLinkCard))
          .link;
      final token = Uri.parse(link.substring(link.indexOf('#') + 1))
          .queryParameters['token']!;
      expect(token, isNotEmpty);
      await _leave(tester);

      // 2. The manager, from the invitation.
      go(tester, '/invite/$managerInvitation');
      await enter(tester, managerEmail, until: button(l10n.inviteAccept));
      expect(find.textContaining(_salonName), findsWidgets);
      expect(find.textContaining(l10n.roleWordManager), findsWidgets);
      await tap(tester, button(l10n.inviteAccept));
      await waitGone(tester, button(l10n.inviteAccept));
      expect(await _membershipOf(managerEmail), {
        'id': isA<String>(),
        'role': 'manager',
        'status': 'active',
      });
      await idle(tester, const Duration(seconds: 2));
      await _leave(tester);

      // 3. The professional, by the link.
      go(tester, '/join?token=$token');
      await enter(tester, proEmail, until: button(l10n.inviteAccept));
      await tap(tester, button(l10n.inviteAccept));
      await waitFor(tester, find.text(l10n.inviteWaitingTitle));
      await _leave(tester);

      // 4. The owner confirms, changes the role and takes the access.
      await enter(tester, jasmimOwnerEmail);
      await _openAccess(tester);
      final row = find.ancestor(
        of: find.text(proName),
        matching: find.byType(Wrap),
      );
      final confirm = find.descendant(
        of: row.first,
        matching: button(l10n.teamAccessConfirm),
      );
      await waitFor(tester, confirm);
      // Scenario 5 of US-103: she sees the name and the e-mail of who took
      // the link, next to the record, before confirming.
      final proProfileName = await Bridge.value('''
        select p.full_name from public.profiles p
        join auth.users u on u.id = p.id where u.email = '$proEmail'
      ''');
      final who = proProfileName is String && proProfileName.isNotEmpty
          ? l10n.teamAccessAcceptor(proProfileName, proEmail)
          : proEmail;
      expect(
        find.descendant(
          of: row.first,
          matching: find.text(l10n.teamAccessAwaitingFrom(who)),
        ),
        findsOneWidget,
      );
      await tap(tester, confirm);
      await waitFor(tester, find.text(l10n.confirmDialogMessage(who)));
      await tap(tester, button(l10n.confirmDialogConfirm));
      await toast(tester, l10n.teamAccessConfirmed(proName));
      expect((await _membershipOf(proEmail))['role'], 'professional');

      await _rowAction(tester, proName, l10n.teamAccessChangeRole);
      await tap(tester, find.text(l10n.inviteDialogRoleManager).last);
      await tap(tester, button(l10n.roleDialogSave));
      await toast(tester, l10n.teamAccessRoleChanged(proName));
      expect((await _membershipOf(proEmail))['role'], 'manager');

      await _rowAction(tester, proName, l10n.teamAccessRemove);
      await tap(tester, button(l10n.teamAccessRemove).last);
      await toast(tester, l10n.teamAccessRemoved(proName));
      expect((await _membershipOf(proEmail))['status'], 'inactive');
      await _leave(tester);

      // 5. The manager has the agenda open; the owner, elsewhere, takes
      // her access.
      await enter(tester, managerEmail);
      go(tester, '/e/$jasmim/agenda');
      await waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data == l10n.liveLabel ||
                  widget.data == l10n.termsAccept),
        ),
      );
      if (find.text(l10n.termsAccept).evaluate().isNotEmpty) {
        await acceptTerms(tester, salon: _salonName);
        go(tester, '/e/$jasmim/agenda');
      }
      await waitFor(tester, find.text(l10n.liveLabel));
      final managerMembership = (await _membershipOf(managerEmail))['id'];
      await callAs(
        jasmimOwnerId,
        "public.deactivate_membership('$managerMembership')",
      );

      // The tab goes to the back and comes to the front again.
      // Through `inactive`, as the browser does, and no frame in between: a
      // hidden app draws none, and a pump would wait.
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await waitFor(tester, find.text(l10n.agendaAccessLost));
      // Jasmim was her only salon: the list is empty.
      await waitFor(tester, find.text(l10n.establishmentsEmptyTitle));
      expect(find.text(_salonName), findsNothing);
      expect(find.byType(HAgendaEntry), findsNothing);
      expect(find.text(l10n.liveLabel), findsNothing);
    },
  );
}
