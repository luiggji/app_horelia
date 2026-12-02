-- The blocks and time off of a closed salon or of a deactivated record stop
-- counting (spec 005, FR-003, FR-058, FR-060; owner's decision of 02/12/2026,
-- decisions.md 6.5, option A; fix 20261202130000). Bianca's account works in
-- the Studio A (which closes), the Espaço B (where her times are read) and
-- the Studio C (where her record is deactivated): what A and C had not yet
-- lived stops hiding her times in B, in every read that offers times, while
-- the appointments follow the spec (A's future ones cancelled, C's kept).
-- The Studio D, unrelated, never changes. Every day is built in the time
-- zone of the salon, never from the session's current_date or time zone.
begin;

select plan(89);

select tests.create_user('dona@a.test', 'Dona A', '13400000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b.test', 'Dona B', '13400000-0000-4000-8000-00000000000b');
select tests.create_user('dona@c.test', 'Dona C', '13400000-0000-4000-8000-00000000000c');
select tests.create_user('dona@d.test', 'Dona D', '13400000-0000-4000-8000-00000000000d');
select tests.create_user('dona@e.test', 'Dona E', '13400000-0000-4000-8000-00000000000e');
select tests.create_user('bianca@tres.test', 'Bianca Três Salões', '13400000-0000-4000-8000-000000000001');
select tests.create_user('rosa@antiga.test', 'Rosa Dados Antigos', '13400000-0000-4000-8000-000000000002');
select tests.create_client('cliente@libera.test', 'Cliente Libera', '+5543990001340', '13400000-0000-4000-8000-000000000003');
select tests.create_client('remarca@libera.test', 'Cliente Remarca', '+5543990001341', '13400000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('13400000-0000-4000-8000-00000000000a', '134a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('13400000-0000-4000-8000-00000000000b', '134a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.create_agenda_salon('13400000-0000-4000-8000-00000000000c', '134a0000-0000-4000-8000-00000000000c', 'Studio C');
select tests.create_agenda_salon('13400000-0000-4000-8000-00000000000d', '134a0000-0000-4000-8000-00000000000d', 'Studio D');
select tests.create_agenda_salon('13400000-0000-4000-8000-00000000000e', '134a0000-0000-4000-8000-00000000000e', 'Studio E');

-- Every salon opens on every national holiday: no day below closes by chance.
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h
cross join public.establishments e where e.id::text like '134a0000-%';

create temp table t (k text primary key, v text) on commit drop;
insert into t values
  ('a', '134a0000-0000-4000-8000-00000000000a'), ('b', '134a0000-0000-4000-8000-00000000000b'),
  ('c', '134a0000-0000-4000-8000-00000000000c'), ('d', '134a0000-0000-4000-8000-00000000000d'),
  ('e', '134a0000-0000-4000-8000-00000000000e'),
  ('dona_a', '13400000-0000-4000-8000-00000000000a'), ('dona_b', '13400000-0000-4000-8000-00000000000b'),
  ('dona_c', '13400000-0000-4000-8000-00000000000c'), ('bianca', '13400000-0000-4000-8000-000000000001'),
  ('rosa', '13400000-0000-4000-8000-000000000002'), ('client', '13400000-0000-4000-8000-000000000003'),
  ('mover', '13400000-0000-4000-8000-000000000004');
-- The base day: a Wednesday two to three weeks ahead, in the salon's zone.
insert into t select 'day', (d + ((3 - extract(isodow from d)::int + 7) % 7))::text
from (select (now() at time zone 'America/Sao_Paulo')::date + 14 as d) as x;

create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text) returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.day(p_plus int default 0) returns date language sql as $$ select pg_temp.v('day')::date + p_plus $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.day(p_plus), p_time) $$;
create function pg_temp.line(p_service text, p_staff text, p_salon text default 'b') returns jsonb
  language sql as $$
    select jsonb_build_object('service_id', pg_temp.id(p_service, p_salon), 'variant_id', null, 'addon_ids', '[]'::jsonb,
      'staff_member_id', case when p_staff is null then null else pg_temp.id(p_staff, p_salon) end) $$;
create function pg_temp.resolved(p_lines jsonb, p_salon text default 'b') returns private.booking_line[]
  language sql as $$ select array(select l from private.resolve_booking_lines(pg_temp.v(p_salon)::uuid, p_lines) as l) $$;
