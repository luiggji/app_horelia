-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M3:
-- the preview of what a change touches before the owner confirms it
-- (contracts/rpc.md, section 3; research R3), calculated now and never
-- kept, with the same internal pieces the writes use, so the number shown is
-- the number that happens (SC-005); and the new mark of the agenda for a
-- time whose professional no longer does its service (R4). US-090 to
-- US-093; FR-002, FR-003, FR-012, FR-013, FR-020, FR-023, FR-027, FR-030,
-- FR-049.
--
-- The confirmation is always the write of spec 004 or 005, which checks
-- everything again (flow rule 17). Times of another salon never enter a
-- preview, not even those of the same professional working there (PER-03,
-- FR-047): a block over there only makes a time off "blocking".

-- ---------------------------------------------------------------------------
-- Shared pieces
-- ---------------------------------------------------------------------------

-- A week of hours as rows, with the rules of private.apply_week_hours
-- (too_many_items, invalid_weekday, invalid_time_range, hours_overlap),
-- without writing.
create function private.week_rows(p_week jsonb)
returns table (weekday smallint, starts_at time, ends_at time)
language plpgsql
stable
set search_path = ''
as $$
declare
  v_item jsonb;
  v_ranges jsonb := '[]'::jsonb;
  v_weekday int;
  v_start text;
  v_end text;
begin
  if p_week is null or jsonb_typeof(p_week) <> 'array' then
    raise exception 'invalid_time_range';
  end if;
  -- At most 4 ranges a day (security review, M2): the overlap check below is
  -- quadratic.
  if jsonb_array_length(p_week) > 28 then
    raise exception 'too_many_items' using detail = 'week';
  end if;
  for v_item in select e from jsonb_array_elements(p_week) as e loop
    if coalesce(jsonb_typeof(v_item -> 'weekday'), '') <> 'number'
      or (v_item ->> 'weekday')::numeric not in (1, 2, 3, 4, 5, 6, 7) then
      raise exception 'invalid_weekday';
    end if;
    v_weekday := (v_item ->> 'weekday')::int;
    v_start := btrim(v_item ->> 'starts_at');
    v_end := btrim(v_item ->> 'ends_at');
    if coalesce(v_start, '') !~ '^([01]?[0-9]|2[0-3]):[0-5][0-9]$'
      or coalesce(v_end, '') !~ '^(([01]?[0-9]|2[0-3]):[0-5][0-9]|24:00)$'
      or v_end::time <= v_start::time then
      raise exception 'invalid_time_range' using detail = v_weekday::text;
    end if;
    v_ranges := v_ranges || jsonb_build_object('weekday', v_weekday, 'starts_at', v_start, 'ends_at', v_end);
  end loop;
  if exists (
    select 1
    from jsonb_array_elements(v_ranges) with ordinality as a (r, i)
    join jsonb_array_elements(v_ranges) with ordinality as b (r, j) on a.i < b.j
    where (a.r ->> 'weekday') = (b.r ->> 'weekday')
      and (a.r ->> 'starts_at')::time < (b.r ->> 'ends_at')::time
      and (b.r ->> 'starts_at')::time < (a.r ->> 'ends_at')::time
  ) then
    raise exception 'hours_overlap';
  end if;
  return query
  select (r ->> 'weekday')::smallint, (r ->> 'starts_at')::time, (r ->> 'ends_at')::time
  from jsonb_array_elements(v_ranges) as r;
end;
$$;

-- A service time inside one range of a week (the rule of the mark
-- outside_schedule of spec 005), the week given as
-- [{weekday, starts_at, ends_at}].
create function private.fits_week(p_starts timestamptz, p_ends timestamptz, p_tz text, p_week jsonb)
returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1 from jsonb_array_elements(coalesce(p_week, '[]'::jsonb)) as w
    where (w ->> 'weekday')::int = extract(isodow from private.local_date(p_starts, p_tz))
      and tstzrange(
            private.local_bound(private.local_date(p_starts, p_tz), (w ->> 'starts_at')::time, p_tz),
            private.local_bound(private.local_date(p_starts, p_tz), (w ->> 'ends_at')::time, p_tz), '[)')
          @> tstzrange(p_starts, p_ends, '[)')
  );
