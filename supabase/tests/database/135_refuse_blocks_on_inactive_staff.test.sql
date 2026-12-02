-- A deactivated record takes no new block nor time off (staff_inactive), by
-- any road; activated again, it takes them again; its appointments keep
-- their rules. When the release runs (record deactivated, salon closed),
-- what has already started is cut at the present and keeps its past part,
-- while the other salon gets the times back (spec 005, FR-058, FR-060;
-- review of 20261202130000, findings 1 and 2; fix 20261202130100). Every day
-- is built in the time zone of the salon, and "started" is counted from
-- now(), never from the session's current_date or time zone.
begin;

select plan(34);

select tests.create_user('dona@a135.test', 'Dona A', '13500000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b135.test', 'Dona B', '13500000-0000-4000-8000-00000000000b');
select tests.create_user('dona@c135.test', 'Dona C', '13500000-0000-4000-8000-00000000000c');
select tests.create_user('gerente@c135.test', 'Gerente C', '13500000-0000-4000-8000-0000000000c1');
select tests.create_user('bianca@c135.test', 'Bianca Três Salões', '13500000-0000-4000-8000-000000000001');
select tests.create_client('cliente@c135.test', 'Cliente Inativa', '+5543990001350', '13500000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('13500000-0000-4000-8000-00000000000a', '135a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('13500000-0000-4000-8000-00000000000b', '135a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.create_agenda_salon('13500000-0000-4000-8000-00000000000c', '135a0000-0000-4000-8000-00000000000c', 'Studio C');
select tests.add_member('135a0000-0000-4000-8000-00000000000c', '13500000-0000-4000-8000-0000000000c1', 'manager');

insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h
cross join public.establishments e where e.id::text like '135a0000-%';

create temp table t (k text primary key, v text) on commit drop;
insert into t values
  ('a', '135a0000-0000-4000-8000-00000000000a'), ('b', '135a0000-0000-4000-8000-00000000000b'),
  ('c', '135a0000-0000-4000-8000-00000000000c'), ('dona_a', '13500000-0000-4000-8000-00000000000a'),
  ('dona_c', '13500000-0000-4000-8000-00000000000c'), ('manager_c', '13500000-0000-4000-8000-0000000000c1'),
  ('bianca', '13500000-0000-4000-8000-000000000001'), ('client', '13500000-0000-4000-8000-000000000003');
-- The base day: a Wednesday two to three weeks ahead, in the salon's zone.
insert into t select 'day', (d + ((3 - extract(isodow from d)::int + 7) % 7))::text
from (select (now() at time zone 'America/Sao_Paulo')::date + 14 as d) as x;

create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text) returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.day(p_plus int default 0) returns date language sql as $$ select pg_temp.v('day')::date + p_plus $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.day(p_plus), p_time) $$;
-- Bianca's free manicures in B on a day, as local HH:MI (clock a week before
-- the base day).
create function pg_temp.slots_b(p_plus int) returns text[] language sql as $$
  select coalesce(array_agg(to_char(s.starts_at at time zone 'America/Sao_Paulo', 'HH24:MI') order by s.starts_at), '{}')
  from private.compute_slots(pg_temp.v('b')::uuid,
    array(select l from private.resolve_booking_lines(pg_temp.v('b')::uuid, jsonb_build_array(jsonb_build_object(
      'service_id', pg_temp.id('manicure', 'b'), 'variant_id', null, 'addon_ids', '[]'::jsonb,
      'staff_member_id', pg_temp.id('bianca', 'b')))) as l),
    pg_temp.day(p_plus), pg_temp.day(p_plus), pg_temp.at('08:00', -7)) as s $$;
create function pg_temp.base() returns text[] language sql as $$
  select array['09:00', '09:30', '10:00', '10:30', '11:00',
    '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'] $$;
create function pg_temp.live(p_staff uuid) returns int language sql as $$
  select count(*)::int from public.agenda_blocks b
  where b.staff_member_id = p_staff and b.active and b.kind in ('block', 'time_off') and upper(b.period) > now() $$;

