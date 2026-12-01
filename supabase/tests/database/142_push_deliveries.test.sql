-- The channel push in the queue of the notices (spec 006, M3; US-060,
-- US-064; FR-001 to FR-006, FR-028, FR-032, FR-033, FR-035, FR-036;
-- research R6, R15): which deliveries are born, what the claim checks right
-- before sending, the short data of the push (Q7) and the final and retried
-- codes of the finish. The clock is fixed through p_now.
begin;

select plan(73);

select tests.create_user('dona@push.test', 'Dona Push', '14200000-0000-4000-8000-000000000001');
select tests.create_client('maria@push.test', 'Maria Push', '+5543990000161', '14200000-0000-4000-8000-000000000002');
select tests.create_client('joana@push.test', 'Joana Push', '+5543990000162', '14200000-0000-4000-8000-000000000003');
select tests.create_client('lia@push.test', 'Lia Push', '+5543990000163', '14200000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('14200000-0000-4000-8000-000000000001', '142a0000-0000-4000-8000-00000000000a');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '142a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;
create function pg_temp.id(p_label text) returns uuid
  language sql as $$ select tests.ref('142a0000-0000-4000-8000-00000000000a'::uuid, p_label) $$;

-- The appointments, born with every outside channel off.
create temp table a on commit drop as
select tests.add_appointment('14200000-0000-4000-8000-000000000002', pg_temp.id('ana'),
    tests.at(tests.agenda_day(1), '10:00'), null, null, 'confirmed', 'RECADO_ISCA_142') as a1,
  tests.add_appointment('14200000-0000-4000-8000-000000000002', pg_temp.id('juliana'),
    tests.at(tests.agenda_day(1), '10:00')) as a2,
  tests.add_appointment('14200000-0000-4000-8000-000000000002', pg_temp.id('bianca'),
    tests.at(tests.agenda_day(2), '10:00')) as a3,
  tests.add_appointment('14200000-0000-4000-8000-000000000003', pg_temp.id('ana'),
    tests.at(tests.agenda_day(2), '15:00')) as a4,
  tests.add_appointment('14200000-0000-4000-8000-000000000002', pg_temp.id('ana'),
    tests.at(tests.agenda_day(3), '10:00')) as a5;
insert into public.waitlist_entries (id, establishment_id, client_profile_id, local_date, periods, lines)
values ('14200000-0000-4000-8000-0000000000e1', '142a0000-0000-4000-8000-00000000000a', '14200000-0000-4000-8000-000000000002',
        tests.agenda_day(1), '{morning}', jsonb_build_array(jsonb_build_object('service_id', pg_temp.id('escova'))));

-- Maria has two phones; Joana has none.
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.register_push_device('codigo-falso-000000-142-a', 'stg');
select public.register_push_device('codigo-falso-000000-142-b', 'stg');
select tests.act_as_postgres();

-- A notice delivered now, and what it gave to the outside channels.
create function pg_temp.say(p_kind public.notification_kind, p_recipient uuid, p_appointment uuid default null,
  p_entry uuid default null, p_now timestamptz default now()) returns uuid language plpgsql as $$
  begin
    return private.notify(p_kind, '142a0000-0000-4000-8000-00000000000a', p_recipient, p_appointment, p_entry, p_now,
      case
        when p_kind = 'waitlist_opening' then jsonb_build_object('establishment_name', 'Studio Bela Flor',
          'services', jsonb_build_array('Escova'), 'local_date', tests.agenda_day(1), 'period_label', 'manhã')
        when p_appointment is not null then private.appointment_payload(p_appointment)
          || jsonb_build_object('address_line', 'RUA_ISCA_142, 100')
        else jsonb_build_object('establishment_name', 'Studio Bela Flor')
      end,
      't142:' || gen_random_uuid(), p_now);
  end $$;
create function pg_temp.out(p_notification uuid) returns text[] language sql as $$
  select coalesce(array_agg(d.channel::text || ':' || d.status::text || coalesce(':' || d.last_error_code, '')
    order by d.channel::text), '{}')
  from public.notification_deliveries d where d.notification_id = p_notification $$;
-- Parks every other queued delivery, so a claim sees only this one.
create function pg_temp.only(p_notification uuid) returns void language sql as $$
  update public.notification_deliveries set status = 'skipped', last_error_code = 'test_parked'
  where status = 'queued' and notification_id <> p_notification $$;
-- The claim with the clock at noon of tomorrow in the salon by default: never
-- inside the quiet hours, whatever the hour the tests run.
create function pg_temp.claim(p_notification uuid, p_now timestamptz default tests.at(current_date + 1, '12:00'))
  returns jsonb language plpgsql as $$
  begin
    perform pg_temp.only(p_notification);
    return private.claim_notification_deliveries_at(50, p_now);
  end $$;
create function pg_temp.push_of(p_notification uuid) returns text language sql as $$
  select d.status::text || coalesce(':' || d.last_error_code, '')
  from public.notification_deliveries d where d.notification_id = p_notification and d.channel = 'push' $$;

-- ---------------------------------------------------------------------------
-- Which deliveries are born (data-model.md, "Que envios nascem")
-- ---------------------------------------------------------------------------
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))), '{}',
  'push and e-mail off: no delivery outside the app');
