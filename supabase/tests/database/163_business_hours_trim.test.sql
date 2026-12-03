-- New hours of the salon with the schedules cut to fit (spec 009, M4;
-- research R5, choice 3B; FR-025 to FR-027, FR-048): without the cut, the
-- refusal of always; with it, the intersection (a range that goes, an empty
-- day, two ranges), widening never widens a schedule, a booked time outside
-- stays and gets outside_schedule, the history keeps the ranges before and
-- after, the cut follows the time zone of a salon out of Paraná, the
-- preview cuts the same way (SC-005), and only the owner writes.
begin;

select plan(20);

select tests.create_user('dona@a163.test', 'Dona A', '16300000-0000-4000-8000-00000000000a');
select tests.create_user('gerente@a163.test', 'Gerente A', '16300000-0000-4000-8000-0000000000a1');
select tests.create_user('dona@m163.test', 'Dona Manaus', '16300000-0000-4000-8000-00000000000c');
select tests.create_client('maria@a163.test', 'Maria Souza', '+5543990001630', '16300000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('16300000-0000-4000-8000-00000000000a', '163a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('16300000-0000-4000-8000-00000000000c', '163a0000-0000-4000-8000-00000000000c', 'Ateliê Manaus', 'America/Manaus');
select tests.add_member('163a0000-0000-4000-8000-00000000000a', '16300000-0000-4000-8000-0000000000a1', 'manager');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h cross join public.establishments e where e.id::text like '163a0000-%';

select set_config('test.a', '163a0000-0000-4000-8000-00000000000a', true);
select set_config('test.m', '163a0000-0000-4000-8000-00000000000c', true);
select set_config('test.ana', tests.ref('163a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.juliana', tests.ref('163a0000-0000-4000-8000-00000000000a', 'juliana')::text, true);
select set_config('test.ana_m', tests.ref('163a0000-0000-4000-8000-00000000000c', 'ana')::text, true);
select set_config('test.day', tests.agenda_day(2, 6)::text, true); -- a Saturday
-- Ana works on Saturday from 9h to 12h and 13h to 18h (the scenario);
-- Juliana only from 13h to 18h on Saturday, and from 9h to 12h on Monday.
delete from public.work_schedules where staff_member_id = current_setting('test.juliana')::uuid;
insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
values (current_setting('test.a')::uuid, current_setting('test.juliana')::uuid, 6, '13:00', '18:00'),
  (current_setting('test.a')::uuid, current_setting('test.juliana')::uuid, 1, '09:00', '12:00');
-- Ana has a time on Saturday at 15h.
select set_config('test.time', tests.add_appointment('16300000-0000-4000-8000-000000000003', current_setting('test.ana')::uuid,
  tests.at(current_setting('test.day')::date, '15:00'))::text, true);
-- The new week: Monday to Friday as before, Saturday from 9h to 14h.
select set_config('test.week', (
  select jsonb_agg(x) from (
    select jsonb_build_object('weekday', d, 'starts_at', '09:00', 'ends_at', '18:00') as x from generate_series(1, 5) as d
    union all select '{"weekday": 6, "starts_at": "09:00", "ends_at": "14:00"}'::jsonb
  ) as y)::text, true);
create function pg_temp.ranges(p_staff text, p_weekday int) returns text language sql as $$
  select coalesce(string_agg(to_char(starts_at, 'HH24:MI') || '-' || to_char(ends_at, 'HH24:MI'), ',' order by starts_at), '')
  from public.work_schedules where staff_member_id = p_staff::uuid and weekday = p_weekday $$;

-- 1. Without the cut, the refusal of always.
select tests.act_as('16300000-0000-4000-8000-00000000000a');
select throws_ok($$ select public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week')::jsonb) $$,
  'work_schedule_outside_business_hours', 'without the cut, schedules outside are refused');
select throws_ok($$ select public.update_business_hours(current_setting('test.a')::uuid, '[{"weekday": 8, "starts_at": "09:00", "ends_at": "14:00"}]', true) $$,
  'invalid_weekday', 'with the cut, a week out of shape keeps the refusals of the week');

-- 2. The preview, then the cut.
select set_config('test.preview', public.preview_salon_change(current_setting('test.a')::uuid,
  jsonb_build_object('kind', 'business_hours', 'week', current_setting('test.week')::jsonb))::text, true);
select set_config('test.r', public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week')::jsonb, true)::text, true);
select tests.act_as_postgres();
select is(
  (select jsonb_agg(x ->> 'display_name' order by x ->> 'display_name') from jsonb_array_elements(current_setting('test.r')::jsonb -> 'schedules_trimmed') as x),
  '["Ana Paula", "Bianca", "Juliana"]'::jsonb, 'the three schedules that left the hours are cut and named'
);
select is(
  (select jsonb_agg(x ->> 'staff_member_id' order by x ->> 'staff_member_id') from jsonb_array_elements(current_setting('test.r')::jsonb -> 'schedules_trimmed') as x),
  (select jsonb_agg(x ->> 'staff_member_id' order by x ->> 'staff_member_id') from jsonb_array_elements(current_setting('test.preview')::jsonb -> 'schedules') as x),
  'the cut names the professionals the preview named'
);
select is(pg_temp.ranges(current_setting('test.ana'), 6), '09:00-12:00,13:00-14:00', 'two ranges: the morning stays, the afternoon ends at 14h');
select is(pg_temp.ranges(current_setting('test.juliana'), 6), '13:00-14:00', 'a range that crosses the hours is cut to them');
select is(pg_temp.ranges(current_setting('test.ana'), 1), '09:00-12:00,13:00-18:00', 'a day the salon keeps is not touched');
select is(pg_temp.ranges(current_setting('test.juliana'), 1), '09:00-12:00', 'widening the hours never widens a schedule');
select ok(
  (select private.appointment_flags(i, now()) ? 'outside_schedule' from public.appointment_items i
   where i.appointment_id = current_setting('test.time')::uuid),
  'the time booked outside stays and gets outside_schedule'
);
select is(
  (select count(distinct i.appointment_id)::int from public.appointment_items i
   where i.establishment_id = current_setting('test.a')::uuid and i.ends_at > now()
     and private.appointment_flags(i, now()) ? 'outside_schedule'),
  (current_setting('test.preview')::jsonb ->> 'appointments_count')::int,
  'the times outside are as many as the preview said'
);
select is(
  (select array[actor_capacity, old_data -> 'ranges' -> -1 ->> 'ends_at', new_data -> 'ranges' -> -1 ->> 'ends_at']
   from public.audit_log where action = 'work_schedule.trimmed' and record_id = current_setting('test.ana')::uuid),
  array['owner', '18:00', '14:00'], 'the history keeps the ranges before and after, by the owner'
);
select ok(
  (select bool_and(new_data::text !~ 'Maria' and old_data::text !~ 'Maria')
   from public.audit_log where action = 'work_schedule.trimmed' and establishment_id = current_setting('test.a')::uuid),
  'the history keeps no data of a client'
);

-- 3. A salon in Manaus: the same local hours, read in its zone.
select tests.add_appointment('16300000-0000-4000-8000-000000000003', current_setting('test.ana_m')::uuid,
  tests.at(current_setting('test.day')::date, '13:00', 'America/Manaus'));
select tests.act_as('16300000-0000-4000-8000-00000000000c');
select public.update_business_hours(current_setting('test.m')::uuid, current_setting('test.week')::jsonb, true);
select tests.act_as_postgres();
select is(pg_temp.ranges(current_setting('test.ana_m'), 6), '09:00-12:00,13:00-14:00', 'in Manaus the schedule is cut in local hours');
select ok(
  (select not (private.appointment_flags(i, now()) ? 'outside_schedule') from public.appointment_items i
   where i.staff_member_id = current_setting('test.ana_m')::uuid and i.ends_at > now()),
  'a time at 13h in Manaus still fits the cut schedule, whatever the zone of the session'
);

-- 4. Only the owner.
select tests.act_as('16300000-0000-4000-8000-0000000000a1');
select throws_ok($$ select public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week')::jsonb, true) $$,
  '42501', 'forbidden', 'the manager is refused');
select tests.act_as('16300000-0000-4000-8000-00000000000c');
select throws_ok($$ select public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week')::jsonb, true) $$,
  'P0002', 'not_found', 'the owner of another salon gets not_found');

-- 5. The size of the week (security review, M2): 28 ranges pass quickly,
-- 29 are refused with too_many_items, by every road.
select set_config('test.week28', (select jsonb_agg(jsonb_build_object('weekday', d, 'starts_at', lpad((6 + 4 * r)::text, 2, '0') || ':00', 'ends_at', lpad((8 + 4 * r)::text, 2, '0') || ':00')) from generate_series(1, 7) as d, generate_series(0, 3) as r)::text, true);
select set_config('test.week29', (current_setting('test.week28')::jsonb
  || '[{"weekday": 1, "starts_at": "23:00", "ends_at": "23:30"}]'::jsonb)::text, true);
select tests.act_as('16300000-0000-4000-8000-00000000000a');
select set_config('test.clock', clock_timestamp()::text, true);
select lives_ok($$ select public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week28')::jsonb, true) $$,
  'a week of 28 ranges (4 a day) is written with the cut');
select ok(clock_timestamp() - current_setting('test.clock')::timestamptz < interval '1 second',
  'and answers in well under a second');
select is(
  array[tests.error_message($$ select public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week29')::jsonb, true) $$),
        tests.error_message($$ select public.update_business_hours(current_setting('test.a')::uuid, current_setting('test.week29')::jsonb) $$),
        tests.error_message($$ select public.set_business_hours(current_setting('test.a')::uuid, current_setting('test.week29')::jsonb) $$),
        tests.error_message($$ select public.set_work_schedule(current_setting('test.ana')::uuid, current_setting('test.week29')::jsonb) $$)],
  array_fill('too_many_items'::text, array[4]), 'a week of 29 ranges is refused with too_many_items, with or without the cut'
);
select is(
  tests.error_message(format('select public.preview_salon_change(%L, %L)', current_setting('test.a'),
    jsonb_build_object('kind', 'business_hours', 'week', current_setting('test.week29')::jsonb))),
  'invalid_change', 'and the preview of such a week is invalid_change'
);

select * from finish();
rollback;
