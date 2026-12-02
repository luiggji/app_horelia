-- Free times and the agenda blocks without an appointment (spec 005, FR-003,
-- FR-024; fix 20261201130000): a block of the salon and a time off (each of
-- the four kinds of spec 004) hide their times from every read that offers
-- times, for a normal query; rescheduling still ignores only the appointment
-- being moved; a block of another professional or of another salon changes
-- nothing. Every day is built in the time zone of the salon, never from the
-- session's current_date or time zone.
begin;

select plan(31);

select tests.create_user('dona@bloqueio.test', 'Dona Bloqueio', '13300000-0000-4000-8000-000000000001');
select tests.create_user('dona@outro.test', 'Dona Outro', '13300000-0000-4000-8000-000000000002');
select tests.create_client('cliente@bloqueio.test', 'Cliente Bloqueio', '+5543990001330', '13300000-0000-4000-8000-000000000003');
select tests.create_client('remarca@bloqueio.test', 'Cliente Remarca', '+5543990001331', '13300000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('13300000-0000-4000-8000-000000000001', '133a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('13300000-0000-4000-8000-000000000002', '133a0000-0000-4000-8000-00000000000b', 'Espaço Outro');

-- Both salons open on every national holiday: no day below closes by chance.
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h
cross join (values ('133a0000-0000-4000-8000-00000000000a'::uuid), ('133a0000-0000-4000-8000-00000000000b'::uuid)) as e (id);

-- The base day: a Wednesday two to three weeks ahead, counted from today in
-- the salon's zone (America/Sao_Paulo).
create temp table t (k text primary key, v text) on commit drop;
insert into t values ('a', '133a0000-0000-4000-8000-00000000000a'), ('b', '133a0000-0000-4000-8000-00000000000b'),
  ('dona', '13300000-0000-4000-8000-000000000001'), ('client', '13300000-0000-4000-8000-000000000003'),
  ('mover', '13300000-0000-4000-8000-000000000004');
insert into t select 'day', (d + ((3 - extract(isodow from d)::int + 7) % 7))::text
from (select (now() at time zone 'America/Sao_Paulo')::date + 14 as d) as x;

create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text default 'a') returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.day(p_plus int default 0) returns date language sql as $$ select pg_temp.v('day')::date + p_plus $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.day(p_plus), p_time) $$;
create function pg_temp.line(p_service text, p_staff text default null, p_salon text default 'a') returns jsonb
  language sql as $$
    select jsonb_build_object('service_id', pg_temp.id(p_service, p_salon), 'variant_id', null, 'addon_ids', '[]'::jsonb,
      'staff_member_id', case when p_staff is null then null else pg_temp.id(p_staff, p_salon) end) $$;
create function pg_temp.resolved(p_lines jsonb, p_salon text default 'a') returns private.booking_line[]
  language sql as $$ select array(select l from private.resolve_booking_lines(pg_temp.v(p_salon)::uuid, p_lines) as l) $$;
-- A clock a week before the base day.
create function pg_temp.now0() returns timestamptz language sql as $$ select pg_temp.at('08:00', -7) $$;
-- The free starts of a day as local HH:MI (a normal query: nothing ignored).
create function pg_temp.slots(p_staff text, p_plus int, p_salon text default 'a') returns text[]
  language sql as $$
    select coalesce(array_agg(to_char(s.starts_at at time zone 'America/Sao_Paulo', 'HH24:MI') order by s.starts_at), '{}')
    from private.compute_slots(pg_temp.v(p_salon)::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line('escova', p_staff, p_salon)), p_salon),
      pg_temp.day(p_plus), pg_temp.day(p_plus), pg_temp.now0()) as s $$;
-- Local HH:MI times of a day as the JSON array of instants a public read
-- answers (rendered in this session, so in the same zone as the answer).
create function pg_temp.instants(p_plus int, p_times text[]) returns jsonb
  language sql as $$
    select coalesce(jsonb_agg(to_jsonb(pg_temp.at(x::time, p_plus)) order by x), '[]'::jsonb) from unnest(p_times) as x $$;

-- Ana's day with nothing on it (every 30 min where the 45 min fit, lunch 12h-13h).
create temp table base (v text[]) on commit drop;
insert into base values (array['09:00', '09:30', '10:00', '10:30', '11:00',
  '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00']);