select private.set_notification_channel('push', true);
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['push:queued'], 'push on: the reminder goes by push, and the e-mail stays off');
select private.set_notification_channel('email', true);
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['email:queued', 'push:queued'], 'both on: the reminder by e-mail and by push');
select is(pg_temp.out(pg_temp.say('appointment_cancelled_by_establishment', '14200000-0000-4000-8000-000000000002', (select a2 from a))),
  array['email:queued', 'push:queued'], 'the cancel by the salon goes by push');
select is(pg_temp.out(pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1')),
  array['email:queued', 'push:queued'], 'the waitlist opening goes by push');
select is(pg_temp.out(pg_temp.say('appointment_confirmed', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['email:queued'], '"Horário confirmado" never goes by push (Q1)');
select is(pg_temp.out(pg_temp.say('establishment_new_appointment', null, (select a1 from a))),
  array['email:queued'], 'a notice to the salon never goes by push, and its e-mail ignores client preferences');
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000003', (select a4 from a))),
  array['email:queued', 'push:skipped:no_device'], 'without a device the push is born skipped with no_device');

select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('push', false);
select tests.act_as_postgres();
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['email:queued'], 'push_enabled off: no push, the e-mail still goes');
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('push', true);
select public.set_notification_preference('email', false);
select tests.act_as_postgres();
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['push:queued'], 'email_enabled off: no e-mail, the push still goes');
select is(pg_temp.out(pg_temp.say('establishment_new_appointment', null, (select a1 from a))),
  array['email:queued'], 'the e-mail of the client off does not touch the e-mail to the salon');
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', true);
select public.set_notification_preference('waitlist_opening', false);
select tests.act_as_postgres();
select is(pg_temp.out(pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1')),
  '{}', 'the type of the opening off: neither push nor e-mail, by any channel');
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['email:queued', 'push:queued'], 'and the other types still go');
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('waitlist_opening', true);
select tests.act_as_postgres();
select private.set_notification_channel('whatsapp', true);
select is(pg_temp.out(pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a))),
  array['email:queued', 'push:queued'], 'WhatsApp never gets a delivery in this slice');
select private.set_notification_channel('whatsapp', false);
select ok(
  exists (select 1 from public.notifications where kind = 'waitlist_opening' and status = 'delivered'
    and recipient_profile_id = '14200000-0000-4000-8000-000000000002' and title = 'Abriu uma vaga'
    and id not in (select notification_id from public.notification_deliveries)),
  'the opening with the type off is still delivered to the list of the app, with its full text (Q4)'
);