-- A clock a week before the base day.
create function pg_temp.now0() returns timestamptz language sql as $$ select pg_temp.at('08:00', -7) $$;
-- The free starts of a day as local HH:MI, for a professional of a salon.
create function pg_temp.slots(p_staff text, p_plus int, p_salon text default 'b', p_service text default 'manicure') returns text[]
  language sql as $$
    select coalesce(array_agg(to_char(s.starts_at at time zone 'America/Sao_Paulo', 'HH24:MI') order by s.starts_at), '{}')
    from private.compute_slots(pg_temp.v(p_salon)::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line(p_service, p_staff, p_salon)), p_salon),
      pg_temp.day(p_plus), pg_temp.day(p_plus), pg_temp.now0()) as s $$;
-- Bianca's manicures in B: the times of the day, 60 min each (lunch 12h-13h).
create function pg_temp.base() returns text[] language sql as $$
  select array['09:00', '09:30', '10:00', '10:30', '11:00',
    '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'] $$;
-- The level of a day in the month of B for Bianca, as a visitor reads it.
create function pg_temp.level(p_plus int) returns text language sql as $$
  select l ->> 'level' from jsonb_array_elements(public.get_availability_month(pg_temp.v('b')::uuid,
    jsonb_build_array(pg_temp.line('manicure', 'bianca')), extract(year from pg_temp.day(p_plus))::int,
    extract(month from pg_temp.day(p_plus))::int) -> 'days') as l
  where (l ->> 'date')::date = pg_temp.day(p_plus) $$;
-- The active blocks without an appointment of a record that have not ended.
create function pg_temp.live(p_staff uuid) returns int language sql as $$
  select count(*)::int from public.agenda_blocks b
  where b.staff_member_id = p_staff and b.active and b.kind in ('block', 'time_off') and upper(b.period) > now() $$;

-- One account, three salons (research R1).
select tests.link_staff_login(pg_temp.id('bianca', 'a'), pg_temp.v('bianca')::uuid);
select tests.link_staff_login(pg_temp.id('bianca', 'b'), pg_temp.v('bianca')::uuid);
select tests.link_staff_login(pg_temp.id('bianca', 'c'), pg_temp.v('bianca')::uuid);

-- ===========================================================================
-- 1. Salon A closes
-- ===========================================================================
-- In A, on Bianca: a block of the salon on the base day 14h-15h; time off of
-- the four kinds (block D+1 9h-12h, other D+2 15h-16h, day_off D+3, vacation
-- D+7 and D+8); an appointment on D+9 at 10h; and a time off that already
-- ended. Ana of B and the Studio D, unrelated, have their own blocks.
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note)
values (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), tstzrange(pg_temp.at('14:00'), pg_temp.at('15:00'), '[)'), 'block', 'Curso');
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values
  (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), 'block', pg_temp.at('09:00', 1), pg_temp.at('12:00', 1), false, pg_temp.v('dona_a')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), 'other', pg_temp.at('15:00', 2), pg_temp.at('16:00', 2), false, pg_temp.v('dona_a')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), 'day_off', pg_temp.at('00:00', 3), pg_temp.at('00:00', 4), true, pg_temp.v('dona_a')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), 'vacation', pg_temp.at('00:00', 7), pg_temp.at('00:00', 9), true, pg_temp.v('dona_a')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('bianca', 'a'), 'other', now() - interval '3 days', now() - interval '2 days', false, pg_temp.v('dona_a')::uuid);
insert into t select 'appt_a', tests.add_appointment(pg_temp.v('client')::uuid, pg_temp.id('bianca', 'a'), pg_temp.at('10:00', 9))::text;
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
values
  (pg_temp.v('b')::uuid, pg_temp.id('ana', 'b'), tstzrange(pg_temp.at('14:00'), pg_temp.at('15:00'), '[)'), 'block'),
  (pg_temp.v('d')::uuid, pg_temp.id('bianca', 'd'), tstzrange(pg_temp.at('14:00'), pg_temp.at('15:00'), '[)'), 'block');
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values (pg_temp.v('d')::uuid, pg_temp.id('ana', 'd'), 'day_off', pg_temp.at('00:00', 3), pg_temp.at('00:00', 4), true,
  '13400000-0000-4000-8000-00000000000d');
-- The client who moves: an appointment in B with Bianca on D+1 at 13h.
insert into t select 'moving', tests.add_appointment(pg_temp.v('mover')::uuid, pg_temp.id('bianca', 'b'), pg_temp.at('13:00', 1))::text;
-- A waitlist entry in B for the day off (D+3), with Bianca.
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values (pg_temp.v('b')::uuid, pg_temp.v('client')::uuid, pg_temp.day(3), '{morning,afternoon}',
  jsonb_build_array(pg_temp.line('manicure', 'bianca')));

