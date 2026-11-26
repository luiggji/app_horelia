-- Time zones (spec 005, FR-066, FR-067; research R4): local days, hours and
-- periods read in the IANA time zone of the salon, with the daylight saving
-- days of 2026 in America/Santiago (change at midnight, as Brazil did) and
-- America/New_York (change at 2h). The availability cases are added by M5.
begin;

select plan(19);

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

select * from finish();
rollback;
