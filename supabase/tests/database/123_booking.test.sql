-- Booking (spec 005, US-041, FR-012 to FR-021; research R6): the scenarios
-- 1 to 10 of US-041 in the database, every refusal, the repeated request,
-- the client record and the values frozen. The race between sessions is in
-- supabase/tests/concurrency.
begin;

select plan(39);

select tests.create_user('dona@marcar.test', 'Dona Marcar', '12300000-0000-4000-8000-000000000001');
select tests.create_user('dona@dalia.test', 'Dona Dália', '12300000-0000-4000-8000-000000000002');
select tests.create_client('maria@marcar.test', 'Maria Souza', '+5543990000041', '12300000-0000-4000-8000-000000000003');
select tests.create_client('joana@marcar.test', 'Joana Lima', '+5543990000041', '12300000-0000-4000-8000-000000000004');
select tests.create_user('sem@marcar.test', 'Sem Celular', '12300000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('12300000-0000-4000-8000-000000000001', '123a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('12300000-0000-4000-8000-000000000002', '123a0000-0000-4000-8000-00000000000b', 'Espaço Dália');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h
cross join (values ('123a0000-0000-4000-8000-00000000000a'::uuid), ('123a0000-0000-4000-8000-00000000000b'::uuid)) as e (id);

create temp table t (k text primary key, v text) on commit drop;
insert into t values ('a', '123a0000-0000-4000-8000-00000000000a'), ('b', '123a0000-0000-4000-8000-00000000000b'),
  ('day', tests.agenda_day(2)::text), ('maria', '12300000-0000-4000-8000-000000000003'),
  ('joana', '12300000-0000-4000-8000-000000000004');
grant select on t to authenticated;
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text default 'a') returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.v('day')::date + p_plus, p_time) $$;
create function pg_temp.line(p_service text, p_staff text default null, p_salon text default 'a') returns jsonb
  language sql as $$
    select jsonb_build_object('service_id', pg_temp.id(p_service, p_salon), 'variant_id', null, 'addon_ids', '[]'::jsonb,
      'staff_member_id', case when p_staff is null then null else pg_temp.id(p_staff, p_salon) end) $$;
-- book(salon, lines, start, request label, note) as the person of the claims, through the public function.
create function pg_temp.book(p_lines jsonb, p_starts timestamptz, p_request text, p_note text default null, p_salon text default 'a')
  returns jsonb language sql as $$
    select public.book_appointment(pg_temp.v(p_salon)::uuid, p_lines, p_starts, tests.ref(pg_temp.v('a')::uuid, p_request), p_note) $$;
create function pg_temp.book_sql(p_lines jsonb, p_starts timestamptz, p_request text, p_note text default null, p_salon text default 'a')
  returns text language sql as $$
    select format('select public.book_appointment(%L, %L, %L, %L, %L)', pg_temp.v(p_salon), p_lines, p_starts,
      tests.ref(pg_temp.v('a')::uuid, p_request), p_note) $$;
grant execute on all functions in schema pg_temp to authenticated;

-- ---------------------------------------------------------------------------
-- US-041 1 and 9: booked at once, confirmed; the record of the client is born
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('maria')::uuid);
create temp table r1 on commit drop as
select pg_temp.book(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('10:00'), 'r1', 'Cabelo cacheado, levo meu creme') as j;
select is((select j ->> 'display_status' from r1), 'confirmed', 'a free time is booked at once, confirmed (US-041 1)');
select is((select j -> 'services' -> 0 ->> 'professional_name' from r1), 'Ana Paula', 'the answer names who serves each service');
select is(
  (select count(*)::int from jsonb_array_elements_text(
     public.get_available_slots(pg_temp.v('a')::uuid, jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.v('day')::date) -> 'slots') as s
   where s::timestamptz = pg_temp.at('10:00')),
  0,
  'the time is no longer free for anyone'
);
select tests.act_as_postgres();
select results_eq(
  $$ select profile_id, first_booked_at is not null from public.clients where establishment_id = pg_temp.v('a')::uuid $$,
  $$ values (pg_temp.v('maria')::uuid, true) $$,
  'her first booking in the salon creates her record (US-041 9, Q7)'
);
select is(
  (select note from public.appointments where id = (select (j ->> 'id')::uuid from r1)),
  'Cabelo cacheado, levo meu creme',
  'the note goes with the appointment'
);
select results_eq(
  $$ select kind::text, staff_member_id from public.agenda_blocks where appointment_id = (select (j ->> 'id')::uuid from r1) $$,
  $$ values ('appointment', pg_temp.id('ana')) $$,
  'the agenda of Ana is taken'
);
select results_eq(
  $$ select action, actor_capacity from public.audit_log where record_id = (select (j ->> 'id')::uuid from r1) $$,
  $$ values ('appointment.created', 'client') $$,
  'one record, as client'
);

