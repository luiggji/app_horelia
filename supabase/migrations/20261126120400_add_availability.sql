-- Spec 005 (agenda and booking), migration M5: the free times, calculated in
-- the database from the catalog, hours, schedules, closures and holidays of
-- spec 004 and the agenda blocks (US-040). The calculation lives in
-- `private` with p_now as a parameter; the three public functions pass now()
-- and are open to visitors (FR-010). FR-003 to FR-011, FR-015, FR-067,
-- FR-070; research R4, R5, R19.

-- ---------------------------------------------------------------------------
-- One line of a booking, resolved against the catalog (research R4).
-- ---------------------------------------------------------------------------

create type private.booking_line as (
  "position" int,
  service_id uuid,
  variant_id uuid,
  addon_ids uuid[],
  service_name text,
  variant_name text,
  addon_names text[],
  price_mode text,
  price_cents bigint,
  duration_minutes int,
  buffer_after_minutes int,
  -- The professional asked for; null = "sem preferência".
  staff_member_id uuid,
  -- Who can do it: the one asked for, or every active professional who does
  -- the service.
  eligible_staff_ids uuid[],
  -- Minutes from the start of the booking to the start of this line.
  offset_minutes int
);

-- Checks p_lines (contracts/rpc-cliente.md, "Formato dos serviços") and
-- returns the lines with duration, price and who can do each one.
create function private.resolve_booking_lines(p_establishment_id uuid, p_lines jsonb)
returns setof private.booking_line
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_item jsonb;
  v_n int;
  v_line private.booking_line;
  v_service public.services;
  v_variant public.service_variants;
  v_live_variants int;
  v_addons jsonb;
  v_staff uuid;
  v_no_preference boolean;
  v_offset int := 0;
  v_ids uuid[];
begin
  if p_lines is null or jsonb_typeof(p_lines) <> 'array'
    or jsonb_array_length(p_lines) not between 1 and (private.agenda_limits()).max_lines then
    raise exception 'invalid_service_choice';
  end if;

  select r.no_preference_enabled into v_no_preference
  from public.establishment_booking_rules r where r.establishment_id = p_establishment_id;

  for v_item, v_n in select e, n from jsonb_array_elements(p_lines) with ordinality as x (e, n) loop
    if jsonb_typeof(v_item) <> 'object' then
      raise exception 'invalid_service_choice';
    end if;
    begin
      v_line := null;
      v_line.service_id := nullif(v_item ->> 'service_id', '')::uuid;
      v_line.variant_id := nullif(v_item ->> 'variant_id', '')::uuid;
      v_staff := nullif(v_item ->> 'staff_member_id', '')::uuid;
      v_addons := coalesce(v_item -> 'addon_ids', '[]'::jsonb);
      if jsonb_typeof(v_addons) <> 'array' then
        raise exception 'invalid_service_choice';
      end if;
      select coalesce(array_agg(a::uuid), '{}') into v_ids from jsonb_array_elements_text(v_addons) as a;
    exception
      when invalid_text_representation then
        raise exception 'invalid_service_choice';
    end;

    select * into v_service from public.services s
    where s.id = v_line.service_id and s.establishment_id = p_establishment_id;
    if v_service.id is null or not private.is_bookable_service(v_service.id) then
      raise exception 'service_unavailable';
    end if;

    -- A service with options takes exactly one live option of its own.
    select count(*) into v_live_variants from public.service_variants v
    where v.service_id = v_service.id and v.deleted_at is null;
    v_variant := null;
    if v_live_variants > 0 then
      select * into v_variant from public.service_variants v
      where v.id = v_line.variant_id and v.service_id = v_service.id and v.deleted_at is null;
      if v_variant.id is null then
        raise exception 'invalid_service_choice';
      end if;
    elsif v_line.variant_id is not null then
      raise exception 'invalid_service_choice';
    end if;

    -- Add-ons of the service itself, live, each once, in the order of the
    -- service.
    if cardinality(v_ids) <> (select count(distinct x) from unnest(v_ids) as x)
      or cardinality(v_ids) <> (
        select count(*) from public.service_addons a
        where a.id = any (v_ids) and a.service_id = v_service.id and a.deleted_at is null
      ) then
      raise exception 'invalid_service_choice';
    end if;

    v_line.position := v_n;
    v_line.service_name := v_service.name;
    v_line.variant_name := v_variant.name;
    v_line.price_mode := v_service.price_mode::text;
    v_line.buffer_after_minutes := v_service.buffer_after_minutes;
    select coalesce(array_agg(a.id order by a.position), '{}'), coalesce(array_agg(a.name order by a.position), '{}'),
      coalesce(sum(a.duration_minutes), 0)::int + coalesce(v_variant.duration_minutes, v_service.duration_minutes),
      case when v_service.price_mode = 'on_evaluation' then null
        else coalesce(sum(a.price_cents), 0)::bigint + coalesce(v_variant.price_cents, v_service.price_cents) end
    into v_line.addon_ids, v_line.addon_names, v_line.duration_minutes, v_line.price_cents
    from public.service_addons a
    where a.id = any (v_ids);

    if v_staff is not null then
      if not exists (
        select 1 from public.staff_members s
        where s.id = v_staff and s.establishment_id = p_establishment_id and s.active
          and private.staff_does_service(s.id, v_service.id)
      ) then
        raise exception 'professional_unavailable';
      end if;
      v_line.staff_member_id := v_staff;
      v_line.eligible_staff_ids := array[v_staff];
    else
      if not coalesce(v_no_preference, false) then
        raise exception 'no_preference_disabled';
      end if;
      select coalesce(array_agg(s.id order by s.position, s.id), '{}') into v_line.eligible_staff_ids
      from public.staff_members s
      where s.establishment_id = p_establishment_id and s.active
        and private.staff_does_service(s.id, v_service.id);
    end if;

    v_line.offset_minutes := v_offset;
    v_offset := v_offset + v_line.duration_minutes;
    return next v_line;
  end loop;