-- ---------------------------------------------------------------------------
-- The claim: a push item, with the devices and the short data
-- ---------------------------------------------------------------------------
create temp table c on commit drop as
select pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a)) as nid;
create temp table c1 on commit drop as
select x as item from jsonb_array_elements(pg_temp.claim((select nid from c))) as x where x ->> 'channel' = 'push';
select is((select count(*)::int from c1), 1, 'the claim hands over the push of the reminder');
select is(
  (select array_agg(k order by k) from c1, jsonb_object_keys(item) as k),
  array['attempts', 'audience', 'channel', 'delivery_id', 'devices', 'kind', 'payload', 'push', 'timezone', 'title', 'to'],
  'the push item has exactly the keys of the contract'
);
select results_eq(
  $$ select item ->> 'to', item ->> 'payload', item ->> 'title', (item ->> 'attempts')::int, item ->> 'timezone', item ->> 'audience' from c1 $$,
  $$ values (null::text, null::text, null::text, 0, 'America/Sao_Paulo', 'client') $$,
  'with no address, no payload and no title (never the full text), the attempts and the time zone'
);
select is(
  (select array_agg(d ->> 'token' order by d ->> 'token') from c1, jsonb_array_elements(item -> 'devices') as d),
  array['codigo-falso-000000-142-a', 'codigo-falso-000000-142-b'],
  'with every device of the account'
);
select is(
  (select array_agg(k order by k) from c1, jsonb_array_elements(item -> 'devices') as d, jsonb_object_keys(d) as k
   where right(d ->> 'token', 2) = '-a'),
  array['device_id', 'token'],
  'each device with its id and its code only'
);
select is(
  (select array_agg(k order by k) from c1, jsonb_object_keys(item -> 'push') as k),
  array['appointment_id', 'ask_attendance', 'establishment_name', 'expires_at', 'kind', 'notification_id', 'starts_at', 'timezone'],
  'the short data of the reminder has exactly these keys: no service, professional, address nor note (Q7)'
);
select results_eq(
  $$ select item -> 'push' ->> 'starts_at', item -> 'push' ->> 'expires_at', (item -> 'push' ->> 'ask_attendance')::boolean,
            item -> 'push' ->> 'establishment_name', item -> 'push' ->> 'notification_id' from c1 $$,
  format($$ values (%L, %L, true, 'Studio Bela Flor', %L) $$,
    to_char(tests.at(tests.agenda_day(1), '10:00') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
    to_char(tests.at(tests.agenda_day(1), '10:00') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
    (select nid from c)),
  'the start in UTC, expiring at the start, asking "Você vem?" and naming the salon (FR-028)'
);
select is(
  (select count(*)::int from c1 where item::text ~ '(RECADO_ISCA_142|RUA_ISCA_142|Escova|Ana Paula|maria@push.test)'),
  0,
  'nothing of the note, the address, the service, who serves nor the e-mail in the item'
);
select is(pg_temp.push_of((select nid from c)), 'sending', 'the claimed push is sending');

-- ---------------------------------------------------------------------------
-- The claim checks each push again (data-model.md, in order)
-- ---------------------------------------------------------------------------
-- The channel switched off by Horélia after the delivery (research R15).
create temp table k (label text primary key, nid uuid) on commit drop;
insert into k select 'off', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a));
select private.set_notification_channel('push', false);
select pg_temp.claim((select nid from k where label = 'off'));
select private.set_notification_channel('push', true);
select is(pg_temp.push_of((select nid from k where label = 'off')), 'skipped:not_configured',
  'the channel switched off after the delivery: not_configured');

-- The preference switched off after the delivery (FR-035).
insert into k select 'pref', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a));
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('push', false);
select tests.act_as_postgres();
select pg_temp.claim((select nid from k where label = 'pref'));
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('push', true);
select tests.act_as_postgres();
select is(pg_temp.push_of((select nid from k where label = 'pref')), 'skipped:preference_off',
  'push switched off after the delivery: preference_off');
insert into k select 'wpref', pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1');
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('waitlist_opening', false);
select tests.act_as_postgres();
select pg_temp.claim((select nid from k where label = 'wpref'));
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('waitlist_opening', true);
select tests.act_as_postgres();
select is(pg_temp.push_of((select nid from k where label = 'wpref')), 'skipped:preference_off',
  'the type of the opening switched off after the delivery: preference_off');

-- A deleted account (FR-005): the row of the notice as it was, read after
-- the deletion (which deletes her notices and their deliveries).
insert into k select 'dn', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000004', (select a1 from a));
create temp table dn on commit drop as
select n from public.notifications n where n.id = (select nid from k where label = 'dn');
select private.erase_account('14200000-0000-4000-8000-000000000004', 'admin');
select results_eq(
  $$ select private.delivery_skip_reason((select n from dn), 'push', now()), private.delivery_skip_reason((select n from dn), 'email', now()) $$,
  $$ values ('account_deleted', 'account_deleted') $$,
  'a deleted account: account_deleted, by push and by e-mail'
);

-- The time cancelled between the delivery and the sending (FR-005).
insert into k select 'cancel', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a5 from a));
update public.appointments set status = 'cancelled_by_client', cancelled_at = now() where id = (select a5 from a);
select pg_temp.claim((select nid from k where label = 'cancel'));
select is(pg_temp.push_of((select nid from k where label = 'cancel')), 'skipped:stale',
  'the reminder of a time cancelled after the delivery: stale');

