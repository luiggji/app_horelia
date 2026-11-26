-- Free times (spec 005, US-040, FR-003 to FR-011, SC-002; research R4, R5,
-- R19): the table of cases of SC-002 and the scenarios 1 to 10 of US-040,
-- on the Studio Bela Flor of the helpers. Every case fixes the clock with
-- p_now and calls the private functions; the public ones are checked for
-- the visitor, the refusals and the shape. The cards (M13) add their cases
-- below.
begin;

select plan(53);

select tests.create_user('dona@livres.test', 'Dona Livres', '12200000-0000-4000-8000-000000000001');
select tests.create_user('dona@dalia.test', 'Dona Dália', '12200000-0000-4000-8000-000000000002');
select tests.create_user('ana@livres.test', 'Ana Paula', '12200000-0000-4000-8000-000000000003');
select tests.create_user('dona@noite.test', 'Dona Noite', '12200000-0000-4000-8000-000000000004');
select tests.create_agenda_salon('12200000-0000-4000-8000-000000000001', '122a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('12200000-0000-4000-8000-000000000002', '122a0000-0000-4000-8000-00000000000b', 'Espaço Dália');

-- Both salons open on every national holiday, so the days around the
-- scenarios never close by chance; the holiday case below takes one back.
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h
cross join (values ('122a0000-0000-4000-8000-00000000000a'::uuid), ('122a0000-0000-4000-8000-00000000000b'::uuid)) as e (id);

create temp table t (k text primary key, v text) on commit drop;
insert into t values ('a', '122a0000-0000-4000-8000-00000000000a'), ('b', '122a0000-0000-4000-8000-00000000000b'),
  ('day', tests.agenda_day(2)::text);
create function pg_temp.v(p_k text) returns text language sql as $$ select v from t where k = p_k $$;
create function pg_temp.id(p_label text, p_salon text default 'a') returns uuid
  language sql as $$ select tests.ref(pg_temp.v(p_salon)::uuid, p_label) $$;
create function pg_temp.day(p_plus int default 0) returns date language sql as $$ select pg_temp.v('day')::date + p_plus $$;
create function pg_temp.at(p_time time, p_plus int default 0) returns timestamptz
  language sql as $$ select tests.at(pg_temp.day(p_plus), p_time) $$;
-- One line: a service with a professional (or null: "sem preferência").
create function pg_temp.line(p_service text, p_staff text default null, p_salon text default 'a') returns jsonb
  language sql as $$
    select jsonb_build_object('service_id', pg_temp.id(p_service, p_salon), 'variant_id', null, 'addon_ids', '[]'::jsonb,
      'staff_member_id', case when p_staff is null then null else pg_temp.id(p_staff, p_salon) end) $$;
create function pg_temp.resolved(p_lines jsonb, p_salon text default 'a') returns private.booking_line[]
  language sql as $$ select array(select l from private.resolve_booking_lines(pg_temp.v(p_salon)::uuid, p_lines) as l) $$;
-- The free starts of a day as local HH:MI, with the clock at p_now.
create function pg_temp.slots(p_lines jsonb, p_day date, p_now timestamptz, p_salon text default 'a') returns text[]
  language sql as $$
    select coalesce(array_agg(to_char(s.starts_at at time zone 'America/Sao_Paulo', 'HH24:MI') order by s.starts_at), '{}')
    from private.compute_slots(pg_temp.v(p_salon)::uuid, pg_temp.resolved(p_lines, p_salon), p_day, p_day, p_now) as s $$;
-- A clock a week before the day of the scenarios.
create function pg_temp.now0() returns timestamptz language sql as $$ select pg_temp.at('08:00', -7) $$;

-- ---------------------------------------------------------------------------
-- US-040 1: schedule, lunch and an appointment of Ana from 10h to 11h
-- ---------------------------------------------------------------------------
select tests.add_busy(pg_temp.id('ana'), pg_temp.at('10:00'), pg_temp.at('11:00'));
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(), pg_temp.now0()),
  array['09:00', '11:00', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'Ana: every 30 min where the 45 min fit whole, none touching 10h-11h, the lunch or 18h (US-040 1)'
);

