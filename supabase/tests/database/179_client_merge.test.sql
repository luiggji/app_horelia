-- Joining a record without an account to the record of an account (spec
-- 008, M8; US-086; research R13; FR-023, FR-024): only the suggested pair,
-- by the owner or the manager; one open request; 7 days and the expiry
-- computed; 30 days after a refusal or an expiry; the numbers without detail;
-- the acceptance moves the appointments, joins the notes, points the old
-- record to the new one and turns on her reminders; the refusal changes
-- nothing; a phone changed meanwhile refuses; another account never reaches
-- the request.
begin;

select plan(32);

select tests.create_user('dona@juntar.test', 'Dona Juntar', '17900000-0000-4000-8000-000000000001');
select tests.create_user('carla@juntar.test', 'Carla Recepção', '17900000-0000-4000-8000-000000000002');
select tests.create_user('bianca@juntar.test', 'Bianca Unhas', '17900000-0000-4000-8000-000000000003');
select tests.create_client('livia@juntar.test', 'Lívia Santos', '+5543999990000', '17900000-0000-4000-8000-000000000004');
select tests.create_client('marta@juntar.test', 'Marta Lima', '+5543999990001', '17900000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('17900000-0000-4000-8000-000000000001', '179a0000-0000-4000-8000-00000000000a', 'Studio Bela Flor');
select tests.add_member('179a0000-0000-4000-8000-00000000000a', '17900000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('179a0000-0000-4000-8000-00000000000a', 'bianca'), '17900000-0000-4000-8000-000000000003');
update public.establishments set district = 'Centro', city = 'Santo Antônio da Platina' where id = '179a0000-0000-4000-8000-00000000000a';
insert into public.profile_notification_preferences (profile_id, reminder_lead) values ('17900000-0000-4000-8000-000000000004', 'hours_2');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '179a0000-0000-4000-8000-00000000000a'),
  ('owner', '17900000-0000-4000-8000-000000000001'),
  ('manager', '17900000-0000-4000-8000-000000000002'),
  ('bianca_login', '17900000-0000-4000-8000-000000000003'),
  ('livia', '17900000-0000-4000-8000-000000000004'),
  ('marta', '17900000-0000-4000-8000-000000000005'),
  ('ana', tests.ref('179a0000-0000-4000-8000-00000000000a', 'ana')),
  ('bianca', tests.ref('179a0000-0000-4000-8000-00000000000a', 'bianca'));
-- The record of her account (one visit and a note) and the record of paper
-- with her phone (two visits with Bianca, one time to come with Ana, a note).
select tests.add_appointment('17900000-0000-4000-8000-000000000004', tests.ref('179a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(tests.agenda_day(-1), '15:00'), null, null, 'completed');
insert into v select 'linked', c.id from public.clients c where c.establishment_id = '179a0000-0000-4000-8000-00000000000a' and c.profile_id = '17900000-0000-4000-8000-000000000004';
insert into public.clients (establishment_id, profile_id) values ('179a0000-0000-4000-8000-00000000000a', '17900000-0000-4000-8000-000000000005');
insert into v select 'marta_record', c.id from public.clients c where c.establishment_id = '179a0000-0000-4000-8000-00000000000a' and c.profile_id = '17900000-0000-4000-8000-000000000005';
insert into v values ('paper', tests.add_salon_client('179a0000-0000-4000-8000-00000000000a', 'Lívia (caderno)', '+5543999990000'));
insert into v values ('other_paper', tests.add_salon_client('179a0000-0000-4000-8000-00000000000a', 'Outra Pessoa', '+5543998760001'));
select tests.add_record_appointment((select id from v where k = 'paper'), tests.ref('179a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(tests.agenda_day(-3), '10:00'), null, '17900000-0000-4000-8000-000000000001', 'completed');
select tests.add_record_appointment((select id from v where k = 'paper'), tests.ref('179a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(tests.agenda_day(-2), '10:00'), null, '17900000-0000-4000-8000-000000000001', 'completed', 'traz o próprio esmalte');
insert into v select 'future', tests.add_record_appointment((select id from v where k = 'paper'), tests.ref('179a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(tests.agenda_day(8), '10:00'), null, '17900000-0000-4000-8000-000000000001');
insert into public.client_notes (client_id, establishment_id, body) values
  ((select id from v where k = 'linked'), '179a0000-0000-4000-8000-00000000000a', 'Chega cedo.'),
  ((select id from v where k = 'paper'), '179a0000-0000-4000-8000-00000000000a', 'Gosta de café.');
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
create function pg_temp.t0() returns timestamptz language sql stable as $$ select tests.at(tests.agenda_day(1) - 2, '10:00') $$;
grant execute on function pg_temp.t0() to public;
create temp table req (k text primary key, id uuid);
grant all on req to public;

-- ---------------------------------------------------------------------------
-- Asking
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('bianca_login'));
select is(
  tests.error_message(format('select private.request_client_merge_at(%L, %L, %L)', pg_temp.v('paper'), pg_temp.v('linked'), pg_temp.t0())),
  'forbidden',
  'the professional does not ask a merge'
);
select tests.claims_as(pg_temp.v('manager'));
select results_eq(
  $$ select tests.error_message(format('select private.request_client_merge_at(%L, %L, %L)', u, l, pg_temp.t0()))
     from (values (pg_temp.v('other_paper'), pg_temp.v('linked')), (pg_temp.v('paper'), pg_temp.v('other_paper')),
                  (pg_temp.v('paper'), pg_temp.v('marta_record')), (pg_temp.v('linked'), pg_temp.v('paper'))) as t (u, l) $$,
  $$ values ('merge_not_suggested'), ('merge_not_suggested'), ('merge_not_suggested'), ('merge_not_suggested') $$,
  'only the suggested pair: phones that differ, two records without an account, another account, the pair reversed'
);
select is(
  private.request_client_merge_at(pg_temp.v('paper'), pg_temp.v('linked'), pg_temp.t0()),
  jsonb_build_object('merge', jsonb_build_object('state', 'pending', 'expires_at', pg_temp.t0() + interval '7 days')),
  'the manager asks the merge of the suggested pair, for 7 days'
);
insert into req select 'r1', r.id from public.client_merge_requests r where r.unlinked_client_id = pg_temp.v('paper');
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)::jsonb
     from (select format('select private.request_client_merge_at(%L, %L, %L)', pg_temp.v('paper'), pg_temp.v('linked'), pg_temp.t0() + interval '1 day') as q) as x $$,
  $$ values ('merge_request_open', jsonb_build_object('expires_at', pg_temp.t0() + interval '7 days')) $$,
  'one open request per record'
);
select tests.act_as_postgres();
select results_eq(
  $$ select n.kind::text, n.recipient_profile_id, n.payload ->> 'merge_request_id', (n.payload ->> 'completed_count')::int,
            (n.payload ->> 'upcoming_count')::int, (n.payload ->> 'expires_at')::timestamptz
     from public.notifications n where n.dedupe_key = 'merge_request:' || (select id from req where k = 'r1') $$,
  $$ values ('client_merge_request', pg_temp.v('livia'), (select id from req where k = 'r1')::text, 2, 1, pg_temp.t0() + interval '7 days') $$,
  'the account is told, with the numbers only'
);
select private.deliver_notification(n.id, n.deliver_at) from public.notifications n
where n.dedupe_key = 'merge_request:' || (select id from req where k = 'r1') and n.status = 'scheduled';
select is(
  (select n.body from public.notifications n where n.dedupe_key = 'merge_request:' || (select id from req where k = 'r1')),
  'Studio Bela Flor quer juntar o seu histórico de lá à sua conta: 2 atendimentos e 1 horário marcado. Você decide até '
    || regexp_replace(private.format_local_day(private.local_date(pg_temp.t0() + interval '7 days', 'America/Sao_Paulo')), '^[^,]+, ', '') || '.',
  'the text of the request'
);
select ok(
  (select private.push_data(n) ->> 'merge_request_id' = (select id from req where k = 'r1')::text
     and private.push_data(n) ->> 'expires_at' = private.utc_text(pg_temp.t0() + interval '7 days')
   from public.notifications n where n.dedupe_key = 'merge_request:' || (select id from req where k = 'r1')),
  'the push carries the request and the end of its 7 days'
);
select is(
  (select count(*)::int from public.audit_log l where l.record_id = pg_temp.v('paper') and l.action = 'client.merge_requested'
     and l.actor_capacity = 'manager'),
  1,
  'the history records the request as the manager'
);

-- ---------------------------------------------------------------------------
-- What the client reads
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('livia'));
select results_eq(
  $$ select r ->> 'state', (r -> 'establishment') - array['address_line', 'initials', 'accent_color'], (r ->> 'completed_count')::int, (r ->> 'upcoming_count')::int, r ->> 'answered_at', r ->> 'timezone'
     from (select private.merge_request_at((select id from req where k = 'r1'), pg_temp.t0() + interval '1 day') as r) as x $$,
  $$ values ('pending', jsonb_build_object('id', pg_temp.v('salon'), 'name', 'Studio Bela Flor', 'logo_path', null, 'district', 'Centro',
             'city', 'Santo Antônio da Platina'), 2, 1, null::text, 'America/Sao_Paulo') $$,
  'she reads the request: the salon, the numbers, no detail'
);
-- The top of CLI-47 as the board draws it (CLI-47 follow-up): the street
-- and number with the district, the initials and the color of the salon.
select results_eq(
  $$ select e ->> 'address_line', e ->> 'initials', e ->> 'accent_color'
     from (select private.merge_request_at((select id from req where k = 'r1'), pg_temp.t0() + interval '1 day') -> 'establishment' as e) as x $$,
  $$ values ('Rua das Flores, 100 · Centro', 'SF', '#B63B64') $$,
  'the street and number with the district, the initials suggested from the name and the color of the salon'
);
select tests.act_as_postgres();
create temp table place_before as
select street, street_number from public.establishments where id = pg_temp.v('salon');
update public.establishments set street = 'Rua das Acácias', street_number = '120', initials = 'BF', accent_color = '#2F6B4F'
where id = pg_temp.v('salon');
select tests.claims_as(pg_temp.v('livia'));
select results_eq(
  $$ select e ->> 'address_line', e ->> 'initials', e ->> 'accent_color'
     from (select private.merge_request_at((select id from req where k = 'r1'), pg_temp.t0() + interval '1 day') -> 'establishment' as e) as x $$,
  $$ values ('Rua das Acácias, 120 · Centro', 'BF', '#2F6B4F') $$,
  'another address, the initials the salon chose and its new color'
);
select tests.act_as_postgres();
update public.establishments set kind = 'home_service' where id = pg_temp.v('salon');
select tests.claims_as(pg_temp.v('livia'));
select is(
  private.merge_request_at((select id from req where k = 'r1'), pg_temp.t0() + interval '1 day') -> 'establishment' -> 'address_line',
  'null'::jsonb,
  'whoever goes to the client shows no street, as on the profile of the place'
);
select tests.act_as_postgres();
update public.establishments e set kind = 'salon', street = b.street, street_number = b.street_number, initials = null,
  accent_color = '#B63B64'
from place_before b where e.id = pg_temp.v('salon');
select tests.claims_as(pg_temp.v('livia'));
select is(
  private.merge_request_at((select id from req where k = 'r1'), pg_temp.t0() + interval '7 days 1 minute') ->> 'state',
  'expired',
  'past 7 days it is expired, without any job'
);
select tests.claims_as(pg_temp.v('marta'));
select results_eq(
  $$ select tests.error_message(format('select private.merge_request_at(%L, %L)', (select id from req where k = 'r1'), pg_temp.t0())),
            tests.error_message(format('select private.answer_merge_request_at(%L, true, %L)', (select id from req where k = 'r1'), pg_temp.t0())) $$,
  $$ values ('not_found', 'not_found') $$,
  'another account neither reads nor answers it'
);

-- ---------------------------------------------------------------------------
-- Declined, then too soon, then asked again 30 days later
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('livia'));
select is(
  private.answer_merge_request_at((select id from req where k = 'r1'), false, pg_temp.t0() + interval '1 day'),
  '{"state": "declined", "moved_appointments": 0}'::jsonb,
  'she declines'
);
select results_eq(
  $$ select private.answer_merge_request_at((select id from req where k = 'r1'), false, pg_temp.t0() + interval '2 days'),
            tests.error_message(q), tests.error_detail(q)
     from (select format('select private.answer_merge_request_at(%L, true, %L)', (select id from req where k = 'r1'), pg_temp.t0() + interval '2 days') as q) as x $$,
  $$ values ('{"state": "declined", "moved_appointments": 0}'::jsonb, 'merge_request_answered', 'declined') $$,
  'the same answer again answers the same; another answer is refused with the state'
);
select tests.act_as_postgres();
select results_eq(
  $$ select count(*)::int from public.appointments a where a.client_id = pg_temp.v('paper') $$,
  $$ values (3) $$,
  'the refusal moves nothing'
);
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)::jsonb
     from (select format('select private.request_client_merge_at(%L, %L, %L)', pg_temp.v('paper'), pg_temp.v('linked'), pg_temp.t0() + interval '10 days') as q) as x $$,
  $$ values ('merge_request_too_soon', jsonb_build_object('next_request_at', pg_temp.t0() + interval '37 days')) $$,
  'the same pair again only 30 days after the refusal'
);
select results_eq(
  format($$ select r -> 'merge' ->> 'state', (r -> 'merge' ->> 'next_request_at')::timestamptz, (r -> 'actions' ->> 'can_request_merge')::boolean
            from (select private.salon_client_at(%L, null, %L) as r) as x $$, pg_temp.v('paper'), pg_temp.t0() + interval '10 days'),
  $$ values ('declined', pg_temp.t0() + interval '37 days', false) $$,
  'the record shows the refusal and when it may be asked again'
);
select is(
  private.request_client_merge_at(pg_temp.v('paper'), pg_temp.v('linked'), pg_temp.t0() + interval '38 days') -> 'merge' ->> 'state',
  'pending',
  'after 30 days it may be asked again'
);
insert into req select 'r2', r.id from public.client_merge_requests r where r.unlinked_client_id = pg_temp.v('paper') and r.status = 'pending';

-- Expired: refused; and asked again it leaves the place of the open one
-- only 30 days later.
select tests.claims_as(pg_temp.v('livia'));
select is(
  tests.error_message(format('select private.answer_merge_request_at(%L, true, %L)', (select id from req where k = 'r2'), pg_temp.t0() + interval '46 days')),
  'merge_request_expired',
  'an expired request is refused'
);

-- A phone changed meanwhile refuses the acceptance.
select tests.act_as_postgres();
update public.profiles set phone_e164 = '+5543999990009' where id = pg_temp.v('livia');
select tests.claims_as(pg_temp.v('livia'));
select is(
  tests.error_message(format('select private.answer_merge_request_at(%L, true, %L)', (select id from req where k = 'r2'), pg_temp.t0() + interval '39 days')),
  'merge_not_suggested',
  'the phone of the account no longer the phone of the record refuses the acceptance'
);
select tests.act_as_postgres();
update public.profiles set phone_e164 = '+5543999990000' where id = pg_temp.v('livia');

-- ---------------------------------------------------------------------------
-- Accepted
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('livia'));
select is(
  private.answer_merge_request_at((select id from req where k = 'r2'), true, pg_temp.t0() + interval '39 days'),
  '{"state": "accepted", "moved_appointments": 3}'::jsonb,
  'she accepts: three appointments move'
);
select tests.act_as_postgres();
select results_eq(
  $$ select count(*)::int, bool_and(a.client_profile_id = pg_temp.v('livia')) from public.appointments a where a.client_id = pg_temp.v('linked') $$,
  $$ values (4, true) $$,
  'every appointment is now on the record of her account'
);
select results_eq(
  $$ select a.reminder_lead::text, a.staff_note, (select count(*)::int from public.notifications n where n.appointment_id = a.id
       and n.kind = 'appointment_reminder' and n.status = 'scheduled')
     from public.appointments a where a.id = pg_temp.v('future') $$,
  $$ values ('hours_2', null::text, 1) $$,
  'the time to come takes her reminder'
);
select results_eq(
  $$ select c.merged_into_client_id, c.full_name, c.phone_e164 from public.clients c where c.id = pg_temp.v('paper') $$,
  $$ values (pg_temp.v('linked'), null::text, null::text) $$,
  'the old record loses name and phone and points to the new one'
);
select is(
  (select n.body from public.client_notes n where n.client_id = pg_temp.v('linked')),
  E'Chega cedo.\n\nGosta de café.',
  'the two notes become one, hers first'
);
select is(
  (select count(*)::int from public.client_notes n where n.client_id = pg_temp.v('paper')),
  0,
  'the old record keeps no note'
);
select ok(
  exists (select 1 from realtime.messages m where m.topic = 'client:' || pg_temp.v('livia')
            and m.payload ->> 'appointment_id' = pg_temp.v('future')::text),
  'her account is signalled for each appointment moved (FR-030)'
);
select tests.claims_as(pg_temp.v('owner'));
select is(
  private.salon_client_at(pg_temp.v('paper'), null, pg_temp.t0() + interval '39 days'),
  jsonb_build_object('merged_into_client_id', pg_temp.v('linked')),
  'a link to the old record leads to the new one'
);
select results_eq(
  format($$ select (r -> 'stats' ->> 'completed')::int, r -> 'merge' ->> 'state' from (select private.salon_client_at(%L, null, %L) as r) as x $$,
         pg_temp.v('linked'), pg_temp.t0() + interval '39 days'),
  $$ values (3, 'accepted') $$,
  'the record of her account counts the whole history'
);
select tests.act_as_postgres();
select results_eq(
  $$ select l.action, l.actor_capacity from public.audit_log l where l.record_id = pg_temp.v('paper') and l.action in ('client.merge_accepted', 'client.merge_declined', 'client.merged')
     order by l.action $$,
  $$ values ('client.merge_accepted', 'client'), ('client.merge_declined', 'client'), ('client.merged', 'client') $$,
  'the history records each answer and the merge'
);

select * from finish();
rollback;
