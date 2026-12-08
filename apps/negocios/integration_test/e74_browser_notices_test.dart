// Spec 010, E74 (US-107; FR-042 to FR-045, ADR-0040), in Chrome with
// `flutter drive`, against the local stack only. The channel `web_push`
// (off in the seed) is on only while this runs.
//
// The browser of the test cannot reach a real push service, and the
// database takes only endpoints of one (Google, Mozilla, Apple, Microsoft).
// So the push service is a fake one at both ends: the page subscribes to an
// endpoint of Google with real P-256 keys made by the browser (only
// `PushManager.subscribe` is replaced), and the push reaches the service
// worker through DevTools (the bridge, as the "Push" button of DevTools).
// The encryption to the push service is proven by the tests of
// `dispatch-notifications` with the vectors of RFC 8291.
//
//   1. The owner of Salão Jasmim opens "Avisos" and turns them on; the
//      browser answers "Permitir" (the bridge allows it through
//      chromedriver, so the page shows the switch); the subscription
//      is kept with the label of the browser.
//   2. The client of the seed books with Joana in the app: the database
//      queues the notice for this browser with the day, the hour and the
//      service, and no name.
//   3. That message reaches the service worker while the agenda of Jasmim
//      is on screen: no notice (it already updates live, US-107 scenario 8).
//   4. The same message with "Avisos" on screen: the notice "Novo horário"
//      shows with the day, the hour and the service.
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/access.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

const String _joana = '5eed0004-0000-4000-8000-00000000f401';
const String _corte = '5eed0004-0000-4000-8000-000000000401';
const String _zone = 'America/Sao_Paulo';

/// cliente.local@horelia.test of the seed.
const String _client = '5eed0005-0000-4000-8000-000000000001';

void _eval(String script) =>
    globalContext.callMethod<JSAny?>('eval'.toJS, script.toJS);

T? _global<T extends JSAny>(String name) =>
    globalContext.getProperty<JSAny?>(name.toJS) as T?;

/// The fake push service in the page: `subscribe` answers an endpoint of
/// Google with keys the browser makes, and `getSubscription` keeps it.
void _fakePushService(String endpoint) => _eval('''
  (async function () {
    const pair = await crypto.subtle.generateKey(
      {name: 'ECDH', namedCurve: 'P-256'}, true, ['deriveBits']);
    const raw = new Uint8Array(await crypto.subtle.exportKey('raw', pair.publicKey));
    const auth = crypto.getRandomValues(new Uint8Array(16));
    const b64 = (bytes) => btoa(String.fromCharCode(...bytes))
      .replace(/\\+/g, '-').replace(/\\//g, '_').replace(/=+\$/, '');
    const endpoint = '$endpoint';
    let current = null;
    const subscription = () => ({
      endpoint,
      expirationTime: null,
      toJSON() {
        return {endpoint, expirationTime: null,
          keys: {p256dh: b64(raw), auth: b64(auth)}};
      },
      async unsubscribe() { current = null; return true; },
    });
    PushManager.prototype.subscribe = async function () {
      current = subscription();
      return current;
    };
    PushManager.prototype.getSubscription = async function () {
      return current;
    };
    window.__e2ePush = 'ready';
  })();
''');