-- Rescheduled: only the reminder of the new time (spec 005, FR-047).
insert into k select 'moved', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a3 from a));
update public.appointment_items set starts_at = starts_at + interval '1 day', ends_at = ends_at + interval '1 day'
where appointment_id = (select a3 from a);
update public.appointments set starts_at = starts_at + interval '1 day', ends_at = ends_at + interval '1 day'
where id = (select a3 from a);
select pg_temp.claim((select nid from k where label = 'moved'));
select is(pg_temp.push_of((select nid from k where label = 'moved')), 'skipped:stale',
  'the reminder of the old time of a rescheduled appointment: stale');
insert into k select 'moved2', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a3 from a));
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'moved2'))) as x where x ->> 'channel' = 'push'),
  1,
  'and the reminder of the new time goes'
);

-- The opening no longer valid.
update public.waitlist_entries set status = 'left' where id = '14200000-0000-4000-8000-0000000000e1';
insert into k select 'left', pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1');
select pg_temp.claim((select nid from k where label = 'left'));
select is(pg_temp.push_of((select nid from k where label = 'left')), 'skipped:stale', 'an opening of an entry no longer active: stale');
update public.waitlist_entries set status = 'active' where id = '14200000-0000-4000-8000-0000000000e1';

-- Expired: the time already started, or the day of the opening ended.
insert into k select 'late', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a));
select pg_temp.claim((select nid from k where label = 'late'), tests.at(tests.agenda_day(1), '10:00'));
select is(pg_temp.push_of((select nid from k where label = 'late')), 'skipped:expired', 'a reminder claimed at the start: expired');
insert into k select 'wlate', pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1');
select pg_temp.claim((select nid from k where label = 'wlate'), tests.at(tests.agenda_day(1), '23:59'));
select is(pg_temp.push_of((select nid from k where label = 'wlate')), 'sending', 'an opening claimed at 23h59 of its day still goes');
insert into k select 'wlate2', pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1');
select pg_temp.claim((select nid from k where label = 'wlate2'), tests.at(tests.agenda_day(1) + 1, '00:00'));
select is(pg_temp.push_of((select nid from k where label = 'wlate2')), 'skipped:expired',
  'an opening claimed when its day ended in the salon: expired');

-- No device any more.
insert into k select 'gone', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a));
create temp table saved_devices on commit drop as select * from public.push_devices where profile_id = '14200000-0000-4000-8000-000000000002';
delete from public.push_devices where profile_id = '14200000-0000-4000-8000-000000000002';
select pg_temp.claim((select nid from k where label = 'gone'));
insert into public.push_devices select * from saved_devices;
select is(pg_temp.push_of((select nid from k where label = 'gone')), 'skipped:no_device', 'no device at the claim: no_device');

-- The e-mail gains only the preference and the deleted account checks.
insert into k select 'mail', pg_temp.say('appointment_reminder', '14200000-0000-4000-8000-000000000002', (select a1 from a));
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', false);
select tests.act_as_postgres();
select pg_temp.claim((select nid from k where label = 'mail'));
select tests.act_as('14200000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', true);
select tests.act_as_postgres();
select is(pg_temp.out((select nid from k where label = 'mail')), array['email:skipped:preference_off', 'push:sending'],
  'the e-mail switched off after the delivery: preference_off, and the push still goes');

