-- Booking locks the salon row (20261202140100; hardening after the review
-- of the release of stale blocks): book_appointment_at checks the salon
-- through private.lock_bookable_establishment, which refuses a salon that
-- is not approved with establishment_unavailable, as before, and leaves the
-- row held FOR SHARE by this transaction; the reads of free times keep the STABLE
-- private.assert_bookable_establishment, which locks nothing. The race with
-- a closing is in supabase/tests/concurrency/scenarios/16_book_vs_closing.sh.
-- The roads that lock an appointment (the client's, the salon's, the job and
-- the deletion of the account) take the salon before it, and join_waitlist
-- takes the bookable lock. The day is built in the time zone of the salon
-- (tests.agenda_day).
begin;

select plan(24);

select tests.create_user('dona@a136.test', 'Dona A', '13600000-0000-4000-8000-00000000000a');
select tests.create_client('cliente@a136.test', 'Cliente Trava', '+5543990001360', '13600000-0000-4000-8000-000000000001');
select tests.create_agenda_salon('13600000-0000-4000-8000-00000000000a', '136a0000-0000-4000-8000-00000000000a', 'Studio Trava');
select tests.create_agenda_salon('13600000-0000-4000-8000-00000000000a', '136a0000-0000-4000-8000-00000000000b', 'Studio Suspenso');
select tests.create_agenda_salon('13600000-0000-4000-8000-00000000000a', '136a0000-0000-4000-8000-00000000000c', 'Studio Fechado');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h cross join public.establishments e where e.id::text like '136a0000-%';
select tests.set_establishment_status('136a0000-0000-4000-8000-00000000000b', 'suspended');
select tests.set_establishment_status('136a0000-0000-4000-8000-00000000000c', 'closed');

-- book <salon letter> <request label>: the statement of a booking of
-- Juliana's escova at 10h of the day of the scenarios.
create function pg_temp.book(p_salon text, p_request text) returns text language sql as $$
  select format('select public.book_appointment(%L, %L, %L, %L)',
    '136a0000-0000-4000-8000-00000000000' || p_salon,
    jsonb_build_array(jsonb_build_object(
      'service_id', tests.ref(('136a0000-0000-4000-8000-00000000000' || p_salon)::uuid, 'escova'),
      'staff_member_id', tests.ref(('136a0000-0000-4000-8000-00000000000' || p_salon)::uuid, 'juliana'))),
    tests.at(tests.agenda_day(2), '10:00'),
    tests.ref('13600000-0000-4000-8000-000000000001', p_request)) $$;
-- Written as postgres (the helpers of time are not for the API roles).
create temp table st (k text primary key, q text) on commit drop;
insert into st values ('b', pg_temp.book('b', 'suspended')), ('c', pg_temp.book('c', 'closed')), ('a', pg_temp.book('a', 'ok')),
  ('x', format('select public.book_appointment(%L, %L, %L, %L)', gen_random_uuid(), '[]',
    tests.at(tests.agenda_day(2), '10:00'), gen_random_uuid()));
grant select on st to authenticated;

-- ---------------------------------------------------------------------------
-- The refusals are the same as before
-- ---------------------------------------------------------------------------
select tests.act_as('13600000-0000-4000-8000-000000000001');
select throws_ok((select q from st where k = 'b'), 'P0001', 'establishment_unavailable', 'a suspended salon is not booked');
select throws_ok((select q from st where k = 'c'), 'P0001', 'establishment_unavailable', 'nor a closed one');
select throws_ok((select q from st where k = 'x'), 'P0001', 'establishment_unavailable', 'nor an unknown id');
select tests.act_as_postgres();
select throws_ok($$ select private.lock_bookable_establishment('136a0000-0000-4000-8000-00000000000b') $$, 'P0001',
  'establishment_unavailable', 'lock_bookable_establishment refuses a salon that is not approved');

-- ---------------------------------------------------------------------------
-- The lock: the row of the salon is held FOR SHARE by this transaction
-- ---------------------------------------------------------------------------
-- The modes this transaction holds on the row of salon A (pgrowlocks; the
-- rows written above already hold FOR KEY SHARE through their foreign keys).
create extension if not exists pgrowlocks with schema extensions;
create function pg_temp.modes() returns text[] language sql as $$
  select coalesce((select l.modes::text[] from extensions.pgrowlocks('public.establishments') as l
    where l.locked_row = (select e.ctid from public.establishments e where e.id = '136a0000-0000-4000-8000-00000000000a')), '{}') $$;
