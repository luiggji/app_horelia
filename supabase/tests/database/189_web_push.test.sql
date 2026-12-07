-- The notices in the browser (spec 010, M8; US-107, FR-043 to FR-046,
-- FR-054, SC-008; research R8 and R9): the subscription is the person's and
-- nobody of a salon reads it; registering is idempotent by the endpoint and
-- passes the endpoint to the account of now; who receives by role (the
-- professional only for her record), never who did it, nothing for what the
-- salon booked, nobody who lost the access or left, nothing for a closed
-- salon; the data with no name, phone nor note of the client; the channel
-- off ends skipped; a browser gone is deleted.
begin;

select plan(25);

select tests.create_user('marta@aviso.test', 'Marta Souza', '18900000-0000-4000-8000-000000000001');
select tests.create_user('julia@aviso.test', 'Júlia Lima', '18900000-0000-4000-8000-000000000002');
select tests.create_user('carla@aviso.test', 'Carla Dias', '18900000-0000-4000-8000-000000000003');
select tests.create_user('bia@aviso.test', 'Bia Rocha', '18900000-0000-4000-8000-000000000004');
select tests.create_client('livia@aviso.test', 'Lívia Santos', '+5543999990000', '18900000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('18900000-0000-4000-8000-000000000001', '189e0000-0000-4000-8000-000000000001');
select tests.add_member('189e0000-0000-4000-8000-000000000001', '18900000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('189e0000-0000-4000-8000-000000000001', 'ana'), '18900000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('189e0000-0000-4000-8000-000000000001', 'bianca'), '18900000-0000-4000-8000-000000000004');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '189e0000-0000-4000-8000-000000000001', h.id from public.holidays h;

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18900000-0000-4000-8000-000000000001'),
  ('julia', '18900000-0000-4000-8000-000000000002'),
  ('carla', '18900000-0000-4000-8000-000000000003'),
  ('bia', '18900000-0000-4000-8000-000000000004'),
  ('livia', '18900000-0000-4000-8000-000000000005'),
  ('salon', '189e0000-0000-4000-8000-000000000001');
create function pg_temp.key(p_seed text) returns text language sql as $$
  select rpad(translate(encode(sha256(convert_to(p_seed, 'UTF8')), 'base64'), '+/=', '-_'), 87, 'A');
$$;
grant execute on function pg_temp.key(text) to public;
create function pg_temp.sub(p_endpoint text, p_label text default 'Chrome no Android') returns jsonb language sql as $$
  select public.register_web_push_subscription(p_endpoint, pg_temp.key(p_endpoint), 'YXV0aHNlY3JldDEy', p_label);
$$;
grant execute on function pg_temp.sub(text, text) to public;
-- The endpoints that would get a notice, by who owns them.
create function pg_temp.targets(p_notification uuid) returns text[] language sql as $$
  select coalesce(array_agg(split_part(t ->> 'endpoint', '/', 6) order by split_part(t ->> 'endpoint', '/', 6)), '{}')
  from private.web_push_targets(p_notification) t;
$$;

-- ---------------------------------------------------------------------------
-- The subscription is the person's (FR-054)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select ok((pg_temp.sub('https://fcm.googleapis.com/fcm/send/marta/1') ->> 'id') is not null, 'the owner subscribes her browser');
select is(
  pg_temp.sub('https://fcm.googleapis.com/fcm/send/marta/1') ->> 'id',
  (select pg_temp.sub('https://fcm.googleapis.com/fcm/send/marta/1') ->> 'id'),
  'subscribing again changes nothing'
);
select throws_ok(
  $$ select public.register_web_push_subscription('http://push.test/x', 'curta', 'x', 'Chrome') $$,
  'P0001', 'invalid_request', 'only an https endpoint with its keys'
);
select throws_ok(
  $$ select count(*) from public.web_push_subscriptions $$,
  '42501', null, 'nobody reads the subscriptions through the API, not even of the salon'
);
select tests.act_as(pg_temp.v('julia'));
select pg_temp.sub('https://fcm.googleapis.com/fcm/send/julia/1');
select tests.act_as(pg_temp.v('carla'));
select pg_temp.sub('https://fcm.googleapis.com/fcm/send/carla/1');
select tests.act_as(pg_temp.v('bia'));
select pg_temp.sub('https://fcm.googleapis.com/fcm/send/bia/1');
-- Another person in the browser of Carla: the endpoint passes to her.
select pg_temp.sub('https://fcm.googleapis.com/fcm/send/carla/2');
select tests.act_as(pg_temp.v('carla'));
select pg_temp.sub('https://fcm.googleapis.com/fcm/send/carla/2');
select tests.act_as_postgres();
select results_eq(
  $$ select profile_id, device_label from public.web_push_subscriptions where endpoint = 'https://fcm.googleapis.com/fcm/send/carla/2' $$,
  $$ values (pg_temp.v('carla'), 'Chrome no Android') $$,
  'one endpoint, one account: the last one that subscribed it'
);
select tests.act_as(pg_temp.v('bia'));
select public.unregister_web_push_subscription('https://fcm.googleapis.com/fcm/send/carla/1');
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.web_push_subscriptions where endpoint = 'https://fcm.googleapis.com/fcm/send/carla/1'),
  1, 'nobody removes the subscription of another person'
);
select tests.act_as(pg_temp.v('carla'));
select public.unregister_web_push_subscription('https://fcm.googleapis.com/fcm/send/carla/1');
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.web_push_subscriptions where profile_id = pg_temp.v('carla')),
  1, 'she removes her own before signing out'
);
select tests.act_as(pg_temp.v('marta'));
select is(
  (select i -> 'done' from jsonb_array_elements(public.get_onboarding_state(pg_temp.v('salon')) -> 'recommended') i
   where i ->> 'item' = 'web_notifications'),
  'true'::jsonb, 'the recommended item of the first steps is done'
);