-- ---------------------------------------------------------------------------
-- US-041 4: the same request twice is one appointment
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('maria')::uuid);
select is(
  (select pg_temp.book(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('10:00'), 'r1') ->> 'id'),
  (select j ->> 'id' from r1),
  'the same request again answers the same appointment (US-041 4)'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log where table_name = 'appointments' and record_id = (select (j ->> 'id')::uuid from r1)),
  1,
  'and writes nothing more'
);

-- ---------------------------------------------------------------------------
-- US-041 2: "sem preferência" goes to the least busy
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('maria')::uuid);
create temp table r2 on commit drop as
select pg_temp.book(jsonb_build_array(pg_temp.line('escova')), pg_temp.at('11:00'), 'r2') as j;
select is(
  (select j -> 'services' -> 0 ->> 'professional_name' from r2),
  'Juliana',
  'sem preferência: Juliana, with no time booked that day, serves before Ana (US-041 2)'
);
select tests.act_as_postgres();
select is(
  (select assigned_by_system from public.appointment_items where appointment_id = (select (j ->> 'id')::uuid from r2)),
  true,
  'and the service is marked as assigned by the system'
);

-- ---------------------------------------------------------------------------
-- US-041 3: two services, one no longer fits: nothing is booked
-- ---------------------------------------------------------------------------
select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('14:45'), pg_temp.at('15:45'));
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', 'ana'), pg_temp.line('manicure', 'bianca')), pg_temp.at('14:00'), 'r3'),
  'P0001', 'slot_unavailable',
  'when one of two services no longer fits, the time is unavailable (US-041 3)'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.appointments where client_profile_id = pg_temp.v('joana')::uuid),
  0,
  'and nothing at all is booked'
);

-- ---------------------------------------------------------------------------
-- US-041 5 to 8: visitor, incomplete sign-up, too close, the limit
-- ---------------------------------------------------------------------------
select set_config('test.args', pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('15:00'), 'r5'), true);
select tests.act_as_anon();
select throws_ok(current_setting('test.args'), '42501', null, 'a visitor cannot book (US-041 5)');
select tests.act_as('12300000-0000-4000-8000-000000000005');
select throws_ok(current_setting('test.args'), 'P0001', 'profile_incomplete', 'an incomplete sign-up cannot book (US-041 6)');

select tests.claims_as(pg_temp.v('joana')::uuid);
select throws_ok(
  format('select private.book_appointment_at(%L, %L, %L, %L, null, null, %L)', pg_temp.v('a'),
    jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('15:00'), gen_random_uuid(), pg_temp.at('14:40')),
  'P0001', 'slot_unavailable',
  'a time that came closer than the minimum advance is unavailable (US-041 7)'
);
select throws_ok(
  format('select private.book_appointment_at(%L, %L, %L, %L, null, null, %L)', pg_temp.v('a'),
    jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('15:00'), gen_random_uuid(), pg_temp.at('08:00', -61)),
  'P0001', 'slot_unavailable',
  'a time beyond the horizon is unavailable'
);

select tests.act_as(pg_temp.v('maria')::uuid);
select lives_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('manicure', 'bianca')), pg_temp.at('09:00', 1), 'r6'),
  'the third future booking in the salon is accepted'
);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('manicure', 'bianca')), pg_temp.at('09:00', 2), 'r7'),
  'P0001', 'booking_limit_reached',
  'the fourth is refused with the limit (US-041 8)'
);
select is(
  tests.error_detail(pg_temp.book_sql(jsonb_build_array(pg_temp.line('manicure', 'bianca')), pg_temp.at('09:00', 2), 'r7')),
  '3',
  'the detail says the limit'
);

-- ---------------------------------------------------------------------------
-- Other refusals
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', null, 'b')), pg_temp.at('10:00'), 'r8', null, 'b'),
  'P0001', 'client_overlap',
  'another time of hers at the same moment, in another salon, is refused'
);
select is(
  tests.error_detail(pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', null, 'b')), pg_temp.at('10:00'), 'r8', null, 'b')),
  (select j ->> 'id' from r1),
  'the detail points at the other appointment'
);
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('16:00'), 'r9', repeat('a', 301)),
  'P0001', 'note_too_long',
  'a note over 300 characters is refused'
);
select tests.act_as_postgres();
update public.staff_members set active = false where id = pg_temp.id('juliana');
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', 'juliana')), pg_temp.at('16:00'), 'r10'),
  'P0001', 'professional_unavailable',
  'a professional who left meanwhile is refused'
);
select tests.act_as_postgres();
update public.staff_members set active = true where id = pg_temp.id('juliana');
update public.services set status = 'paused' where id = pg_temp.id('manicure');
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('manicure', 'bianca')), pg_temp.at('16:00'), 'r11'),
  'P0001', 'service_unavailable',
  'a service paused meanwhile is refused'
);
select tests.act_as_postgres();
update public.services set status = 'active' where id = pg_temp.id('manicure');
update public.establishments set status = 'suspended' where id = pg_temp.v('b')::uuid;
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', null, 'b')), pg_temp.at('16:00'), 'r12', null, 'b'),
  'P0001', 'establishment_unavailable',
  'a suspended salon takes no booking'
);
select tests.act_as_postgres();
update public.establishments set status = 'approved' where id = pg_temp.v('b')::uuid;