-- Before: A's blocks and time off hide Bianca's times in B (the problem).
select is(
  pg_temp.slots('bianca', 0),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'before closing: the block of A hides 13h30 to 14h30 of Bianca in B'
);
select is(pg_temp.slots('bianca', 3), '{}'::text[], 'before closing: the day off in A empties her day in B');
select is(pg_temp.level(3), 'full', 'before closing: the month of B shows the day off as full');
select is(
  private.next_free_slot_for_staff(pg_temp.id('bianca', 'b'), pg_temp.at('08:00', 3)),
  pg_temp.at('09:00', 5),
  'before closing: her next free time in B skips the day off'
);
select is(
  (select count(*)::int from public.notifications n join public.waitlist_entries w on w.id = n.waitlist_entry_id
   where n.kind = 'waitlist_opening' and w.establishment_id = pg_temp.v('b')::uuid and w.local_date = pg_temp.day(3)),
  0,
  'before closing: the waitlist entry for the day off got no notice'
);
select set_config('test.b', pg_temp.v('b'), true);
select set_config('test.a', pg_temp.v('a'), true);
select set_config('test.line_b', jsonb_build_array(pg_temp.line('manicure', 'bianca'))::text, true);
select set_config('test.d0_14', pg_temp.at('14:00')::text, true);
select set_config('test.d1_10', pg_temp.at('10:00', 1)::text, true);
select set_config('test.moving', pg_temp.v('moving'), true);
select set_config('test.client', pg_temp.v('client'), true);
select set_config('test.mover', pg_temp.v('mover'), true);
select tests.act_as(current_setting('test.client')::uuid);
select throws_ok(
  format('select public.book_appointment(%L, %L, %L, %L)', current_setting('test.b'), current_setting('test.line_b'),
    current_setting('test.d0_14'), gen_random_uuid()),
  'P0001', 'slot_unavailable',
  'before closing: booking Bianca in B at 14h is refused'
);
select tests.act_as(current_setting('test.mover')::uuid);
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', current_setting('test.moving'), current_setting('test.d1_10')),
  'P0001', 'slot_unavailable',
  'before closing: moving to D+1 at 10h, under the time off of A, is refused'
);

-- The owner closes A.
select tests.act_as_postgres();
select set_config('test.dona_a', pg_temp.v('dona_a'), true);
select tests.act_as(current_setting('test.dona_a')::uuid);
select lives_ok(
  format('select public.close_establishment(%L)', current_setting('test.a')),
  'the owner closes A'
);
select tests.act_as_postgres();

-- In the data.
select is(pg_temp.live(pg_temp.id('bianca', 'a')), 0, 'A: no block nor time off of Bianca that has not ended is active');
select is(
  (select count(*)::int from public.agenda_blocks b where b.establishment_id = pg_temp.v('a')::uuid
   and b.kind in ('block', 'time_off') and b.active and upper(b.period) > now()),
  0,
  'A: nothing of the closed salon still counts'
);
select is(
  (select count(*)::int from public.staff_time_off o where o.establishment_id = pg_temp.v('a')::uuid
   and o.deleted_at is not null and o.ends_at > now()),
  4,
  'A: the four time off that had not ended are cancelled, as cancel_time_off does'
);
select is(
  (select deleted_at from public.staff_time_off o where o.establishment_id = pg_temp.v('a')::uuid and o.ends_at < now()),
  null,
  'A: the time off that had already ended stays as it was'
);
select ok(
  (select bool_and(b.released_at is not null) from public.agenda_blocks b
   where b.establishment_id = pg_temp.v('a')::uuid and b.kind in ('block', 'time_off') and upper(b.period) > now()),
  'A: each one has its released_at'
);
select is(
  (select status::text from public.establishments where id = pg_temp.v('a')::uuid),
  'closed',
  'A is closed'
);

-- The appointments follow the spec (Q6, FR-060): A's future one is cancelled
-- by the salon; B's is untouched.
select is(
  (select status::text from public.appointments where id = pg_temp.v('appt_a')::uuid),
  'cancelled_by_establishment',
  'the future appointment in A is cancelled by the salon, as before'
);
select is(
  (select status::text from public.appointments where id = pg_temp.v('moving')::uuid),
  'confirmed',
  'the appointment in B is untouched'
);
select is(
  (select count(*)::int from public.agenda_blocks b where b.appointment_id = pg_temp.v('moving')::uuid and b.active),
  (select count(*)::int from public.agenda_blocks b where b.appointment_id = pg_temp.v('moving')::uuid),
  'and its blocks still count'
);