select ok(not 'For Share' = any (pg_temp.modes()), 'before: the row of the salon is not held FOR SHARE');
select is(private.assert_bookable_establishment('136a0000-0000-4000-8000-00000000000a'), 'America/Sao_Paulo',
  'assert_bookable_establishment answers the time zone');
select ok(not 'For Share' = any (pg_temp.modes()), 'and locks nothing (the reads of free times stay read-only)');
select is(private.lock_bookable_establishment('136a0000-0000-4000-8000-00000000000a'), 'America/Sao_Paulo',
  'lock_bookable_establishment answers the time zone of an approved salon');
select ok('For Share' = any (pg_temp.modes()), 'and leaves the row held FOR SHARE by this transaction');

select tests.act_as('13600000-0000-4000-8000-000000000001');
create function pg_temp.run(p_sql text) returns jsonb language plpgsql as $$
  declare v jsonb; begin execute p_sql into v; return v; end $$;
select isnt(pg_temp.run((select q from st where k = 'a')) ->> 'id', null, 'a booking in an approved salon goes through');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Owner, security definer, volatility, search_path and grants
-- ---------------------------------------------------------------------------
select is(
  (select array_agg(row(p.oid::regprocedure::text, p.proowner::regrole::text, p.prosecdef, p.provolatile, p.proconfig::text,
     p.proacl::text, pg_get_function_result(p.oid))::text order by p.proname collate "C")
   from pg_proc p where p.oid in ('private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz, bigint)'::regprocedure,
     'private.lock_bookable_establishment(uuid)'::regprocedure,
     'private.assert_bookable_establishment(uuid)'::regprocedure)),
  array[
    row('private.assert_bookable_establishment(uuid)', 'postgres', true, 's', '{"search_path=\"\""}', '{postgres=X/postgres}', 'text')::text,
    row('private.book_appointment_at(uuid,jsonb,timestamp with time zone,uuid,text,uuid,timestamp with time zone,bigint)', 'postgres', true, 'v',
      '{"search_path=\"\""}', '{postgres=X/postgres}', 'jsonb')::text,
    row('private.lock_bookable_establishment(uuid)', 'postgres', true, 'v', '{"search_path=\"\""}', '{postgres=X/postgres}', 'text')::text],
  'book_appointment_at keeps its signature, owner and grants; the lock is volatile and only for postgres; the assert stays stable'
);
select ok(
  position('private.lock_bookable_establishment(p_establishment_id)' in
    pg_get_functiondef('private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz, bigint)'::regprocedure)) > 0
  and position('assert_bookable_establishment' in
    pg_get_functiondef('private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz, bigint)'::regprocedure)) = 0,
  'book_appointment_at checks the salon with the lock, not with the read-only assert'
);

-- ---------------------------------------------------------------------------
-- The roads that lock an appointment take the salon first (review of the
-- batch, findings 1 and 2)
-- ---------------------------------------------------------------------------
select tests.create_agenda_salon('13600000-0000-4000-8000-00000000000a', '136a0000-0000-4000-8000-00000000000d', 'Studio Ordem');
create temp table d_appt on commit drop as
select tests.add_appointment('13600000-0000-4000-8000-000000000001', tests.ref('136a0000-0000-4000-8000-00000000000d', 'juliana'),
  tests.at(tests.agenda_day(3), '10:00')) as id;
grant select on d_appt to authenticated;
create function pg_temp.modes_d() returns text[] language sql as $$
  select coalesce((select l.modes::text[] from extensions.pgrowlocks('public.establishments') as l
    where l.locked_row = (select e.ctid from public.establishments e where e.id = '136a0000-0000-4000-8000-00000000000d')), '{}') $$;
select ok(not 'For Share' = any (pg_temp.modes_d()), 'before: the other salon is not held FOR SHARE');
select tests.claims_as('13600000-0000-4000-8000-000000000001');
select is((private.my_appointment((select id from d_appt), true)).id, (select id from d_appt),
  'my_appointment with the lock still answers her appointment');
select tests.act_as_postgres();
select ok('For Share' = any (pg_temp.modes_d()), 'and holds her salon FOR SHARE (cancel, reschedule, confirm, reminder)');