-- US-040 2: "sem preferência" between Ana and Juliana, Juliana busy all afternoon.
select tests.add_busy(pg_temp.id('juliana'), pg_temp.at('13:00'), pg_temp.at('18:00'));
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova')), pg_temp.day(), pg_temp.now0()),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'sem preferência: a time shows when at least one of the two is free (US-040 2)'
);

-- US-040 3: escova with Ana, then manicure with Bianca (busy 14h-15h).
select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('14:00'), pg_temp.at('15:00'));
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana'), pg_temp.line('manicure', 'bianca')), pg_temp.day(), pg_temp.now0()),
  array['09:00', '14:30', '15:00', '15:30', '16:00'],
  'two services in sequence: only where the escova fits Ana and, right after, the manicure fits Bianca (US-040 3)'
);
select is(
  (select s.staff_options from private.compute_slots(pg_temp.v('a')::uuid,
     pg_temp.resolved(jsonb_build_array(pg_temp.line('escova', 'ana'), pg_temp.line('manicure', 'bianca'))),
     pg_temp.day(), pg_temp.day(), pg_temp.now0()) as s
   where s.starts_at = pg_temp.at('09:00')),
  jsonb_build_array(jsonb_build_array(pg_temp.id('ana')), jsonb_build_array(pg_temp.id('bianca'))),
  'each start says who can do each line'
);

-- The cleaning after the service (Q8): Juliana's escova with 15 min of cleaning, busy at 11h.
select tests.add_busy(pg_temp.id('juliana'), pg_temp.at('11:00', 1), pg_temp.at('11:30', 1));
update public.services set buffer_after_minutes = 15 where id = pg_temp.id('escova');
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'juliana')), pg_temp.day(1), pg_temp.now0()),
  array['09:00', '09:30', '10:00', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'the cleaning has to fit too: 10h is the last start before 11h, 17h the last before 18h'
);
update public.services set buffer_after_minutes = 0 where id = pg_temp.id('escova');

-- ---------------------------------------------------------------------------
-- US-040 6: minimum advance and horizon
-- ---------------------------------------------------------------------------
select is(
  (pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(), pg_temp.at('10:10')))[1],
  '11:00',
  'today, nothing starts before the minimum advance of 30 min (US-040 6)'
);
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(), pg_temp.at('08:00', -61)),
  '{}'::text[],
  'a day beyond the horizon of 60 days has no free time'
);
select isnt(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(), pg_temp.at('08:00', -60)),
  '{}'::text[],
  'the last day of the horizon still has'
);

-- ---------------------------------------------------------------------------
-- Holidays, closures, days without hours
-- ---------------------------------------------------------------------------
insert into t select 'holiday', min(h.holiday_date)::text from public.holidays h
where h.active and h.holiday_date > current_date + 3 and extract(isodow from h.holiday_date) between 1 and 6;
delete from public.establishment_holiday_openings o using public.holidays h
where o.holiday_id = h.id and o.establishment_id = pg_temp.v('a')::uuid and h.holiday_date = pg_temp.v('holiday')::date;
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.v('holiday')::date, pg_temp.v('holiday')::date - 5),
  '{}'::text[],
  'a national holiday the salon does not open on has no free time'
);
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select pg_temp.v('a')::uuid, h.id from public.holidays h where h.holiday_date = pg_temp.v('holiday')::date;
select isnt(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.v('holiday')::date, pg_temp.v('holiday')::date - 5),
  '{}'::text[],
  'and has when the salon chose to open'
);
insert into public.establishment_closures (establishment_id, starts_on, ends_on)
values (pg_temp.v('a')::uuid, pg_temp.day(3), pg_temp.day(3));
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(3), pg_temp.now0()),
  '{}'::text[],
  'a closure has no free time'
);
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(-extract(isodow from pg_temp.day())::int + 7), pg_temp.now0()),
  '{}'::text[],
  'Sunday, when the salon does not open, has no free time'
);