end;
$$;

-- A local time of a day as the bound of a range: the instant, or, where the
-- time does not exist, the first one after the jump.
create function private.local_bound(p_day date, p_time time, p_tz text)
returns timestamptz
language sql
stable
set search_path = ''
as $$
  select coalesce(private.local_instant(p_day, p_time, p_tz), (p_day + p_time) at time zone p_tz);
$$;

-- ---------------------------------------------------------------------------
-- The free starts and who can do each line (research R4). One query over
-- sets: candidates in the step of the salon from the start of each range of
-- the schedule (in local time), each line inside a range of the schedule of
-- a professional and of the hours of the salon, with the cleaning after it,
-- and no active block of her agenda in any salon (the GiST index).
-- ---------------------------------------------------------------------------

create function private.compute_slots(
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
          and ab.appointment_id is distinct from p_ignore_appointment_id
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

-- ---------------------------------------------------------------------------
-- The month, the nearest and who serves "sem preferência"
-- ---------------------------------------------------------------------------

-- The level of each day of a month (FR-006): closed, full (none), few (1 or
-- 2, Q8) or available (3 or more). Days outside the window (past, beyond the
-- horizon) are closed.
create function private.day_levels(
  p_establishment_id uuid,
  p_lines private.booking_line[],
  p_year int,
  p_month int,
  p_now timestamptz,
  p_ignore_appointment_id uuid default null
)
returns table (day date, level text)
language sql
stable
security definer
set search_path = ''
as $$
  with month as (
    select make_date(p_year, p_month, 1) as first_day,
      (make_date(p_year, p_month, 1) + interval '1 month' - interval '1 day')::date as last_day
  ),
  bounds as (
    select private.local_date(p_now, e.timezone) as today, r.horizon_days as horizon
    from public.establishments e
    join public.establishment_booking_rules r on r.establishment_id = e.id
    where e.id = p_establishment_id
  ),
  -- Day by day: one query per day keeps the cost linear in the days, also
  -- with 5 lines and "sem preferência" (the worst input of a visitor).
  counts as (
    select d::date as day, x.n
    from month m
    cross join generate_series(m.first_day, m.last_day, interval '1 day') as d
    cross join lateral (
      select count(*) as n
      from private.compute_slots(p_establishment_id, p_lines, d::date, d::date, p_now, p_ignore_appointment_id) as s
    ) as x
  ),
  staff_ids as (
    select distinct x as id from unnest(p_lines) as l cross join lateral unnest(l.eligible_staff_ids) as x
  )
  select d::date,
    case
      when d::date < b.today or d::date > b.today + b.horizon then 'closed'
      when private.is_closed_day(p_establishment_id, d::date) then 'closed'
      when not exists (
        select 1 from public.business_hours h
        where h.establishment_id = p_establishment_id and h.weekday = extract(isodow from d::date)
      ) then 'closed'
      when not exists (
        select 1 from public.work_schedules w
        where w.staff_member_id in (select si.id from staff_ids si) and w.weekday = extract(isodow from d::date)
      ) then 'closed'
      when coalesce(c.n, 0) = 0 then 'full'
      when c.n <= (private.agenda_limits()).few_slots_max then 'few'
      else 'available'
    end
  from month m
  cross join bounds b
  cross join generate_series(m.first_day, m.last_day, interval '1 day') as d
  left join counts c on c.day = d::date
  order by 1;
$$;

-- Up to three free times nearest to the one asked for, from three days
-- before to seven after, never that one (FR-008).
create function private.nearest_slots(
  p_establishment_id uuid,
  p_lines private.booking_line[],
  p_around timestamptz,
  p_limit int,
  p_now timestamptz,
  p_ignore_appointment_id uuid default null
)
returns setof timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select x.starts_at
  from (
    select s.starts_at
    from public.establishments e,
      private.compute_slots(
        p_establishment_id, p_lines,
        private.local_date(p_around, e.timezone) - 3, private.local_date(p_around, e.timezone) + 7,
        p_now, p_ignore_appointment_id
      ) as s
    where e.id = p_establishment_id and s.starts_at <> p_around
    order by abs(extract(epoch from s.starts_at - p_around)), s.starts_at
    limit least(greatest(coalesce(p_limit, 3), 0), 3)
  ) as x
  order by x.starts_at;
$$;

-- "Sem preferência" (research R5): among the given professionals, the one
-- with the fewest busy minutes on the local day, in every salon (one
-- agenda); ties by the order of the team, then by id.
create function private.assign_staff(p_staff_ids uuid[], p_day date, p_tz text)
returns uuid[]
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(array_agg(s.id order by busy.minutes, s.position, s.id), '{}')
  from public.staff_members s
  cross join lateral (
    select coalesce(sum(extract(epoch from (upper(b.period * d.r) - lower(b.period * d.r)))), 0) as minutes
    from public.agenda_blocks b
    cross join (select private.local_day_range(p_day, p_tz) as r) as d
    where b.agenda_owner_id = coalesce(s.profile_id, s.id)
      and b.active
      and b.kind in ('appointment', 'buffer')
      and b.period && d.r
  ) as busy
  where s.id = any (p_staff_ids);
$$;

-- ---------------------------------------------------------------------------
-- Next free time and "has a free time on a day" (research R19)
-- ---------------------------------------------------------------------------

-- The shortest bookable service a professional does (the shortest option,
-- no add-ons, with its cleaning), as one line.
create function private.shortest_line_for_staff(p_staff_member_id uuid)
returns private.booking_line[]
language sql
stable
security definer
set search_path = ''
as $$
  select array[row(
    1, x.service_id, null, '{}'::uuid[], null, null, '{}'::text[], null, null,
    x.duration, x.buffer, p_staff_member_id, array[p_staff_member_id], 0
  )::private.booking_line]
  from (
    select s.id as service_id,
      coalesce(s.duration_minutes, (
        select min(v.duration_minutes) from public.service_variants v
        where v.service_id = s.id and v.deleted_at is null
      )) as duration,
      s.buffer_after_minutes as buffer
    from public.staff_services ss
    join public.services s on s.id = ss.service_id
    join public.staff_members m on m.id = ss.staff_member_id
    where ss.staff_member_id = p_staff_member_id
      and m.active
      and private.is_bookable_service(s.id)
    order by 2, 3, s.id
    limit 1
  ) as x
  where x.duration is not null;
$$;

-- The first free start of a set of lines, looking at today first, then the
-- next two days and then a week at a time up to the horizon, stopping at
-- the first.
create function private.first_free_slot(p_establishment_id uuid, p_lines private.booking_line[], p_now timestamptz)
returns timestamptz
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_horizon int;
  v_today date;
  v_from date;
  v_to date;
  v_found timestamptz;
begin
  if p_lines is null or cardinality(p_lines) = 0 then
    return null;
  end if;
  select e.timezone, r.horizon_days into v_tz, v_horizon
  from public.establishments e
  join public.establishment_booking_rules r on r.establishment_id = e.id
  where e.id = p_establishment_id and e.status = 'approved';
  if v_tz is null then
    return null;
  end if;
  v_today := private.local_date(p_now, v_tz);
  -- The cards and profiles look only so far ahead (public-read.md): a salon
  -- with a long horizon and no free time costs a bounded search.
  v_horizon := least(v_horizon, (private.agenda_limits()).next_free_slot_days);
  v_from := v_today;
  v_to := v_today;
  while v_from <= v_today + v_horizon loop
    select min(s.starts_at) into v_found
    from private.compute_slots(p_establishment_id, p_lines, v_from, v_to, p_now) as s;
    if v_found is not null then
      return v_found;
    end if;
    -- Today, then the next two days, then a week at a time: in the evening
    -- today is usually over and tomorrow usually has a time.
    v_from := v_to + 1;
    v_to := least(v_from + case when v_from = v_today + 1 then 1 else 6 end, v_today + v_horizon);
  end loop;
  return null;
end;
$$;

create function private.next_free_slot_for_staff(p_staff_member_id uuid, p_now timestamptz)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select private.first_free_slot(s.establishment_id, private.shortest_line_for_staff(s.id), p_now)
  from public.staff_members s
  where s.id = p_staff_member_id;
$$;

-- The earliest of the visible team. The professionals whose shortest
-- service lasts the same are calculated together, as one "sem preferência"
-- line, so a salon costs one calculation per duration instead of one per
-- professional.
create function private.next_free_slot_for_establishment(p_establishment_id uuid, p_now timestamptz)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select min(private.first_free_slot(
    p_establishment_id,
    array[row(1, null, null, '{}'::uuid[], null, null, '{}'::text[], null, null,
      g.duration, g.buffer, null, g.staff_ids, 0)::private.booking_line],
    p_now
  ))
  from (
    select (x.l[1]).duration_minutes as duration, (x.l[1]).buffer_after_minutes as buffer,
      array_agg(v.staff_id) as staff_ids
    from private.visible_staff_ids(p_establishment_id) as v (staff_id)
    cross join lateral (select private.shortest_line_for_staff(v.staff_id) as l) as x
    where x.l is not null
    group by 1, 2
  ) as g;
$$;

-- "Horário hoje" and "Quando: amanhã" (CLI-13) and the suggestions "Com
-- horário hoje por aqui" (CLI-15b).
create function private.has_free_slot_on(p_establishment_id uuid, p_day date, p_now timestamptz)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.visible_staff_ids(p_establishment_id) as v (staff_id)
    cross join lateral private.compute_slots(
      p_establishment_id, private.shortest_line_for_staff(v.staff_id), p_day, p_day, p_now
    ) as s
  );