-- ---------------------------------------------------------------------------
-- Who receives, decided when it goes (FR-043, research R8)
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
update private.notification_channels set enabled = true where channel = 'web_push';
insert into v select 'ana_appt', tests.add_appointment(pg_temp.v('livia'), tests.ref(pg_temp.v('salon'), 'ana'),
  tests.at(tests.agenda_day(1), '10:00'));
insert into v select 'juliana_appt', tests.add_appointment(pg_temp.v('livia'), tests.ref(pg_temp.v('salon'), 'juliana'),
  tests.at(tests.agenda_day(1), '11:00'));
insert into v select 'n_ana', n.id from public.notifications n
  where n.appointment_id = pg_temp.v('ana_appt') and n.kind = 'establishment_new_appointment';
insert into v select 'n_juliana', n.id from public.notifications n
  where n.appointment_id = pg_temp.v('juliana_appt') and n.kind = 'establishment_new_appointment';
select is(
  (select array_agg(d.channel::text || ':' || d.status::text order by d.channel::text) from public.notification_deliveries d
   where d.notification_id = pg_temp.v('n_ana') and d.channel = 'web_push'),
  array['web_push:queued'], 'a new appointment by the client goes to the browsers of the team'
);
select is(pg_temp.targets(pg_temp.v('n_ana')), array['carla', 'julia', 'marta'], 'the owner, the manager and the professional of the appointment');
select is(pg_temp.targets(pg_temp.v('n_juliana')), array['julia', 'marta'], 'a professional never gets the appointment of another');
select results_eq(
  $$ select x - 'starts_at', (x ->> 'starts_at') = private.utc_text(a.starts_at)
     from (select private.web_push_data(pg_temp.v('n_ana')) as x) s, public.appointments a where a.id = pg_temp.v('ana_appt') $$,
  $$ values (jsonb_build_object('kind', 'establishment_new_appointment', 'establishment_id', pg_temp.v('salon'),
       'appointment_id', pg_temp.v('ana_appt'), 'time_zone', 'America/Sao_Paulo', 'service_name', 'Escova'), true) $$,
  'the data: kind, ids, the instant in UTC, the time zone and the service'
);
select ok(
  private.web_push_data(pg_temp.v('n_ana'))::text !~* '(lívia|livia|santos|99999|recado|note|phone)',
  'never the name, the phone nor the note of the client (FR-044)'
);
select results_eq(
  $$ select x ->> 'channel', jsonb_array_length(x -> 'web_push_targets'), x -> 'web_push_data' ->> 'kind',
       (select bool_and(t ? 'subscription_id' and t ? 'endpoint' and t ? 'p256dh' and t ? 'auth')
        from jsonb_array_elements(x -> 'web_push_targets') t)
     from jsonb_array_elements(private.claim_notification_deliveries_at(50, now())) x
     where x ->> 'channel' = 'web_push' and x -> 'web_push_data' ->> 'appointment_id' = pg_temp.v('ana_appt')::text $$,
  $$ values ('web_push', 3, 'establishment_new_appointment', true) $$,
  'the claim hands the function the targets and the data'
);

-- Who did it does not get it: the owner who booked as a client of her salon.
insert into v select 'own_appt', tests.add_appointment(pg_temp.v('marta'), tests.ref(pg_temp.v('salon'), 'ana'),
  tests.at(tests.agenda_day(1), '14:00'));
