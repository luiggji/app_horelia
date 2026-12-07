-- The fit-in (encaixe) of the salon (spec 008, M5; US-082; research R6;
-- FR-007 to FR-010): each line of the table of R6 (what it skips, what it
-- asks to confirm, what it never skips), the local day and time with a
-- daylight saving change, conflicts with an appointment, a cleaning
-- interval, a block, a time off and a time in another salon (only "busy"),
-- the client overlap in the same salon only, and a fit-in across midnight.
begin;

select plan(23);

select tests.create_user('dona@encaixe.test', 'Dona Encaixe', '17500000-0000-4000-8000-000000000001');
select tests.create_user('ana@encaixe.test', 'Ana Paula', '17500000-0000-4000-8000-000000000002');
select tests.create_client('livia@encaixe.test', 'Lívia Santos', '+5543999990000', '17500000-0000-4000-8000-000000000003');
select tests.create_user('dona2@encaixe.test', 'Dona Outra', '17500000-0000-4000-8000-000000000004');
select tests.create_user('dona3@encaixe.test', 'Dona Nova York', '17500000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('17500000-0000-4000-8000-000000000001', '175a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('17500000-0000-4000-8000-000000000004', '175b0000-0000-4000-8000-00000000000b', 'Espaço Outro');
select tests.create_agenda_salon('17500000-0000-4000-8000-000000000005', '175c0000-0000-4000-8000-00000000000c', 'Studio NY', 'America/New_York');
-- Ana attends in both salons with one account (one agenda).
select tests.link_staff_login(tests.ref('175a0000-0000-4000-8000-00000000000a', 'ana'), '17500000-0000-4000-8000-000000000002');
select tests.link_staff_login(tests.ref('175b0000-0000-4000-8000-00000000000b', 'ana'), '17500000-0000-4000-8000-000000000002');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '175a0000-0000-4000-8000-00000000000a'),
  ('other', '175b0000-0000-4000-8000-00000000000b'),
  ('ny', '175c0000-0000-4000-8000-00000000000c'),
  ('owner', '17500000-0000-4000-8000-000000000001'),
  ('ny_owner', '17500000-0000-4000-8000-000000000005'),
  ('livia', '17500000-0000-4000-8000-000000000003'),
  ('ana', tests.ref('175a0000-0000-4000-8000-00000000000a', 'ana')),
  ('juliana', tests.ref('175a0000-0000-4000-8000-00000000000a', 'juliana')),
  ('bianca', tests.ref('175a0000-0000-4000-8000-00000000000a', 'bianca')),
  ('escova', tests.ref('175a0000-0000-4000-8000-00000000000a', 'escova')),
  ('manicure', tests.ref('175a0000-0000-4000-8000-00000000000a', 'manicure')),
  ('ny_bianca', tests.ref('175c0000-0000-4000-8000-00000000000c', 'bianca')),
  ('ny_manicure', tests.ref('175c0000-0000-4000-8000-00000000000c', 'manicure'));
insert into v values ('cida', tests.add_salon_client('175a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'));
insert into v values ('ny_cida', tests.add_salon_client('175c0000-0000-4000-8000-00000000000c', 'Cida NY', '+14155552671'));
insert into public.clients (establishment_id, profile_id) values ('175a0000-0000-4000-8000-00000000000a', '17500000-0000-4000-8000-000000000003');
insert into v select 'livia_record', c.id from public.clients c
  where c.establishment_id = '175a0000-0000-4000-8000-00000000000a' and c.profile_id = '17500000-0000-4000-8000-000000000003';
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
create function pg_temp.line(p_service text, p_staff text) returns jsonb language sql stable as $$
  select jsonb_build_object('service_id', pg_temp.v(p_service), 'staff_member_id', pg_temp.v(p_staff)) $$;
grant execute on function pg_temp.line(text, text) to public;
-- The clock: 8h of the Monday before the Wednesday two weeks ahead.
create function pg_temp.now() returns timestamptz language sql stable as $$ select tests.at(tests.agenda_day(2) - 2, '08:00') $$;
grant execute on function pg_temp.now() to public;
create function pg_temp.fit(p_client text, p_lines jsonb, p_day date, p_time time, p_confirm boolean default false,
  p_now timestamptz default null, p_salon text default 'salon')