-- ---------------------------------------------------------------------------
-- The short data of each kind, and the end of the day in the salon
-- ---------------------------------------------------------------------------
insert into k select 'cx', pg_temp.say('appointment_cancelled_by_establishment', '14200000-0000-4000-8000-000000000002', (select a2 from a));
create temp table cx on commit drop as
select private.push_data(n) as d from public.notifications n where n.id = (select nid from k where label = 'cx');
select is(
  (select array_agg(k order by k) from cx, jsonb_object_keys(d) as k),
  array['appointment_id', 'establishment_name', 'expires_at', 'kind', 'notification_id', 'starts_at', 'timezone'],
  'the short data of the cancel: the start, no "Você vem?"'
);
insert into k select 'wx', pg_temp.say('waitlist_opening', '14200000-0000-4000-8000-000000000002', null, '14200000-0000-4000-8000-0000000000e1');
create temp table wx on commit drop as
select private.push_data(n) as d from public.notifications n where n.id = (select nid from k where label = 'wx');
select is(
  (select array_agg(k order by k) from wx, jsonb_object_keys(d) as k),
  array['establishment_name', 'expires_at', 'kind', 'local_date', 'notification_id', 'period_label', 'timezone'],
  'the short data of the opening: the day and the period, no service'
);
select results_eq(
  $$ select d ->> 'local_date', d ->> 'period_label', d ->> 'expires_at' from wx $$,
  format($$ values (%L, 'manhã', %L) $$, tests.agenda_day(1),
    to_char(tests.at(tests.agenda_day(1) + 1, '00:00') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')),
  'the opening expires at the end of its day in the time zone of the salon, in UTC'
);

-- America/Santiago: midnight is skipped when daylight saving starts.
select tests.create_agenda_salon('14200000-0000-4000-8000-000000000001', '142a0000-0000-4000-8000-00000000000b', 'Studio Santiago', 'America/Santiago');
create function pg_temp.opening_expiry(p_day date) returns text language sql as $$
  select private.push_data(row(
    gen_random_uuid(), '142a0000-0000-4000-8000-00000000000b', 'client', '14200000-0000-4000-8000-000000000002',
    'waitlist_opening', null, null, now(), 'scheduled', null, null, null, null,
    jsonb_build_object('local_date', p_day, 'period_label', 'manhã'), 'x', now(), now()
  )::public.notifications) ->> 'expires_at' $$;
create temp table dst on commit drop as
select d::date as day from generate_series(date '2026-08-15', date '2026-09-30', interval '1 day') as d
where private.local_instant(d::date + 1, '00:00', 'America/Santiago') is null
limit 1;
select is((select count(*)::int from dst), 1, 'the time zone database has a skipped midnight in Santiago in 2026');
select is(
  pg_temp.opening_expiry((select day from dst)),
  to_char(private.local_day_start((select day from dst) + 1, 'America/Santiago') at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
  'an opening on the eve of the change expires at the first instant of the next day (01:00)'
);
select is(
  pg_temp.opening_expiry((select day from dst)),
  to_char(((select day from dst) + 1 + time '01:00') at time zone 'America/Santiago' at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
  'which is 01:00 local of the next day'
);
select is(pg_temp.opening_expiry(date '2026-07-10'), '2026-07-11T04:00:00Z', 'in the Chilean winter, local midnight is 04:00 UTC');
select is(pg_temp.opening_expiry(date '2026-12-10'), '2026-12-11T03:00:00Z', 'in the Chilean summer, 03:00 UTC');

-- ---------------------------------------------------------------------------
-- The quiet hours stay the same for push (FR-036): a cancel at 22h of a time
-- of another day is born at 8h; one at 7h of the same day, at once.
-- ---------------------------------------------------------------------------
create temp table qh on commit drop as
select private.notify('appointment_cancelled_by_establishment', '142a0000-0000-4000-8000-00000000000a',
  '14200000-0000-4000-8000-000000000002', (select a2 from a), null,
  private.quiet_hours_adjust('142a0000-0000-4000-8000-00000000000a', tests.at(tests.agenda_day(1) - 1, '22:00'),
    tests.agenda_day(1), tests.at(tests.agenda_day(1) - 1, '22:00')),
  private.appointment_payload((select a2 from a)), 't142:qh22', tests.at(tests.agenda_day(1) - 1, '22:00')) as at22,
  private.notify('appointment_cancelled_by_establishment', '142a0000-0000-4000-8000-00000000000a',
  '14200000-0000-4000-8000-000000000002', (select a2 from a), null,
  private.quiet_hours_adjust('142a0000-0000-4000-8000-00000000000a', tests.at(tests.agenda_day(1), '07:00'),
    tests.agenda_day(1), tests.at(tests.agenda_day(1), '07:00')),
  private.appointment_payload((select a2 from a)), 't142:qh07', tests.at(tests.agenda_day(1), '07:00')) as at07;
select is(pg_temp.out((select at22 from qh)), '{}', 'the cancel found at 22h waits: no push in the quiet hours');
select results_eq(
  $$ select n.delivered_at, d.next_attempt_at, d.status::text from public.notifications n
     join public.notification_deliveries d on d.notification_id = n.id and d.channel = 'push'
     where n.id = (select at07 from qh) $$,
  $$ values (tests.at(tests.agenda_day(1), '07:00'), tests.at(tests.agenda_day(1), '07:00'), 'queued') $$,
  'the cancel at 7h of the same day is delivered and pushed at once'
);
select ok(private.deliver_due_notifications(tests.at(tests.agenda_day(1), '08:00')) >= 1, 'the job of 8h delivers the one that waited');
select results_eq(
  $$ select n.delivered_at, d.next_attempt_at, d.status::text from public.notifications n
     join public.notification_deliveries d on d.notification_id = n.id and d.channel = 'push'
     where n.id = (select at22 from qh) $$,
  $$ values (tests.at(tests.agenda_day(1), '08:00'), tests.at(tests.agenda_day(1), '08:00'), 'queued') $$,
  'and its push is born at 8h, with the delivery to the list'
);

-- ---------------------------------------------------------------------------
-- The finish: final and retried codes of the push
-- ---------------------------------------------------------------------------
create temp table f (code text primary key, id uuid, attempts int) on commit drop;
insert into f
select x.code, gen_random_uuid(), x.attempts
from (values ('fcm_unregistered', 0), ('fcm_invalid', 0), ('fcm_auth', 0), ('fcm_429', 0), ('fcm_5xx', 0), ('timeout', 0),
             ('fcm_5xx_last', 5), ('sent', 0)) as x (code, attempts);
insert into public.notification_deliveries (id, notification_id, establishment_id, channel, status, attempts)
select f.id, n.id, n.establishment_id, 'push', 'sending', f.attempts
from f
cross join lateral (
  select n.id, n.establishment_id from public.notifications n
  where n.status = 'delivered' and not exists (select 1 from public.notification_deliveries d where d.notification_id = n.id and d.channel = 'push')
  order by n.id offset (select count(*) from f f2 where f2.code < f.code) limit 1
) as n;
grant select on f to service_role, authenticated;
set local role service_role;
select public.finish_notification_delivery(id, 'failed', null, case code when 'fcm_5xx_last' then 'fcm_5xx' else code end)
from f where code <> 'sent';
select public.finish_notification_delivery(id, 'sent', 'projects/x/messages/' || repeat('9', 250), null) from f where code = 'sent';
reset role;
select results_eq(
  $$ select f.code, d.status::text, d.attempts::int, d.last_error_code, d.status = 'queued' and d.next_attempt_at > now()
     from f join public.notification_deliveries d on d.id = f.id where f.code <> 'sent' order by f.code $$,
  $$ values ('fcm_429', 'queued', 1, 'fcm_429', true), ('fcm_5xx', 'queued', 1, 'fcm_5xx', true),
            ('fcm_5xx_last', 'failed', 6, 'fcm_5xx', false), ('fcm_auth', 'queued', 1, 'fcm_auth', true),
            ('fcm_invalid', 'failed', 1, 'fcm_invalid', false), ('fcm_unregistered', 'failed', 1, 'fcm_unregistered', false),
            ('timeout', 'queued', 1, 'timeout', true) $$,
  'fcm_unregistered and fcm_invalid are final at once; fcm_auth, 429, 5xx and timeout retry until the sixth attempt'
);
select results_eq(
  $$ select d.status::text, char_length(d.provider_message_id), d.attempts::int from f join public.notification_deliveries d on d.id = f.id
     where f.code = 'sent' $$,
  $$ values ('sent', 200, 1) $$,
  'sent keeps the name of the message of Firebase, up to 200 characters'
);

-- ---------------------------------------------------------------------------
-- The quiet hours at the claim (FR-036; security review, finding 1): a push
-- still in the queue inside 21h to 8h of the salon waits until 8h, unless it
-- is about a time of the same local day. The e-mail keeps spec 005.
-- ---------------------------------------------------------------------------
create function pg_temp.cancel_at(p_salon uuid, p_appointment uuid, p_starts timestamptz, p_now timestamptz, p_label text)
  returns uuid language sql as $$
  select private.notify('appointment_cancelled_by_establishment', p_salon, '14200000-0000-4000-8000-000000000002',
    p_appointment, null, p_now, jsonb_build_object('establishment_name', 'Studio', 'starts_at', p_starts),
    't142:quiet:' || p_label, p_now) $$;
insert into k select 'q2050', pg_temp.cancel_at('142a0000-0000-4000-8000-00000000000a', (select a2 from a),
  tests.at(tests.agenda_day(1), '10:00'), tests.at(tests.agenda_day(1) - 3, '20:50'), 'q2050');
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'q2050'),
     tests.at(tests.agenda_day(1) - 3, '23:40'))) as x where x ->> 'channel' = 'push'),
  0,
  'a push delivered at 20h50 and claimed at 23h40 in Brasília is not handed over'
);
select results_eq(
  $$ select status::text, next_attempt_at, attempts::int from public.notification_deliveries
     where notification_id = (select nid from k where label = 'q2050') and channel = 'push' $$,
  $$ values ('queued', tests.at(tests.agenda_day(1) - 2, '08:00'), 0) $$,
  'it stays queued for 8h of the salon, with no attempt spent'
);
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'q2050'),
     tests.at(tests.agenda_day(1) - 2, '07:59'))) as x where x ->> 'channel' = 'push'),
  0,
  'at 7h59 it still waits'
);
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'q2050'),
     tests.at(tests.agenda_day(1) - 2, '08:01'))) as x where x ->> 'channel' = 'push'),
  1,
  'claimed after 8h it is handed over'
);
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'q2050'),
     tests.at(tests.agenda_day(1) - 2, '08:02'))) as x where x ->> 'channel' = 'push'),
  0,
  'only once'
);
-- A retry that falls at 21h05 waits for 8h too.
insert into k select 'qretry', pg_temp.cancel_at('142a0000-0000-4000-8000-00000000000a', (select a2 from a),
  tests.at(tests.agenda_day(1), '10:00'), tests.at(tests.agenda_day(1) - 3, '20:40'), 'qretry');