-- Every read of B offers her times again.
select is(pg_temp.slots('bianca', 0), pg_temp.base(), 'after: the base day in B has every time (block of A)');
select is(pg_temp.slots('bianca', 1),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'after: D+1 has the morning again (time off of kind block); only her own appointment at 13h stays');
select is(pg_temp.slots('bianca', 2), pg_temp.base(), 'after: D+2 has every time (time off of kind other)');
select is(pg_temp.slots('bianca', 3), pg_temp.base(), 'after: D+3 has every time (day off)');
select is(pg_temp.slots('bianca', 7), pg_temp.base(), 'after: D+7 has every time (vacation, first day)');
select is(pg_temp.slots('bianca', 8), pg_temp.base(), 'after: D+8 has every time (vacation, second day)');
select is(pg_temp.slots('bianca', 9), pg_temp.base(), 'after: D+9 has every time (the cancelled appointment of A)');
select is(
  (select s.staff_options from private.compute_slots(pg_temp.v('b')::uuid,
     pg_temp.resolved(jsonb_build_array(pg_temp.line('manicure', null))), pg_temp.day(), pg_temp.day(), pg_temp.now0()) as s
   where s.starts_at = pg_temp.at('14:00')),
  jsonb_build_array(jsonb_build_array(pg_temp.id('bianca', 'b'))),
  'after: sem preferência at 14h offers Bianca'
);
select is(pg_temp.level(3), 'available', 'after: the month of B shows the day off as available');
select is(
  private.next_free_slot_for_staff(pg_temp.id('bianca', 'b'), pg_temp.at('08:00', 3)),
  pg_temp.at('09:00', 3),
  'after: her next free time in B is the morning of the old day off'
);
select set_config('test.day0', pg_temp.day()::text, true);
select set_config('test.base0', (select jsonb_agg(to_jsonb(pg_temp.at(x::time)) order by x) from unnest(pg_temp.base()) as x)::text, true);
select tests.act_as_anon();
select is(
  public.get_available_slots(current_setting('test.b')::uuid, current_setting('test.line_b')::jsonb,
    current_setting('test.day0')::date) -> 'slots',
  current_setting('test.base0')::jsonb,
  'after: get_available_slots, as a visitor, offers the whole day'
);
select ok(
  public.get_nearest_slots(current_setting('test.b')::uuid, current_setting('test.line_b')::jsonb,
    current_setting('test.d0_14')::timestamptz) -> 'slots'
    @> jsonb_build_array(current_setting('test.d0_14')::timestamptz - interval '30 minutes',
      current_setting('test.d0_14')::timestamptz + interval '30 minutes'),
  'after: get_nearest_slots around 14h offers 13h30 and 14h30, which the block of A hid'
);
select tests.act_as_postgres();
-- The waitlist of B is told (the release enqueued the opening).
select ok(
  exists (select 1 from pgmq.q_agenda_openings q where q.message ->> 'establishment_id' = pg_temp.v('b')
    and q.message ->> 'reason' = 'block_released' and (q.message ->> 'local_date')::date = pg_temp.day(3)),
  'after: the opening of the old day off in B is sent to the round'
);
select isnt(
  private.offer_waitlist_entry((select w.id from public.waitlist_entries w
    where w.establishment_id = pg_temp.v('b')::uuid and w.local_date = pg_temp.day(3)), now()),
  null,
  'after: the round offers the waitlist entry of that day'
);
select is(
  (select count(*)::int from public.notifications n join public.waitlist_entries w on w.id = n.waitlist_entry_id
   where n.kind = 'waitlist_opening' and w.establishment_id = pg_temp.v('b')::uuid and w.local_date = pg_temp.day(3)),
  1,
  'after: the waitlist entry for the old day off gets its notice'
);
select tests.act_as(current_setting('test.client')::uuid);
select lives_ok(
  format('select public.book_appointment(%L, %L, %L, %L)', current_setting('test.b'), current_setting('test.line_b'),
    current_setting('test.d0_14'), gen_random_uuid()),
  'after: booking Bianca in B at 14h works'
);
select tests.act_as(current_setting('test.mover')::uuid);
select lives_ok(
  format('select public.reschedule_appointment(%L, %L)', current_setting('test.moving'), current_setting('test.d1_10')),
  'after: moving to D+1 at 10h works'
);
select tests.act_as_postgres();
select is(
  (select starts_at from public.appointments where id = pg_temp.v('moving')::uuid),
  pg_temp.at('10:00', 1),
  'and the appointment is now at 10h'
);