$$;

-- ---------------------------------------------------------------------------
-- Public functions (contracts/rpc-cliente.md, "Horários livres"): open to
-- visitors; they say nothing about who booked or why a time is taken.
-- ---------------------------------------------------------------------------

-- The salon accepts bookings: approved. Anything else (or an unknown id)
-- answers establishment_unavailable.
create function private.assert_bookable_establishment(p_establishment_id uuid)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
begin
  select e.timezone into v_tz from public.establishments e
  where e.id = p_establishment_id and e.status = 'approved';
  if v_tz is null then
    raise exception 'establishment_unavailable';
  end if;
  return v_tz;
end;
$$;

create function private.availability_month(
  p_establishment_id uuid,
  p_lines private.booking_line[],
  p_year int,
  p_month int,
  p_now timestamptz,
  p_ignore_appointment_id uuid default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text := private.assert_bookable_establishment(p_establishment_id);
  v_today date := private.local_date(p_now, v_tz);
  v_horizon int;
  v_first date;
begin
  if p_year is null or p_month is null or p_month not between 1 and 12 or p_year not between 2000 and 2200 then
    raise exception 'invalid_period';
  end if;
  v_first := make_date(p_year, p_month, 1);
  select r.horizon_days into v_horizon from public.establishment_booking_rules r where r.establishment_id = p_establishment_id;
  return jsonb_build_object(
    'year', p_year,
    'month', p_month,
    'timezone', v_tz,
    'today', v_today,
    'has_previous', v_first > v_today,
    'has_next', (v_first + interval '1 month')::date <= v_today + v_horizon,
    'days', coalesce((
      select jsonb_agg(jsonb_build_object('date', l.day, 'level', l.level) order by l.day)
      from private.day_levels(p_establishment_id, p_lines, p_year, p_month, p_now, p_ignore_appointment_id) as l
    ), '[]'::jsonb)
  );
end;
$$;

create function public.get_availability_month(p_establishment_id uuid, p_lines jsonb, p_year int, p_month int)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_year is null or p_month is null or p_month not between 1 and 12 or p_year not between 2000 and 2200 then
    raise exception 'invalid_period';
  end if;
  perform private.assert_bookable_establishment(p_establishment_id);
  return private.availability_month(
    p_establishment_id,
    array(select l from private.resolve_booking_lines(p_establishment_id, p_lines) as l),
    p_year, p_month, now()
  );
end;
$$;

create function public.get_available_slots(p_establishment_id uuid, p_lines jsonb, p_date date)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_lines private.booking_line[];
  v_tz text;
begin
  if p_date is null then
    raise exception 'invalid_period';
  end if;
  v_tz := private.assert_bookable_establishment(p_establishment_id);
  v_lines := array(select l from private.resolve_booking_lines(p_establishment_id, p_lines) as l);
  return jsonb_build_object(
    'date', p_date,
    'timezone', v_tz,
    'slots', coalesce((
      select jsonb_agg(s.starts_at order by s.starts_at)
      from private.compute_slots(p_establishment_id, v_lines, p_date, p_date, now()) as s
    ), '[]'::jsonb)
  );
end;
$$;

create function public.get_nearest_slots(p_establishment_id uuid, p_lines jsonb, p_around timestamptz, p_limit int default 3)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_lines private.booking_line[];
  v_tz text;
begin
  if p_around is null then
    raise exception 'invalid_period';
  end if;
  v_tz := private.assert_bookable_establishment(p_establishment_id);
  v_lines := array(select l from private.resolve_booking_lines(p_establishment_id, p_lines) as l);
  return jsonb_build_object(
    'timezone', v_tz,
    'slots', coalesce((
      select jsonb_agg(s order by s)
      from private.nearest_slots(p_establishment_id, v_lines, p_around, p_limit, now()) as s
    ), '[]'::jsonb)
  );
end;
$$;

grant execute on function public.get_availability_month(uuid, jsonb, int, int) to anon, authenticated;
grant execute on function public.get_available_slots(uuid, jsonb, date) to anon, authenticated;
grant execute on function public.get_nearest_slots(uuid, jsonb, timestamptz, int) to anon, authenticated;