/// The notices the service worker shows now, as JSON (title and body).
Future<List<Map<String, Object?>>> _notices(WidgetTester tester) async {
  _eval('''
    window.__e2eNotices = null;
    navigator.serviceWorker.ready
      .then((r) => r.getNotifications())
      .then((list) => {
        window.__e2eNotices = JSON.stringify(
          list.map((n) => ({title: n.title, body: n.body, tag: n.tag})));
      });
  ''');
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 200));
    final value = _global<JSString>('__e2eNotices');
    if (value != null) {
      return (jsonDecode(value.toDart) as List).cast<Map<String, Object?>>();
    }
  }
  throw TestFailure('the service worker did not list its notices');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E74: browser notices with the fake push service',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      final mark = runMark();
      final endpoint = 'https://fcm.googleapis.com/fcm/send/e2e-e74-$mark';
      final origin = Uri.base.origin;
      await Bridge.sql('''
        update private.notification_channels set enabled = true
        where channel = 'web_push';
      ''');
      addTearDown(
        () => Bridge.sql('''
          update private.notification_channels set enabled = false
          where channel = 'web_push';
        '''),
      );

      // 1. "Avisos", turned on.
      await bootstrap(AppFlavor.dev);
      await enter(tester, jasmimOwnerEmail);
      await Bridge.grantNotifications(origin);
      _fakePushService(endpoint);
      for (var i = 0; i < 50 && _global<JSString>('__e2ePush') == null; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      go(tester, '/e/$jasmim/notifications');
      await waitFor(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              (widget is HButton && widget.label == l10n.noticesTurnOn) ||
              widget is HSwitchRow ||
              (widget is Text && widget.data == l10n.termsAccept),
        ),
      );
      if (find.text(l10n.termsAccept).evaluate().isNotEmpty) {
        await acceptTerms(tester, salon: 'Salão Jasmim');
        go(tester, '/e/$jasmim/notifications');
      }
      // Allowed already, the page shows the switch, still off; otherwise
      // the invitation with "Ligar".
      final switchRow = find.byType(HSwitchRow);
      if (switchRow.evaluate().isNotEmpty) {
        expect(tester.widget<HSwitchRow>(switchRow).value, isFalse);
        await tap(tester, switchRow);
      } else {
        await tap(tester, button(l10n.noticesTurnOn));
      }
      try {
        await waitFor(tester, find.text(l10n.noticesOnMessage));
      } on TestFailure catch (error) {
        final state = globalContext.callMethod<JSAny?>(
          'eval'.toJS,
          '''
          JSON.stringify({permission: window.Notification && Notification.permission,
            push: 'PushManager' in window, worker: !!navigator.serviceWorker,
            controller: !!(navigator.serviceWorker && navigator.serviceWorker.controller),
            fake: window.__e2ePush || null})'''
              .toJS,
        );
        fail('$error\nBrowser: ${(state as JSString?)?.toDart}');
      }
      final kept = (await Bridge.rows('''
        select w.device_label, u.email
        from public.web_push_subscriptions w
        join auth.users u on u.id = w.profile_id
        where w.endpoint = '$endpoint'
      ''')).single;
      expect(kept, {
        'device_label': 'Chrome · computador',
        'email': jasmimOwnerEmail,
      });

      // 2. A client books with Joana.
      final appointment =
          '${await Bridge.value('''
        select gen_random_uuid()::text
      ''')}';
      await Bridge.sql('''
        do \$\$
        declare
          v_salon uuid := '$jasmim';
          v_client uuid;
          v_service public.services;
          v_starts timestamptz;
        begin
          -- The client of the seed, booking in the app.
          select c.id into v_client from public.clients c
          where c.establishment_id = v_salon and c.profile_id = '$_client';
          if v_client is null then
            insert into public.clients (establishment_id, profile_id)
            values (v_salon, '$_client') returning id into v_client;
          end if;
          select * into v_service from public.services where id = '$_corte';
          -- Jasmim is in review, so the booking functions refuse its
          -- services: the first whole hour from 10h to 16h, 3 to 40 days
          -- ahead, with nothing on Joana's agenda (the exclusion of the
          -- agenda still guards it).
          select min(t.at) into v_starts
          from generate_series(3, 40) as d (n)
          cross join generate_series(10, 16) as h (n)
          cross join lateral (
            select private.local_day_start(
              private.local_date(now(), '$_zone') + d.n, '$_zone')
              + make_interval(hours => h.n) as at
          ) as t
          where not exists (
            select 1 from public.agenda_blocks b
            where b.staff_member_id = '$_joana' and b.active
              and b.period && tstzrange(t.at,
                t.at + make_interval(mins => v_service.duration_minutes), '[)')
          );
          insert into public.appointments (id, establishment_id, client_id,
            client_profile_id, starts_at, ends_at, total_cents,
            cancel_notice_hours, late_tolerance_minutes, request_id)
          values ('$appointment', v_salon, v_client, '$_client', v_starts,
            v_starts + make_interval(mins => v_service.duration_minutes),
            v_service.price_cents, 24, 15, gen_random_uuid());
          insert into public.appointment_items (establishment_id,
            appointment_id, position, service_id, service_name, price_mode,
            price_cents, duration_minutes, buffer_after_minutes,
            staff_member_id, starts_at, ends_at)
          values (v_salon, '$appointment', 1, v_service.id, v_service.name,
            v_service.price_mode, v_service.price_cents,
            v_service.duration_minutes, v_service.buffer_after_minutes,
            '$_joana', v_starts,
            v_starts + make_interval(mins => v_service.duration_minutes));
          perform private.write_appointment_blocks('$appointment');
        end
        \$\$;
        select private.deliver_due_notifications(now());
      ''');
      final claimed = await Bridge.value('''
        select x.item from jsonb_array_elements(
          to_jsonb(public.claim_notification_deliveries(50))) as x (item)
        where x.item ->> 'channel' = 'web_push'
          and x.item -> 'web_push_data' ->> 'appointment_id' = '$appointment'
      ''');
      expect(claimed, isNotNull, reason: 'no web_push delivery was queued');
      final item = claimed! as Map<String, Object?>;
      final data = (item['web_push_data']! as Map).cast<String, Object?>();
      expect(data['kind'], 'establishment_new_appointment');
      expect(data['service_name'], 'Corte');
      final clientName = await Bridge.value('''
        select p.full_name from public.profiles p where p.id = '$_client'
      ''');
      expect(jsonEncode(item), isNot(contains('$clientName')));
      expect(
        (item['web_push_targets']! as List).map((t) => (t as Map)['endpoint']),
        contains(endpoint),
      );
      // The message of dispatch-notifications (webPushMessage).
      final message = {'v': 1, ...data};

      // 3. With the agenda of Jasmim on screen: nothing.
      go(tester, '/e/$jasmim/agenda');
      await waitFor(tester, find.text(l10n.liveLabel));
      await Bridge.push(origin, message);
      await idle(tester, const Duration(seconds: 3));
      expect(await _notices(tester), isEmpty);

      // 4. With "Avisos" on screen: "Novo horário".
      go(tester, '/e/$jasmim/notifications');
      await waitFor(tester, find.text(l10n.noticesOnMessage));
      await Bridge.push(origin, message);
      await idle(tester, const Duration(seconds: 3));
      final shown = await _notices(tester);
      expect(shown, hasLength(1), reason: '$shown');
      expect(shown.single['title'], l10n.webPushNewTitle);
      expect(shown.single['tag'], appointment);
      expect('${shown.single['body']}', endsWith('· Corte'));
      expect('${shown.single['body']}', isNot(contains('$clientName')));
    },
  );
}
