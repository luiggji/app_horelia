import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import 'bridge.dart';
import 'salon.dart';

/// What the scenarios of spec 010 (E70 to E74) share: the people and the
/// salons of the 010 seed (supabase/seed.sql, "Spec 010"), the fresh people
/// and drafts each run writes through the bridge, and the steps of the
/// entry. Only the local stack.

/// Salão Jasmim (seed of specs 004 and 010): in review, with Júlia in the
/// management and Carla, a professional linked to the record of Pri.
const String jasmim = '5eed0000-0000-4000-8000-0000000000e4';
const String jasmimOwnerEmail = 'dona.jasmim@example.com';
const String jasmimOwnerId = '5eed0000-0000-4000-8000-000000000004';

/// The admin of the seed who opens the drafts (as `admin_create_...`).
const String seedAdminId = '5eed0000-0000-4000-8000-000000000005';

/// The sign-in, from the e-mail to the code (Mailpit), and the wait for
/// [until] (the screen she lands on; the menu of the account by default).
/// With [sharedDevice] she ticks "Este é o computador do salão" first
/// (FR-028).
Future<void> enter(
  WidgetTester tester,
  String email, {
  Finder? until,
  bool sharedDevice = false,
}) async {
  await waitFor(tester, find.text(l10n.signInSubmit));
  // Auth sends one code a minute to the same address (E7 proves it).
  final last = _lastCode[email];
  if (last != null) {
    final wait = const Duration(seconds: 62) - last.elapsed;
    if (wait > Duration.zero) await idle(tester, wait);
  }
  _lastCode[email] = Stopwatch()..start();
  await tester.enterText(field(l10n.signInEmailLabel), email);
  await tester.pump(const Duration(milliseconds: 300));
  if (sharedDevice) await tap(tester, find.text(l10n.signInSharedDevice));
  final before = await Bridge.mailCount(email);
  await tap(tester, button(l10n.signInSubmit));
  final code = await Bridge.code(email, count: before + 1);
  await waitFor(tester, find.byType(HCodeField));
  await tester.enterText(find.byType(HCodeField), code);
  await waitFor(
    tester,
    until ?? accountButton(),
    timeout: const Duration(seconds: 45),
  );
  // The redirect of the sign-in may still move once after the screen shows.
  await idle(tester, const Duration(seconds: 2));
}

final Map<String, Stopwatch> _lastCode = {};

/// The menu of the account, on top of every screen of the panel once in.
Finder accountButton() {
  final prefix = l10n.accountMenu('\u0000').split('\u0000').first;
  return find.byWidgetPredicate(
    (widget) =>
        widget is PopupMenuButton &&
        (widget.tooltip?.startsWith(prefix) ?? false),
  );
}

/// The terms of the establishment (NGW-32), when the gate asks for them:
/// the owner ticks the box with the name of the salon; the team accepts the
/// terms of the account.
Future<void> acceptTerms(WidgetTester tester, {required String salon}) async {
  final owner = find.text(l10n.termsOwnerCheck(salon));
  final team = find.text(l10n.termsTeamCheck);
  await waitFor(tester, find.text(l10n.termsAccept));
  await tap(tester, owner.evaluate().isNotEmpty ? owner : team);
  await tap(tester, button(l10n.termsAccept));
  await waitGone(tester, find.text(l10n.termsAccept));
}

/// A person with a confirmed e-mail and no salon yet, as the seed writes
/// them (the profile comes from the trigger of auth.users); her id.
Future<String> newPerson(String email, String name) async {
  final id = '${await Bridge.value('select gen_random_uuid()::text')}';
  await Bridge.sql('''
    insert into auth.users (
      id, instance_id, aud, role, email, email_confirmed_at,
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
      confirmation_token, recovery_token, email_change_token_new,
      email_change, email_change_token_current, phone_change,
      phone_change_token, reauthentication_token
    ) values (
      '$id', '00000000-0000-0000-0000-000000000000', 'authenticated',
      'authenticated', '$email', now(),
      '{"provider": "email", "providers": ["email"]}',
      jsonb_build_object('full_name', '$name'), now(), now(),
      '', '', '', '', '', '', '', ''
    );
  ''');
  return id;
}

/// The invitation [email] has to [establishmentId] that is still open.
Future<String> openInvitationOf(String establishmentId, String email) async =>
    '${await Bridge.value('''
  select i.id::text from public.invitations i
  where i.establishment_id = '$establishmentId' and i.email = '$email'
    and i.status = 'pending'
  order by i.created_at desc limit 1
''')}';

/// Whether the switch [key] of the second step is on (M5; off in the seed).
Future<void> setSwitch(String key, {required bool on}) => Bridge.sql('''
  update private.security_switches set enabled = $on where key = '$key';
''');

/// The texts of [finder] (its [Text] widgets), for reading a value off the
/// screen (the key of the second step, the recovery codes).
List<String> textsIn(Finder finder) => [
  for (final element
      in find.descendant(of: finder, matching: find.byType(Text)).evaluate())
    ?(element.widget as Text).data,
];