-- Isolation: nothing of another professional or of an unrelated salon moved.
select is(pg_temp.live(pg_temp.id('ana', 'b')), 1, 'the block of Ana in B still counts');
select is(pg_temp.live(pg_temp.id('bianca', 'd')), 1, 'the block of the Studio D still counts');
select is(pg_temp.live(pg_temp.id('ana', 'd')), 1, 'the day off of the Studio D still counts');
select is(
  (select count(*)::int from public.staff_time_off o where o.establishment_id = pg_temp.v('d')::uuid and o.deleted_at is not null),
  0,
  'no time off of the Studio D was cancelled'
);
select is(
  (select count(*)::int from public.audit_log l where l.establishment_id in (pg_temp.v('b')::uuid, pg_temp.v('d')::uuid)
   and l.action = 'agenda.released'),
  0,
  'and no release was logged for B or D'
);

-- The history: one summary for the salon, with counts only, and the block
-- logged as released with the reason; the closing itself keeps its own.
select is(
  (select row(l.table_name, l.record_id, l.reason, l.new_data, l.actor_capacity)::text from public.audit_log l
   where l.establishment_id = pg_temp.v('a')::uuid and l.action = 'agenda.released'),
  row('establishments', pg_temp.v('a')::uuid, 'establishment_closed', '{"blocks": 1, "time_off": 4}'::jsonb, 'owner')::text,
  'audit: one agenda.released for A, by the owner, counts only'
);
select is(
  (select l.reason from public.audit_log l
   where l.establishment_id = pg_temp.v('a')::uuid and l.action = 'agenda_block.released'),
  'establishment_closed',
  'audit: the block of the salon is logged as released, with the reason'
);
select is(
  (select count(*)::int from public.audit_log l
   where l.establishment_id = pg_temp.v('a')::uuid and l.table_name = 'establishments' and l.action <> 'agenda.released'
     and l.created_at = now() and l.reason is not null),
  0,
  'audit: the change of status of A carries no borrowed reason (the context is given back)'
);

-- Idempotent: nothing more to release, and closing again is refused.
select is(
  private.release_future_agenda(pg_temp.v('a')::uuid, null, 'establishment_closed'),
  '{"blocks": 0, "time_off": 0}'::jsonb,
  'releasing A again finds nothing'
);
select is(
  (select count(*)::int from public.audit_log l where l.establishment_id = pg_temp.v('a')::uuid and l.action = 'agenda.released'),
  1,
  'and logs nothing'
);
select tests.act_as(current_setting('test.dona_a')::uuid);
select throws_ok(
  format('select public.close_establishment(%L)', current_setting('test.a')),
  'P0001', 'invalid_status_transition',
  'closing A again is refused'
);
select tests.act_as_postgres();

-- ===========================================================================
-- 2. Bianca's record in C is deactivated (and the salon suspended first)
-- ===========================================================================
-- In C, on Bianca: D+12 (Monday) a block 10h-11h, an appointment at 13h and
-- time off of kind other 15h-16h; D+13 a day off; D+14 time off of kind
-- block 9h-12h; D+15 and D+16 vacation. Juliana of C has a day off on D+13.
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
values (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), tstzrange(pg_temp.at('10:00', 12), pg_temp.at('11:00', 12), '[)'), 'block');
insert into t select 'appt_c', tests.add_appointment(pg_temp.v('client')::uuid, pg_temp.id('bianca', 'c'), pg_temp.at('13:00', 12))::text;
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values
  (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'other', pg_temp.at('15:00', 12), pg_temp.at('16:00', 12), false, pg_temp.v('dona_c')::uuid),
  (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'day_off', pg_temp.at('00:00', 13), pg_temp.at('00:00', 14), true, pg_temp.v('dona_c')::uuid),
  (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'block', pg_temp.at('09:00', 14), pg_temp.at('12:00', 14), false, pg_temp.v('dona_c')::uuid),
  (pg_temp.v('c')::uuid, pg_temp.id('bianca', 'c'), 'vacation', pg_temp.at('00:00', 15), pg_temp.at('00:00', 17), true, pg_temp.v('dona_c')::uuid),
  (pg_temp.v('c')::uuid, pg_temp.id('juliana', 'c'), 'day_off', pg_temp.at('00:00', 13), pg_temp.at('00:00', 14), true, pg_temp.v('dona_c')::uuid);
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values (pg_temp.v('b')::uuid, pg_temp.v('client')::uuid, pg_temp.day(13), '{morning,afternoon}',
  jsonb_build_array(pg_temp.line('manicure', 'bianca')));

