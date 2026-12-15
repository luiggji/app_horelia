// Spec 005, E24 and E25 (US-044, SC-005), the web side, in Chrome with
// `flutter drive` (research R24). Runs paired with the Patrol test
// apps/cliente/integration_test/agenda/e24_e25_cross_test.dart:
//
// E24: the owner opens the agenda of Studio Bela Flor on a day with free
//      times; the client books in the app; the time shows here within 5 s.
// E25: the owner cancels it with a reason (the app checks its side).
//
// With E2E_CROSS=solo (plan B of R24) it runs alone: the booking is a direct
// call to the booking function, as the seeded client.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bridge.dart';
import 'support/salon.dart' show acceptTermsIfAsked, screenTexts;

const bool _solo = String.fromEnvironment('E2E_CROSS') == 'solo';

// The seed (supabase/seed.sql): the salon, its owner, Marina and the haircut.
const String _salonId = '5eed0000-0000-4000-8000-0000000000e1';
const String _ownerEmail = 'dona.belaflor@example.com';
const String _marinaId = '5eed0004-0000-4000-8000-00000000f101';
const String _haircutId = '5eed0004-0000-4000-8000-000000000101';
const String _seededClientId = '5eed0005-0000-4000-8000-000000000001';
const String _seededClientName = 'Cliente Local';
const String _zone = 'America/Sao_Paulo';
const String _lines =
    '[{"service_id": "$_haircutId", "staff_member_id": "$_marinaId"}]';

/// The client the Android side signs up (e24_e25_cross_test.dart).
const String _crossClientName = 'Bruna Cruzada Teste';

/// The first day of the window of E24, in days after today in the salon:
/// `AgendaWindow.e24` of apps/cliente/integration_test/support/agenda.dart.
const int _window = 18;

/// SC-005: what one side does shows on the other within 5 s.
const Duration _live = Duration(seconds: 5);

final AppLocalizations l10n = lookupAppLocalizations(const Locale('pt'));

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is HTextField && widget.label == label,
);

Finder _button(String label) => find.byWidgetPredicate(
  (widget) => widget is HButton && widget.label == label,
);

/// The piece of the agenda of one appointment (its first service, keyed
/// `entry-<item id>` by the agenda) with the name of [client]: never another
/// appointment of the same client, such as one cancelled before on the same
/// time.
Finder _entry(String client, String itemId) => find.byWidgetPredicate(
  (widget) =>
      widget is HAgendaEntry &&
      widget.title == client &&
      widget.key == ValueKey('entry-$itemId'),
);

/// The first service of the appointment [appointmentId].
Future<String> _firstItem(String appointmentId) async =>
    '${await Bridge.value('''
  select i.id from public.appointment_items i
  where i.appointment_id = '$appointmentId'
  order by i.position limit 1