update public.notification_deliveries set attempts = 2, last_error_code = 'fcm_5xx', next_attempt_at = tests.at(tests.agenda_day(1) - 3, '21:05')
where notification_id = (select nid from k where label = 'qretry') and channel = 'push';
select pg_temp.claim((select nid from k where label = 'qretry'), tests.at(tests.agenda_day(1) - 3, '21:05'));
select results_eq(
  $$ select status::text, next_attempt_at, attempts::int from public.notification_deliveries
     where notification_id = (select nid from k where label = 'qretry') and channel = 'push' $$,
  $$ values ('queued', tests.at(tests.agenda_day(1) - 2, '08:00'), 2) $$,
  'a retry due at 21h05 waits for 8h, keeping its attempts'
);
-- About a time of the same local day: at once, as in spec 005.
insert into k select 'qsame', pg_temp.cancel_at('142a0000-0000-4000-8000-00000000000a', (select a2 from a),
  tests.at(tests.agenda_day(1), '10:00'), tests.at(tests.agenda_day(1), '06:30'), 'qsame');
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'qsame'),
     tests.at(tests.agenda_day(1), '07:00'))) as x where x ->> 'channel' = 'push'),
  1,
  'a push about a time of the same day, claimed at 7h, goes at once'
);
-- A reminder found inside the quiet hours always waits for 8h, even on the
-- day of the time (research R15: the reminder never goes in the night).
insert into k select 'r0030', private.notify('appointment_reminder', '142a0000-0000-4000-8000-00000000000a',
  '14200000-0000-4000-8000-000000000002', (select a1 from a), null, tests.at(tests.agenda_day(1), '00:10'),
  private.appointment_payload((select a1 from a)), 't142:quiet:r0030', tests.at(tests.agenda_day(1), '00:10'));
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'r0030'),
     tests.at(tests.agenda_day(1), '00:30'))) as x where x ->> 'channel' = 'push'),
  0,
  'a reminder of a 10h time claimed at 00h30 of the same day is held'
);
select results_eq(
  $$ select status::text, next_attempt_at from public.notification_deliveries
     where notification_id = (select nid from k where label = 'r0030') and channel = 'push' $$,
  $$ values ('queued', tests.at(tests.agenda_day(1), '08:00')) $$,
  'until 8h of the salon'
);
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'r0030'),
     tests.at(tests.agenda_day(1), '08:01'))) as x where x ->> 'channel' = 'push'),
  1,
  'and goes at 8h01'
);
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'r0030'),
     tests.at(tests.agenda_day(1), '08:02'))) as x where x ->> 'channel' = 'push'),
  0,
  'only once'
);
create temp table early on commit drop as
select tests.add_appointment('14200000-0000-4000-8000-000000000002', pg_temp.id('juliana'),
  tests.at(tests.agenda_day(1), '07:30')) as id;