select tests.link_staff_login(pg_temp.id('bianca', 'a'), pg_temp.v('bianca')::uuid);
select tests.link_staff_login(pg_temp.id('bianca', 'b'), pg_temp.v('bianca')::uuid);
select tests.link_staff_login(pg_temp.id('bianca', 'c'), pg_temp.v('bianca')::uuid);

select set_config('test.c', pg_temp.v('c'), true);
select set_config('test.bianca_c', pg_temp.id('bianca', 'c')::text, true);
select set_config('test.dona_c', pg_temp.v('dona_c'), true);
select set_config('test.manager_c', pg_temp.v('manager_c'), true);
select set_config('test.d1_09', pg_temp.at('09:00', 1)::text, true);
select set_config('test.d1_12', pg_temp.at('12:00', 1)::text, true);
select set_config('test.d2_09', pg_temp.at('09:00', 2)::text, true);
select set_config('test.d2_18', pg_temp.at('18:00', 2)::text, true);
select set_config('test.d5_00', pg_temp.at('00:00', 5)::text, true);
select set_config('test.d6_00', pg_temp.at('00:00', 6)::text, true);

-- ===========================================================================
-- 1. Deactivated, with something already started: cut, not erased
-- ===========================================================================
-- In C, on Bianca: a vacation that started two days ago and ends at the
-- local midnight after D+1, and a day off ahead on D+5.
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values
  (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'vacation', now() - interval '2 days', pg_temp.at('00:00', 2), true, pg_temp.v('dona_c')::uuid),
  (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'day_off', pg_temp.at('00:00', 5), pg_temp.at('00:00', 6), true, pg_temp.v('dona_c')::uuid);

select is(pg_temp.slots_b(1), '{}'::text[], 'before: the started vacation in C empties D+1 of Bianca in B');
select is(pg_temp.slots_b(5), '{}'::text[], 'before: the day off ahead in C empties D+5 too');

select tests.act_as(current_setting('test.dona_c')::uuid);
select lives_ok(
  format('select public.set_staff_member_active(%L, false)', current_setting('test.bianca_c')),
  'the owner of C deactivates Bianca''s record'
);
select tests.act_as_postgres();

select is(
  (select row(o.deleted_at is null, o.ends_at = now(), o.all_day, o.starts_at = now() - interval '2 days')::text
   from public.staff_time_off o where o.staff_member_id = pg_temp.id('bianca', 'c') and o.kind = 'vacation'),
  row(true, true, false, true)::text,
  'the started vacation is cut at the present, not cancelled: its past part stays'
);
select is(
  (select row(b.active, upper(b.period) = now(), lower(b.period) = now() - interval '2 days')::text
   from public.agenda_blocks b join public.staff_time_off o on o.id = b.time_off_id
   where o.staff_member_id = pg_temp.id('bianca', 'c') and o.kind = 'vacation'),
  row(true, true, true)::text,
  'its block is shortened to end now'
);
select is(
  (select o.deleted_at is not null from public.staff_time_off o
   where o.staff_member_id = pg_temp.id('bianca', 'c') and o.kind = 'day_off'),
  true,
  'the day off that had not started is cancelled, as before'
);
select is(pg_temp.live(pg_temp.id('bianca', 'c')), 0, 'nothing of her record counts ahead');
select is(pg_temp.slots_b(1), pg_temp.base(), 'after: D+1 of Bianca in B has every time again');
select is(pg_temp.slots_b(5), pg_temp.base(), 'after: D+5 too');
select is(
  (select l.new_data from public.audit_log l where l.record_id = pg_temp.id('bianca', 'c') and l.action = 'agenda.released'),
  '{"blocks": 0, "time_off": 2}'::jsonb,
  'audit: counts every row cut or released, and nothing else'
);
select is(
  private.release_future_agenda(pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'staff_member_deactivated'),
  '{"blocks": 0, "time_off": 0}'::jsonb,
  'run again, the release finds nothing (the cut rows end now)'
);

