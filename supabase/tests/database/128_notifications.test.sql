-- Notices (spec 005, FR-045 to FR-050; research R14, R15, R17, R18): who
-- reads, the deliveries and the channels out of the API. The scheduling (M8)
-- and the functions (M6) add their cases below.
begin;

select plan(18);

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
  $$ values ('email', false, 80), ('in_app', true, null), ('push', false, null), ('whatsapp', false, null) $$,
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

select * from finish();
rollback;