$$;

-- The schedules of a salon cut to new hours (choice 3B, R5): for each
-- professional and day, the intersection of each range of her schedule with
-- each range of the salon. A range that crosses none goes; a day may end
-- empty; widening the hours never widens a schedule. Used by the preview and
-- by update_business_hours (M4), so both cut the same way.
create function private.trim_schedules_to_hours(p_establishment_id uuid, p_week jsonb)
returns table (staff_member_id uuid, weekday smallint, starts_at time, ends_at time)
language sql
stable
security definer
set search_path = ''
as $$
  select w.staff_member_id, w.weekday, greatest(w.starts_at, b.starts_at), least(w.ends_at, b.ends_at)
  from public.work_schedules w
  join private.week_rows(p_week) as b on b.weekday = w.weekday
  where w.establishment_id = p_establishment_id
    and greatest(w.starts_at, b.starts_at) < least(w.ends_at, b.ends_at)
  order by 1, 2, 3;
$$;

-- The valid future times of one salon (confirmed or attendance confirmed,
-- not ended at p_now), one row per service of a time.
create function private.future_items(p_establishment_id uuid, p_now timestamptz)
returns setof public.appointment_items
language sql
stable
security definer
set search_path = ''
as $$
  select i.*
  from public.appointment_items i
  join public.appointments a on a.id = i.appointment_id
  where i.establishment_id = p_establishment_id
    and a.establishment_id = p_establishment_id
    and a.status in ('confirmed', 'attendance_confirmed')
    and i.ends_at > p_now;
$$;

-- The times a change touches, from the services it touches: the exact
-- count and up to 50 times ordered by their start, each with the client as
-- the agenda names her (spec 005, Q7) for the owner and the manager, and
-- "Cliente" for the professional; never a time of another salon.
create function private.affected_appointments(p_establishment_id uuid, p_item_ids uuid[], p_names boolean)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with touched as (
    select a.id, a.starts_at, a.ends_at, a.client_profile_id,
      array_agg(i.service_name order by i.position) as services,
      (array_agg(i.staff_member_id order by i.position))[1] as staff_member_id
    from public.appointment_items i
    join public.appointments a on a.id = i.appointment_id
    where i.id = any (coalesce(p_item_ids, '{}'::uuid[]))
      and i.establishment_id = p_establishment_id
      and a.establishment_id = p_establishment_id
    group by a.id
  )
  select jsonb_build_object(
    'appointments_count', (select count(*)::int from touched),
    'appointments', coalesce((
      select jsonb_agg(x.j order by x.starts_at, x.id)
      from (
        select t.id, t.starts_at, jsonb_build_object(
          'appointment_id', t.id,
          'starts_at', t.starts_at,
          'ends_at', t.ends_at,
          'client_label', case when p_names
            then coalesce((select p.full_name from public.profiles p where p.id = t.client_profile_id), 'Cliente')
            else 'Cliente' end,
          'staff_member_id', t.staff_member_id,
          'staff_display_name', (select s.display_name from public.staff_members s where s.id = t.staff_member_id),
          'services', to_jsonb(t.services)
        ) as j
        from touched t
        order by t.starts_at, t.id
        limit 50
      ) as x
    ), '[]'::jsonb)
  );
$$;

