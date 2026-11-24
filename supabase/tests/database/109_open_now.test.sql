-- "Open now" (spec 004, FR-028, US-023 scenarios 1, 2, 5 and 6): the rule of
-- private.is_open_at, read in the time zone of the salon, never the
-- server's. The same table of cases is the Dart test of Place.openStatus.
--
-- Salon S (America/Sao_Paulo): Monday to Saturday 09:00 to 19:00, except
-- Wednesday 09:00 to 12:00 and 13:00 to 18:00; Sunday closed; recess from
-- 24/12/2026 to 02/01/2027; opens on Finados (02/11/2026).
-- Salon N (America/New_York, daylight saving from 14/03/2027): Saturday and
-- Sunday 10:00 to 20:00.
begin;

select plan(19);

select tests.create_user('ana@a.test', 'Ana Dona', '19000000-0000-4000-8000-0000000000a1');
select tests.create_establishment('19000000-0000-4000-8000-0000000000a1', 'Salao S', 'salon', '19000000-0000-4000-8000-0000000000e1');
select tests.create_establishment('19000000-0000-4000-8000-0000000000a1', 'Salao N', 'salon', '19000000-0000-4000-8000-0000000000e2');
update public.establishments set timezone = 'America/New_York' where id = '19000000-0000-4000-8000-0000000000e2';
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
select '19000000-0000-4000-8000-0000000000e1', d, '09:00', '19:00' from unnest(array[1, 2, 4, 5, 6]) as d
union all values
  ('19000000-0000-4000-8000-0000000000e1'::uuid, 3, '09:00'::time, '12:00'::time),
  ('19000000-0000-4000-8000-0000000000e1', 3, '13:00', '18:00'),
  ('19000000-0000-4000-8000-0000000000e2', 6, '10:00', '20:00'),
  ('19000000-0000-4000-8000-0000000000e2', 7, '10:00', '20:00');
insert into public.establishment_closures (establishment_id, starts_on, ends_on, note)
values ('19000000-0000-4000-8000-0000000000e1', '2026-12-24', '2027-01-02', 'Recesso');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '19000000-0000-4000-8000-0000000000e1', id from public.holidays where holiday_date = '2026-11-02';

create function tests.open109(p_salon text, p_at text)
returns boolean
language sql
as $$
  select private.is_open_at(
    case p_salon when 'S' then '19000000-0000-4000-8000-0000000000e1'::uuid else '19000000-0000-4000-8000-0000000000e2'::uuid end,
    p_at::timestamptz
  );
$$;

select is(tests.open109('S', '2026-12-02 13:00Z'), true, 'Wednesday 10:00 local: open (scenario 1)');
select is(tests.open109('S', '2026-12-02 15:30Z'), false, 'Wednesday 12:30 local: closed for lunch (scenario 2)');
select is(tests.open109('S', '2026-12-02 16:00Z'), true, 'Wednesday 13:00 local: open again, the start counts');
select is(tests.open109('S', '2026-12-02 21:00Z'), false, 'Wednesday 18:00 local: closed, the end does not count');
select is(tests.open109('S', '2026-12-01 21:59Z'), true, 'Tuesday 18:59 local: open');
select is(tests.open109('S', '2026-12-01 22:00Z'), false, 'Tuesday 19:00 local: closed');
select is(tests.open109('S', '2026-12-01 01:00Z'), false, 'Monday 22:00 local, already Tuesday in UTC: closed');
select is(tests.open109('S', '2026-12-01 12:30Z'), true, 'Tuesday 09:30 local: open');
select is(tests.open109('S', '2026-12-06 15:00Z'), false, 'Sunday: closed');
select is(tests.open109('S', '2026-11-20 13:00Z'), false, 'a national holiday: closed (scenario 5)');
select is(tests.open109('S', '2026-11-02 13:00Z'), true, 'a holiday the salon chose to open on: open');
select is(tests.open109('S', '2026-12-28 13:00Z'), false, 'inside the recess: closed (scenario 6)');
select is(tests.open109('S', '2027-01-04 13:00Z'), true, 'after the recess: open');
select is(tests.open109('N', '2027-03-13 14:30Z'), false, 'New York, Saturday 09:30 EST: closed');
select is(tests.open109('N', '2027-03-13 15:30Z'), true, 'New York, Saturday 10:30 EST: open');
select is(tests.open109('N', '2027-03-14 14:30Z'), true, 'New York, Sunday 10:30 EDT, the day the clocks go forward: open');

select results_eq(
  $$ select * from private.closed_days('19000000-0000-4000-8000-0000000000e1', '2026-12-22', '2027-01-03') $$,
  $$ select d::date from generate_series('2026-12-24'::date, '2027-01-02'::date, interval '1 day') as d $$,
  'the closed days of a recess, holidays inside it counted once'
);
select results_eq(
  $$ select * from private.closed_days('19000000-0000-4000-8000-0000000000e1', '2026-11-01', '2026-11-21') $$,
  $$ values ('2026-11-15'::date), ('2026-11-20'::date) $$,
  'holidays close the salon unless it chose to open'
);
select is(private.is_open_at(gen_random_uuid(), now()), false, 'an unknown salon is never open');

select * from finish();
rollback;