returns jsonb language sql as $$
  select private.salon_book_at(pg_temp.v(p_salon), pg_temp.v(p_client), p_lines, null, p_day, p_time, true, p_confirm,
    gen_random_uuid(), null, coalesce(p_now, pg_temp.now())) $$;
grant execute on function pg_temp.fit(text, jsonb, date, time, boolean, timestamptz, text) to public;
create function pg_temp.err(p_sql text) returns text language sql as $$ select tests.error_message(p_sql) $$;
grant execute on function pg_temp.err(text) to public;

select tests.claims_as(pg_temp.v('owner'));

-- ---------------------------------------------------------------------------
-- What the fit-in skips: the step, the advance, the horizon, the limit
-- ---------------------------------------------------------------------------
create temp table fitted (k text primary key, r jsonb);
grant all on fitted to public;
insert into fitted values ('step', pg_temp.fit('cida', jsonb_build_array(pg_temp.line('escova', 'juliana')), tests.agenda_day(2), '10:07'));
select results_eq(
  $$ select (r -> 'appointment' ->> 'starts_at')::timestamptz, (r -> 'appointment' ->> 'fit_in')::boolean, r -> 'history' -> 0 ->> 'action'
     from fitted where k = 'step' $$,
  $$ values (tests.at(tests.agenda_day(2), '10:07'), true, 'appointment.fit_in') $$,
  'off the step of the free times, saved as a fit-in'
);
select lives_ok(
  $$ select pg_temp.fit('cida', jsonb_build_array(pg_temp.line('escova', 'juliana')), tests.agenda_day(2), '11:00', false,
       tests.at(tests.agenda_day(2), '10:55')) $$,
  'five minutes ahead, inside the minimum advance'
);
select lives_ok(
  $$ select pg_temp.fit('cida', jsonb_build_array(pg_temp.line('escova', 'juliana')), tests.agenda_day(20), '10:00') $$,
  'beyond the horizon of the salon'
);
select lives_ok(
  $$ select pg_temp.fit('livia_record', jsonb_build_array(pg_temp.line('escova', 'juliana')), tests.agenda_day(w), '15:00')
     from generate_series(3, 6) as w $$,
  'beyond the limit of times per client'
);

-- ---------------------------------------------------------------------------
-- Out of the schedule: asks to confirm, saying who
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)::jsonb
     from (select format('select pg_temp.fit(%L, %L::jsonb, %L, %L)', 'cida',
             jsonb_build_array(pg_temp.line('escova', 'juliana'), pg_temp.line('manicure', 'bianca')), tests.agenda_day(2), '17:00') as q) as x $$,
  $$ values ('outside_hours', jsonb_build_array(jsonb_build_object('staff_member_id', pg_temp.v('bianca'), 'display_name', 'Bianca', 'reason', 'outside_schedule'))) $$,
  'past the schedule of Bianca only, the fit-in says who is out'
);
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)::jsonb -> 0 ->> 'reason', jsonb_array_length(tests.error_detail(q)::jsonb)
     from (select format('select pg_temp.fit(%L, %L::jsonb, %L, %L)', 'cida', jsonb_build_array(pg_temp.line('escova', 'juliana')),
             tests.agenda_day(2, 7), '10:00') as q) as x $$,
  $$ values ('outside_hours', 'closed_day', 1) $$,
  'on the weekly day off of the salon, closed_day'
);
insert into fitted values ('confirmed', pg_temp.fit('cida', jsonb_build_array(pg_temp.line('escova', 'juliana')), tests.agenda_day(2, 7), '10:00', true));
select ok(
  (select r -> 'appointment' -> 'flags' from fitted where k = 'confirmed') ? 'outside_schedule',
  'confirmed, it is saved and the agenda marks it outside the schedule'
);
select results_eq(
  $$ select tests.error_message(format('select pg_temp.fit(%L, %L::jsonb, %L, %L)', 'cida', jsonb_build_array(pg_temp.line('escova', 'juliana')),
       tests.agenda_day(2), '23:30')) $$,
  $$ values ('outside_hours') $$,
  'a fit-in across midnight is outside the schedule'
);