''')}';

/// Pumps frames until [finder] shows, for up to [timeout]; returns how long
/// it took. The endless animations (the live dot, the loading flower) never
/// settle, so no pumpAndSettle.
Future<Duration> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isNotEmpty) return watch.elapsed;
  }
  throw TestFailure(
    'Not shown within $timeout: $finder\nOn the screen: ${screenTexts()}',
  );
}

/// Pumps frames until [finder] shows nothing, for up to [timeout].
Future<void> _waitGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < timeout) {
    await tester.pump(const Duration(milliseconds: 200));
    if (finder.evaluate().isEmpty) return;
  }
  throw TestFailure('Still shown after $timeout: $finder');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<Object?> _callAs(String profileId, String call) {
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

/// Waits until the database has the appointment of [client] on [day] in
/// Bela Flor, and returns its id.
Future<String> _waitAppointment(String client, String day) async {
  final deadline = DateTime.now().add(const Duration(minutes: 10));
  while (true) {
    final id = await Bridge.value('''
      select a.id from public.appointments a
      join public.profiles p on p.id = a.client_profile_id
      where a.establishment_id = '$_salonId' and p.full_name = '$client'
        and a.status = 'confirmed'
        and private.local_date(a.starts_at, '$_zone') = '$day'::date
      order by a.created_at desc limit 1
    ''');
    if (id != null) return '$id';
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('no appointment of $client on $day');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E24 and E25: the web agenda and the app, live',
    timeout: const Timeout(Duration(minutes: 20)),
    (tester) async {
      // Typing goes to the test keyboard, not to the text fields of the
      // browser: the web engine asserts ("The DOM element of this text
      // editing strategy is not currently active") when a field it never
      // focused changes, and that assertion alone failed the test.
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
      await bootstrap(AppFlavor.dev);

      // The owner signs in with the e-mail code (Mailpit).
      await _waitFor(tester, find.text(l10n.signInMessage));
      await tester.enterText(_field(l10n.signInEmailLabel), _ownerEmail);
      final before = await Bridge.mailCount(_ownerEmail);
      await _tap(tester, _button(l10n.signInSubmit));
      final code = await Bridge.code(_ownerEmail, count: before + 1);
      await _waitFor(tester, find.byType(HCodeField));
      await tester.enterText(find.byType(HCodeField), code);
      // In: the list of salons, or straight the agenda of her only salon.
      await _waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data == l10n.establishmentsTitle ||
                  widget.data == l10n.liveLabel),
        ),
      );

      // The agenda of the first day with free times of Marina in the window
      // of E24 (days 18 to 48 in the salon; the app's scenarios use the
      // days before), where her agenda has nothing yet, by its link.
      final day =
          '${await Bridge.value('''
        select min(d.day)::text as day
        from (
          select distinct private.local_date(s.starts_at, '$_zone') as day
          from private.compute_slots(
            '$_salonId'::uuid,
            array(
              select l from private.resolve_booking_lines(
                '$_salonId'::uuid, '$_lines'::jsonb
              ) as l
            ),
            private.local_date(now(), '$_zone') + $_window,
            private.local_date(now(), '$_zone') + ${_window + 30},
            now()
          ) as s
        ) as d
        where not exists (
          select 1 from public.agenda_blocks b
          where b.agenda_owner_id = private.agenda_owner_of('$_marinaId'::uuid)
            and b.active
            and b.period && tstzrange(
              private.local_instant(d.day, '00:00', '$_zone'),
              private.local_instant(d.day + 1, '00:00', '$_zone'),
              '[)'
            )
        )
      ''')}';
      if (day == 'null') throw TestFailure('Marina has no untouched day');
      GoRouter.of(tester.element(find.byType(Navigator).first))
          .go('/e/$_salonId/agenda?date=$day&view=day&staff=$_marinaId');
      // "Ao vivo": the agenda listens to the changes of the salon.
      // The salon asks for the terms of a version newer than hers first
      // (spec 010, the gate of the salon), then opens where she was going.
      await _waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              (widget.data == l10n.liveLabel ||
                  widget.data == l10n.termsAccept ||
                  widget.data == l10n.termsContinue),
        ),
      );
      await acceptTermsIfAsked(tester);
      await _waitFor(tester, find.text(l10n.liveLabel));

      // E24: a booking made elsewhere shows here within 5 s of the database.
      final String client;
      if (_solo) {
        client = _seededClientName;
        await _callAs(_seededClientId, '''
          public.book_appointment(
            '$_salonId'::uuid, '$_lines'::jsonb,
            (select max(s.starts_at) from private.compute_slots(
              '$_salonId'::uuid,
              array(
            select l from private.resolve_booking_lines(
              '$_salonId'::uuid, '$_lines'::jsonb
            ) as l
          ),
              '$day'::date, '$day'::date, now()) as s),
            gen_random_uuid()
          )
        ''');
      } else {
        client = _crossClientName;
        await Bridge.signal('e24_web_ready', {'day': day});
      }
      final appointmentId = await _waitAppointment(client, day);
      final entry = _entry(client, await _firstItem(appointmentId));
      final took = await _waitFor(tester, entry, timeout: _live);
      // Shown in the log of the run, for SC-005.
      // ignore: avoid_print
      print(
        'E24: the time showed ${took.inMilliseconds} ms after the database',
      );

      // E25: the owner cancels it with a reason.
      if (!_solo) await Bridge.waitSignal('e25_app_ready');
      await _tap(tester, entry);
      await _tap(tester, _button(l10n.detailCancel));
      await _waitFor(tester, _field(l10n.cancelReasonLabel));
      await tester.enterText(
        _field(l10n.cancelReasonLabel),
        'Imprevisto no salão',
      );
      await _tap(tester, _button(l10n.cancelConfirm));
      // Done: the sheet closes (the agenda shows no confirmation of its
      // own; the client gets the notice) and the database says cancelled.
      await _waitGone(tester, _field(l10n.cancelReasonLabel));
      expect(
        await Bridge.value(
          'select status::text from public.appointments '
          "where id = '$appointmentId'",
        ),
        'cancelled_by_establishment',
      );
    },
  );
}