select is(
  pg_temp.slots('bianca', 12),
  array['09:00', '11:00', '14:00', '16:00', '16:30', '17:00'],
  'before deactivating: the block, the appointment and the time off of C hide her times in B'
);
select is(pg_temp.slots('bianca', 13), '{}'::text[], 'before deactivating: the day off in C empties her day in B');

-- A suspension is not a closing (Q6, FR-059): everything keeps counting.
select tests.set_establishment_status(pg_temp.v('c')::uuid, 'suspended');
select is(pg_temp.live(pg_temp.id('bianca', 'c')), 5, 'C suspended: her blocks and time off still count');
select is(pg_temp.slots('bianca', 13), '{}'::text[], 'C suspended: her day in B is still taken');
select tests.set_establishment_status(pg_temp.v('c')::uuid, 'approved');
select is(pg_temp.live(pg_temp.id('bianca', 'c')), 5, 'C approved again: nothing changed');

select set_config('test.c', pg_temp.v('c'), true);
select set_config('test.bianca_c', pg_temp.id('bianca', 'c')::text, true);
select set_config('test.dona_c', pg_temp.v('dona_c'), true);
select set_config('test.d13_10', pg_temp.at('10:00', 13)::text, true);
select set_config('test.d14_10', pg_temp.at('10:00', 14)::text, true);
select tests.act_as(current_setting('test.client')::uuid);
select throws_ok(
  format('select public.book_appointment(%L, %L, %L, %L)', current_setting('test.b'), current_setting('test.line_b'),
    current_setting('test.d13_10'), gen_random_uuid()),
  'P0001', 'slot_unavailable',
  'before deactivating: booking Bianca in B on the day off is refused'
);
select tests.act_as(current_setting('test.mover')::uuid);
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', current_setting('test.moving'), current_setting('test.d14_10')),
  'P0001', 'slot_unavailable',
  'before deactivating: moving to D+14 at 10h, under the time off of C, is refused'
);

select tests.act_as(current_setting('test.dona_c')::uuid);
select lives_ok(
  format('select public.set_staff_member_active(%L, false)', current_setting('test.bianca_c')),
  'the owner of C deactivates Bianca''s record'
);
select tests.act_as_postgres();

