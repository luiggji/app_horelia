import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

import 'bridge.dart';

/// What the scenarios of spec 009 (E50 to E53) share: the salons and the
/// people of the 009 seed (supabase/seed.sql, "Spec 009"), the steps on the
/// screen and the times they book through the bridge. Only the local stack.

/// Studio Lírio (Salão A), plan Flor (3 professionals), São Paulo time.
const String lirio = '5eed0009-0000-4000-8000-0000000000e1';

/// Espaço Hortênsia (Salão B).
const String hortensia = '5eed0009-0000-4000-8000-0000000000e2';
const String zone = 'America/Sao_Paulo';

const String ownerEmail = 'dona.lirio@horelia.test';
const String ownerId = '5eed0009-0000-4000-8000-000000000001';
const String managerEmail = 'gerente.lirio@horelia.test';
const String otherOwnerEmail = 'dona.hortensia@horelia.test';

/// The client of the times of Lírio, Juliana Martins.
const String clientProfileId = '5eed0009-0000-4000-8000-000000000009';
const String clientName = 'Juliana Martins';

const String livia = '5eed0009-0000-4000-8000-00000000f101';
const String ana = '5eed0009-0000-4000-8000-00000000f102';
const String paula = '5eed0009-0000-4000-8000-00000000f103';

const String corte = '5eed0009-0000-4000-8000-000000000101';
const String escova = '5eed0009-0000-4000-8000-000000000102';
const String manicure = '5eed0009-0000-4000-8000-000000000104';
const String manicureGel = '5eed0009-0000-4000-8000-000000000105';

final AppLocalizations l10n = lookupAppLocalizations(const Locale('pt'));

/// A short mark of this run, so a name never repeats on a stack that ran
/// the scenario before.
String runMark() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

Finder field(String label) => find.byWidgetPredicate(
  (widget) => widget is HTextField && widget.label == label,
);

/// The text box inside the [HTextField] labelled [label].
Finder input(String label) =>
    find.descendant(of: field(label), matching: find.byType(TextField));

Finder button(String label) => find.byWidgetPredicate(
  (widget) => widget is HButton && widget.label == label,
);

/// Pumps frames until [finder] shows, for up to [timeout]. The endless
/// animations (the loading flower, the live dot) never settle, so no
/// pumpAndSettle.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await tester.pump(const Duration(milliseconds: 200));
    if (_found(finder)) return;
  }
  throw TestFailure(
    'Not shown within $timeout: $finder\nOn the screen: ${screenTexts()}',
  );
}

/// Whether [finder] finds something. `.first`, `.last` and `.at` of a
/// finder that finds nothing throw instead of finding nothing.
bool _found(Finder finder) {
  try {
    return finder.evaluate().isNotEmpty;
    // ignore: avoid_catching_errors, the throw of an empty `.first`.
  } on StateError {
    return false;
  }
}

/// The texts on the screen, for a failure to say where it stopped.
List<String> screenTexts() => [
  for (final element in find.byType(Text).evaluate())
    ?(element.widget as Text).data,
];

/// Pumps frames until [finder] shows nothing, for up to [timeout].
Future<void> waitGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await tester.pump(const Duration(milliseconds: 200));
    if (!_found(finder)) return;
  }
  throw TestFailure('Still shown after $timeout: $finder');
}

/// Waits for the quick notice [message] and for it to leave: it sits over
/// the bar at the bottom, where the next tap may go.
Future<void> toast(WidgetTester tester, String message) async {
  await waitFor(tester, find.text(message));
  await waitGone(tester, find.text(message));
}

/// Pumps frames for [duration], letting the answers of the database in.
Future<void> idle(WidgetTester tester, Duration duration) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < duration) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> type(WidgetTester tester, Finder finder, String text) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.enterText(finder.first, text);
  await tester.pump(const Duration(milliseconds: 300));
}

/// Signs [email] in with the e-mail code (Mailpit) and waits to be in.
Future<void> signIn(WidgetTester tester, String email) async {
  await waitFor(tester, find.text(l10n.signInMessage));
  await tester.enterText(field(l10n.signInEmailLabel), email);
  final before = await Bridge.mailCount(email);
  await tap(tester, button(l10n.signInSubmit));
  final code = await Bridge.code(email, count: before + 1);
  await waitFor(tester, find.byType(HCodeField));
  await tester.enterText(find.byType(HCodeField), code);
  // In: the list of salons, the agenda of her only salon or, after
  // signing out, the screen she was on (rule 16); the account button is on
  // all of them. The redirect of the sign-in may still move once after it
  // shows, so a link opened at once could be undone.
  await waitFor(tester, _accountButton());
  await idle(tester, const Duration(seconds: 3));
  await acceptTermsIfAsked(tester);
}

/// The terms the panel asks for after signing in (NGW-32, spec 010): the
/// seed has a version newer than the one each person accepted, and E70 to
/// E72 prove that screen. The other scenarios accept them, as she does, and
/// the gate goes on to where she was going: the owner ticks the box with
/// the name of her salon, the team the one of the account.
Future<void> acceptTermsIfAsked(WidgetTester tester) async {
  final asked = find.byWidgetPredicate(
    (widget) =>
        widget is HButton &&
        (widget.label == l10n.termsAccept ||
            widget.label == l10n.termsContinue),
  );
  if (!_found(asked)) return;
  await tap(tester, find.byType(HCheckbox));
  await tap(tester, asked);
  await waitGone(tester, asked);
  await idle(tester, const Duration(seconds: 2));
}

/// The menu of the account, on top of every screen once signed in.
Finder _accountButton() {
  final prefix = l10n.accountMenu('\u0000').split('\u0000').first;
  return find.byWidgetPredicate(
    (widget) =>
        widget is PopupMenuButton &&
        (widget.tooltip?.startsWith(prefix) ?? false),
  );
}

