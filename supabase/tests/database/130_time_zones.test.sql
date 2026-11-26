-- Time zones (spec 005, FR-066, FR-067; research R4): local days, hours and
-- periods read in the IANA time zone of the salon, with the daylight saving
-- days of 2026 in America/Santiago (change at midnight, as Brazil did) and
-- America/New_York (change at 2h). The availability cases are added by M5.
begin;

select plan(26);

-- Sao Paulo has no daylight saving: 09:00 is 12:00 UTC.
select is(
  private.local_instant('2026-11-27', '09:00', 'America/Sao_Paulo'),
  '2026-11-27 12:00:00+00'::timestamptz,
  'Sao Paulo: 09:00 local is 12:00 UTC'
);
select is(
  private.local_instant('2026-11-27', '24:00', 'America/Sao_Paulo'),
  '2026-11-28 03:00:00+00'::timestamptz,
  '24:00 is the start of the next day'
);

-- Santiago, 6 Sep 2026: midnight jumps to 01:00 (a day of 23 h).
select is(
  private.local_instant('2026-09-06', '00:30', 'America/Santiago'),
  null,
  'Santiago: a time that does not exist gives null'
);
select is(
  private.local_instant('2026-09-06', '01:00', 'America/Santiago'),
  '2026-09-06 04:00:00+00'::timestamptz,
  'Santiago: 01:00 is the first hour of the short day'
);
select is(
  upper(private.local_day_range('2026-09-06', 'America/Santiago')) - lower(private.local_day_range('2026-09-06', 'America/Santiago')),
  interval '23 hours',
  'Santiago: the day the clock jumps has 23 h'
);

-- Santiago, 4 Apr 2026: 24:00 goes back to 23:00 (a day of 25 h).
select is(
  private.local_instant('2026-04-04', '23:30', 'America/Santiago'),
  '2026-04-05 02:30:00+00'::timestamptz,
  'Santiago: a repeated time gives the first occurrence'
);
select is(
  upper(private.local_day_range('2026-04-04', 'America/Santiago')) - lower(private.local_day_range('2026-04-04', 'America/Santiago')),
  interval '25 hours',
  'Santiago: the day the clock goes back has 25 h'
);

-- New York, 8 Mar 2026: 02:00 jumps to 03:00.
select is(
  private.local_instant('2026-03-08', '02:30', 'America/New_York'),
  null,
  'New York: 02:30 does not exist on 8 Mar'
);
select is(
  private.local_instant('2026-03-08', '03:00', 'America/New_York'),
  '2026-03-08 07:00:00+00'::timestamptz,
  'New York: 03:00 is in daylight time'
);
select is(
  upper(private.local_day_range('2026-03-08', 'America/New_York')) - lower(private.local_day_range('2026-03-08', 'America/New_York')),
  interval '23 hours',
  'New York: 8 Mar has 23 h'
);

-- New York, 1 Nov 2026: 02:00 goes back to 01:00.
select is(
  private.local_instant('2026-11-01', '01:30', 'America/New_York'),
  '2026-11-01 05:30:00+00'::timestamptz,
  'New York: 01:30 on 1 Nov is the first one (daylight time)'
);
select is(
  upper(private.local_day_range('2026-11-01', 'America/New_York')) - lower(private.local_day_range('2026-11-01', 'America/New_York')),
  interval '25 hours',
  'New York: 1 Nov has 25 h'
);

-- Local day of an instant.
select is(
  private.local_date('2026-11-28 02:30:00+00', 'America/Sao_Paulo'),
  date '2026-11-27',
  '02:30 UTC is still the day before in Sao Paulo'
);

-- Periods at the turn of 12h and 18h.
select is(private.day_period_of('2026-11-27 14:59:00+00', 'America/Sao_Paulo'), 'morning'::public.day_period, '11:59 is morning');
select is(private.day_period_of('2026-11-27 15:00:00+00', 'America/Sao_Paulo'), 'afternoon'::public.day_period, '12:00 is afternoon');
select is(private.day_period_of('2026-11-27 20:59:00+00', 'America/Sao_Paulo'), 'afternoon'::public.day_period, '17:59 is afternoon');
select is(private.day_period_of('2026-11-27 21:00:00+00', 'America/Sao_Paulo'), 'evening'::public.day_period, '18:00 is evening');

-- The time zone of the session changes nothing.
set local timezone = 'Asia/Tokyo';
select is(
  private.local_instant('2026-11-27', '09:00', 'America/Sao_Paulo'),
  '2026-11-27 12:00:00+00'::timestamptz,
  'a session in another time zone gets the same instant'
);
select is(
  private.local_date('2026-11-28 02:30:00+00', 'America/Sao_Paulo'),
  date '2026-11-27',
  'and the same local day'
);