select is(pg_temp.live(pg_temp.id('bianca', 'c')), 0, 'C: nothing of her record that has not ended counts');
select is(
  (select count(*)::int from public.staff_time_off o where o.staff_member_id = pg_temp.id('bianca', 'c') and o.deleted_at is not null),
  4,
  'C: her four time off are cancelled'
);
select is(
  (select status::text from public.appointments where id = pg_temp.v('appt_c')::uuid),
  'confirmed',
  'C: her appointment stays, as Q5 says'
);
select is(
  (select bool_and(b.active) from public.agenda_blocks b where b.appointment_id = pg_temp.v('appt_c')::uuid),
  true,
  'C: and its blocks still count'
);
select is(pg_temp.live(pg_temp.id('juliana', 'c')), 1, 'C: the day off of Juliana, another professional, still counts');
select is(pg_temp.slots('bianca', 12),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'after: D+12 in B has every time but her kept appointment in C');
select is(pg_temp.slots('bianca', 13), pg_temp.base(), 'after: D+13 has every time (day off)');
select is(pg_temp.slots('bianca', 14), pg_temp.base(), 'after: D+14 has every time (time off of kind block)');
select is(pg_temp.slots('bianca', 15), pg_temp.base(), 'after: D+15 has every time (vacation)');
select is(pg_temp.slots('bianca', 16), pg_temp.base(), 'after: D+16 has every time (vacation)');
select is(pg_temp.level(13), 'available', 'after: the month of B shows the day off as available');
select is(
  private.next_free_slot_for_staff(pg_temp.id('bianca', 'b'), pg_temp.at('08:00', 13)),
  pg_temp.at('09:00', 13),
  'after: her next free time in B is the morning of the old day off'
);
select ok(
  exists (select 1 from pgmq.q_agenda_openings q where q.message ->> 'establishment_id' = pg_temp.v('b')
    and q.message ->> 'reason' = 'block_released' and (q.message ->> 'local_date')::date = pg_temp.day(13)),
  'after: the opening of the old day off in B is sent to the round'
);
select isnt(
  private.offer_waitlist_entry((select w.id from public.waitlist_entries w
    where w.establishment_id = pg_temp.v('b')::uuid and w.local_date = pg_temp.day(13)), now()),
  null,
  'after: the round offers the waitlist entry of that day'
);
select is(
  (select count(*)::int from public.notifications n join public.waitlist_entries w on w.id = n.waitlist_entry_id
   where n.kind = 'waitlist_opening' and w.establishment_id = pg_temp.v('b')::uuid and w.local_date = pg_temp.day(13)),
  1,
  'after: the waitlist entry in B for the old day off gets its notice'
);
select tests.act_as(current_setting('test.client')::uuid);
select lives_ok(
  format('select public.book_appointment(%L, %L, %L, %L)', current_setting('test.b'), current_setting('test.line_b'),
    current_setting('test.d13_10'), gen_random_uuid()),
  'after: booking Bianca in B on the old day off works'
);
select tests.act_as(current_setting('test.mover')::uuid);
select lives_ok(
  format('select public.reschedule_appointment(%L, %L)', current_setting('test.moving'), current_setting('test.d14_10')),
  'after: moving to D+14 at 10h works'
);
select tests.act_as_postgres();
select is(
  (select row(l.table_name, l.reason, l.new_data, l.actor_capacity)::text from public.audit_log l
   where l.record_id = pg_temp.id('bianca', 'c') and l.action = 'agenda.released'),
  row('staff_members', 'staff_member_deactivated', '{"blocks": 1, "time_off": 4}'::jsonb, 'owner')::text,
  'audit: one agenda.released for her record, by the owner, counts only'
);

-- Activated again: nothing comes back by itself.
select tests.act_as(current_setting('test.dona_c')::uuid);
select lives_ok(
  format('select public.set_staff_member_active(%L, true)', current_setting('test.bianca_c')),
  'the owner activates her record again'
);
select tests.act_as_postgres();
select is(pg_temp.live(pg_temp.id('bianca', 'c')), 0, 'reactivated: the released blocks and time off stay released');
select is(
  (select count(*)::int from public.staff_time_off o where o.staff_member_id = pg_temp.id('bianca', 'c') and o.deleted_at is null),
  0,
  'reactivated: no time off came back'
);
select is(pg_temp.slots('bianca', 15), pg_temp.base(), 'reactivated: her times in B stay free');
-- Deactivated again: nothing left, nothing logged.
select tests.act_as(current_setting('test.dona_c')::uuid);
select public.set_staff_member_active(current_setting('test.bianca_c')::uuid, false);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log l where l.record_id = pg_temp.id('bianca', 'c') and l.action = 'agenda.released'),
  1,
  'deactivated again: nothing to release, nothing logged'
);

-- ===========================================================================
-- 3. What already existed: a salon closed and a record deactivated before
--    this fix (the triggers switched off to rebuild that state)
-- ===========================================================================
-- Rosa works in B (Juliana's record), in E and in C (Ana's record).
select tests.link_staff_login(pg_temp.id('juliana', 'b'), pg_temp.v('rosa')::uuid);
select tests.link_staff_login(pg_temp.id('ana', 'e'), pg_temp.v('rosa')::uuid);
select tests.link_staff_login(pg_temp.id('ana', 'c'), pg_temp.v('rosa')::uuid);
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
values (pg_temp.v('e')::uuid, pg_temp.id('ana', 'e'), tstzrange(pg_temp.at('09:00', 19), pg_temp.at('18:00', 19), '[)'), 'block');
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values
  (pg_temp.v('e')::uuid, pg_temp.id('ana', 'e'), 'vacation', pg_temp.at('00:00', 20), pg_temp.at('00:00', 21), true,
   '13400000-0000-4000-8000-00000000000e'),
  (pg_temp.v('c')::uuid, pg_temp.id('ana', 'c'), 'day_off', pg_temp.at('00:00', 21), pg_temp.at('00:00', 22), true, pg_temp.v('dona_c')::uuid);