-- ---------------------------------------------------------------------------
-- The record is never linked by the phone (spec 003, FR-020)
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('joana')::uuid);
select lives_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('16:00'), 'r13'),
  'Joana books, with the same phone number as Maria'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.clients where establishment_id = pg_temp.v('a')::uuid
     and profile_id in (pg_temp.v('maria')::uuid, pg_temp.v('joana')::uuid)),
  2,
  'and gets her own record: the phone never links accounts'
);

-- ---------------------------------------------------------------------------
-- US-041 10: values and rules frozen
-- ---------------------------------------------------------------------------
update public.services set price_cents = 12000, duration_minutes = 90 where id = pg_temp.id('escova');
update public.establishment_booking_rules set free_cancel_hours = 2, late_tolerance_minutes = 5 where establishment_id = pg_temp.v('a')::uuid;
select tests.act_as(pg_temp.v('maria')::uuid);
create temp table r1b on commit drop as
select public.get_my_appointment((select (j ->> 'id')::uuid from r1)) as j;
select results_eq(
  $$ select (j -> 'services' -> 0 ->> 'price_cents')::int, (j -> 'services' -> 0 ->> 'duration_minutes')::int,
            (j ->> 'cancel_notice_hours')::int, (j ->> 'total_cents')::int from r1b $$,
  $$ values (8000, 45, 24, 8000) $$,
  'price, duration and deadline stay those of the moment of booking (US-041 10)'
);
select tests.act_as_postgres();
select is(
  (select late_tolerance_minutes from public.appointments where id = (select (j ->> 'id')::uuid from r1)),
  15,
  'the tolerance too'
);
update public.services set price_cents = 8000, duration_minutes = 45 where id = pg_temp.id('escova');

-- ---------------------------------------------------------------------------
-- The entry of the waitlist of that day is served (FR-043)
-- ---------------------------------------------------------------------------
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values (pg_temp.v('b')::uuid, pg_temp.v('joana')::uuid, pg_temp.v('day')::date + 1, '{morning}', jsonb_build_array(pg_temp.line('escova', null, 'b')));
select tests.act_as(pg_temp.v('joana')::uuid);
select lives_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', null, 'b')), pg_temp.at('10:00', 1), 'r14', null, 'b'),
  'booking in the salon on a day of her waitlist'
);
select tests.act_as_postgres();
select is(
  (select status::text from public.waitlist_entries where client_profile_id = pg_temp.v('joana')::uuid),
  'booked',
  'serves her entry of that day'
);

-- ---------------------------------------------------------------------------
-- Reads: hers only
-- ---------------------------------------------------------------------------
select tests.act_as(pg_temp.v('joana')::uuid);
select throws_ok(
  format('select public.get_my_appointment(%L)', (select j ->> 'id' from r1)),
  'P0002', 'not_found',
  'another client opening the appointment by id gets not_found (FR-062)'
);
select is(
  (select jsonb_array_length(public.list_my_appointments('upcoming') -> 'appointments')),
  2,
  'upcoming lists her two appointments'
);
select is(
  (select jsonb_array_length(public.list_my_appointments('past') -> 'appointments')),
  0,
  'and nothing in the past yet'
);
select tests.act_as(pg_temp.v('maria')::uuid);
select is(
  (select public.list_my_appointments('upcoming') -> 'appointments' -> 0 ->> 'starts_at')::timestamptz,
  pg_temp.at('10:00'),
  'in order of time'
);

-- ---------------------------------------------------------------------------
-- A deleted account (spec 003): refused before anything
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
update public.profiles
set deleted_at = now(), full_name = null, phone_e164 = null, terms_version = null, terms_accepted_at = null,
  privacy_version = null, privacy_accepted_at = null
where id = '12300000-0000-4000-8000-000000000005';
select tests.act_as('12300000-0000-4000-8000-000000000005');
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.at('17:00'), 'r15'),
  'P0001', 'account_deleted',
  'a deleted account cannot book'
);
select throws_ok(
  $$ select public.guard_request() $$,
  'P0001', 'account_deleted',
  'and the request guard of spec 003 refuses it first'
);

select tests.act_as(pg_temp.v('maria')::uuid);
select throws_ok(
  pg_temp.book_sql(jsonb_build_array(pg_temp.line('escova')), null, 'no-start'),
  'P0001', 'invalid_period', 'booking without a start: invalid_period, before any work'
);
select tests.act_as_postgres();

select * from finish();
rollback;