-- ---------------------------------------------------------------------------
-- US-040 10: Ana with login also in Espaço Dália, busy there from 14h to 15h
-- ---------------------------------------------------------------------------
select tests.link_staff_login(pg_temp.id('ana'), '12200000-0000-4000-8000-000000000003');
select tests.link_staff_login(pg_temp.id('ana', 'b'), '12200000-0000-4000-8000-000000000003');
select tests.add_busy(pg_temp.id('ana', 'b'), pg_temp.at('14:00', 2), pg_temp.at('15:00', 2));
select is(
  pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(2), pg_temp.now0()),
  array['09:00', '09:30', '10:00', '10:30', '11:00', '13:00', '15:00', '15:30', '16:00', '16:30', '17:00'],
  'busy in Espaço Dália, Ana is not free at the same time in Studio Bela Flor (US-040 10)'
);
select is(
  (select jsonb_agg(k) from (select jsonb_object_keys(public.get_available_slots(pg_temp.v('a')::uuid,
     jsonb_build_array(pg_temp.line('escova', 'ana')), pg_temp.day(2))) as k order by 1) x),
  '["date", "slots", "timezone"]'::jsonb,
  'the answer has only the day, the zone and the starts, nothing of who booked'
);

-- ---------------------------------------------------------------------------
-- Midnight: a salon open until 24:00
-- ---------------------------------------------------------------------------
select tests.create_agenda_salon('12200000-0000-4000-8000-000000000004', '122a0000-0000-4000-8000-00000000000c', 'Studio Noite');
insert into t values ('c', '122a0000-0000-4000-8000-00000000000c');
delete from public.work_schedules where establishment_id = pg_temp.v('c')::uuid;
delete from public.business_hours where establishment_id = pg_temp.v('c')::uuid;
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
select pg_temp.v('c')::uuid, d, '18:00', '24:00' from generate_series(1, 6) as d;
insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
select pg_temp.v('c')::uuid, pg_temp.id('ana', 'c'), d, '18:00', '24:00' from generate_series(1, 6) as d;
select is(
  (select max(x) from unnest(pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'ana', 'c')), pg_temp.day(), pg_temp.now0(), 'c')) as x),
  '23:00',
  'until midnight: 23h is the last start of a 45 min service, nothing goes past 24h'
);

-- ---------------------------------------------------------------------------
-- US-040 4: the month, with the four levels
-- ---------------------------------------------------------------------------
-- Bianca's manicure (60 min): full on day +7, two left on day +8.
select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('09:00', 7), pg_temp.at('12:00', 7));
select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('13:00', 7), pg_temp.at('18:00', 7));
select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('09:00', 8), pg_temp.at('12:00', 8));
select tests.add_busy(pg_temp.id('bianca'), pg_temp.at('13:00', 8), pg_temp.at('16:30', 8));
create temp table month on commit drop as
select * from private.day_levels(pg_temp.v('a')::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line('manicure', 'bianca'))),
  extract(year from pg_temp.day(7))::int, extract(month from pg_temp.day(7))::int, pg_temp.now0());
create temp table month2 on commit drop as
select * from private.day_levels(pg_temp.v('a')::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line('manicure', 'bianca'))),
  extract(year from pg_temp.day(8))::int, extract(month from pg_temp.day(8))::int, pg_temp.now0());
select is((select level from month where day = pg_temp.day(7)), 'full', 'a day with no free time is full');
select is((select level from month2 where day = pg_temp.day(8)), 'few', 'a day with 1 or 2 free times is few (Q8)');
select is((select level from month where day = pg_temp.day(9) union all select level from month2 where day = pg_temp.day(9) limit 1),
  'available', 'a day with 3 or more is available');
select is((select level from month where extract(isodow from day) = 7 limit 1), 'closed', 'a day the salon does not open is closed');
select is((select level from month where day < pg_temp.now0()::date order by day limit 1), 'closed', 'a past day is closed');
delete from public.work_schedules where staff_member_id = pg_temp.id('bianca') and weekday = extract(isodow from pg_temp.day(9));
select is(
  (select level from private.day_levels(pg_temp.v('a')::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line('manicure', 'bianca'))),
     extract(year from pg_temp.day(9))::int, extract(month from pg_temp.day(9))::int, pg_temp.now0()) as l where l.day = pg_temp.day(9)),
  'closed',
  'a day with no schedule of whoever does the service is closed'
);
select is(
  (select count(*)::int from jsonb_array_elements(public.get_availability_month(pg_temp.v('a')::uuid,
     jsonb_build_array(pg_temp.line('manicure', 'bianca')), extract(year from pg_temp.day())::int, extract(month from pg_temp.day())::int) -> 'days')),
  extract(day from (date_trunc('month', pg_temp.day()) + interval '1 month - 1 day'))::int,
  'the public month has one entry per day'
);