-- The services that nobody active would do once a professional stops doing
-- the given ones (deactivated, or unmarked).
create function private.services_left_without_staff(p_staff_member_id uuid, p_service_ids uuid[])
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', sv.id, 'name', sv.name) order by sv.position, sv.id), '[]'::jsonb)
  from public.services sv
  where sv.id = any (coalesce(p_service_ids, '{}'::uuid[]))
    and sv.deleted_at is null
    and exists (
      select 1 from public.staff_services ss where ss.service_id = sv.id and ss.staff_member_id = p_staff_member_id
    )
    and not exists (
      select 1 from public.staff_services ss
      join public.staff_members s on s.id = ss.staff_member_id
      where ss.service_id = sv.id and s.active and s.id <> p_staff_member_id
    );
$$;

-- What the release of a deactivation (private.release_future_agenda, F30)
-- would cut or release now: the time off not ended, and the blocks (and any
-- time off block left without its row) not ended.
create function private.release_preview(p_staff_member_id uuid, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with time_off as (
    select t.kind::text as kind, t.starts_at, t.ends_at
    from public.staff_time_off t
    where t.staff_member_id = p_staff_member_id and t.deleted_at is null and t.ends_at > p_now
  ),
  blocks as (
    select 'block'::text as kind, lower(b.period) as starts_at, upper(b.period) as ends_at
    from public.agenda_blocks b
    where b.staff_member_id = p_staff_member_id
      and b.active
      and upper(b.period) > p_now
      and (b.kind = 'block' or (b.kind = 'time_off' and not exists (
        select 1 from public.staff_time_off t
        where t.id = b.time_off_id and t.deleted_at is null and t.ends_at > p_now
      )))
  )
  select jsonb_build_object(
    'time_off', (select count(*)::int from time_off),
    'blocks', (select count(*)::int from blocks),
    'items', coalesce((
      select jsonb_agg(jsonb_build_object('kind', x.kind, 'starts_at', x.starts_at, 'ends_at', x.ends_at)
        order by x.starts_at, x.kind)
      from (select * from time_off union all select * from blocks) as x
    ), '[]'::jsonb)
  );
$$;

-- ---------------------------------------------------------------------------
-- The mark of the agenda for a professional who no longer does the service
-- of a confirmed time (R4, FR-023): the version of spec 005 (M7) with
-- staff_service_removed. The old marks do not change; a deleted service
-- keeps its own mark (service_unavailable) and not this one.
-- ---------------------------------------------------------------------------

create or replace function private.appointment_flags(p_item public.appointment_items, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(f order by f), '[]'::jsonb)
  from public.appointments a
  join public.establishments e on e.id = a.establishment_id
  join public.staff_members s on s.id = p_item.staff_member_id
  join public.profiles p on p.id = a.client_profile_id
  cross join lateral (values
    (case when a.cancelled_late then 'late_cancel' end),
    (case when a.rescheduled_late_at is not null then 'late_reschedule' end),
    (case when a.status in ('confirmed', 'attendance_confirmed') and not exists (
        select 1 from public.work_schedules w
        where w.staff_member_id = p_item.staff_member_id
          and w.weekday = extract(isodow from private.local_date(p_item.starts_at, e.timezone))
          and tstzrange(
                private.local_bound(private.local_date(p_item.starts_at, e.timezone), w.starts_at, e.timezone),
                private.local_bound(private.local_date(p_item.starts_at, e.timezone), w.ends_at, e.timezone), '[)')
              @> tstzrange(p_item.starts_at, p_item.ends_at, '[)')
      ) then 'outside_schedule' end),
    (case when not s.active then 'staff_inactive' end),
    (case when not private.is_bookable_service(p_item.service_id) and e.status = 'approved' then 'service_unavailable' end),
    (case when a.closed_automatically then 'auto_closed' end),
    (case when a.status in ('confirmed', 'attendance_confirmed') and a.ends_at <= p_now then 'unclosed' end),
    (case when p.deleted_at is not null then 'account_deleted' end),
    (case when a.status in ('confirmed', 'attendance_confirmed')
        and p_item.ends_at > p_now
        and not private.staff_does_service(p_item.staff_member_id, p_item.service_id)
        and exists (select 1 from public.services sv where sv.id = p_item.service_id and sv.deleted_at is null)
      then 'staff_service_removed' end)
  ) as x (f)
  where a.id = p_item.appointment_id and x.f is not null;
$$;

-- ---------------------------------------------------------------------------
-- The preview (contracts/rpc.md, section 3)
-- ---------------------------------------------------------------------------

create function private.preview_salon_change_at(p_establishment_id uuid, p_change jsonb, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
  v_change jsonb := coalesce(p_change, '{}'::jsonb);
  v_kind text := v_change ->> 'kind';
  v_tz text := v_viewer.timezone;
  v_names boolean := v_viewer.role in ('owner', 'manager');
  v_result jsonb;
  v_service public.services;
  v_staff public.staff_members;
  v_items uuid[];
  v_ids uuid[];
  v_week jsonb;
  v_from date;
  v_to date;
  v_starts timestamptz;
  v_ends timestamptz;
  v_conflicts jsonb;
  v_refusal text;
  v_all_day boolean;
begin
  if v_kind is null or v_kind not in (
    'service_update', 'service_pause', 'service_delete', 'staff_deactivate', 'staff_services',
    'work_schedule', 'business_hours', 'closure', 'holiday_close', 'time_off'
  ) then
    raise exception 'invalid_change';
  end if;

  -- Who may ask (policies.md): time off for the owner, the manager and the
  -- professional herself; every other kind for the owner only.
  if v_kind = 'time_off' then
    if not (v_viewer.role in ('owner', 'manager') or (
      v_viewer.role = 'professional' and v_viewer.staff_member_id is not null
      and v_viewer.staff_member_id::text = v_change ->> 'staff_member_id'
    )) then
      raise exception 'forbidden' using errcode = '42501';
    end if;
  elsif v_viewer.role <> 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_viewer.status = 'closed' then
    raise exception 'establishment_closed';
  end if;

  -- No list of a change is longer than a salon (security review, M2); the
  -- week has its own cap (28 ranges) in private.week_rows.
  if jsonb_typeof(v_change) <> 'object' or exists (
    select 1 from jsonb_each(v_change) as e
    where case when jsonb_typeof(e.value) = 'array' then jsonb_array_length(e.value) > 200 else false end
  ) then
    raise exception 'invalid_change';
  end if;

  v_result := jsonb_build_object('kind', v_kind, 'blocking', false, 'refusal', null);

  -- The service of the service kinds, the record of the staff kinds: of this
  -- salon, or not_found.
  if v_kind in ('service_update', 'service_pause', 'service_delete') then
    begin
      select * into v_service from public.services s
      where s.id = (v_change ->> 'service_id')::uuid and s.establishment_id = p_establishment_id;
    exception when invalid_text_representation then
      raise exception 'invalid_change';
    end;
    if v_service.id is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
  elsif v_kind in ('staff_deactivate', 'staff_services', 'work_schedule', 'time_off') then
    begin
      select * into v_staff from public.staff_members s
      where s.id = (v_change ->> 'staff_member_id')::uuid and s.establishment_id = p_establishment_id;
    exception when invalid_text_representation then
      raise exception 'invalid_change';
    end;
    if v_staff.id is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
  end if;

  case v_kind
  -- Price or duration: how many times keep what they booked (FR-012).
  when 'service_update' then
    begin
      select coalesce(array_agg(i.id), '{}') into v_items
      from private.future_items(p_establishment_id, p_now) as i
      where i.service_id = v_service.id
        and (
          v_change ? 'price_cents' or v_change ? 'duration_minutes'
          or i.variant_id in (
            select (x ->> 'id')::uuid from jsonb_array_elements(coalesce(v_change -> 'variants', '[]'::jsonb)) as x
          )
          or i.addon_ids && array(
            select (x ->> 'id')::uuid from jsonb_array_elements(coalesce(v_change -> 'addons', '[]'::jsonb)) as x
          )
        );
    exception when invalid_text_representation or cannot_coerce or invalid_parameter_value then
      raise exception 'invalid_change';
    end;
    return v_result || jsonb_build_object(
      'appointments_count', private.affected_appointments(p_establishment_id, v_items, v_names) -> 'appointments_count'
    );

  when 'service_pause', 'service_delete' then
    if v_service.deleted_at is not null then
      v_refusal := 'service_deleted';
    elsif v_kind = 'service_delete' and v_service.taken_down_at is not null then
      v_refusal := 'taken_down';
    end if;
    select coalesce(array_agg(i.id), '{}') into v_items
    from private.future_items(p_establishment_id, p_now) as i
    where i.service_id = v_service.id;
    return v_result || jsonb_build_object('refusal', v_refusal)
      || private.affected_appointments(p_establishment_id, v_items, v_names);

  -- Deactivating: her times stay and get the mark; her time off and blocks
  -- not lived are released (F30); the services only she does lose her.
  when 'staff_deactivate' then
    select coalesce(array_agg(i.id), '{}') into v_items
    from private.future_items(p_establishment_id, p_now) as i
    where i.staff_member_id = v_staff.id;
    return v_result
      || private.affected_appointments(p_establishment_id, v_items, v_names)
      || jsonb_build_object(
        'released', case when v_staff.active then private.release_preview(v_staff.id, p_now)
          else jsonb_build_object('time_off', 0, 'blocks', 0, 'items', '[]'::jsonb) end,
        'services_without_staff', case when v_staff.active then private.services_left_without_staff(
          v_staff.id, array(select ss.service_id from public.staff_services ss where ss.staff_member_id = v_staff.id))
          else '[]'::jsonb end
      );

  -- Unmarking services: her times in them stay with the new mark.
  when 'staff_services' then
    begin
      select coalesce(array_agg(distinct (x #>> '{}')::uuid), '{}') into v_ids
      from jsonb_array_elements(coalesce(v_change -> 'service_ids', 'null'::jsonb)) as x;
    exception when invalid_text_representation or invalid_parameter_value then
      raise exception 'invalid_change';
    end;
    if jsonb_typeof(v_change -> 'service_ids') is distinct from 'array' then
      raise exception 'invalid_change';
    end if;
    if exists (
      select 1 from unnest(v_ids) as x
      where not exists (
        select 1 from public.services sv where sv.id = x and sv.establishment_id = p_establishment_id and sv.deleted_at is null
      )
    ) then
      v_refusal := 'staff_service_mismatch';
    end if;
    select coalesce(array_agg(i.id), '{}') into v_items
    from private.future_items(p_establishment_id, p_now) as i
    where i.staff_member_id = v_staff.id and not (i.service_id = any (v_ids));
    return v_result || jsonb_build_object('refusal', v_refusal)
      || private.affected_appointments(p_establishment_id, v_items, v_names)
      || jsonb_build_object('services_without_staff', case when v_staff.active then private.services_left_without_staff(
        v_staff.id, array(select ss.service_id from public.staff_services ss
                          where ss.staff_member_id = v_staff.id and not (ss.service_id = any (v_ids))))
        else '[]'::jsonb end);

  -- A new schedule of one professional: the times that fall outside it and
  -- did not before (Q5 of spec 005: they stay and get the mark).
  when 'work_schedule' then
    begin
      select coalesce(jsonb_agg(jsonb_build_object(
        'weekday', r.weekday, 'starts_at', private.hhmm(r.starts_at), 'ends_at', private.hhmm(r.ends_at)
      ) order by r.weekday, r.starts_at), '[]'::jsonb) into v_week
      from private.week_rows(v_change -> 'week') as r;
    exception when others then
      raise exception 'invalid_change';
    end;
    if exists (
      select 1 from jsonb_array_elements(v_week) as w
      where not exists (
        select 1 from public.business_hours b
        where b.establishment_id = p_establishment_id
          and b.weekday = (w ->> 'weekday')::int
          and b.starts_at <= (w ->> 'starts_at')::time
          and (w ->> 'ends_at')::time <= b.ends_at
      )
    ) then
      v_refusal := 'work_schedule_outside_business_hours';
    end if;
    select coalesce(array_agg(i.id), '{}') into v_items
    from private.future_items(p_establishment_id, p_now) as i
    where i.staff_member_id = v_staff.id
      and private.fits_week(i.starts_at, i.ends_at, v_tz, private.week_ranges_json(p_establishment_id, v_staff.id))
      and not private.fits_week(i.starts_at, i.ends_at, v_tz, v_week);
    return v_result || jsonb_build_object('refusal', v_refusal)
      || private.affected_appointments(p_establishment_id, v_items, v_names)
      || jsonb_build_object('schedules', jsonb_build_array(jsonb_build_object(
        'staff_member_id', v_staff.id, 'display_name', v_staff.display_name,
        'before', private.week_ranges_json(p_establishment_id, v_staff.id), 'after', v_week)));

  -- New hours of the salon with the schedules cut to them (3B): which
  -- schedules change, and the times that fall outside the cut schedule.
  when 'business_hours' then
    begin
      perform 1 from private.week_rows(v_change -> 'week');
    exception when others then
      raise exception 'invalid_change';
    end;
    -- The cut once for the whole salon, then read per professional.
    with cut as materialized (
      select * from private.trim_schedules_to_hours(p_establishment_id, v_change -> 'week')
    ),
    after as (
      select s.id as staff_member_id, coalesce((
        select jsonb_agg(jsonb_build_object(
          'weekday', t.weekday, 'starts_at', private.hhmm(t.starts_at), 'ends_at', private.hhmm(t.ends_at)
        ) order by t.weekday, t.starts_at)
        from cut as t
        where t.staff_member_id = s.id
      ), '[]'::jsonb) as week
      from public.staff_members s
      where s.establishment_id = p_establishment_id
    )
    select
      coalesce((
        select jsonb_agg(jsonb_build_object(
          'staff_member_id', s.id, 'display_name', s.display_name,
          'before', private.week_ranges_json(p_establishment_id, s.id), 'after', a.week
        ) order by s.position, s.id)
        from public.staff_members s
        join after a on a.staff_member_id = s.id
        where a.week <> private.week_ranges_json(p_establishment_id, s.id)
      ), '[]'::jsonb),
      coalesce((
        select array_agg(i.id)
        from private.future_items(p_establishment_id, p_now) as i
        join after a on a.staff_member_id = i.staff_member_id
        where private.fits_week(i.starts_at, i.ends_at, v_tz, private.week_ranges_json(p_establishment_id, i.staff_member_id))
          and not private.fits_week(i.starts_at, i.ends_at, v_tz, a.week)
      ), '{}')
    into v_week, v_items;
    return v_result
      || private.affected_appointments(p_establishment_id, v_items, v_names)
      || jsonb_build_object('schedules', v_week);

  -- A closure or a holiday the salon stops opening on is refused over a
  -- time (spec 005, P1): the same times the refusal would list.
  when 'closure', 'holiday_close' then
    begin
      if v_kind = 'closure' then
        v_from := (v_change ->> 'starts_on')::date;
        v_to := (v_change ->> 'ends_on')::date;
        if v_from is null or v_to is null or v_to < v_from or v_to - v_from > 365 then
          raise exception 'invalid_change';
        end if;
      else
        select h.holiday_date into v_from from public.holidays h
        where h.id = (v_change ->> 'holiday_id')::uuid and h.active;
        v_to := v_from;
        if not exists (select 1 from public.holidays h where h.id = (v_change ->> 'holiday_id')::uuid) then
          raise exception 'not_found' using errcode = 'P0002';
        end if;
      end if;
    exception when invalid_text_representation or datetime_field_overflow or invalid_datetime_format then
      raise exception 'invalid_change';
    end;
    select coalesce(array_agg(distinct b.appointment_item_id), '{}') into v_items
    from public.agenda_blocks b
    where b.establishment_id = p_establishment_id
      and b.kind = 'appointment'
      and b.active
      and upper(b.period) > p_now
      and v_from is not null
      and private.local_date(lower(b.period), v_tz) between v_from and v_to;
    v_result := v_result || private.affected_appointments(p_establishment_id, v_items, v_names);
    return v_result || jsonb_build_object('blocking', (v_result ->> 'appointments_count')::int > 0);

  -- Time off over a time is refused (agenda_conflict), also over a block or
  -- a time of the same person in another salon: blocking, listing only the
  -- times of this salon.
  when 'time_off' then
    begin
      v_starts := (v_change ->> 'starts_at')::timestamptz;
      v_ends := (v_change ->> 'ends_at')::timestamptz;
      v_all_day := coalesce((v_change ->> 'all_day')::boolean, false);
    exception when others then
      raise exception 'invalid_change';
    end;
    if v_all_day then
      v_starts := private.local_day_start(private.local_date(v_starts, v_tz), v_tz);
      v_ends := private.local_day_start(private.local_date(v_ends, v_tz) + 1, v_tz);
    end if;
    if v_starts is null or v_ends is null or v_ends <= v_starts or v_ends - v_starts > interval '366 days' then
      raise exception 'invalid_change';
    end if;
    if not v_staff.active then
      v_refusal := 'staff_inactive';
    elsif exists (
      select 1 from public.staff_time_off t
      where t.staff_member_id = v_staff.id and t.deleted_at is null
        and tstzrange(t.starts_at, t.ends_at) && tstzrange(v_starts, v_ends)
    ) then
      v_refusal := 'time_off_overlaps';
    end if;
    v_conflicts := private.agenda_conflicts(
      private.agenda_owner_of(v_staff.id), tstzrange(v_starts, v_ends, '[)'), null, false, null
    );
    select coalesce(array_agg(distinct b.appointment_item_id), '{}') into v_items
    from public.agenda_blocks b
    where b.establishment_id = p_establishment_id
      and b.staff_member_id = v_staff.id
      and b.kind = 'appointment'
      and b.active
      and b.period && tstzrange(v_starts, v_ends, '[)');
    return v_result
      || jsonb_build_object('refusal', v_refusal, 'blocking', jsonb_array_length(v_conflicts) > 0)
      || private.affected_appointments(p_establishment_id, v_items, v_names);
  end case;
  -- Every kind returned above.
  raise exception 'invalid_change';
end;
$$;

create function public.preview_salon_change(p_establishment_id uuid, p_change jsonb)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.preview_salon_change_at(p_establishment_id, p_change, now());
$$;

-- ---------------------------------------------------------------------------
-- Grants (policies.md, section 3)
-- ---------------------------------------------------------------------------

revoke execute on function private.week_rows(jsonb) from public, anon, authenticated, service_role;
revoke execute on function private.fits_week(timestamptz, timestamptz, text, jsonb) from public, anon, authenticated, service_role;
revoke execute on function private.trim_schedules_to_hours(uuid, jsonb) from public, anon, authenticated, service_role;
revoke execute on function private.future_items(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.affected_appointments(uuid, uuid[], boolean) from public, anon, authenticated, service_role;
revoke execute on function private.services_left_without_staff(uuid, uuid[]) from public, anon, authenticated, service_role;
revoke execute on function private.release_preview(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.appointment_flags(public.appointment_items, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.preview_salon_change_at(uuid, jsonb, timestamptz) from public, anon, authenticated, service_role;

revoke execute on function public.preview_salon_change(uuid, jsonb) from public, anon, service_role;
grant execute on function public.preview_salon_change(uuid, jsonb) to authenticated;
