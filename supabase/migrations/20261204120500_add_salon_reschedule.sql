-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M6: rescheduling by the salon in one place
-- (contracts/rpc-salao.md, "Remarcar"; research R10). FR-011 to FR-014;
-- US-083.
--
-- Under horelia.salon_action = 'reschedule', in one transaction: the old
-- blocks out, the professional of each service as asked (the services, the
-- options, the prices and the order never change, and the services move
-- together, keeping the intervals between them), the new blocks in (the
-- exclusion decides), back to "confirmed", the reminder made again (always,
-- also when only the professional changes), one history record
-- appointment.rescheduled_by_establishment with the professionals before and
-- after, late_reschedule_used untouched, and the notice period computed again
-- (answer P2A). The old time goes to the waitlist by the trigger of the
-- blocks (spec 005, FR-041).
--
-- Locks, as the booking of M5: the client (advisory), the salon FOR SHARE,
-- then the appointment FOR UPDATE (the order of the closing), then the
-- professionals FOR SHARE.

-- ---------------------------------------------------------------------------
-- Who may move an appointment, and to whom (contracts/policies.md): owner and
-- manager any appointment of the salon; a professional only one whose
-- services are all hers, and only to herself. An unknown appointment and one
-- of another salon answer not_found.
-- ---------------------------------------------------------------------------

create function private.salon_reschedule_role(p_appointment_id uuid)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role text := private.assert_staff_action(p_appointment_id, '{owner,manager,professional}');
  v_mine uuid;
begin
  if v_role = 'professional' then
    select s.id into v_mine from public.staff_members s
    join public.appointments a on a.establishment_id = s.establishment_id
    where a.id = p_appointment_id and s.profile_id = (select auth.uid()) and s.active;
    if v_mine is null or exists (
      select 1 from public.appointment_items i where i.appointment_id = p_appointment_id and i.staff_member_id <> v_mine
    ) then
      raise exception 'forbidden' using errcode = '42501';
    end if;
  end if;
  return v_role;
end;
$$;

-- The services of the appointment with the professionals of p_moves
-- ([{ "item_id", "staff_member_id" }]; without it, the ones of today): each
-- item of this appointment at most once, each professional active in the
-- salon and doing the service, and a professional moving only to herself.
create function private.moved_lines(p_appointment_id uuid, p_moves jsonb, p_role text)
returns private.booking_line[]
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_lines private.booking_line[] := private.appointment_lines(p_appointment_id);
  v_establishment uuid;
  v_move jsonb;
  v_item uuid;
  v_staff uuid;
  v_position int;
  v_seen uuid[] := '{}'::uuid[];
  v_mine uuid;
begin
  if p_moves is null or p_moves = 'null'::jsonb then
    return v_lines;
  end if;
  if jsonb_typeof(p_moves) <> 'array' or jsonb_array_length(p_moves) > (private.agenda_limits()).max_lines then
    raise exception 'invalid_request';
  end if;
  select a.establishment_id into v_establishment from public.appointments a where a.id = p_appointment_id;
  if p_role = 'professional' then
    select s.id into v_mine from public.staff_members s
    where s.establishment_id = v_establishment and s.profile_id = (select auth.uid()) and s.active;
  end if;
  for v_move in select e from jsonb_array_elements(p_moves) as x (e) loop
    if jsonb_typeof(v_move) <> 'object' then
      raise exception 'invalid_request';
    end if;
    begin
      v_item := (v_move ->> 'item_id')::uuid;
      v_staff := (v_move ->> 'staff_member_id')::uuid;
    exception when invalid_text_representation then
      raise exception 'invalid_request';
    end;
    select i.position into v_position from public.appointment_items i
    where i.id = v_item and i.appointment_id = p_appointment_id;
    if v_position is null or v_staff is null or v_item = any (v_seen) then
      raise exception 'invalid_request';
    end if;
    v_seen := v_seen || v_item;
    if p_role = 'professional' and v_staff is distinct from v_mine then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if not exists (
      select 1 from public.staff_members s
      where s.id = v_staff and s.establishment_id = v_establishment and s.active
        and private.staff_does_service(s.id, v_lines[v_position].service_id)
    ) then
      raise exception 'professional_unavailable';
    end if;
    v_lines[v_position].staff_member_id := v_staff;
    v_lines[v_position].eligible_staff_ids := array[v_staff];
  end loop;
  return v_lines;