-- ---------------------------------------------------------------------------
-- US-040 5: the nearest times on a full day
-- ---------------------------------------------------------------------------
select is(
  (select count(*)::int from private.nearest_slots(pg_temp.v('a')::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line('manicure', 'bianca'))),
     pg_temp.at('10:00', 7), 3, pg_temp.now0())),
  3,
  'a full day offers three nearest times (US-040 5)'
);
select is(
  (select count(*)::int from private.nearest_slots(pg_temp.v('a')::uuid, pg_temp.resolved(jsonb_build_array(pg_temp.line('manicure', 'bianca'))),
     pg_temp.at('16:30', 8), 3, pg_temp.now0()) as s where s = pg_temp.at('16:30', 8)),
  0,
  'never the time asked for'
);

-- ---------------------------------------------------------------------------
-- US-040 9 and 7: only approved salons; the visitor sees the same
-- ---------------------------------------------------------------------------
select set_config('test.args', format('select jsonb_array_length(public.get_available_slots(%L, %L, %L) -> %L)',
  pg_temp.v('a'), jsonb_build_array(pg_temp.line('escova', 'juliana')), pg_temp.day(20), 'slots'), true);
select set_config('test.expected', cardinality(pg_temp.slots(jsonb_build_array(pg_temp.line('escova', 'juliana')), pg_temp.day(20), now()))::text, true);
select tests.act_as_anon();
select results_eq(
  current_setting('test.args'),
  format('values (%s)', current_setting('test.expected')),
  'a visitor sees the same free times as anyone (US-040 7)'
);
select tests.act_as_postgres();
create temp table b_lines on commit drop as
select pg_temp.resolved(jsonb_build_array(pg_temp.line('escova', 'juliana', 'b')), 'b') as v;
update public.establishments set status = 'suspended' where id = pg_temp.v('b')::uuid;
select set_config('test.args', format('select public.get_available_slots(%L, %L, %L)', pg_temp.v('b'),
  jsonb_build_array(pg_temp.line('escova', null, 'b')), pg_temp.day(20)), true);
select tests.act_as_anon();
select throws_ok(
  current_setting('test.args'),
  'P0001', 'establishment_unavailable',
  'a suspended salon has no free time (US-040 9)'
);
select throws_ok(
  format('select public.get_availability_month(%L, %L, 2026, 1)', gen_random_uuid(), '[]'),
  'P0001', 'establishment_unavailable',
  'an unknown salon answers the same'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from private.compute_slots(pg_temp.v('b')::uuid,
     (select v from b_lines), pg_temp.day(), pg_temp.day(), pg_temp.now0())),
  0,
  'and the calculation itself returns nothing for it'
);

-- ---------------------------------------------------------------------------
-- The lines (research R4)
-- ---------------------------------------------------------------------------
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'), jsonb_build_array(pg_temp.line('escova', 'bianca'))),
  'P0001', 'professional_unavailable',
  'a professional who does not do the service is refused'
);
update public.staff_members set active = false where id = pg_temp.id('juliana');
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'), jsonb_build_array(pg_temp.line('escova', 'juliana'))),
  'P0001', 'professional_unavailable',
  'an inactive professional is refused'
);
update public.staff_members set active = true where id = pg_temp.id('juliana');
update public.services set status = 'paused' where id = pg_temp.id('manicure');
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'), jsonb_build_array(pg_temp.line('manicure'))),
  'P0001', 'service_unavailable',
  'a paused service is refused'
);
update public.services set status = 'active' where id = pg_temp.id('manicure');
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'), jsonb_build_array(pg_temp.line('escova', null, 'b'))),
  'P0001', 'service_unavailable',
  'a service of another salon is refused'
);
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'),
    (select jsonb_agg(pg_temp.line('escova')) from generate_series(1, 6))),
  'P0001', 'invalid_service_choice',
  'more than 5 services are refused'
);
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'),
    jsonb_build_array(pg_temp.line('escova') || jsonb_build_object('variant_id', gen_random_uuid()))),
  'P0001', 'invalid_service_choice',
  'an option on a service without options is refused'
);
update public.establishment_booking_rules set no_preference_enabled = false where establishment_id = pg_temp.v('a')::uuid;
select throws_ok(
  format('select private.resolve_booking_lines(%L, %L)', pg_temp.v('a'), jsonb_build_array(pg_temp.line('escova'))),
  'P0001', 'no_preference_disabled',
  '"sem preferência" is refused where the salon switched it off'
);
update public.establishment_booking_rules set no_preference_enabled = true where establishment_id = pg_temp.v('a')::uuid;

