-- Spec 005 (agenda and booking), fix: the free times hid only the blocks of
-- an appointment. `appointment_id is distinct from p_ignore_appointment_id`
-- is false when both are null, so a block of the salon or a time off (no
-- appointment) was skipped by every read without an appointment to ignore:
-- the day, the month, the nearest times, the next free time of the cards and
-- the check of book_appointment. The parameter means "when rescheduling,
-- ignore the blocks of the appointment being moved"; with no appointment
-- given, every active block counts (FR-003, FR-024).
--
-- The function as M5 (20261126120400) left it, with only that predicate
-- changed. `create or replace` keeps its owner and its grants (execute only
-- for postgres): 133_slots_respect_blocks checks both.

create or replace function private.compute_slots(
  p_establishment_id uuid,
  p_lines private.booking_line[],
  p_from date,
  p_to date,
  p_now timestamptz,
  p_ignore_appointment_id uuid default null
)
returns table (starts_at timestamptz, local_date date, staff_options jsonb)
language sql
stable
security definer
set search_path = ''
as $$
  with bounds as (
    select e.timezone as tz, r.min_advance_minutes as advance, r.horizon_days as horizon,
      r.slot_step_minutes as step, private.local_date(p_now, e.timezone) as today
    from public.establishments e
    join public.establishment_booking_rules r on r.establishment_id = e.id
    where e.id = p_establishment_id and e.status = 'approved'
      -- A missing day is no day, never the whole horizon.
      and p_from is not null and p_to is not null
  ),
  days as (
    select d::date as day
    from bounds b, generate_series(greatest(p_from, b.today), least(p_to, b.today + b.horizon), interval '1 day') as d
    where not private.is_closed_day(p_establishment_id, d::date)
  ),
  lines as (
    select l."position", l.duration_minutes, l.buffer_after_minutes, l.offset_minutes, l.eligible_staff_ids
    from unnest(p_lines) as l
  ),
  line_staff as (
    select l."position", x.staff_id
    from lines l cross join lateral unnest(l.eligible_staff_ids) as x (staff_id)
  ),
  staff as (
    select s.id, coalesce(s.profile_id, s.id) as owner
    from public.staff_members s
    where s.id in (select ls.staff_id from line_staff ls)
  ),
  work as (
    select w.staff_member_id as staff_id, d.day, w.starts_at, w.ends_at,
      tstzrange(private.local_bound(d.day, w.starts_at, b.tz), private.local_bound(d.day, w.ends_at, b.tz), '[)') as r
    from public.work_schedules w
    join days d on w.weekday = extract(isodow from d.day)
    cross join bounds b
    where w.staff_member_id in (select st.id from staff st)
  ),
  biz as (
    select d.day,
      tstzrange(private.local_bound(d.day, h.starts_at, b.tz), private.local_bound(d.day, h.ends_at, b.tz), '[)') as r
    from public.business_hours h
    join days d on h.weekday = extract(isodow from d.day)
    cross join bounds b
    where h.establishment_id = p_establishment_id
  ),
  candidates as (
    select distinct w.day, private.local_instant(w.day, t::time, b.tz) as st
    from work w
    cross join bounds b
    cross join lateral generate_series(
      w.day + w.starts_at, w.day + w.ends_at - interval '1 minute', make_interval(mins => b.step)
    ) as t
    where w.staff_id in (select ls.staff_id from line_staff ls where ls."position" = 1)
  ),
  open_candidates as (
    select c.day, c.st
    from candidates c, bounds b
    where c.st is not null and c.st >= p_now + make_interval(mins => b.advance)
  ),
  fits as (
    select c.day, c.st, l."position", ls.staff_id
    from open_candidates c
    cross join lines l
    join line_staff ls on ls."position" = l."position"
    join staff st on st.id = ls.staff_id
    cross join lateral (
      select tstzrange(
        c.st + make_interval(mins => l.offset_minutes),
        c.st + make_interval(mins => l.offset_minutes + l.duration_minutes + l.buffer_after_minutes),
        '[)'
      ) as iv
    ) as x
    -- Joins, not correlated scans: the ranges of the schedule and of the
    -- salon do not overlap, so each one matches at most once.
    join work w on w.staff_id = ls.staff_id and w.day = c.day and w.r @> x.iv
    join biz z on z.day = c.day and z.r @> x.iv
    where not exists (
        select 1 from public.agenda_blocks ab
        where ab.agenda_owner_id = st.owner
          and ab.active
          and ab.period && x.iv
          and (p_ignore_appointment_id is null or ab.appointment_id is distinct from p_ignore_appointment_id)
      )
  ),
  per_line as (
    select f.day, f.st, f."position", jsonb_agg(distinct f.staff_id order by f.staff_id) as ids
    from fits f
    group by f.day, f.st, f."position"
  )
  select p.st, p.day, jsonb_agg(p.ids order by p."position")
  from per_line p
  group by p.day, p.st
  having count(*) = (select count(*) from lines)
  order by p.st;
$$;