end;
$$;

-- The appointment can be moved now: open, before its start, in an approved
-- salon (establishment_unavailable), its services on the air. The time zone.
create function private.assert_salon_reschedulable(p_row public.appointments, p_now timestamptz)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_row.status not in ('confirmed', 'attendance_confirmed') or p_now >= p_row.starts_at then
    raise exception 'invalid_appointment_status' using detail = p_row.status::text;
  end if;
  if exists (
    select 1 from public.appointment_items i
    where i.appointment_id = p_row.id and not private.is_bookable_service(i.service_id)
  ) then
    raise exception 'service_unavailable';
  end if;
  return private.assert_bookable_establishment(p_row.establishment_id);
end;
$$;

-- The professionals of each service, for the history ({position,
-- display_name}, display names only).
create function private.lines_staff_json(p_lines private.booking_line[])
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object('position', l."position", 'display_name', s.display_name) order by l."position"), '[]'::jsonb)
  from unnest(p_lines) as l
  join public.staff_members s on s.id = l.staff_member_id;
$$;

-- ---------------------------------------------------------------------------
-- The free times of the rescheduling: by the public rules, with the
-- professionals of p_moves, ignoring the appointment itself. The same shape
-- as get_reschedule_month and get_reschedule_slots of the client.
-- ---------------------------------------------------------------------------