insert into k select 'r0730', private.notify('appointment_reminder', '142a0000-0000-4000-8000-00000000000a',
  '14200000-0000-4000-8000-000000000002', (select id from early), null, tests.at(tests.agenda_day(1), '00:10'),
  private.appointment_payload((select id from early)), 't142:quiet:r0730', tests.at(tests.agenda_day(1), '00:10'));
select pg_temp.claim((select nid from k where label = 'r0730'), tests.at(tests.agenda_day(1), '00:30'));
select is(pg_temp.push_of((select nid from k where label = 'r0730')), 'queued',
  'a reminder of a 7h30 time claimed at 00h30 is held too');
select pg_temp.claim((select nid from k where label = 'r0730'), tests.at(tests.agenda_day(1), '08:01'));
select is(pg_temp.push_of((select nid from k where label = 'r0730')), 'skipped:expired',
  'and at 8h01, with the time already started, it is skipped as expired, never sent');
insert into k select 'c0030', pg_temp.cancel_at('142a0000-0000-4000-8000-00000000000a', (select a2 from a),
  tests.at(tests.agenda_day(1), '10:00'), tests.at(tests.agenda_day(1), '00:10'), 'c0030');
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'c0030'),
     tests.at(tests.agenda_day(1), '00:30'))) as x where x ->> 'channel' = 'push'),
  1,
  'a cancel of a time of the same day, claimed at 00h30, still goes at once'
);
-- Another time zone: the quiet hours are those of the salon, not Brasília.
select tests.create_agenda_salon('14200000-0000-4000-8000-000000000001', '142a0000-0000-4000-8000-00000000000c', 'Studio Manaus', 'America/Manaus');
insert into k select 'qmao', pg_temp.cancel_at('142a0000-0000-4000-8000-00000000000c', null,
  tests.at(tests.agenda_day(1), '10:00', 'America/Manaus'), tests.at(tests.agenda_day(1) - 3, '20:50', 'America/Manaus'), 'qmao');