-- ---------------------------------------------------------------------------
-- What the fit-in never skips
-- ---------------------------------------------------------------------------
select results_eq(
  $$ select pg_temp.err(format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true, %L)', 'livia_record', jsonb_build_array(pg_temp.line('manicure', 'bianca')),
                         tests.agenda_day(2), t::time, tests.at(tests.agenda_day(2), '10:00')))
     from unnest(array['09:58', '09:59:30']) as t $$,
  $$ values ('start_in_past'), (null::text) $$,
  'a start in the past is refused, with one minute of slack'
);
select is(
  pg_temp.err(format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true)', 'cida', jsonb_build_array(pg_temp.line('escova', 'juliana')),
    (pg_temp.now() + interval '367 days')::date, '10:00')),
  'invalid_period',
  'more than 366 days ahead is a typing error'
);
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)::jsonb
     from (select format('select pg_temp.fit(%L, %L::jsonb, %L, %L)', 'cida',
             jsonb_build_array(pg_temp.line('escova', 'juliana'), jsonb_build_object('service_id', pg_temp.v('manicure'))), tests.agenda_day(2), '14:00') as q) as x $$,
  $$ values ('professional_required', '{"position": 2}'::jsonb) $$,
  'every service names its professional, the position counting from 1'
);
select results_eq(
  $$ select pg_temp.err(format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true)', 'cida', l, tests.agenda_day(2), '14:00'))
     from unnest(array[jsonb_build_array(pg_temp.line('manicure', 'juliana')), jsonb_build_array(jsonb_build_object('service_id', gen_random_uuid(), 'staff_member_id', pg_temp.v('juliana')))]) as l $$,
  $$ values ('professional_unavailable'), ('service_unavailable') $$,
  'a professional who does not do the service, an unknown service'
);

-- Daylight saving (ADR-0016), in a salon of New York with the test clock: a
-- time that does not exist is refused; a repeated one takes the first.
select tests.claims_as(pg_temp.v('ny_owner'));
select is(
  pg_temp.err(format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true, %L, %L)', 'ny_cida',
    jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('ny_manicure'), 'staff_member_id', pg_temp.v('ny_bianca'))),
    '2027-03-14', '02:30', '2027-03-01T12:00:00Z', 'ny')),
  'invalid_local_time',
  'a time that does not exist in the time zone of the salon is refused'
);
select is(
  (pg_temp.fit('ny_cida', jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('ny_manicure'), 'staff_member_id', pg_temp.v('ny_bianca'))),
     '2027-11-07', '01:30', true, '2027-11-01T12:00:00Z', 'ny') -> 'appointment' ->> 'starts_at')::timestamptz,
  '2027-11-07T05:30:00Z'::timestamptz,
  'a repeated time takes the first one (summer time)'
);
select tests.claims_as(pg_temp.v('owner'));

-- ---------------------------------------------------------------------------
-- Conflicts: the exclusion decides, the refusal explains
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.add_record_appointment(pg_temp.v('livia_record'), pg_temp.v('bianca'), tests.at(tests.agenda_day(4), '10:00'));
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note)
values (pg_temp.v('salon'), pg_temp.v('bianca'), tstzrange(tests.at(tests.agenda_day(4), '14:00'), tests.at(tests.agenda_day(4), '15:00')), 'block', 'Reunião');
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, reason, created_by)
values (pg_temp.v('salon'), pg_temp.v('juliana'), 'day_off', tests.at(tests.agenda_day(4), '16:30'), tests.at(tests.agenda_day(4), '17:30'),
        'Consulta', pg_temp.v('owner'));
select tests.add_record_appointment(tests.add_salon_client(pg_temp.v('other'), 'Cliente de Lá', '+5543998760050'),
  tests.ref(pg_temp.v('other'), 'ana'), tests.at(tests.agenda_day(4), '10:00'), null, '17500000-0000-4000-8000-000000000004');
