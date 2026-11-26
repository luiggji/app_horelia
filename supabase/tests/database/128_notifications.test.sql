-- Notices (spec 005, FR-045 to FR-050; research R14, R15, R17, R18): who
-- reads, the deliveries and the channels out of the API. The scheduling (M8)
-- and the functions (M6) add their cases below.
begin;

select plan(9);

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

select * from finish();
rollback;