-- ---------------------------------------------------------------------------
-- M5: free times on the days of the change (FR-067). One salon per zone,
-- Ana with a 30 min escova; the clock (p_now) ten days before.
-- ---------------------------------------------------------------------------
reset timezone;
select tests.create_user('dona@fusos.test', 'Dona Fusos', '13000000-0000-4000-8000-000000000001');
select tests.create_agenda_salon('13000000-0000-4000-8000-000000000001', '130a0000-0000-4000-8000-0000000000c1', 'Studio Santiago', 'America/Santiago');
select tests.create_agenda_salon('13000000-0000-4000-8000-000000000001', '130a0000-0000-4000-8000-0000000000c2', 'Studio Nova York', 'America/New_York');
update public.services set duration_minutes = 30
where id in (tests.ref('130a0000-0000-4000-8000-0000000000c1', 'escova'), tests.ref('130a0000-0000-4000-8000-0000000000c2', 'escova'));
delete from public.work_schedules where establishment_id in ('130a0000-0000-4000-8000-0000000000c1', '130a0000-0000-4000-8000-0000000000c2');
delete from public.business_hours where establishment_id in ('130a0000-0000-4000-8000-0000000000c1', '130a0000-0000-4000-8000-0000000000c2');
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
values ('130a0000-0000-4000-8000-0000000000c1', 7, '00:00', '02:00'),
       ('130a0000-0000-4000-8000-0000000000c1', 6, '22:00', '24:00'),
       ('130a0000-0000-4000-8000-0000000000c2', 7, '00:00', '04:00');
insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
select h.establishment_id, tests.ref(h.establishment_id, 'ana'), h.weekday, h.starts_at, h.ends_at
from public.business_hours h
where h.establishment_id in ('130a0000-0000-4000-8000-0000000000c1', '130a0000-0000-4000-8000-0000000000c2');

create function pg_temp.utc_slots(p_salon uuid, p_day date) returns text[]
  language sql as $$
    select coalesce(array_agg(to_char(s.starts_at at time zone 'UTC', 'HH24:MI') order by s.starts_at), '{}')
    from private.compute_slots(
      p_salon,
      array(select l from private.resolve_booking_lines(p_salon, jsonb_build_array(jsonb_build_object(
        'service_id', tests.ref(p_salon, 'escova'), 'staff_member_id', tests.ref(p_salon, 'ana')))) as l),
      p_day, p_day, p_day::timestamptz - interval '10 days') as s $$;

select is(
  pg_temp.utc_slots('130a0000-0000-4000-8000-0000000000c1', '2026-09-06'),
  array['04:00', '04:30'],
  'Santiago, 6 Sep: 00:00 and 00:30 do not exist and are not offered; 01:00 and 01:30 are'
);
select is(
  pg_temp.utc_slots('130a0000-0000-4000-8000-0000000000c1', '2026-04-04'),
  array['01:00', '01:30', '02:00', '02:30'],
  'Santiago, 4 Apr: 23:00 and 23:30 repeat, and only their first occurrence is offered'
);
select is(
  pg_temp.utc_slots('130a0000-0000-4000-8000-0000000000c2', '2026-03-08'),
  array['05:00', '05:30', '06:00', '06:30', '07:00', '07:30'],
  'New York, 8 Mar: 02:00 and 02:30 do not exist; the day keeps 00:00 to 04:00 local'
);
select is(
  pg_temp.utc_slots('130a0000-0000-4000-8000-0000000000c2', '2026-11-01'),
  array['04:00', '04:30', '05:00', '05:30', '07:00', '07:30', '08:00', '08:30'],
  'New York, 1 Nov: 01:00 and 01:30 repeat and are offered once, at their first occurrence'
);
set local timezone = 'Asia/Tokyo';
select is(
  pg_temp.utc_slots('130a0000-0000-4000-8000-0000000000c2', '2026-11-01'),
  array['04:00', '04:30', '05:00', '05:30', '07:00', '07:30', '08:00', '08:30'],
  'a session in another time zone gets the same free times'
);
reset timezone;

-- Changing the time zone of the salon keeps the booked instants.
select tests.add_busy(tests.ref('130a0000-0000-4000-8000-0000000000c2', 'ana'), '2026-11-01 05:00:00+00', '2026-11-01 05:30:00+00');
update public.establishments set timezone = 'America/Sao_Paulo' where id = '130a0000-0000-4000-8000-0000000000c2';
select is(
  (select a.starts_at from public.appointments a join public.appointment_items i on i.appointment_id = a.id
   where i.staff_member_id = tests.ref('130a0000-0000-4000-8000-0000000000c2', 'ana')),
  '2026-11-01 05:00:00+00'::timestamptz,
  'changing the time zone of the salon keeps the instant of an appointment'
);
select is(
  (select count(*)::int from public.agenda_blocks b
   where b.staff_member_id = tests.ref('130a0000-0000-4000-8000-0000000000c2', 'ana')
     and b.period = tstzrange('2026-11-01 05:00:00+00', '2026-11-01 05:30:00+00')),
  1,
  'and its block'
);

select * from finish();
rollback;
