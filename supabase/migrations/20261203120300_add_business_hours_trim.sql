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
    for v_row in
      select s.id, s.display_name,
        private.week_ranges_json(p_establishment_id, s.id) as before,
        coalesce((
          select jsonb_agg(jsonb_build_object(
            'weekday', t.weekday, 'starts_at', private.hhmm(t.starts_at), 'ends_at', private.hhmm(t.ends_at)
          ) order by t.weekday, t.starts_at)
          from private.trim_schedules_to_hours(p_establishment_id, p_week) as t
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

revoke execute on function public.update_business_hours(uuid, jsonb, boolean) from public, anon, service_role;
grant execute on function public.update_business_hours(uuid, jsonb, boolean) to authenticated;