-- ---------------------------------------------------------------------------
-- "Sem preferência" serves the least busy, counting the other salon
-- ---------------------------------------------------------------------------
select tests.add_busy(pg_temp.id('juliana'), pg_temp.at('09:00', 10), pg_temp.at('10:00', 10));
select is(
  (private.assign_staff(array[pg_temp.id('ana'), pg_temp.id('juliana')], pg_temp.day(10), 'America/Sao_Paulo'))[1],
  pg_temp.id('ana'),
  'the professional with fewer busy minutes on the day comes first'
);
select tests.add_busy(pg_temp.id('ana', 'b'), pg_temp.at('13:00', 10), pg_temp.at('15:00', 10));
select is(
  (private.assign_staff(array[pg_temp.id('ana'), pg_temp.id('juliana')], pg_temp.day(10), 'America/Sao_Paulo'))[1],
  pg_temp.id('juliana'),
  'her hours in the other salon count (one agenda)'
);

-- ---------------------------------------------------------------------------
-- US-040 8: next free time and "has a free time on the day"
-- ---------------------------------------------------------------------------
select is(
  private.next_free_slot_for_staff(pg_temp.id('bianca'), pg_temp.at('08:00', 7)),
  pg_temp.at('16:30', 8),
  'the next free time of a professional skips her full day'
);
select is(
  private.next_free_slot_for_establishment(pg_temp.v('a')::uuid, pg_temp.at('08:00', 7)),
  pg_temp.at('09:00', 7),
  'the salon shows the earliest of the team'
);
select ok(
  not private.has_free_slot_on(pg_temp.v('a')::uuid, pg_temp.day(3), pg_temp.now0())
    and private.has_free_slot_on(pg_temp.v('a')::uuid, pg_temp.day(1), pg_temp.now0()),
  '"has a free time on the day" is false on a closed day and true on an open one'
);

-- ---------------------------------------------------------------------------
-- M13: the cards and the filters (US-040 8, FR-009)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
update public.establishments set status = 'approved' where id = pg_temp.v('b')::uuid;
create temp table place (j jsonb) on commit drop;
grant insert, select on place to anon;
select set_config('test.slug', (select slug from public.establishments where id = '122a0000-0000-4000-8000-00000000000a'), true);
select tests.act_as_anon();
insert into place select public.get_public_place(current_setting('test.slug'));
select results_eq(
  $$ select (j ->> 'free_cancel_hours')::int, (j ->> 'late_tolerance_minutes')::int, (j ->> 'accepts_no_preference')::boolean,
            j ->> 'next_free_slot' is not null from place $$,
  $$ values (24, 15, true, true) $$,
  'the profile of the place has the commitments, "sem preferência" and the next free time'
);
select ok(
  (select bool_and(m ->> 'next_free_slot' is not null) from jsonb_array_elements(public.list_public_team('122a0000-0000-4000-8000-00000000000a')) as m),
  'each card of the team has her next free time'
);
select ok(
  (select bool_and(p ->> 'next_free_slot' is not null)
   from jsonb_array_elements(public.search_public_places(null, null, null, null, null, null, false, false, false, 'any') -> 'places') as p),
  'the cards of the search have the next free time'
);
select tests.act_as_postgres();
-- Studio Noite opens only from 18h: after closing time today it has nothing
-- left today; Espaço Dália closes today with a closure.
insert into public.establishment_closures (establishment_id, starts_on, ends_on)
values (pg_temp.v('b')::uuid, private.local_date(now(), 'America/Sao_Paulo'), private.local_date(now(), 'America/Sao_Paulo'));
select set_config('test.today', (select coalesce(jsonb_agg(p ->> 'id' order by p ->> 'id'), '[]')::text
  from jsonb_array_elements(public.search_public_places(null, null, null, null, null, null, false, false, false, 'today', 'relevance',
    null, null, null, array[pg_temp.v('a'), pg_temp.v('b')]::uuid[]) -> 'places') as p), true);