-- In each road, the salon is locked before the appointment row.
create function pg_temp.salon_first(p_fn regprocedure, p_salon text, p_appointment text) returns boolean language sql as $$
  select position(p_salon in pg_get_functiondef(p_fn)) between 1 and position(p_appointment in pg_get_functiondef(p_fn)) - 1 $$;
select ok(pg_temp.salon_first('private.my_appointment(uuid, boolean)', 'lock_salon_share', 'for update'),
  'my_appointment: the salon before the appointment');
select ok(pg_temp.salon_first('private.cancel_by_establishment_at(uuid, text, timestamptz)', 'lock_salon_share', 'for update'),
  'cancel by the salon: the salon before the appointment');
select ok(pg_temp.salon_first('private.close_appointment_at(uuid, public.close_outcome, timestamptz)', 'lock_salon_share', 'for update'),
  'completed or no show: the salon before the appointment');
select ok(pg_temp.salon_first('private.auto_close_appointments(timestamptz)', 'for share of e skip locked', 'for update of a skip locked'),
  'the job: the salon (skip locked) with each appointment');
select ok(pg_temp.salon_first('private.erase_agenda_of_profile()', 'for share of e', 'for update'),
  'the deletion of the account: her salons before her appointments');
select ok(pg_temp.salon_first('private.join_waitlist_at(uuid, jsonb, date[], public.day_period[], timestamptz)', 'lock_client(v_uid)', 'lock_bookable_establishment'),
  'join_waitlist: the bookable lock right after the lock of the account');
select is(
  (select array_agg(row(p.oid::regprocedure::text, p.proowner::regrole::text, p.prosecdef, p.proconfig::text, p.proacl::text)::text
     order by p.oid::regprocedure::text collate "C")
   from pg_proc p where p.oid in ('private.lock_salon_share(uuid)'::regprocedure, 'private.my_appointment(uuid, boolean)'::regprocedure,
     'private.cancel_by_establishment_at(uuid, text, timestamptz)'::regprocedure,
     'private.close_appointment_at(uuid, public.close_outcome, timestamptz)'::regprocedure,
     'private.auto_close_appointments(timestamptz)'::regprocedure, 'private.erase_agenda_of_profile()'::regprocedure,
     'private.join_waitlist_at(uuid, jsonb, date[], public.day_period[], timestamptz)'::regprocedure)),
  array(select row(x, 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}')::text from unnest(array[
    'private.auto_close_appointments(timestamp with time zone)',
    'private.cancel_by_establishment_at(uuid,text,timestamp with time zone)',
    'private.close_appointment_at(uuid,close_outcome,timestamp with time zone)',
    'private.erase_agenda_of_profile()',
    'private.join_waitlist_at(uuid,jsonb,date[],day_period[],timestamp with time zone)',
    'private.lock_salon_share(uuid)',
    'private.my_appointment(uuid,boolean)']) as x order by x collate "C"),
  'the recreated roads and lock_salon_share: owner, security definer, empty search_path, only postgres'
);

-- 20261204120900: booking, rescheduling and cancelling by the client give
-- way to a deadlock in the exclusion and try again (up to five times); the
-- functions keep their signature, security definer, empty search_path and
-- grants (the race itself is in supabase/tests/concurrency, scenario 32).
select is(
  (select count(*)::int from pg_catalog.pg_proc p
   where p.oid in ('private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz, bigint)'::regprocedure,
                   'private.reschedule_appointment_at(uuid, timestamptz, boolean, timestamptz)'::regprocedure,
                   'private.cancel_appointment_at(uuid, public.cancel_reason, boolean, timestamptz)'::regprocedure)
     and p.prosrc like '%deadlock_detected%'
     and p.prosecdef and coalesce(p.proconfig @> array['search_path=""'], false)
     and not has_function_privilege('authenticated', p.oid, 'execute')),
  3,
  'the three roads of the client try again on a deadlock, and stay internal'
);
select ok(
  has_function_privilege('authenticated', 'public.book_appointment(uuid, jsonb, timestamptz, uuid, text, uuid, bigint)', 'execute')
    and has_function_privilege('authenticated', 'public.reschedule_appointment(uuid, timestamptz, boolean)', 'execute')
    and has_function_privilege('authenticated', 'public.cancel_appointment(uuid, public.cancel_reason, boolean)', 'execute'),
  'the public functions of the client keep their grants'
);

select * from finish();
rollback;