-- ===========================================================================
-- 2. Every road that writes a block or a time off on the inactive record
-- ===========================================================================
select tests.act_as(current_setting('test.dona_c')::uuid);
select throws_ok(
  format('select public.block_agenda_time(%L, %L, %L, %L)', current_setting('test.c'), current_setting('test.bianca_c'),
    current_setting('test.d2_09'), current_setting('test.d2_18')),
  'P0001', 'staff_inactive',
  'block_agenda_time by the owner: staff_inactive'
);
select throws_ok(
  format('select public.create_time_off(%L, %L, %L, %L)', current_setting('test.bianca_c'), 'vacation',
    current_setting('test.d1_09'), current_setting('test.d1_12')),
  'P0001', 'staff_inactive',
  'create_time_off by the owner: staff_inactive'
);
select throws_ok(
  format('select public.create_time_off(%L, %L, %L, %L, true)', current_setting('test.bianca_c'), 'day_off',
    current_setting('test.d5_00'), current_setting('test.d5_00')),
  'P0001', 'staff_inactive',
  'create_time_off of a whole day: staff_inactive'
);
select tests.act_as(current_setting('test.manager_c')::uuid);
select throws_ok(
  format('select public.block_agenda_time(%L, %L, %L, %L)', current_setting('test.c'), current_setting('test.bianca_c'),
    current_setting('test.d2_09'), current_setting('test.d2_18')),
  'P0001', 'staff_inactive',
  'block_agenda_time by the manager: staff_inactive'
);
select throws_ok(
  format('select public.create_time_off(%L, %L, %L, %L)', current_setting('test.bianca_c'), 'other',
    current_setting('test.d1_09'), current_setting('test.d1_12')),
  'P0001', 'staff_inactive',
  'create_time_off by the manager: staff_inactive'
);
select tests.act_as_postgres();
select throws_ok(
  format('insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by) values (%L, %L, %L, %L, %L, %L)',
    pg_temp.v('c'), pg_temp.id('bianca', 'c'), 'vacation', pg_temp.at('00:00', 7), pg_temp.at('00:00', 9), pg_temp.v('dona_c')),
  'P0001', 'staff_inactive',
  'a time off written straight into staff_time_off: its mirror refuses with staff_inactive'
);
select throws_ok(
  format('insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind) values (%L, %L, tstzrange(%L, %L, %L), %L)',
    pg_temp.v('c'), pg_temp.id('bianca', 'c'), pg_temp.at('09:00', 2), pg_temp.at('10:00', 2), '[)', 'block'),
  'P0001', 'staff_inactive',
  'a block written straight into agenda_blocks: staff_inactive'
);
select is(
  (select count(*)::int from public.staff_time_off o where o.staff_member_id = pg_temp.id('bianca', 'c') and o.deleted_at is null and o.ends_at > now()),
  0,
  'no time off was left behind by the refusals'
);
select is(pg_temp.slots_b(2), pg_temp.base(), 'and her times in B stay free');

-- Appointments keep their rules (Q5): an appointment on the inactive record
-- is still written with its blocks.
select lives_ok(
  format('select tests.add_appointment(%L, %L, %L)', pg_temp.v('client'), pg_temp.id('bianca', 'c'), pg_temp.at('10:00', 3)),
  'an appointment block on the inactive record is not refused by this rule'
);
-- Another professional of C, active, still gets blocks.
select set_config('test.juliana_c', pg_temp.id('juliana', 'c')::text, true);
select tests.act_as(current_setting('test.dona_c')::uuid);
select lives_ok(
  format('select public.block_agenda_time(%L, %L, %L, %L)', current_setting('test.c'), current_setting('test.juliana_c'),
    current_setting('test.d2_09'), current_setting('test.d2_18')),
  'an active professional of the same salon still gets a block'
);