-- ---------------------------------------------------------------------------
-- A block of the salon (FR-024), written by the owner through the RPC:
-- Ana, base day, 14h to 15h.
-- ---------------------------------------------------------------------------
select set_config('test.salon', pg_temp.v('a'), true);
select set_config('test.ana', pg_temp.id('ana')::text, true);
select set_config('test.from', pg_temp.at('14:00')::text, true);
select set_config('test.to', pg_temp.at('15:00')::text, true);
select set_config('test.dona', pg_temp.v('dona'), true);
select tests.act_as(current_setting('test.dona')::uuid);
select set_config('test.block', public.block_agenda_time(current_setting('test.salon')::uuid, current_setting('test.ana')::uuid,
  current_setting('test.from')::timestamptz, current_setting('test.to')::timestamptz, 'Curso')::text, true);
select tests.act_as_postgres();

select is(
  (select appointment_id from public.agenda_blocks where id = current_setting('test.block')::uuid),
  null,
  'a block of the salon has no appointment'
);
select is(
  pg_temp.slots('ana', 0),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'the calculation hides every start whose 45 min cross the block of 14h-15h'
);
select is(
  pg_temp.slots('juliana', 0),
  (select v from base),
  'the block of Ana changes nothing for Juliana'
);
select is(
  (select s.staff_options from private.compute_slots(pg_temp.v('a')::uuid,
     pg_temp.resolved(jsonb_build_array(pg_temp.line('escova'))), pg_temp.day(), pg_temp.day(), pg_temp.now0()) as s
   where s.starts_at = pg_temp.at('14:00')),
  jsonb_build_array(jsonb_build_array(pg_temp.id('juliana'))),
  'sem preferência: 14h is still offered, with Juliana only'
);

-- The public reads, as a visitor.
select set_config('test.expected', pg_temp.instants(0,
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '15:00', '15:30', '16:00', '16:30', '17:00'])::text, true);
select set_config('test.nearest', pg_temp.instants(0, array['13:00', '15:00', '15:30'])::text, true);
select set_config('test.lines', jsonb_build_array(pg_temp.line('escova', 'ana'))::text, true);
select set_config('test.day', pg_temp.day()::text, true);
select set_config('test.around', pg_temp.at('14:00')::text, true);
select tests.act_as_anon();
select is(
  public.get_available_slots(current_setting('test.salon')::uuid, current_setting('test.lines')::jsonb,
    current_setting('test.day')::date) -> 'slots',
  current_setting('test.expected')::jsonb,
  'get_available_slots: the visitor does not see the blocked times'
);
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_available_slots(current_setting('test.salon')::uuid,
     current_setting('test.lines')::jsonb, current_setting('test.day')::date)) as k),
  array['date', 'slots', 'timezone'],
  'and nothing says why a time is taken (FR-010)'
);
select is(
  public.get_nearest_slots(current_setting('test.salon')::uuid, current_setting('test.lines')::jsonb,
    current_setting('test.around')::timestamptz) -> 'slots',
  current_setting('test.nearest')::jsonb,
  'get_nearest_slots around 14h: the nearest free ones, none inside the block'
);

-- Booking a blocked time is refused at the check, not at the constraint.
select tests.act_as_postgres();
select set_config('test.client', pg_temp.v('client'), true);
select tests.act_as(current_setting('test.client')::uuid);
select throws_ok(
  format('select public.book_appointment(%L, %L, %L, %L)', current_setting('test.salon'), current_setting('test.lines'),
    current_setting('test.around'), gen_random_uuid()),
  'P0001', 'slot_unavailable',
  'book_appointment at 14h, inside the block: slot_unavailable'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Time off, the four kinds of spec 004, mirrored as `time_off` blocks
-- ---------------------------------------------------------------------------
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, created_by)
values
  (pg_temp.v('a')::uuid, pg_temp.id('ana'), 'block', pg_temp.at('09:00', 1), pg_temp.at('12:00', 1), false, pg_temp.v('dona')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('ana'), 'other', pg_temp.at('15:00', 2), pg_temp.at('16:00', 2), false, pg_temp.v('dona')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('ana'), 'day_off', pg_temp.at('00:00', 3), pg_temp.at('00:00', 4), true, pg_temp.v('dona')::uuid),
  (pg_temp.v('a')::uuid, pg_temp.id('ana'), 'vacation', pg_temp.at('00:00', 7), pg_temp.at('00:00', 9), true, pg_temp.v('dona')::uuid);