alter table public.establishments disable trigger establishments_release_agenda_on_closing;
alter table public.staff_members disable trigger staff_members_release_agenda_on_deactivation;
select tests.set_establishment_status(pg_temp.v('e')::uuid, 'closed');
update public.staff_members set active = false where id = pg_temp.id('ana', 'c');
alter table public.establishments enable trigger establishments_release_agenda_on_closing;
alter table public.staff_members enable trigger staff_members_release_agenda_on_deactivation;

select is(pg_temp.live(pg_temp.id('ana', 'e')) + pg_temp.live(pg_temp.id('ana', 'c')), 3,
  'the old state: the closed salon and the inactive record still have their blocks');
select is(pg_temp.slots('juliana', 19, 'b', 'escova'), '{}'::text[], 'and they empty Rosa''s days in B');
select ok(
  (private.release_stale_agenda() ->> 'blocks')::int >= 1,
  'release_stale_agenda (what the migration runs) releases them'
);
select is(pg_temp.live(pg_temp.id('ana', 'e')) + pg_temp.live(pg_temp.id('ana', 'c')), 0,
  'nothing of the closed salon nor of the inactive record counts any more');
select is(
  array[pg_temp.slots('juliana', 19, 'b', 'escova'), pg_temp.slots('juliana', 20, 'b', 'escova'), pg_temp.slots('juliana', 21, 'b', 'escova')],
  array[
    array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
    array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
    array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00']],
  'Rosa''s three days in B have every time again'
);
select is(
  (select array_agg(row(l.establishment_id = pg_temp.v('e')::uuid, l.reason, l.actor_capacity)::text order by l.reason)
   from public.audit_log l where l.action = 'agenda.released'
     and l.establishment_id in (pg_temp.v('e')::uuid, pg_temp.v('c')::uuid) and l.record_id <> pg_temp.id('bianca', 'c')),
  array[row(true, 'establishment_closed', 'system')::text, row(false, 'staff_member_deactivated', 'system')::text],
  'audit: each one logged, by the system, with its reason'
);
select is(
  coalesce(current_setting('horelia.erasure', true), ''),
  '',
  'the mark that lets it write in a closed salon is given back'
);
select is(private.release_stale_agenda(), '{"blocks": 0, "time_off": 0}'::jsonb, 'run again, it releases nothing');
select throws_ok(
  format('update public.agenda_blocks set note = %L where establishment_id = %L', 'x', pg_temp.v('e')),
  'P0001', 'establishment_closed',
  'and the closed salon is read-only again'
);

-- ===========================================================================
-- 4. The functions and triggers: owner, security definer, empty search_path,
--    execute only for postgres
-- ===========================================================================
select is(
  (select array_agg(row(p.proname, p.proowner::regrole::text, p.prosecdef, p.proconfig::text, p.proacl::text)::text order by p.proname)
   from pg_proc p where p.pronamespace = 'private'::regnamespace
     and p.proname in ('release_future_agenda', 'release_agenda_on_closing', 'release_agenda_on_deactivation', 'release_stale_agenda')),
  array[
    row('release_agenda_on_closing', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}')::text,
    row('release_agenda_on_deactivation', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}')::text,
    row('release_future_agenda', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}')::text,
    row('release_stale_agenda', 'postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}')::text],
  'the four new functions: owner postgres, security definer, empty search_path, execute only for postgres'
);
select ok(
  not has_function_privilege('anon', 'private.release_future_agenda(uuid, uuid, text)', 'execute')
  and not has_function_privilege('authenticated', 'private.release_future_agenda(uuid, uuid, text)', 'execute')
  and not has_function_privilege('service_role', 'private.release_future_agenda(uuid, uuid, text)', 'execute')
  and not has_function_privilege('anon', 'private.release_stale_agenda()', 'execute')
  and not has_function_privilege('authenticated', 'private.release_stale_agenda()', 'execute')
  and not has_function_privilege('service_role', 'private.release_stale_agenda()', 'execute'),
  'no API role can call the release'
);
select is(
  (select array_agg(row(c.relname, g.tgname, g.tgenabled)::text order by g.tgname) from pg_trigger g join pg_class c on c.oid = g.tgrelid
   where g.tgname in ('establishments_release_agenda_on_closing', 'staff_members_release_agenda_on_deactivation')),
  array[row('establishments', 'establishments_release_agenda_on_closing', 'O')::text,
    row('staff_members', 'staff_members_release_agenda_on_deactivation', 'O')::text],
  'both triggers are in place and enabled'
);

select * from finish();
rollback;