select tests.claims_as(pg_temp.v('owner'));
select results_eq(
  $$ select tests.error_message(q), (select jsonb_agg(e - 'starts_at' - 'ends_at') from jsonb_array_elements(tests.error_detail(q)::jsonb) as e) @> want
     from (select format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true)', 'cida', jsonb_build_array(pg_temp.line(s, st)), tests.agenda_day(4), t::time) as q, want, n
           from (values (1, 'manicure', 'bianca', '10:30', '[{"kind": "appointment", "client_name": "Lívia Santos"}]'::jsonb),
                        (2, 'manicure', 'bianca', '14:30', '[{"kind": "block"}]'::jsonb),
                        (3, 'escova', 'juliana', '16:30', '[{"kind": "time_off"}]'::jsonb),
                        (4, 'escova', 'ana', '10:15', '[{"kind": "busy_elsewhere"}]'::jsonb)) as x (n, s, st, t, want)) as y
     order by n $$,
  $$ values ('agenda_conflict', true), ('agenda_conflict', true), ('agenda_conflict', true), ('agenda_conflict', true) $$,
  'an appointment (named), a block, a time off and a time in another salon refuse the fit-in, and the refusal says what'
);
select is(
  (select jsonb_agg(e ->> 'kind') from jsonb_array_elements(tests.error_detail(format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true)', 'cida',
     jsonb_build_array(pg_temp.line('escova', 'ana')), tests.agenda_day(4), '10:15'))::jsonb) as e),
  '["busy_elsewhere"]'::jsonb,
  'a time in another salon is only busy: no kind, no name'
);
select is(
  (select count(*)::int from public.appointments a where a.client_id = pg_temp.v('cida') and a.starts_at::date = tests.agenda_day(4)),
  0,
  'and nothing of a refused fit-in is written'
);

-- The client overlap: only in the same salon, never revealing another.
select results_eq(
  $$ select tests.error_message(q), tests.error_detail(q)::jsonb ->> 'starts_at'
     from (select format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true)', 'livia_record', jsonb_build_array(pg_temp.line('escova', 'ana')),
             tests.agenda_day(4), '10:15') as q) as x $$,
  $$ values ('client_overlap', to_jsonb(tests.at(tests.agenda_day(4), '10:00')) #>> '{}') $$,
  'another time of hers in this salon is refused'
);
select tests.act_as_postgres();
insert into public.clients (establishment_id, profile_id) values (pg_temp.v('other'), pg_temp.v('livia'));
select tests.add_record_appointment(
  (select c.id from public.clients c where c.establishment_id = pg_temp.v('other') and c.profile_id = pg_temp.v('livia')),
  tests.ref(pg_temp.v('other'), 'bianca'), tests.at(tests.agenda_day(5), '10:00'));
select tests.claims_as(pg_temp.v('owner'));
select is(
  pg_temp.err(format('select pg_temp.fit(%L, %L::jsonb, %L, %L, true)', 'livia_record', jsonb_build_array(pg_temp.line('escova', 'juliana')),
    tests.agenda_day(5), '10:00')),
  null,
  'her time in another salon is never read nor revealed'
);

-- Each refusal leaves the agenda of the day as it was; a confirmed fit-in
-- on a free moment writes its blocks.
select is(
  (select count(*)::int from public.agenda_blocks b
   where b.appointment_id = (select (r -> 'appointment' ->> 'id')::uuid from fitted where k = 'step') and b.active),
  1,
  'the fit-in writes its blocks'
);
select results_eq(
  $$ select a.source::text, a.booked_by, a.fit_in from public.appointments a
     where a.id = (select (r -> 'appointment' ->> 'id')::uuid from fitted where k = 'step') $$,
  $$ values ('establishment', pg_temp.v('owner'), true) $$,
  'with the source, the booker and the fit-in mark'
);
select is(
  pg_temp.err(format($$ select private.salon_book_at(%L, %L, %L::jsonb, null, %L, null, true, true, gen_random_uuid(), null, %L) $$,
    pg_temp.v('salon'), pg_temp.v('cida'), jsonb_build_array(pg_temp.line('escova', 'juliana')), tests.agenda_day(2), pg_temp.now())),
  'invalid_request',
  'a day without a time is refused'
);
select is(
  (select count(*)::int from public.audit_log l where l.table_name = 'appointments' and l.action = 'appointment.created'
     and l.record_id = (select (r -> 'appointment' ->> 'id')::uuid from fitted where k = 'step')
     and (l.new_data ->> 'fit_in')::boolean),
  1,
  'one history record per fit-in, with the mark'
);
select tests.act_as_postgres();

select * from finish();
rollback;