/// Signs out from the menu of the account, as she does, and waits for the
/// screen to sign in again.
Future<void> signOut(WidgetTester tester) async {
  await tap(tester, _accountButton());
  await tap(tester, find.text(l10n.signOut).last);
  await waitFor(tester, find.text(l10n.signInMessage));
}

/// Opens [location] as a link typed in the browser.
void go(WidgetTester tester, String location) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);

/// Calls [call] (SQL) as the account [profileId], through the bridge.
Future<Object?> callAs(String profileId, String call) {
  final claims =
      '{"sub": "$profileId", "role": "authenticated", "aud": "authenticated"}';
  return Bridge.value('''
    with claims as materialized (
      select set_config('request.jwt.claims', '$claims', true) as c,
        set_config('request.jwt.claim.sub', '$profileId', true) as s,
        set_config('request.jwt.claim.role', 'authenticated', true) as r
    )
    select ($call)::text as result from claims
  ''');
}

/// A time of Juliana at Lírio for [serviceId] with [staffId], on the first
/// free start the agenda offers from [fromDays] to [toDays] days after
/// today in the salon ([where] narrows the starts, on `s.starts_at`).
/// Written as postgres, like the seed: her own bookings would stop at the
/// limit of the salon (3 ahead), and the scenarios need more. The blocks
/// come from the same function the bookings use, so the agenda still never
/// takes the same time twice. Returns the id of the appointment.
Future<String> book({
  required String serviceId,
  required String staffId,
  int fromDays = 5,
  int toDays = 40,
  String where = 'true',
}) async {
  final id = '${await Bridge.value('select gen_random_uuid()::text')}';
  final lines = '[{"service_id": "$serviceId", "staff_member_id": "$staffId"}]';
  await Bridge.sql('''
    do \$\$
    declare
      v_salon uuid := '$lirio';
      v_tz text := '$zone';
      v_client uuid;
      v_service public.services;
      v_starts timestamptz;
    begin
      select c.id into v_client from public.clients c
      where c.establishment_id = v_salon and c.profile_id = '$clientProfileId';
      select * into v_service from public.services where id = '$serviceId';
      select min(s.starts_at) into v_starts
      from private.compute_slots(
        v_salon,
        array(
          select l from private.resolve_booking_lines(v_salon, '$lines'::jsonb) as l
        ),
        private.local_date(now(), v_tz) + $fromDays,
        private.local_date(now(), v_tz) + $toDays,
        now()
      ) as s
      where $where;
      if v_starts is null then
        raise exception 'e2e: no free time for the booking';
      end if;
      insert into public.appointments (id, establishment_id, client_id,
        client_profile_id, starts_at, ends_at, total_cents,
        cancel_notice_hours, late_tolerance_minutes, request_id)
      values ('$id', v_salon, v_client, '$clientProfileId', v_starts,
        v_starts + make_interval(mins => v_service.duration_minutes),
        v_service.price_cents, 24, 15, gen_random_uuid());
      insert into public.appointment_items (establishment_id, appointment_id,
        position, service_id, service_name, price_mode, price_cents,
        duration_minutes, buffer_after_minutes, staff_member_id, starts_at,
        ends_at)
      values (v_salon, '$id', 1, v_service.id, v_service.name,
        v_service.price_mode, v_service.price_cents,
        v_service.duration_minutes, v_service.buffer_after_minutes,
        '$staffId', v_starts,
        v_starts + make_interval(mins => v_service.duration_minutes));
      perform private.write_appointment_blocks('$id');
    end
    \$\$;
  ''');
  return id;
}

/// The day of [appointmentId] in the salon (`2026-12-12`).
Future<String> dayOf(String appointmentId) async =>
    '${await Bridge.value('''
  select private.local_date(a.starts_at, '$zone')::text
  from public.appointments a where a.id = '$appointmentId'
''')}';

/// The status of [appointmentId].
Future<String> statusOf(String appointmentId) async =>
    '${await Bridge.value('''
  select a.status::text from public.appointments a where a.id = '$appointmentId'
''')}';

/// The piece of the agenda of [appointmentId] (its first service, keyed
/// `entry-<item id>` by the agenda).
Future<Finder> agendaEntry(String appointmentId) async {
  final item = await Bridge.value('''
    select i.id from public.appointment_items i
    where i.appointment_id = '$appointmentId' order by i.position limit 1
  ''');
  return find.byWidgetPredicate(
    (widget) => widget is HAgendaEntry && widget.key == ValueKey('entry-$item'),
  );
}

/// Opens the agenda of the day of [appointmentId] (of [staffId] only, when
/// given) and waits for its piece with the mark [mark] (or, with [mark]
/// null, without any of the marks of spec 009).
Future<void> expectAgendaMark(
  WidgetTester tester, {
  required String appointmentId,
  required String? mark,
  String? staffId,
}) async {
  final day = await dayOf(appointmentId);
  final staff = staffId == null ? '' : '&staff=$staffId';
  go(tester, '/e/$lirio/agenda?date=$day&view=day$staff');
  await waitFor(tester, find.text(l10n.liveLabel));
  final entry = await agendaEntry(appointmentId);
  await waitFor(tester, entry);
  final marks = {
    for (final m in tester.widget<HAgendaEntry>(entry.first).marks) m.label,
  };
  if (mark == null) {
    expect(
      marks.intersection({
        l10n.markOutsideSchedule,
        l10n.markStaffInactive,
        l10n.markServiceUnavailable,
        l10n.markStaffServiceRemoved,
      }),
      isEmpty,
      reason: 'marks of $appointmentId: $marks',
    );
  } else {
    expect(marks, contains(mark), reason: 'marks of $appointmentId: $marks');
  }
}