select ok(
  not (current_setting('test.today')::jsonb ? pg_temp.v('b')),
  '"Horário hoje" leaves out a salon closed today'
);
select is(
  (current_setting('test.today')::jsonb ? pg_temp.v('a')),
  private.has_free_slot_on(pg_temp.v('a')::uuid, private.local_date(now(), 'America/Sao_Paulo'), now()),
  'and keeps a salon exactly when it has a free time still today'
);
select ok(
  (select count(*) from jsonb_array_elements(public.search_public_places(null, null, null, null, null, null, false, false, false, 'tomorrow', 'relevance',
     null, null, null, array[pg_temp.v('b')]::uuid[]) -> 'places')) =
  (case when private.has_free_slot_on(pg_temp.v('b')::uuid, private.local_date(now(), 'America/Sao_Paulo') + 1, now()) then 1 else 0 end),
  '"Quando: amanhã" follows the free times of tomorrow'
);
select ok(
  not exists (select 1 from jsonb_array_elements(public.suggest_public_search('x') -> 'places_with_slot_today') as p
              where p ->> 'id' = pg_temp.v('b')),
  'the suggestions "Com horário hoje por aqui" leave out the salon closed today'
);

-- A missing day, moment or month is refused before any work, never read as
-- the whole horizon (the cost of the open reads).
select tests.act_as_postgres();
select set_config('test.lines', jsonb_build_array(pg_temp.line('escova'))::text, true);
select set_config('test.salon', pg_temp.v('a'), true);
select tests.act_as_anon();
select throws_ok(
  format('select public.get_available_slots(%L, %L, null)', current_setting('test.salon'), current_setting('test.lines')),
  'P0001', 'invalid_period', 'free times without a day: invalid_period'
);
select throws_ok(
  format('select public.get_nearest_slots(%L, %L, null)', current_setting('test.salon'), current_setting('test.lines')),
  'P0001', 'invalid_period', 'nearest times without a moment: invalid_period'
);
select throws_ok(
  format('select public.get_availability_month(%L, %L, null, 1)', current_setting('test.salon'), current_setting('test.lines')),
  'P0001', 'invalid_period', 'a month without a year: invalid_period'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from private.compute_slots(pg_temp.v('a')::uuid,
     array(select l from private.resolve_booking_lines(pg_temp.v('a')::uuid, current_setting('test.lines')::jsonb) as l),
     null, null, now())),
  0,
  'and the calculation itself reads no day from a missing bound'
);

-- The next free time of the cards and profiles is looked for 60 days ahead
-- at most, whatever the horizon of the salon (public-read.md).
update public.establishment_booking_rules set horizon_days = 120 where establishment_id = pg_temp.v('a')::uuid;
insert into public.establishment_closures (establishment_id, starts_on, ends_on)
values (pg_temp.v('a')::uuid, private.local_date(now(), 'America/Sao_Paulo'), private.local_date(now(), 'America/Sao_Paulo') + 61);
select is(
  private.next_free_slot_for_establishment(pg_temp.v('a')::uuid, now()),
  null,
  'closed for the next 61 days: no next free time on the card, even with a horizon of 120'
);
update public.establishment_closures set ends_on = private.local_date(now(), 'America/Sao_Paulo') + 40
where establishment_id = pg_temp.v('a')::uuid;
select ok(
  private.next_free_slot_for_establishment(pg_temp.v('a')::uuid, now()) is not null,
  'closed for 41 days: the first free time after it'
);

select * from finish();
rollback;
