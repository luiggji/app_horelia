-- Hours of the salon, work schedules, closures and holidays (spec 004,
-- US-023, FR-023 to FR-026; plan P1 and P4).
begin;

select plan(22);

select tests.create_user('ana@a.test', 'Ana Dona', '17000000-0000-4000-8000-0000000000a1');
select tests.create_user('mia@a.test', 'Mia Gerente', '17000000-0000-4000-8000-0000000000a2');
select tests.create_establishment('17000000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '17000000-0000-4000-8000-0000000000e1');
select tests.set_plan('17000000-0000-4000-8000-0000000000e1', 'jardim');
select tests.add_member('17000000-0000-4000-8000-0000000000e1', '17000000-0000-4000-8000-0000000000a2', 'manager');

select tests.act_as('17000000-0000-4000-8000-0000000000a1');

-- Monday to Saturday 9h to 19h, a lunch break on Saturday (scenario 1).
select lives_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', (
       select jsonb_agg(jsonb_build_object('weekday', d, 'starts_at', '09:00', 'ends_at', '19:00'))
       from generate_series(1, 5) as d
     ) || '[{"weekday": 6, "starts_at": "9:00", "ends_at": "12:00"}, {"weekday": 6, "starts_at": "13:00", "ends_at": "18:00"}]'::jsonb) $$,
  'the owner sets the week of the salon'
);
select results_eq(
  $$ select weekday::int, starts_at::text, ends_at::text from public.business_hours
     where establishment_id = '17000000-0000-4000-8000-0000000000e1' and weekday >= 5 order by weekday, starts_at $$,
  $$ values (5, '09:00:00', '19:00:00'), (6, '09:00:00', '12:00:00'), (6, '13:00:00', '18:00:00') $$,
  'two ranges on the same day keep the lunch between them; Sunday is closed'
);

-- Invalid ranges (scenario 3), never slot_unavailable.
select throws_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[{"weekday": 1, "starts_at": "09:00", "ends_at": "12:00"}, {"weekday": 1, "starts_at": "11:00", "ends_at": "15:00"}]') $$,
  'P0001', 'hours_overlap', 'overlapping ranges are refused'
);
select throws_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[{"weekday": 1, "starts_at": "19:00", "ends_at": "09:00"}]') $$,
  'P0001', 'invalid_time_range', 'an inverted range is refused'
);
select throws_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[{"weekday": 1, "starts_at": "22:00", "ends_at": "25:00"}]') $$,
  'P0001', 'invalid_time_range', 'a range past midnight is refused'
);
select throws_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[{"weekday": 8, "starts_at": "09:00", "ends_at": "10:00"}]') $$,
  'P0001', 'invalid_weekday', 'a weekday out of 1 to 7 is refused'
);
select lives_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', (
       select jsonb_agg(jsonb_build_object('weekday', d, 'starts_at', '09:00', 'ends_at', '19:00'))
       from generate_series(1, 5) as d
     ) || '[{"weekday": 6, "starts_at": "09:00", "ends_at": "12:00"}, {"weekday": 6, "starts_at": "13:00", "ends_at": "18:00"}, {"weekday": 7, "starts_at": "20:00", "ends_at": "24:00"}]'::jsonb) $$,
  'a range may end at 24:00'
);

-- A new professional's schedule is born equal to the salon's (scenario 4).
select set_config('tests.joana', public.save_staff_member('17000000-0000-4000-8000-0000000000e1', '{"display_name": "Joana"}')::text, true);
select is(
  (select count(*)::int from public.work_schedules where staff_member_id = current_setting('tests.joana')::uuid),
  8,
  'her schedule is born with the eight ranges of the salon'
);
select lives_ok(
  format('select public.set_work_schedule(%L, %L)', current_setting('tests.joana'),
    '[{"weekday": 2, "starts_at": "10:00", "ends_at": "16:00"}, {"weekday": 6, "starts_at": "09:00", "ends_at": "12:00"}]'),
  'the owner sets a schedule inside the hours of the salon'
);
select throws_ok(
  format('select public.set_work_schedule(%L, %L)', current_setting('tests.joana'),
    '[{"weekday": 2, "starts_at": "08:00", "ends_at": "16:00"}]'),
  'P0001', 'work_schedule_outside_business_hours', 'a schedule outside the hours of the salon is refused'
);
select throws_ok(
  format('select public.set_work_schedule(%L, %L)', current_setting('tests.joana'),
    '[{"weekday": 6, "starts_at": "11:00", "ends_at": "14:00"}]'),
  'P0001', 'work_schedule_outside_business_hours', 'a schedule across the lunch of the salon is refused'
);
select throws_ok(
  format('select public.set_work_schedule(%L, %L)', current_setting('tests.joana'),
    '[{"weekday": 7, "starts_at": "10:00", "ends_at": "12:00"}]'),
  'P0001', 'work_schedule_outside_business_hours', 'a schedule on a day the salon does not open at that time is refused'
);

-- Reducing the salon with a schedule outside is refused (P1), saying who
-- and which day.
select throws_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[{"weekday": 2, "starts_at": "11:00", "ends_at": "16:00"}, {"weekday": 6, "starts_at": "09:00", "ends_at": "12:00"}]') $$,
  'P0001', 'work_schedule_outside_business_hours', 'reducing the hours of the salon with a schedule outside is refused'
);
select is(
  tests.error_detail($$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[{"weekday": 2, "starts_at": "11:00", "ends_at": "16:00"}, {"weekday": 6, "starts_at": "09:00", "ends_at": "12:00"}]') $$)::jsonb,
  jsonb_build_array(jsonb_build_object('staff_member_id', current_setting('tests.joana')::uuid, 'display_name', 'Joana', 'weekday', 2)),
  'the refusal says who and which day stay outside'
);

-- Closures (FR-025) and holidays (FR-026, P4).
select lives_ok(
  $$ select public.add_establishment_closure('17000000-0000-4000-8000-0000000000e1', '2026-12-24', '2027-01-02', 'Recesso') $$,
  'the owner adds a recess'
);
select throws_ok(
  $$ select public.add_establishment_closure('17000000-0000-4000-8000-0000000000e1', '2027-01-02', '2026-12-24') $$,
  'P0001', 'invalid_closure_range', 'a closure that ends before it starts is refused'
);
select throws_ok(
  $$ select public.add_establishment_closure('17000000-0000-4000-8000-0000000000e1', '2027-01-01', '2028-01-02') $$,
  'P0001', 'invalid_closure_range', 'a closure over 366 days is refused'
);
select is(
  (select count(*)::int from public.holidays where holiday_date between '2026-01-01' and '2030-12-31'),
  50,
  'ten national holidays a year from 2026 to 2030'
);
select is_empty(
  $$ select 1 from public.holidays where name ilike '%carnaval%' or name ilike '%corpus%' $$,
  'Carnival and Corpus Christi are not loaded (P4)'
);
select lives_ok(
  format('select public.set_holiday_opening(%L, %L, true)', '17000000-0000-4000-8000-0000000000e1',
    (select id from public.holidays where holiday_date = '2026-11-20')),
  'the owner chooses to open on a holiday'
);

-- Only the owner.
select tests.act_as('17000000-0000-4000-8000-0000000000a2');
select throws_ok(
  $$ select public.set_business_hours('17000000-0000-4000-8000-0000000000e1', '[]') $$,
  '42501', null, 'the manager does not set the hours of the salon'
);
select throws_ok(
  $$ select public.add_establishment_closure('17000000-0000-4000-8000-0000000000e1', '2026-12-01', '2026-12-01') $$,
  '42501', null, 'nor add a closure'
);

select * from finish();
rollback;