select is(
  pg_temp.targets((select n.id from public.notifications n where n.appointment_id = pg_temp.v('own_appt')
    and n.kind = 'establishment_new_appointment')),
  array['carla', 'julia'], 'never who did it'
);
-- A cancellation by the client: the same rule, without her.
update public.appointments set status = 'cancelled_by_client', cancelled_at = now(), cancelled_by = pg_temp.v('livia'),
  cancellation_reason = 'other'
where id = pg_temp.v('juliana_appt');
select is(
  pg_temp.targets((select n.id from public.notifications n where n.appointment_id = pg_temp.v('juliana_appt')
    and n.kind = 'establishment_appointment_cancelled')),
  array['julia', 'marta'], 'a cancellation by the client goes to the owner and the manager'
);

-- Losing the access, leaving, the salon closed (FR-046).
update public.memberships set status = 'inactive' where profile_id = pg_temp.v('julia');
select is(pg_temp.targets(pg_temp.v('n_ana')), array['carla', 'marta'], 'whoever lost the access is out, with nothing deleted');
select is(
  (select count(*)::int from public.web_push_subscriptions where profile_id = pg_temp.v('julia')),
  1, 'her subscription stays hers'
);
select tests.act_as(pg_temp.v('carla'));
select public.leave_establishment(pg_temp.v('salon'));
select tests.act_as_postgres();
select is(pg_temp.targets(pg_temp.v('n_ana')), array['marta'], 'whoever left the salon is out');

-- The channel turned off: what was queued ends skipped (SC-008).
update public.notification_deliveries d set status = 'queued'
from public.notifications n where n.id = d.notification_id and d.channel = 'web_push' and n.id = pg_temp.v('n_ana');
update private.notification_channels set enabled = false where channel = 'web_push';
select private.claim_notification_deliveries_at(50, now());
select is(
  (select d.status::text || ':' || d.last_error_code from public.notification_deliveries d
   where d.notification_id = pg_temp.v('n_ana') and d.channel = 'web_push'),
  'skipped:not_configured', 'with the channel off, it ends skipped'
);

-- The salon booked it: no notice to the browsers (spec 008, FR-043).
update private.notification_channels set enabled = true where channel = 'web_push';
insert into v select 'salon_appt', tests.add_record_appointment(
  tests.add_salon_client(pg_temp.v('salon'), 'Dona Cida', '+5543998765432', null, pg_temp.v('marta')),
  tests.ref(pg_temp.v('salon'), 'bianca'), tests.at(tests.agenda_day(1), '15:00'), null, pg_temp.v('marta'));
select is(
  (select count(*)::int from public.notification_deliveries d join public.notifications n on n.id = d.notification_id
   where n.appointment_id = pg_temp.v('salon_appt') and d.channel = 'web_push'),
  0, 'what the salon booked makes no notice to the browsers of the team'
);

-- A closed salon tells nobody.
update public.establishments set status = 'closed' where id = pg_temp.v('salon');
select is(pg_temp.targets(pg_temp.v('n_ana')), '{}'::text[], 'a closed salon tells nobody');

-- ---------------------------------------------------------------------------
-- The outcome of each browser (F86)
-- ---------------------------------------------------------------------------

insert into v select 'w_' || split_part(endpoint, '/', 6), id from public.web_push_subscriptions
where endpoint in ('https://fcm.googleapis.com/fcm/send/marta/1', 'https://fcm.googleapis.com/fcm/send/carla/2', 'https://fcm.googleapis.com/fcm/send/julia/1');
set local role service_role;
select public.finish_web_push_target(pg_temp.v('w_marta'), 'sent');
select public.finish_web_push_target(pg_temp.v('w_carla'), 'gone');
select public.finish_web_push_target(pg_temp.v('w_julia'), 'failed');
reset role;
select results_eq(
  $$ select split_part(endpoint, '/', 6), last_success_at is not null, failure_count from public.web_push_subscriptions order by 1 $$,
  $$ values ('bia', false, 0), ('julia', false, 1), ('marta', true, 0) $$,
  'sent marks the success, gone deletes the browser, failed counts'
);
select throws_ok(
  $$ select public.finish_web_push_target(gen_random_uuid(), 'talvez') $$,
  'P0001', 'invalid_request', 'only sent, gone or failed'
);
select ok(
  has_function_privilege('service_role', 'public.finish_web_push_target(uuid, text)', 'execute')
    and not has_function_privilege('authenticated', 'public.finish_web_push_target(uuid, text)', 'execute')
    and has_function_privilege('authenticated', 'public.register_web_push_subscription(text, text, text, text)', 'execute')
    and not has_function_privilege('anon', 'public.register_web_push_subscription(text, text, text, text)', 'execute')
    and not has_function_privilege('service_role', 'private.web_push_targets(uuid)', 'execute'),
  'the browser registers as the person; the function finishes as the service role'
);

select * from finish();
rollback;
