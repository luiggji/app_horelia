-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M4:
-- new hours of the salon that may cut the schedules to fit them, in the
-- same transaction (choice 3B, research R5). US-092; FR-025 to FR-027,
-- FR-048.
--
-- set_business_hours (spec 004) does not change: the import and the old
-- callers keep its refusal. The cut uses private.trim_schedules_to_hours
-- (M3), the same piece the preview shows, so the preview and the write cut
-- the same way (SC-005).

-- Without p_trim_schedules, the same as set_business_hours (refused with
-- work_schedule_outside_business_hours and the list). With it, the hours are
-- written and each schedule that leaves them is cut to the intersection,
-- one history entry per professional (work_schedule.trimmed, the ranges
-- before and after, no client data). Times already booked outside stay and
-- get the mark outside_schedule (spec 005, Q5). Answers the professionals
-- whose schedule was cut.
create function public.update_business_hours(
  p_establishment_id uuid,
  p_week jsonb,
  p_trim_schedules boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_changed jsonb := '[]'::jsonb;
  v_row record;
begin
  perform private.require_salon_owner(p_establishment_id);

  if coalesce(p_trim_schedules, false) then
    -- The rules of the week first (invalid_weekday, invalid_time_range,
    -- hours_overlap), before anything is cut.
    perform 1 from private.week_rows(p_week);
    -- The schedules before and after the cut, calculated before any write.
    -- The cut once for the whole salon, then read per professional.
    for v_row in
      with cut as materialized (
        select * from private.trim_schedules_to_hours(p_establishment_id, p_week)
      )
      select s.id, s.display_name,
        private.week_ranges_json(p_establishment_id, s.id) as before,
        coalesce((
          select jsonb_agg(jsonb_build_object(
            'weekday', t.weekday, 'starts_at', private.hhmm(t.starts_at), 'ends_at', private.hhmm(t.ends_at)
          ) order by t.weekday, t.starts_at)
          from cut as t
          where t.staff_member_id = s.id
        ), '[]'::jsonb) as after
      from public.staff_members s
      where s.establishment_id = p_establishment_id
      order by s.position, s.id
    loop
      if v_row.after <> v_row.before then
        v_changed := v_changed || jsonb_build_object(
          'staff_member_id', v_row.id, 'display_name', v_row.display_name,
          'before', v_row.before, 'after', v_row.after
        );
      end if;
    end loop;
  end if;

  perform private.set_audit_context('owner');
  perform private.apply_week_hours(p_establishment_id, null, p_week);
  for v_row in select x from jsonb_array_elements(v_changed) as x loop
    delete from public.work_schedules where staff_member_id = (v_row.x ->> 'staff_member_id')::uuid;
    insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
    select p_establishment_id, (v_row.x ->> 'staff_member_id')::uuid,
      (r ->> 'weekday')::smallint, (r ->> 'starts_at')::time, (r ->> 'ends_at')::time
    from jsonb_array_elements(v_row.x -> 'after') as r;
    perform private.write_audit(
      p_establishment_id, 'work_schedule.trimmed', 'staff_members', (v_row.x ->> 'staff_member_id')::uuid,
      jsonb_build_object('ranges', v_row.x -> 'before'),
      jsonb_build_object('ranges', v_row.x -> 'after')
    );
  end loop;
  perform private.check_schedules_now();
  perform private.clear_audit_context();

  return jsonb_build_object('schedules_trimmed', coalesce((
    select jsonb_agg(jsonb_build_object('staff_member_id', x -> 'staff_member_id', 'display_name', x -> 'display_name'))
    from jsonb_array_elements(v_changed) as x
  ), '[]'::jsonb));
end;
$$;

-- The rules of a week of spec 004 (private.apply_week_hours), as they were,
-- with the cap of 28 ranges first (security review of the spec 009
-- database, M2). set_business_hours, set_work_schedule, the import and
-- update_business_hours all go through it.
create or replace function private.apply_week_hours(p_establishment_id uuid, p_staff_member_id uuid, p_week jsonb)
returns void
language plpgsql
security definer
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
  -- Spec 009 (security review, M2): at most 4 ranges a day; the overlap
  -- check below is quadratic.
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

  if p_staff_member_id is null then
    delete from public.business_hours where establishment_id = p_establishment_id;
    insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
    select p_establishment_id, (r ->> 'weekday')::smallint, (r ->> 'starts_at')::time, (r ->> 'ends_at')::time
    from jsonb_array_elements(v_ranges) as r;
  else
    delete from public.work_schedules where staff_member_id = p_staff_member_id;
    insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
    select p_establishment_id, p_staff_member_id, (r ->> 'weekday')::smallint, (r ->> 'starts_at')::time, (r ->> 'ends_at')::time
    from jsonb_array_elements(v_ranges) as r;
  end if;
exception
  -- Second barrier: never the raw 23P01, which the app reads as a taken slot.
  when exclusion_violation then
    raise exception 'hours_overlap';
end;
$$;

revoke execute on function private.apply_week_hours(uuid, uuid, jsonb) from public, anon, authenticated, service_role;
revoke execute on function public.update_business_hours(uuid, jsonb, boolean) from public, anon, service_role;
grant execute on function public.update_business_hours(uuid, jsonb, boolean) to authenticated;