select is(
  (select count(*)::int from jsonb_array_elements(pg_temp.claim((select nid from k where label = 'qmao'),
     tests.at(tests.agenda_day(1) - 3, '20:55', 'America/Manaus'))) as x where x ->> 'channel' = 'push'),
  1,
  'in Manaus, 20h55 local (21h55 in Brasília) is not quiet: it goes'
);
insert into k select 'qmao2', pg_temp.cancel_at('142a0000-0000-4000-8000-00000000000c', null,
  tests.at(tests.agenda_day(1), '10:00', 'America/Manaus'), tests.at(tests.agenda_day(1) - 3, '20:50', 'America/Manaus'), 'qmao2');
select pg_temp.claim((select nid from k where label = 'qmao2'), tests.at(tests.agenda_day(1) - 3, '21:30', 'America/Manaus'));
select results_eq(
  $$ select status::text, next_attempt_at from public.notification_deliveries
     where notification_id = (select nid from k where label = 'qmao2') and channel = 'push' $$,
  $$ values ('queued', tests.at(tests.agenda_day(1) - 2, '08:00', 'America/Manaus')) $$,
  'in Manaus, 21h30 local waits for 8h of Manaus'
);
-- The e-mail keeps spec 005: claimed inside the quiet hours, it goes.
select is(
  (select status::text from public.notification_deliveries
   where notification_id = (select nid from k where label = 'qmao2') and channel = 'email'),
  'sending',
  'the e-mail of the same notice was handed over at 21h30 (no quiet check for the e-mail)'
);

-- The reaper says what it guarantees: idempotent for e-mail, not for push
-- (security review, finding 6).
select matches(
  obj_description('private.reap_stuck_deliveries(timestamptz)'::regprocedure, 'pg_proc'),
  'push may go out twice',
  'the comment of the reaper does not promise idempotency for push'
);

-- ---------------------------------------------------------------------------
-- Only the service role claims and finishes
-- ---------------------------------------------------------------------------
select tests.act_as('14200000-0000-4000-8000-000000000002');
select throws_ok($$ select public.claim_notification_deliveries(1) $$, '42501', null, 'an account cannot claim');
select throws_ok(
  format('select public.finish_notification_delivery(%L, %L)', (select id from f where code = 'sent'), 'sent'),
  '42501', null, 'nor finish'
);
select tests.act_as_anon();
select throws_ok($$ select public.claim_notification_deliveries(1) $$, '42501', null, 'a visitor cannot claim');
select tests.act_as_postgres();
set local role service_role;
select lives_ok($$ select public.claim_notification_deliveries(5) $$, 'the service role claims through the public function');
reset role;

select * from finish();
rollback;