select is(
  (select count(*)::int from public.agenda_blocks b
   where b.staff_member_id = pg_temp.id('ana') and b.kind = 'time_off' and b.active and b.appointment_id is null),
  4,
  'each time off is a block without an appointment'
);
select is(
  pg_temp.slots('ana', 1),
  array['13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'time off of kind block (9h-12h): the morning is gone'
);
select is(
  pg_temp.slots('ana', 2),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '13:30', '14:00', '16:00', '16:30', '17:00'],
  'time off of kind other (15h-16h): 14h30, 15h and 15h30 are gone'
);
select is(pg_temp.slots('ana', 3), '{}'::text[], 'a day off: no free time');
select is(pg_temp.slots('ana', 7), '{}'::text[], 'vacation, first day: no free time');
select is(pg_temp.slots('ana', 8), '{}'::text[], 'vacation, second day: no free time');
select is(pg_temp.slots('juliana', 3), (select v from base), 'the day off of Ana changes nothing for Juliana');

-- A whole day blocked by the salon (the longest block, 9h to 18h).
select set_config('test.from', pg_temp.at('09:00', 9)::text, true);
select set_config('test.to', pg_temp.at('18:00', 9)::text, true);
select tests.act_as(current_setting('test.dona')::uuid);
select public.block_agenda_time(current_setting('test.salon')::uuid, current_setting('test.ana')::uuid,
  current_setting('test.from')::timestamptz, current_setting('test.to')::timestamptz);
select tests.act_as_postgres();
select is(pg_temp.slots('ana', 9), '{}'::text[], 'a whole day blocked by the salon: no free time');

-- The month, as a visitor: those days are full, not available.
select set_config('test.month_lines', jsonb_build_array(pg_temp.line('escova', 'ana'))::text, true);
create temp table probe (k text primary key, d date) on commit drop;
insert into probe values ('day_off', pg_temp.day(3)), ('vacation', pg_temp.day(8)), ('blocked', pg_temp.day(9)),
  ('partial', pg_temp.day(2));
grant select on probe to anon;
select tests.act_as_anon();
select is(
  (select l ->> 'level' from jsonb_array_elements(public.get_availability_month(current_setting('test.salon')::uuid,
     current_setting('test.month_lines')::jsonb, extract(year from p.d)::int, extract(month from p.d)::int) -> 'days') as l
   where (l ->> 'date')::date = p.d),
  'full',
  'get_availability_month: the day off is full'
) from probe p where p.k = 'day_off';
select is(
  (select l ->> 'level' from jsonb_array_elements(public.get_availability_month(current_setting('test.salon')::uuid,
     current_setting('test.month_lines')::jsonb, extract(year from p.d)::int, extract(month from p.d)::int) -> 'days') as l
   where (l ->> 'date')::date = p.d),
  'full',
  'get_availability_month: a day of vacation is full'
) from probe p where p.k = 'vacation';
select is(
  (select l ->> 'level' from jsonb_array_elements(public.get_availability_month(current_setting('test.salon')::uuid,
     current_setting('test.month_lines')::jsonb, extract(year from p.d)::int, extract(month from p.d)::int) -> 'days') as l
   where (l ->> 'date')::date = p.d),
  'full',
  'get_availability_month: the day blocked by the salon is full'
) from probe p where p.k = 'blocked';
select is(
  (select l ->> 'level' from jsonb_array_elements(public.get_availability_month(current_setting('test.salon')::uuid,
     current_setting('test.month_lines')::jsonb, extract(year from p.d)::int, extract(month from p.d)::int) -> 'days') as l
   where (l ->> 'date')::date = p.d),
  'available',
  'and a day with one hour off still has times'
) from probe p where p.k = 'partial';
select tests.act_as_postgres();

-- The next free time of the cards and profiles (FR-009): with the clock on
-- the morning of the day off (Saturday), Ana's is Monday at 9h.
select is(
  private.next_free_slot_for_staff(pg_temp.id('ana'), pg_temp.at('08:00', 3)),
  pg_temp.at('09:00', 5),
  'next free time of Ana: not on the day off, the next open day'
);