create function private.salon_reschedule_month_at(p_appointment_id uuid, p_year int, p_month int, p_moves jsonb, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role text := private.salon_reschedule_role(p_appointment_id);
  v_row public.appointments;
  v_lines private.booking_line[];
begin
  select * into v_row from public.appointments a where a.id = p_appointment_id;
  perform private.assert_salon_reschedulable(v_row, p_now);
  v_lines := private.moved_lines(p_appointment_id, p_moves, v_role);
  return private.availability_month(v_row.establishment_id, v_lines, p_year, p_month, p_now, v_row.id);
end;
$$;

create function private.salon_reschedule_slots_at(p_appointment_id uuid, p_date date, p_moves jsonb, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role text := private.salon_reschedule_role(p_appointment_id);
  v_row public.appointments;
  v_tz text;
  v_lines private.booking_line[];
begin
  if p_date is null then
    raise exception 'invalid_period';
  end if;
  select * into v_row from public.appointments a where a.id = p_appointment_id;
  v_tz := private.assert_salon_reschedulable(v_row, p_now);
  v_lines := private.moved_lines(p_appointment_id, p_moves, v_role);
  return jsonb_build_object(
    'date', p_date,
    'timezone', v_tz,
    'slots', coalesce((
      select jsonb_agg(s.starts_at order by s.starts_at)
      from private.compute_slots(v_row.establishment_id, v_lines, p_date, p_date, p_now, v_row.id) as s
    ), '[]'::jsonb)
  );
end;
$$;

create function public.get_salon_reschedule_month(p_appointment_id uuid, p_year int, p_month int, p_moves jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.salon_reschedule_month_at(p_appointment_id, p_year, p_month, p_moves, now());
$$;

create function public.get_salon_reschedule_slots(p_appointment_id uuid, p_date date, p_moves jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.salon_reschedule_slots_at(p_appointment_id, p_date, p_moves, now());
$$;

-- ---------------------------------------------------------------------------
-- The rescheduling: p_starts_at (a free time) or p_local_date + p_local_time
-- (the rules of the fit-in, research R6), never both.
-- ---------------------------------------------------------------------------

create function private.salon_reschedule_at(
  p_appointment_id uuid,
  p_moves jsonb,
  p_starts_at timestamptz,
  p_local_date date,
  p_local_time time,
  p_confirm_outside_hours boolean,
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role text := private.salon_reschedule_role(p_appointment_id);
  v_fit_in boolean := p_local_date is not null or p_local_time is not null;
  v_row public.appointments;
  v_tz text;
  v_rule int;
  v_before private.booking_line[];
  v_lines private.booking_line[];
  v_start timestamptz;
  v_delta interval;
  v_overlap jsonb;
  v_outside jsonb;
begin
  if (p_starts_at is null) = (not v_fit_in) then
    raise exception 'invalid_request';
  end if;

  -- The client (advisory), the salon, then the appointment (see the head).
  perform private.lock_client_record((select a.client_id from public.appointments a where a.id = p_appointment_id));
  perform private.lock_salon_share((select a.establishment_id from public.appointments a where a.id = p_appointment_id));
  select * into v_row from public.appointments a where a.id = p_appointment_id for update;
  v_tz := private.assert_salon_reschedulable(v_row, p_now);
  v_before := private.appointment_lines(v_row.id);
  v_lines := private.moved_lines(v_row.id, p_moves, v_role);

  if v_fit_in then
    v_start := private.salon_local_start(v_row.establishment_id, p_local_date, p_local_time);
    if v_start < p_now - interval '1 minute' then
      raise exception 'start_in_past';
    end if;
    if v_start > p_now + interval '366 days' then
      raise exception 'invalid_period';
    end if;
  else
    v_start := p_starts_at;
  end if;

  -- The same destination again (the same start and the same professionals)
  -- changes nothing.
  if v_start = v_row.starts_at and not exists (
    select 1 from unnest(v_lines) as l join unnest(v_before) as b on b."position" = l."position"
    where l.staff_member_id is distinct from b.staff_member_id
  ) then
    return private.salon_appointment_at(v_row.id, p_now);
  end if;

  if v_fit_in then
    v_outside := private.outside_hours(v_row.establishment_id, v_lines, v_start);
    if jsonb_array_length(v_outside) > 0 and not coalesce(p_confirm_outside_hours, false) then
      raise exception 'outside_hours' using detail = v_outside::text;
    end if;
  elsif not exists (
    select 1 from private.compute_slots(v_row.establishment_id, v_lines, private.local_date(v_start, v_tz),
      private.local_date(v_start, v_tz), p_now, v_row.id) as s
    where s.starts_at = v_start
  ) then
    raise exception 'slot_unavailable';
  end if;

  v_delta := v_start - v_row.starts_at;
  v_overlap := private.client_overlap_in_salon(v_row.client_id, v_start, v_row.ends_at + v_delta, v_row.id);
  if v_overlap is not null then
    raise exception 'client_overlap' using detail = v_overlap::text;
  end if;

  -- The professionals FOR SHARE, in the order of their ids, then active
  -- again under the lock.
  perform 1 from public.staff_members s
  where s.id in (select l.staff_member_id from unnest(v_lines) as l)
  order by s.id
  for share;
  if exists (
    select 1 from unnest(v_lines) as l
    where not exists (select 1 from public.staff_members s where s.id = l.staff_member_id and s.active)
  ) then
    raise exception 'professional_unavailable';
  end if;

  select r.free_cancel_hours into v_rule from public.establishment_booking_rules r where r.establishment_id = v_row.establishment_id;

  perform set_config('horelia.salon_action', 'reschedule', true);
  perform private.set_audit_context(v_role);
  -- Up to five tries: a deadlock in the exclusion (two sessions writing the
  -- same moment at once) gives way and tries again, now waiting for the
  -- other.
  for v_try in 1..5 loop
  begin
    perform private.release_appointment_blocks(v_row.id, p_now);
    update public.appointment_items i
    set starts_at = i.starts_at + v_delta,
      ends_at = i.ends_at + v_delta,
      staff_member_id = l.staff_member_id,
      assigned_by_system = case when l.staff_member_id = i.staff_member_id then i.assigned_by_system else false end
    from unnest(v_lines) as l
    where i.appointment_id = v_row.id and i.position = l."position";
    update public.appointments
    set starts_at = v_start,
      ends_at = ends_at + v_delta,
      status = 'confirmed',
      attendance_confirmed_at = null,
      fit_in = v_fit_in,
      cancel_notice_hours = private.salon_cancel_notice_hours(v_rule, v_start, p_now)
    where id = v_row.id;
    perform private.write_appointment_blocks(v_row.id);
    exit;
  exception
    when deadlock_detected then
      if v_try = 5 then
        perform set_config('horelia.salon_action', '', true);
        raise exception 'slot_unavailable';
      end if;
    when exclusion_violation then
      perform set_config('horelia.salon_action', '', true);
      if v_fit_in then
        raise exception 'agenda_conflict' using detail = private.lines_conflicts(
          v_row.establishment_id,
          array(select l.staff_member_id from unnest(v_lines) as l order by l."position"),
          array(select tstzrange(v_start + make_interval(mins => l.offset_minutes),
                                 v_start + make_interval(mins => l.offset_minutes + l.duration_minutes + l.buffer_after_minutes), '[)')
                from unnest(v_lines) as l order by l."position"),
          v_row.id)::text;
      end if;
      raise exception 'slot_unavailable';
  end;
  end loop;

  -- One record (SC-007): the start and the professionals before and after.
  perform private.write_audit(
    v_row.establishment_id, 'appointment.rescheduled_by_establishment', 'appointments', v_row.id,
    jsonb_build_object('status', v_row.status, 'starts_at', v_row.starts_at, 'ends_at', v_row.ends_at,
      'staff', private.lines_staff_json(v_before)),
    jsonb_build_object('status', 'confirmed', 'starts_at', v_start, 'ends_at', v_row.ends_at + v_delta,
      'staff', private.lines_staff_json(v_lines), 'fit_in', v_fit_in)
  );
  -- The reminder with the new time and the new name (also when only the
  -- professional changed).
  perform private.schedule_reminder(v_row.id, p_now);
  perform set_config('horelia.salon_action', '', true);
  perform private.clear_audit_context();
  return private.salon_appointment_at(v_row.id, p_now);
end;
$$;

create function public.reschedule_appointment_by_establishment(
  p_appointment_id uuid,
  p_moves jsonb,
  p_starts_at timestamptz default null,
  p_local_date date default null,
  p_local_time time default null,
  p_confirm_outside_hours boolean default false
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.salon_reschedule_at(p_appointment_id, p_moves, p_starts_at, p_local_date, p_local_time, p_confirm_outside_hours, now());
$$;

-- The detail of a time (spec 005, M7; M3 of this spec): can_reschedule
-- (open, before the start, the salon approved, and the role allows: owner
-- and manager any time, a professional only when every service is hers), and
-- the history of a rescheduling by the salon with the professionals before
-- and after (from_staff and to_staff: one {position, display_name} per
-- service, in the order of the services).

create or replace function private.salon_appointment_at(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role text := private.assert_staff_action(p_appointment_id, '{owner,manager,professional}');
  v_row public.appointments;
  v_mine uuid;
  v_open boolean;
begin
  select * into v_row from public.appointments a where a.id = p_appointment_id;
  select s.id into v_mine from public.staff_members s
  where s.establishment_id = v_row.establishment_id and s.profile_id = (select auth.uid()) and s.active;
  v_open := v_row.status in ('confirmed', 'attendance_confirmed');

  return jsonb_build_object(
    'appointment', jsonb_build_object(
      'id', v_row.id,
      'establishment_id', v_row.establishment_id,
      'timezone', (select e.timezone from public.establishments e where e.id = v_row.establishment_id),
      'starts_at', v_row.starts_at,
      'ends_at', v_row.ends_at,
      'status', v_row.status,
      'attendance', private.attendance_label(v_row, p_now),
      'note', v_row.note,
      -- The reason the client gave when she cancelled (CLI-42).
      'client_reason', v_row.cancellation_reason,
      'flags', coalesce((
        select jsonb_agg(distinct f)
        from public.appointment_items i, jsonb_array_elements_text(private.appointment_flags(i, p_now)) as f
        where i.appointment_id = v_row.id
      ), '[]'::jsonb),
      'client', (
        select jsonb_build_object('name', k ->> 'name', 'whatsapp_e164', k ->> 'whatsapp_e164',
          'has_app', (k ->> 'has_app')::boolean)
        from private.client_contact(v_row.client_id) as k
      ),
      'client_id', v_row.client_id,
      'source', v_row.source,
      'fit_in', v_row.fit_in,
      'booked_by_name', (select p.full_name from public.profiles p where p.id = v_row.booked_by),
      'staff_note', v_row.staff_note
    ),
    -- The professional sees only her services.
    'items', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id, 'service_name', i.service_name, 'variant_name', i.variant_name,
        'addon_names', to_jsonb(i.addon_names), 'staff_member_id', i.staff_member_id,
        'staff_display_name', s.display_name, 'starts_at', i.starts_at, 'ends_at', i.ends_at,
        'buffer_minutes', i.buffer_after_minutes
      ) order by i.position)
      from public.appointment_items i
      join public.staff_members s on s.id = i.staff_member_id
      where i.appointment_id = v_row.id and (v_role <> 'professional' or i.staff_member_id = v_mine)
    ), '[]'::jsonb),
    'history', coalesce((
      select jsonb_agg(jsonb_build_object(
        'at', l.created_at,
        'actor_role', l.actor_capacity,
        'actor_name', case when l.actor_capacity in ('owner', 'manager', 'professional') then p.full_name end,
        -- The names the app maps (contracts/rpc-salao.md, notes).
        'action', case
          when l.action = 'appointment.created' and coalesce((l.new_data ->> 'fit_in')::boolean, false) then 'appointment.fit_in'
          when l.action = 'appointment.created' and l.new_data ->> 'source' = 'establishment' then 'appointment.booked_by_establishment'
          when l.action = 'appointment.created' then 'appointment.booked'
          when l.action = 'appointment.status_changed'
            and l.old_data ->> 'status' in ('completed', 'no_show')
            and l.new_data ->> 'status' in ('completed', 'no_show') then 'appointment.corrected'
          when l.action = 'appointment.status_changed' then 'appointment.' || (l.new_data ->> 'status')
          else l.action
        end,
        'from_status', l.old_data ->> 'status',
        'to_status', l.new_data ->> 'status',
        'late', coalesce((l.new_data ->> 'late')::boolean, (l.new_data ->> 'cancelled_late')::boolean, false),
        'reason', l.reason
      ) || case when l.action = 'appointment.rescheduled_by_establishment' then jsonb_build_object(
          'from_staff', l.old_data -> 'staff', 'to_staff', l.new_data -> 'staff') else '{}'::jsonb end
      order by l.created_at, l.action)
      from public.audit_log l
      left join public.profiles p on p.id = l.actor_id
      where l.table_name = 'appointments' and l.record_id = v_row.id
    ), '[]'::jsonb),
    -- Regra 17: the screen shows only what the server allows now.
    'actions', jsonb_build_object(
      'can_cancel', v_open and p_now < v_row.starts_at,
      'can_complete', v_open and p_now >= v_row.starts_at,
      'can_mark_no_show', v_open and p_now >= v_row.starts_at + make_interval(mins => v_row.late_tolerance_minutes),
      'can_correct', v_role in ('owner', 'manager') and v_row.status in ('completed', 'no_show')
        and p_now <= v_row.starts_at + interval '7 days',
      'can_reschedule', v_open and p_now < v_row.starts_at
        and exists (select 1 from public.establishments e where e.id = v_row.establishment_id and e.status = 'approved')
        and (v_role in ('owner', 'manager') or (v_mine is not null and not exists (
          select 1 from public.appointment_items i where i.appointment_id = v_row.id and i.staff_member_id <> v_mine))),
      'can_open_record', exists (
        select 1 from public.clients c
        left join public.profiles p on p.id = c.profile_id
        where c.id = v_row.client_id
          and c.erased_at is null and c.merged_into_client_id is null and p.deleted_at is null
          and (v_role in ('owner', 'manager') or c.id in (select private.my_client_ids_as_staff()))
      )
    )
  );
end;
$$;

-- History (spec 005; M5 of this spec): the rescheduling by the salon is
-- recorded once by its function, never by this trigger.

create or replace function private.audit_appointments()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'appointment.created', 'appointments', new.id, null,
      private.appointment_audit_values(new) || jsonb_build_object('total_cents', new.total_cents)
        || case when new.source = 'establishment' then jsonb_strip_nulls(jsonb_build_object(
             'source', new.source, 'fit_in', new.fit_in,
             'staff_note_changed', case when new.staff_note is not null then true end))
           else '{}'::jsonb end
    );
    return null;
  end if;

  -- The rescheduling by the salon writes its own single record
  -- (appointment.rescheduled_by_establishment, SC-007).
  if coalesce(current_setting('horelia.salon_action', true), '') = 'reschedule' then
    return null;
  end if;

  if new.starts_at <> old.starts_at or new.ends_at <> old.ends_at then
    perform private.write_audit(
      new.establishment_id, 'appointment.rescheduled', 'appointments', new.id,
      private.appointment_audit_values(old),
      private.appointment_audit_values(new) || jsonb_build_object('late', new.rescheduled_late_at is distinct from old.rescheduled_late_at)
    );
  elsif new.status <> old.status then
    perform private.write_audit(
      new.establishment_id, 'appointment.status_changed', 'appointments', new.id,
      jsonb_build_object('status', old.status),
      jsonb_strip_nulls(jsonb_build_object(
        'status', new.status,
        'cancellation_reason', new.cancellation_reason,
        'cancelled_late', case when new.cancelled_late then true end,
        'closed_automatically', case when new.closed_automatically then true end
      ))
    );
  elsif new.reminder_lead <> old.reminder_lead then
    perform private.write_audit(
      new.establishment_id, 'appointment.reminder_changed', 'appointments', new.id,
      jsonb_build_object('reminder_lead', old.reminder_lead),
      jsonb_build_object('reminder_lead', new.reminder_lead)
    );
  elsif new.staff_note is distinct from old.staff_note then
    perform private.write_audit(
      new.establishment_id, 'appointment.staff_note_changed', 'appointments', new.id, null,
      jsonb_build_object('staff_note_changed', true)
    );
  end if;
  return null;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.salon_reschedule_role(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.moved_lines(uuid, jsonb, text) from public, anon, authenticated, service_role;
revoke execute on function private.assert_salon_reschedulable(public.appointments, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.lines_staff_json(private.booking_line[]) from public, anon, authenticated, service_role;
revoke execute on function private.salon_reschedule_month_at(uuid, int, int, jsonb, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.salon_reschedule_slots_at(uuid, date, jsonb, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.salon_reschedule_at(uuid, jsonb, timestamptz, date, time, boolean, timestamptz)
  from public, anon, authenticated, service_role;

revoke execute on function public.get_salon_reschedule_month(uuid, int, int, jsonb) from public, anon, service_role;
revoke execute on function public.get_salon_reschedule_slots(uuid, date, jsonb) from public, anon, service_role;
revoke execute on function public.reschedule_appointment_by_establishment(uuid, jsonb, timestamptz, date, time, boolean)
  from public, anon, service_role;
grant execute on function public.get_salon_reschedule_month(uuid, int, int, jsonb) to authenticated;
grant execute on function public.get_salon_reschedule_slots(uuid, date, jsonb) to authenticated;
grant execute on function public.reschedule_appointment_by_establishment(uuid, jsonb, timestamptz, date, time, boolean) to authenticated;