-- ===========================================================================
-- 3. Activated again: blocks and time off are accepted again
-- ===========================================================================
select lives_ok(
  format('select public.set_staff_member_active(%L, true)', current_setting('test.bianca_c')),
  'the owner activates her record again'
);
select lives_ok(
  format('select public.create_time_off(%L, %L, %L, %L)', current_setting('test.bianca_c'), 'other',
    current_setting('test.d1_09'), current_setting('test.d1_12')),
  'reactivated: create_time_off works'
);
select lives_ok(
  format('select public.block_agenda_time(%L, %L, %L, %L)', current_setting('test.c'), current_setting('test.bianca_c'),
    current_setting('test.d2_09'), current_setting('test.d2_18')),
  'reactivated: block_agenda_time works'
);
select tests.act_as_postgres();
select is(pg_temp.live(pg_temp.id('bianca', 'c')), 2, 'reactivated: both count again');
select is(pg_temp.slots_b(2), '{}'::text[], 'and the new block takes her day in B, as any block does');

-- ===========================================================================
-- 4. A salon that closes with a time off and a block already started: cut
--    too (the block on Ana, another professional of A, so it crosses no
--    time off of Bianca)
-- ===========================================================================
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), 'vacation', now() - interval '1 day', pg_temp.at('00:00', 1), true, pg_temp.v('dona_a')::uuid);
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
values (pg_temp.v('a')::uuid, pg_temp.id('ana', 'a'), tstzrange(now() - interval '30 seconds', now() + interval '2 hours', '[)'), 'block');
select set_config('test.a', pg_temp.v('a'), true);
select set_config('test.dona_a', pg_temp.v('dona_a'), true);
select is(pg_temp.slots_b(0), '{}'::text[], 'before closing: the started vacation in A empties the base day in B');
select tests.act_as(current_setting('test.dona_a')::uuid);
select public.close_establishment(current_setting('test.a')::uuid);
select tests.act_as_postgres();
select is(
  (select row(o.deleted_at is null, o.ends_at = now(), o.all_day)::text
   from public.staff_time_off o where o.staff_member_id = pg_temp.id('bianca', 'a')),
  row(true, true, false)::text,
  'closing: the started vacation is cut at the present, not cancelled'
);
select is(
  (select row(b.active, upper(b.period) = now(), lower(b.period) = now() - interval '30 seconds')::text
   from public.agenda_blocks b where b.staff_member_id = pg_temp.id('ana', 'a') and b.kind = 'block'),
  row(true, true, true)::text,
  'closing: the started block of the salon is cut at the present, with its start kept'
);
select is(pg_temp.slots_b(0), pg_temp.base(), 'after closing: the base day in B has every time again');

-- ===========================================================================
-- 4b. What already existed (the one-off release at the end of 20261202130100):
--     a record deactivated before the fix, with a time off already started,
--     is cut too, not cancelled
-- ===========================================================================
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values (pg_temp.v('c')::uuid, pg_temp.id('ana', 'c'), 'vacation', now() - interval '1 day', now() + interval '3 days', true, pg_temp.v('dona_c')::uuid);
alter table public.staff_members disable trigger staff_members_release_agenda_on_deactivation;
update public.staff_members set active = false where id = pg_temp.id('ana', 'c');
alter table public.staff_members enable trigger staff_members_release_agenda_on_deactivation;
select ok((private.release_stale_agenda() ->> 'time_off')::int >= 1, 'release_stale_agenda finds the old time off');
select is(
  (select row(o.deleted_at is null, o.ends_at = now(), o.all_day)::text
   from public.staff_time_off o where o.staff_member_id = pg_temp.id('ana', 'c')),
  row(true, true, false)::text,
  'the old started time off is cut at the present, not cancelled'
);

-- ===========================================================================
-- 5. The recreated functions keep owner, security definer, empty
--    search_path and grants
-- ===========================================================================
select is(
  (select array_agg(row(p.oid::regprocedure::text, p.proowner::regrole::text, p.prosecdef, p.proconfig::text,
     p.proacl::text, pg_get_function_result(p.oid))::text order by p.proname)
   from pg_proc p where p.oid in ('private.agenda_blocks_prepare()'::regprocedure,
     'private.release_future_agenda(uuid, uuid, text)'::regprocedure)),
  array[
    row('private.agenda_blocks_prepare()', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}', 'trigger')::text,
    row('private.release_future_agenda(uuid,uuid,text)', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}', 'jsonb')::text],
  'agenda_blocks_prepare and release_future_agenda: same signature, owner, security definer, search_path and grants'
);

select * from finish();
rollback;