-- ---------------------------------------------------------------------------
-- Another salon: the whole team of the Espaço Outro blocked on the base day
-- ---------------------------------------------------------------------------
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
select pg_temp.v('b')::uuid, s.id, tstzrange(pg_temp.at('09:00'), pg_temp.at('18:00'), '[)'), 'block'
from public.staff_members s where s.establishment_id = pg_temp.v('b')::uuid;
select is(
  private.has_free_slot_on(pg_temp.v('b')::uuid, pg_temp.day(), pg_temp.now0()),
  false,
  'has_free_slot_on ("Horário hoje"): a day the whole team is blocked has none'
);
select is(
  private.next_free_slot_for_establishment(pg_temp.v('b')::uuid, pg_temp.at('08:00')),
  pg_temp.at('09:00', 1),
  'next free time of that salon: the next day'
);
select is(
  pg_temp.slots('juliana', 1),
  (select v from base),
  'the blocks of another salon change nothing here'
);
select is(
  private.has_free_slot_on(pg_temp.v('a')::uuid, pg_temp.day(), pg_temp.now0()),
  true,
  'and this salon still has free time that day'
);

-- ---------------------------------------------------------------------------
-- Rescheduling still ignores only the appointment being moved
-- ---------------------------------------------------------------------------
-- Ana, base day + 14: the appointment to move at 9h, a block of the salon at
-- 14h-15h and an appointment of another client at 16h-16h45.
insert into t select 'moving', tests.add_appointment(pg_temp.v('mover')::uuid, pg_temp.id('ana'), pg_temp.at('09:00', 14))::text;
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
values (pg_temp.v('a')::uuid, pg_temp.id('ana'), tstzrange(pg_temp.at('14:00', 14), pg_temp.at('15:00', 14), '[)'), 'block');
select tests.add_busy(pg_temp.id('ana'), pg_temp.at('16:00', 14), pg_temp.at('16:45', 14));

select is(
  pg_temp.slots('ana', 14),
  array['10:00', '10:30', '11:00', '13:00', '15:00', '17:00'],
  'a normal query hides the appointment, the block and the other appointment'
);
select is(
  (select coalesce(array_agg(to_char(s.starts_at at time zone 'America/Sao_Paulo', 'HH24:MI') order by s.starts_at), '{}')
   from private.compute_slots(pg_temp.v('a')::uuid, private.appointment_lines(pg_temp.v('moving')::uuid),
     pg_temp.day(14), pg_temp.day(14), pg_temp.now0(), pg_temp.v('moving')::uuid) as s),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '15:00', '17:00'],
  'rescheduling: its own time comes back; the block and the other appointment still hide theirs'
);
select set_config('test.moving', pg_temp.v('moving'), true);
select set_config('test.day14', pg_temp.day(14)::text, true);
select set_config('test.expected14', pg_temp.instants(14,
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '15:00', '17:00'])::text, true);
select set_config('test.mover', pg_temp.v('mover'), true);
select tests.act_as(current_setting('test.mover')::uuid);
select is(
  public.get_reschedule_slots(current_setting('test.moving')::uuid, current_setting('test.day14')::date) -> 'slots',
  current_setting('test.expected14')::jsonb,
  'get_reschedule_slots answers the same for the client'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- The function keeps its shape, owner and grants
-- ---------------------------------------------------------------------------
select is(
  (select row(p.proowner::regrole::text, p.prosecdef, p.proconfig::text, p.proacl::text)::text
   from pg_proc p where p.oid = 'private.compute_slots(uuid, private.booking_line[], date, date, timestamptz, uuid)'::regprocedure),
  row('postgres', true, '{"search_path=\"\""}', '{postgres=X/postgres}')::text,
  'compute_slots: owner postgres, security definer, empty search_path, execute only for postgres'
);
select ok(
  not has_function_privilege('anon', 'private.compute_slots(uuid, private.booking_line[], date, date, timestamptz, uuid)', 'execute')
  and not has_function_privilege('authenticated', 'private.compute_slots(uuid, private.booking_line[], date, date, timestamptz, uuid)', 'execute'),
  'neither anon nor authenticated can call it'
);
select ok(
  pg_get_functiondef('private.compute_slots(uuid, private.booking_line[], date, date, timestamptz, uuid)'::regprocedure)
    like '%(p_ignore_appointment_id is null or ab.appointment_id is distinct from p_ignore_appointment_id)%',
  'the blocks are ignored only for the appointment being moved'
);

select * from finish();
rollback;
