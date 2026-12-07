-- Notices (spec 005, FR-045 to FR-050; research R14, R15, R17, R18): who
-- reads, the deliveries and the channels out of the API. The scheduling (M8)
-- and the functions (M6) add their cases below.
begin;

select plan(59);

select tests.create_user('dona@avisos.test', 'Dona Avisos', '12800000-0000-4000-8000-000000000001');
select tests.create_client('maria@avisos.test', 'Maria Avisos', '+5543990000031', '12800000-0000-4000-8000-000000000002');
select tests.create_client('joana@avisos.test', 'Joana Avisos', '+5543990000032', '12800000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('12800000-0000-4000-8000-000000000001', '128a0000-0000-4000-8000-00000000000a');

insert into public.notifications (id, establishment_id, audience, recipient_profile_id, kind, deliver_at, status, delivered_at, title, body, dedupe_key)
values
  ('12800000-0000-4000-8000-0000000000a1', '128a0000-0000-4000-8000-00000000000a', 'client', '12800000-0000-4000-8000-000000000002',
   'appointment_confirmed', now(), 'delivered', now(), 'Horário confirmado', 'Texto', 'probe:1'),
  ('12800000-0000-4000-8000-0000000000a2', '128a0000-0000-4000-8000-00000000000a', 'client', '12800000-0000-4000-8000-000000000002',
   'appointment_reminder', now() + interval '1 day', 'scheduled', null, null, null, 'probe:2'),
  ('12800000-0000-4000-8000-0000000000a3', '128a0000-0000-4000-8000-00000000000a', 'client', '12800000-0000-4000-8000-000000000003',
   'appointment_confirmed', now(), 'delivered', now(), 'Horário confirmado', 'Texto', 'probe:3'),
  ('12800000-0000-4000-8000-0000000000a4', '128a0000-0000-4000-8000-00000000000a', 'establishment', null,
   'establishment_new_appointment', now(), 'delivered', now(), 'Novo horário', 'Texto', 'probe:4');
insert into public.notification_deliveries (notification_id, establishment_id, channel)
values ('12800000-0000-4000-8000-0000000000a1', '128a0000-0000-4000-8000-00000000000a', 'email');

select throws_ok(
  $$ insert into public.notifications (establishment_id, audience, recipient_profile_id, kind, deliver_at, dedupe_key)
     values ('128a0000-0000-4000-8000-00000000000a', 'client', '12800000-0000-4000-8000-000000000002', 'appointment_confirmed', now(), 'probe:1') $$,
  '23505', null,
  'the same dedupe key is never written twice'
);
select throws_ok(
  $$ insert into public.notifications (establishment_id, audience, kind, deliver_at, dedupe_key)
     values ('128a0000-0000-4000-8000-00000000000a', 'client', 'appointment_confirmed', now(), 'probe:5') $$,
  '23514', null,
  'a notice for a client names her'
);
select results_eq(
  $$ select channel, enabled, daily_cap from private.notification_channels order by channel $$,
  $$ values ('email', false, 80), ('in_app', true, null), ('push', false, null), ('web_push', false, null),
       ('whatsapp', false, null) $$,
  'only the list of the app is on; e-mail waits with a cap of 80 a day (Q2)'
);

select tests.act_as('12800000-0000-4000-8000-000000000002');
select results_eq(
  $$ select id from public.notifications $$,
  $$ values ('12800000-0000-4000-8000-0000000000a1'::uuid) $$,
  'a client reads only her own notices already delivered'
);
select throws_ok(
  $$ select * from public.notification_deliveries $$,
  '42501', null,
  'no account reads the deliveries'
);
select throws_ok(
  $$ select * from private.notification_channels $$,
  '42501', null,
  'nor the channels'
);
select throws_ok(
  $$ update public.notifications set read_at = now() $$,
  '42501', null,
  'marking as read is only by function'
);
select tests.act_as('12800000-0000-4000-8000-000000000001');
select is_empty(
  $$ select * from public.notifications $$,
  'the notices for the salon have no read through the API'
);
select tests.act_as('12800000-0000-4000-8000-000000000002');
select is_empty(
  $$ select * from public.profile_notification_preferences $$,
  'with no saved preference, there is no row'
);

-- ---------------------------------------------------------------------------
-- M6: preferences, channels, the list, the count and reading
-- ---------------------------------------------------------------------------
select tests.act_as('12800000-0000-4000-8000-000000000002');
select is(public.get_notification_preferences() ->> 'reminder_lead', 'hours_24', 'the default lead is 24 h');
select is(public.save_notification_preferences('hours_2') ->> 'reminder_lead', 'hours_2', 'she saves another');
select is(public.get_notification_preferences() ->> 'reminder_lead', 'hours_2', 'and reads it back');
select is(
  public.get_notification_channels(),
  '{"in_app": true, "email": false, "whatsapp": false, "push": false}'::jsonb,
  'the channels on: only the list of the app'
);
select results_eq(
  $$ select x ->> 'id', x ->> 'title', (x ->> 'read')::boolean, x ->> 'place_slug' is not null
     from jsonb_array_elements(public.list_my_notifications()) as x $$,
  $$ values ('12800000-0000-4000-8000-0000000000a1', 'Horário confirmado', false, true) $$,
  'the list has only her delivered notices'
);
select is(public.count_my_unread_notifications(), 1, 'one unread');
select lives_ok($$ select public.mark_notification_read('12800000-0000-4000-8000-0000000000a1') $$, 'she reads it');
select is(public.count_my_unread_notifications(), 0, 'none unread; reading again is not an error');
select throws_ok(
  $$ select public.mark_notification_read('12800000-0000-4000-8000-0000000000a3') $$,
  'P0002', 'not_found', 'a notice of another client is not_found'
);
select tests.act_as_postgres();



-- ---------------------------------------------------------------------------
-- M8: the notices born from an appointment (data-model.md, "Avisos")
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '128a0000-0000-4000-8000-00000000000a', h.id from public.holidays h;
create temp table n on commit drop as
select tests.add_appointment('12800000-0000-4000-8000-000000000003', tests.ref('128a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(tests.agenda_day(1), '15:00'), null, null, 'confirmed', 'RECADO_ISCA_7f3a') as id;
create function pg_temp.kinds(p_id uuid) returns text[] language sql as $$
  select array_agg(x.kind::text || ':' || x.status::text order by x.kind::text, x.status::text)
  from public.notifications x where x.appointment_id = p_id $$;

select is(
  pg_temp.kinds((select id from n)),
  array['appointment_confirmed:delivered', 'appointment_reminder:scheduled', 'establishment_new_appointment:delivered'],
  'a new appointment: "Horário confirmado" and the notice to the salon delivered, the reminder scheduled'
);
select results_eq(
  $$ select title, body like 'Escova com Ana Paula, % · Studio Bela Flor.%' from public.notifications
     where appointment_id = (select id from n) and kind = 'appointment_confirmed' $$,
  $$ values ('Horário confirmado', true) $$,
  'the text names the services, who serves and the salon, in pt-BR'
);
select is(
  (select deliver_at from public.notifications where appointment_id = (select id from n) and kind = 'appointment_reminder'),
  tests.at(tests.agenda_day(1), '15:00') - interval '24 hours',
  'the reminder goes 24 h before by default'
);
select is(
  (select count(*)::int from public.notifications
   where appointment_id = (select id from n) and (payload::text || coalesce(body, '')) like '%RECADO_ISCA_7f3a%'),
  0,
  'no notice carries the note of the client (FR-049)'
);
select is(
  (select audience::text || ':' || coalesce(recipient_profile_id::text, '-') from public.notifications
   where appointment_id = (select id from n) and kind = 'establishment_new_appointment'),
  'establishment:-',
  'the notice to the salon names no client (P9)'
);

-- A new lead: the reminder is scheduled again, the old one cancelled.
update public.appointments set reminder_lead = 'hours_2' where id = (select id from n);
select results_eq(
  $$ select deliver_at, status::text from public.notifications
     where appointment_id = (select id from n) and kind = 'appointment_reminder' order by deliver_at $$,
  $$ values (tests.at(tests.agenda_day(1), '15:00') - interval '24 hours', 'cancelled'),
            (tests.at(tests.agenda_day(1), '15:00') - interval '2 hours', 'scheduled') $$,
  'changing the lead cancels the reminder and schedules the new one'
);

-- Reschedule: the salon is told, the reminder follows the new time.
update public.appointment_items set starts_at = starts_at + interval '1 day', ends_at = ends_at + interval '1 day'
where appointment_id = (select id from n);
update public.appointments set starts_at = starts_at + interval '1 day', ends_at = ends_at + interval '1 day'
where id = (select id from n);
select is(
  (select deliver_at from public.notifications
   where appointment_id = (select id from n) and kind = 'appointment_reminder' and status = 'scheduled'),
  tests.at(tests.agenda_day(1) + 1, '15:00') - interval '2 hours',
  'a reschedule schedules the reminder of the new time'
);
select ok(
  (select body like '%passou de%para%' from public.notifications
   where appointment_id = (select id from n) and kind = 'establishment_appointment_rescheduled'),
  'and tells the salon the old and the new time'
);

-- Cancel by the salon: the client is told, neutral, never the reason.
select private.set_audit_context('owner', 'Motivo interno secreto');
update public.appointments set status = 'cancelled_by_establishment' where id = (select id from n);
select private.clear_audit_context();
select is(
  (select count(*)::int from public.notifications
   where appointment_id = (select id from n) and kind = 'appointment_reminder' and status = 'scheduled'),
  0,
  'a cancelled appointment never gets its reminder'
);
select is(
  (select recipient_profile_id from public.notifications
   where appointment_id = (select id from n) and kind = 'appointment_cancelled_by_establishment'),
  '12800000-0000-4000-8000-000000000003'::uuid,
  'the client is told the salon cancelled'
);
select is(
  (select count(*)::int from public.notifications where (payload::text || coalesce(body, '')) like '%secreto%'),
  0,
  'never with the internal reason'
);

-- Cancel by the client: the salon is told, with "fora do prazo".
create temp table n2 on commit drop as
select tests.add_appointment('12800000-0000-4000-8000-000000000003', tests.ref('128a0000-0000-4000-8000-00000000000a', 'juliana'),
  tests.at(tests.agenda_day(1), '10:00')) as id;
update public.appointments set status = 'cancelled_by_client', cancelled_late = true where id = (select id from n2);
select ok(
  (select body like '%fora do prazo%' from public.notifications
   where appointment_id = (select id from n2) and kind = 'establishment_appointment_cancelled'),
  'a cancel by the client tells the salon, with "fora do prazo"'
);

-- No show tells the client nothing.
create temp table n3 on commit drop as
select tests.add_appointment('12800000-0000-4000-8000-000000000003', tests.ref('128a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(tests.agenda_day(1), '10:00')) as id;
update public.appointments set status = 'no_show' where id = (select id from n3);
select is(
  pg_temp.kinds((select id from n3)),
  array['appointment_confirmed:delivered', 'appointment_reminder:cancelled', 'establishment_new_appointment:delivered'],
  'no show: the reminder is cancelled and the client is told nothing'
);

-- ---------------------------------------------------------------------------
-- M8: the reminder by Q8 and the quiet hours, with the clock fixed
-- ---------------------------------------------------------------------------
create temp table q on commit drop as
select tests.add_appointment('12800000-0000-4000-8000-000000000002', tests.ref('128a0000-0000-4000-8000-00000000000a', 'juliana'),
  tests.at(tests.agenda_day(2), '15:00')) as id15,
  tests.add_appointment('12800000-0000-4000-8000-000000000002', tests.ref('128a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(tests.agenda_day(3), '08:15')) as id0815;
create function pg_temp.reminder_at(p_id uuid, p_now timestamptz) returns timestamptz language plpgsql as $$
  declare v_id uuid := private.schedule_reminder(p_id, p_now);
  begin
    return (select deliver_at from public.notifications where id = v_id);
  end $$;
select is(
  pg_temp.reminder_at((select id15 from q), tests.at(tests.agenda_day(2), '05:00')),
  tests.at(tests.agenda_day(2), '09:00'),
  'booked 10 h before: the 24 h passed, the reminder goes 6 h before'
);
select is(
  pg_temp.reminder_at((select id15 from q), tests.at(tests.agenda_day(2), '14:40')),
  null,
  'with less than 30 min left there is no reminder'
);
update public.appointments set reminder_lead = 'hours_2' where id = (select id0815 from q);
select is(
  pg_temp.reminder_at((select id0815 from q), tests.at(tests.agenda_day(3) - 2, '12:00')),
  tests.at(tests.agenda_day(3) - 1, '20:00'),
  'at 8h15 with 2 h: 6h15 is quiet, 8h leaves no 30 min, so 20h of the eve'
);
update public.appointments set reminder_lead = 'hours_24' where id = (select id0815 from q);
select is(
  pg_temp.reminder_at((select id0815 from q), tests.at(tests.agenda_day(3) - 1, '22:00')),
  null,
  'booked at 22h for 8h15: both ways out are past, no reminder (research R15)'
);
select is(
  private.quiet_hours_adjust('128a0000-0000-4000-8000-00000000000a', tests.at(tests.agenda_day(2), '22:30'),
    tests.agenda_day(2) + 3, tests.at(tests.agenda_day(2), '22:30')),
  tests.at(tests.agenda_day(2) + 1, '08:00'),
  'a notice about another day found at 22h30 goes at 8h'
);
select is(
  private.quiet_hours_adjust('128a0000-0000-4000-8000-00000000000a', tests.at(tests.agenda_day(2), '07:00'),
    tests.agenda_day(2), tests.at(tests.agenda_day(2), '07:00')),
  tests.at(tests.agenda_day(2), '07:00'),
  'about the same day, at once'
);

-- ---------------------------------------------------------------------------
-- M8: delivery, channels, the daily cap, retries (service role only)
-- ---------------------------------------------------------------------------
select ok(
  private.deliver_due_notifications(tests.at(tests.agenda_day(2), '09:01')) >= 1,
  'the job of the minute delivers what is due'
);
select is(
  (select count(*)::int from public.notification_deliveries),
  1,
  'with the e-mail off, no delivery outside the app (only the one written by hand above)'
);
delete from public.notification_deliveries;
select private.set_notification_channel('email', true, 1);
create temp table q2 on commit drop as
select tests.add_appointment('12800000-0000-4000-8000-000000000002', tests.ref('128a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(tests.agenda_day(4), '10:00')) as id;
select is(
  (select count(*)::int from public.notification_deliveries d join public.notifications x on x.id = d.notification_id
   where x.appointment_id = (select id from q2) and d.channel = 'email' and d.status = 'queued'),
  2,
  'with the e-mail on, each delivered notice gets an e-mail to send'
);
set local role service_role;
create temp table claimed on commit drop as select public.claim_notification_deliveries(10) as j;
reset role;
select is(
  (select jsonb_array_length(j) from claimed),
  1,
  'the Edge Function claims up to the daily cap'
);
select is(
  (select count(*)::int from public.notification_deliveries where last_error_code = 'daily_cap'),
  1,
  'and the one over the cap is skipped with daily_cap'
);
set local role service_role;
select public.finish_notification_delivery(((select j from claimed) -> 0 ->> 'delivery_id')::uuid, 'failed', null, 'resend_429');
reset role;
select results_eq(
  format($$ select status::text, attempts::int, next_attempt_at > now() + interval '50 seconds'
            from public.notification_deliveries where id = %L $$, (select j from claimed) -> 0 ->> 'delivery_id'),
  $$ values ('queued', 1, true) $$,
  'a failure goes back to the queue, a minute later'
);
select ok(
  (select case j -> 0 ->> 'audience' when 'client' then j -> 0 ->> 'to' = 'maria@avisos.test'
     else j -> 0 ->> 'to' = 'contato@example.com' end from claimed),
  'the address is read at the moment: the account of the client, or the contact of the salon'
);
select tests.act_as('12800000-0000-4000-8000-000000000002');
select throws_ok(
  $$ select public.claim_notification_deliveries(1) $$,
  '42501', null,
  'only the service role claims'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Spec 006, M3: the e-mail respects the preferences of the client (Q4), the
-- claim checks them again, hands over the attempts, and the daily cap of
-- the e-mail never counts push.
-- ---------------------------------------------------------------------------
update private.notification_channels set daily_cap = 80 where channel = 'email';
create function pg_temp.notice128(p_kind public.notification_kind, p_label text) returns uuid language sql as $$
  select private.notify(p_kind, '128a0000-0000-4000-8000-00000000000a', '12800000-0000-4000-8000-000000000002', null, null,
    now(), jsonb_build_object('establishment_name', 'Studio Bela Flor', 'local_date', current_date + 1, 'period_label', 'manhã',
      'starts_at', now() + interval '1 day'), 'spec006:128:' || p_label, now()) $$;
create function pg_temp.email128(p_notification uuid) returns text language sql as $$
  select coalesce((select d.status::text || coalesce(':' || d.last_error_code, '') from public.notification_deliveries d
    where d.notification_id = p_notification and d.channel = 'email'), 'none') $$;
create function pg_temp.claim128(p_notification uuid) returns jsonb language plpgsql as $$
  begin
    update public.notification_deliveries set status = 'skipped', last_error_code = 'test_parked'
    where status = 'queued' and notification_id <> p_notification;
    return private.claim_notification_deliveries_at(50, now());
  end $$;
create temp table e128 (label text primary key, nid uuid) on commit drop;

select tests.act_as('12800000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', false);
select tests.act_as_postgres();
insert into e128 select 'off', pg_temp.notice128('appointment_confirmed', 'off');
select is(pg_temp.email128((select nid from e128 where label = 'off')), 'none', 'her e-mail off: no e-mail is born');
select results_eq(
  $$ select status::text, title from public.notifications where id = (select nid from e128 where label = 'off') $$,
  $$ values ('delivered', 'Horário confirmado') $$,
  'and the notice is still in the list of the app'
);
select tests.act_as('12800000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', true);
select public.set_notification_preference('waitlist_opening', false);
select tests.act_as_postgres();
insert into e128 select 'type', pg_temp.notice128('waitlist_opening', 'type');
select is(pg_temp.email128((select nid from e128 where label = 'type')), 'none', 'the type of the opening off: no e-mail');
select is((select status::text from public.notifications where id = (select nid from e128 where label = 'type')), 'delivered',
  'and the opening is still in the list of the app (Q4)');
select tests.act_as('12800000-0000-4000-8000-000000000002');
select public.set_notification_preference('waitlist_opening', true);
select tests.act_as_postgres();

insert into e128 select 'later', pg_temp.notice128('appointment_confirmed', 'later');
select is(pg_temp.email128((select nid from e128 where label = 'later')), 'queued', 'with her e-mail on, the e-mail is born');
select tests.act_as('12800000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', false);
select tests.act_as_postgres();
select pg_temp.claim128((select nid from e128 where label = 'later'));
select tests.act_as('12800000-0000-4000-8000-000000000002');
select public.set_notification_preference('email', true);
select tests.act_as_postgres();
select is(pg_temp.email128((select nid from e128 where label = 'later')), 'skipped:preference_off',
  'her e-mail switched off before the claim: preference_off');

-- Two pushes already sent today, and an e-mail cap of 1.
update private.notification_channels set daily_cap = 1 where channel = 'email';
update public.notification_deliveries set status = 'skipped' where channel = 'email' and status in ('sending', 'sent');
insert into public.notification_deliveries (notification_id, establishment_id, channel, status, sent_at)
select n.id, n.establishment_id, 'push', 'sent', now() from public.notifications n
where n.status = 'delivered' and n.audience = 'client'
  and not exists (select 1 from public.notification_deliveries d where d.notification_id = n.id and d.channel = 'push')
limit 2;
insert into e128 select 'cap', pg_temp.notice128('appointment_confirmed', 'cap');
create temp table c128 on commit drop as
select x as item from jsonb_array_elements(pg_temp.claim128((select nid from e128 where label = 'cap'))) as x;
select is((select count(*)::int from c128 where item ->> 'channel' = 'email'), 1,
  'the pushes sent today do not count in the daily cap of the e-mail');
select results_eq(
  $$ select (item ->> 'attempts')::int, item ->> 'to', item ? 'devices' from c128 where item ->> 'channel' = 'email' $$,
  $$ values (0, 'maria@avisos.test', false) $$,
  'the e-mail item carries the attempts, the address read at the moment, and no devices'
);

-- Spec 007, M7: the two kinds of the reviews go through the same delivery.
-- One that no longer holds is cancelled instead of delivered, so neither the
-- list nor a channel gets it; the kinds of specs 005 and 006 above kept
-- their cases.
insert into e128 select 'replied', pg_temp.notice128('review_replied', 'replied');
select results_eq(
  $$ select status::text, title from public.notifications where id = (select nid from e128 where label = 'replied') $$,
  $$ values ('cancelled'::text, null::text) $$,
  'review_replied without a reply that exists is cancelled at the delivery'
);
insert into e128 select 'invited', pg_temp.notice128('review_invitation', 'invited');
select is((select status::text from public.notifications where id = (select nid from e128 where label = 'invited')), 'cancelled',
  'review_invitation without a completed visit is cancelled at the delivery');
select is(pg_temp.email128((select nid from e128 where label = 'replied')) || ' ' || pg_temp.email128((select nid from e128 where label = 'invited')),
  'none none', 'and neither gets an e-mail');

-- Spec 008, M3: an appointment of a record without an account (written here
-- as the salon would) makes no notice of a client, no reminder, and the
-- salon's cancel tells nobody.
select tests.act_as_postgres();
create temp table r008 on commit drop as
select tests.add_record_appointment(
  tests.add_salon_client('128a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'),
  tests.ref('128a0000-0000-4000-8000-00000000000a', 'bianca'), tests.at(tests.agenda_day(6), '15:00'), null,
  '12800000-0000-4000-8000-000000000001') as id;
grant select on r008 to public;
select tests.act_as('12800000-0000-4000-8000-000000000001');
select public.cancel_appointment_by_establishment((select id from r008), 'Imprevisto') is not null;
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = (select id from r008)
     and (n.audience = 'client' or n.kind in ('appointment_reminder', 'appointment_confirmed', 'appointment_cancelled_by_establishment'))),
  0,
  'spec 008: without an account, no notice of a client is born, and none becomes a notice of the salon'
);

-- Spec 008, M7: what the salon books for a client with an account tells her
-- ("Horário marcado pelo salão") and never the salon.
select tests.act_as_postgres();
insert into public.clients (establishment_id, profile_id) values ('128a0000-0000-4000-8000-00000000000a', '12800000-0000-4000-8000-000000000003')
on conflict (establishment_id, profile_id) do nothing;
select tests.claims_as('12800000-0000-4000-8000-000000000001');
create temp table r008b on commit drop as
select (private.salon_book_at('128a0000-0000-4000-8000-00000000000a',
  (select c.id from public.clients c where c.establishment_id = '128a0000-0000-4000-8000-00000000000a' and c.profile_id = '12800000-0000-4000-8000-000000000003'),
  jsonb_build_array(jsonb_build_object('service_id', tests.ref('128a0000-0000-4000-8000-00000000000a', 'escova'),
    'staff_member_id', tests.ref('128a0000-0000-4000-8000-00000000000a', 'juliana'))),
  null, tests.agenda_day(7), '16:00', true, true, gen_random_uuid(), null, now()) -> 'appointment' ->> 'id')::uuid as id;
select tests.act_as_postgres();
select is(
  (select array_agg(n.kind::text order by n.kind::text) from public.notifications n where n.appointment_id = (select id from r008b)),
  array['appointment_booked_by_establishment', 'appointment_reminder'],
  'spec 008: booked by the salon, the client is told and reminded'
);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = (select id from r008b) and n.audience = 'establishment'),
  0,
  'spec 008: and the salon is never told of what its team booked'
);

select * from finish();
rollback;
