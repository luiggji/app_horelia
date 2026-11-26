-- Spec 005 (agenda and booking), migration M7: the agenda of the salon on
-- the web (contracts/rpc-salao.md, Q1): the salons of the person, the day
-- and the week by professional, the detail of a time with its history and
-- the actions the server allows, block and release, cancel with a reason,
-- completed and no show, the rules (P3) and the attendance metrics
-- (SC-011). FR-023 to FR-028, FR-054, FR-056, FR-057, FR-063; research R8,
-- R10, R11; P3, P4, P10.

-- ---------------------------------------------------------------------------
-- Who acts in the salon
-- ---------------------------------------------------------------------------

-- The one place that checks a person of the salon: the role in the salon of
-- the record, never "in some salon" (spec 001), and her professional record
-- there. P4: the second factor for owner and manager enters here, later.
create function private.require_salon_member(
  p_establishment_id uuid,
  p_roles public.membership_role[],
  out role public.membership_role,
  out staff_member_id uuid
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  select m.role into role
  from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = v_uid
    and m.status = 'active' and m.role = any (p_roles);
  if role is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select s.id into staff_member_id
  from public.staff_members s
  where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.active;
end;
$$;

-- Owner, manager, or "the professional of the time": the one who serves at
-- least one of its services (P10). Answers the capacity of the caller.
create function private.assert_staff_action(p_appointment_id uuid, p_roles public.membership_role[])
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_establishment uuid;
  v_ctx record;
begin
  perform private.require_signed_in();
  select a.establishment_id into v_establishment from public.appointments a where a.id = p_appointment_id;
  -- An unknown id and an id of a salon she is not part of answer the same,
  -- so the ids of other salons cannot be probed.
  if v_establishment is null or not exists (
    select 1 from public.memberships m
    where m.establishment_id = v_establishment and m.profile_id = (select auth.uid()) and m.status = 'active'
  ) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_ctx := private.require_salon_member(v_establishment, p_roles);
  if v_ctx.role = 'professional' and not exists (
    select 1 from public.appointment_items i
    where i.appointment_id = p_appointment_id and i.staff_member_id = v_ctx.staff_member_id
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return v_ctx.role::text;
end;
$$;

-- ---------------------------------------------------------------------------
-- NEG-01, NEG-02: the salons of the person and her pending invitations (P7)
-- ---------------------------------------------------------------------------

create function public.list_my_establishments()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_email text := private.current_user_confirmed_email();
begin
  return jsonb_build_object(
    'establishments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', e.id,
        'name', e.name,
        'status', e.status,
        'accent_color', e.accent_color,
        'logo_path', e.logo_path,
        'city', e.city,
        'role', m.role,
        'read_only', e.status = 'closed',
        'staff_member_id', (
          select s.id from public.staff_members s
          where s.establishment_id = e.id and s.profile_id = v_uid and s.active
        )
      ) order by e.status = 'closed', e.name)
      from public.memberships m
      join public.establishments e on e.id = m.establishment_id
      where m.profile_id = v_uid and m.status = 'active'
    ), '[]'::jsonb),
    'invitations', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id,
        'establishment_name', e.name,
        'role', i.role,
        'expires_at', i.expires_at
      ) order by i.created_at)
      from public.invitations i
      join public.establishments e on e.id = i.establishment_id
      where v_email is not null and i.email = v_email
        and public.effective_status(i) = 'pending'
        and e.status <> 'closed'
    ), '[]'::jsonb)
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- NEG-03: the agenda
-- ---------------------------------------------------------------------------

-- The marks of a service of an appointment, calculated now (Q5, FR-057):
-- the time booked stands, and the salon decides.
create function private.appointment_flags(p_item public.appointment_items, p_now timestamptz)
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
    (case when p.deleted_at is not null then 'account_deleted' end)
  ) as x (f)
  where a.id = p_item.appointment_id and x.f is not null;
$$;

-- What the salon sees of the attendance (Q3).
create function private.attendance_label(p_appointment public.appointments, p_now timestamptz)
returns text
language sql
stable
set search_path = ''
as $$
  select case
    when p_appointment.attendance_confirmed_at is not null or p_appointment.status = 'attendance_confirmed' then 'confirmed'
    when p_appointment.status = 'confirmed' and p_now >= p_appointment.starts_at - interval '24 hours' then 'no_answer'
    else 'not_requested'
  end;
$$;

create function private.salon_agenda_at(
  p_establishment_id uuid,
  p_from date,
  p_days int,
  p_staff_member_id uuid,
  p_now timestamptz
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.require_salon_member(p_establishment_id, '{owner,manager,professional}');
  v_establishment public.establishments;
  v_scope uuid[];
  v_range tstzrange;
begin
  select * into v_establishment from public.establishments e where e.id = p_establishment_id;
  if p_from is null or coalesce(p_days, 1) not in (1, 7) then
    raise exception 'invalid_period';
  end if;

  -- The professional sees only hers (PER-07); owner and manager the whole
  -- team or the one they chose.
  if v_ctx.role = 'professional' then
    if p_staff_member_id is not null and p_staff_member_id is distinct from v_ctx.staff_member_id then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    v_scope := case when v_ctx.staff_member_id is null then '{}'::uuid[] else array[v_ctx.staff_member_id] end;
  elsif p_staff_member_id is not null then
    if not exists (select 1 from public.staff_members s where s.id = p_staff_member_id and s.establishment_id = p_establishment_id) then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    v_scope := array[p_staff_member_id];
  else
    select coalesce(array_agg(s.id order by s.position, s.id), '{}') into v_scope
    from public.staff_members s where s.establishment_id = p_establishment_id;
  end if;

  v_range := tstzrange(
    private.local_day_start(p_from, v_establishment.timezone),
    private.local_day_start(p_from + coalesce(p_days, 1), v_establishment.timezone), '[)'
  );

  return jsonb_build_object(
    'establishment', jsonb_build_object(
      'id', v_establishment.id, 'name', v_establishment.name,
      'timezone', v_establishment.timezone, 'status', v_establishment.status,
      'accent_color', v_establishment.accent_color, 'logo_path', v_establishment.logo_path,
      'city', v_establishment.city
    ),
    'viewer', jsonb_build_object('role', v_ctx.role, 'staff_member_id', v_ctx.staff_member_id),
    'staff', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', s.id, 'display_name', s.display_name, 'active', s.active, 'sort_order', s.position,
        'photo_path', private.staff_photo_path(s.id)
      ) order by s.position, s.id)
      from public.staff_members s where s.id = any (v_scope)
    ), '[]'::jsonb),
    'days', (
      select jsonb_agg(jsonb_build_object(
        'date', d.day,
        'open', not private.is_closed_day(p_establishment_id, d.day) and exists (
          select 1 from public.business_hours h
          where h.establishment_id = p_establishment_id and h.weekday = extract(isodow from d.day)
        ),
        'work', coalesce((
          select jsonb_agg(jsonb_build_object(
            'staff_member_id', w.staff_member_id,
            'starts_at', private.local_bound(d.day, w.starts_at, v_establishment.timezone),
            'ends_at', private.local_bound(d.day, w.ends_at, v_establishment.timezone)
          ) order by w.staff_member_id, w.starts_at)
          from public.work_schedules w
          where w.staff_member_id = any (v_scope) and w.weekday = extract(isodow from d.day)
            and not private.is_closed_day(p_establishment_id, d.day)
        ), '[]'::jsonb)
      ) order by d.day)
      from (select (p_from + n)::date as day from generate_series(0, coalesce(p_days, 1) - 1) as n) as d
    ),
    'entries', coalesce((
      select jsonb_agg(x.entry order by x.starts_at, x.staff_member_id)
      from (
        -- The services of the appointments (cancelled ones too, with their mark).
        select i.starts_at, i.staff_member_id, jsonb_build_object(
          'type', 'appointment',
          'appointment_id', a.id,
          'item_id', i.id,
          'staff_member_id', i.staff_member_id,
          'starts_at', i.starts_at,
          'ends_at', i.ends_at,
          'service_name', i.service_name,
          'variant_name', i.variant_name,
          'addon_names', to_jsonb(i.addon_names),
          'client', jsonb_build_object('name', p.full_name, 'whatsapp_e164', p.phone_e164),
          'status', a.status,
          'attendance', private.attendance_label(a, p_now),
          'note', a.note,
          'flags', private.appointment_flags(i, p_now)
        ) as entry
        from public.appointment_items i
        join public.appointments a on a.id = i.appointment_id
        join public.profiles p on p.id = a.client_profile_id
        where i.establishment_id = p_establishment_id
          and i.staff_member_id = any (v_scope)
          and tstzrange(i.starts_at, i.ends_at, '[)') && v_range
        union all
        select lower(b.period), b.staff_member_id, case b.kind
          when 'buffer' then jsonb_build_object(
            'type', 'buffer', 'appointment_id', b.appointment_id, 'staff_member_id', b.staff_member_id,
            'starts_at', lower(b.period), 'ends_at', upper(b.period))
          when 'block' then jsonb_build_object(
            'type', 'block', 'block_id', b.id, 'staff_member_id', b.staff_member_id,
            'starts_at', lower(b.period), 'ends_at', upper(b.period), 'note', b.note)
          else jsonb_build_object(
            'type', 'time_off', 'staff_member_id', b.staff_member_id,
            'starts_at', lower(b.period), 'ends_at', upper(b.period), 'kind', o.kind,
            'label', case o.kind when 'day_off' then 'Folga' when 'vacation' then 'Férias'
              when 'block' then 'Bloqueio' else 'Ausência' end)
        end
        from public.agenda_blocks b
        left join public.staff_time_off o on o.id = b.time_off_id
        where b.establishment_id = p_establishment_id
          and b.staff_member_id = any (v_scope)
          and b.active
          and b.kind in ('buffer', 'block', 'time_off')
          and b.period && v_range
        union all
        -- The same professional busy in another salon: when, nothing else
        -- (FR-028).
        select lower(o.period), s.id, jsonb_build_object(
          'type', 'busy_elsewhere', 'staff_member_id', s.id,
          'starts_at', lower(o.period), 'ends_at', upper(o.period))
        from public.staff_members s
        join public.agenda_blocks o on o.agenda_owner_id = s.profile_id
        where s.id = any (v_scope)
          and s.profile_id is not null
          and o.establishment_id <> p_establishment_id
          and o.active
          and o.period && v_range
      ) as x
    ), '[]'::jsonb),
    -- What was left open, any day (Q4).
    'unclosed', coalesce((
      -- The name and the services, so the card makes sense when the time is
      -- outside the period shown (the professional sees only her services).
      select jsonb_agg(jsonb_build_object(
        'appointment_id', a.id,
        'starts_at', a.starts_at,
        'staff_member_ids', (
          select jsonb_agg(distinct i.staff_member_id) from public.appointment_items i where i.appointment_id = a.id
        ),
        'client_name', (select p.full_name from public.profiles p where p.id = a.client_profile_id),
        'service_name', (
          select string_agg(i.service_name, ' e ' order by i.position) from public.appointment_items i
          where i.appointment_id = a.id and i.staff_member_id = any (v_scope)
        )
      ) order by a.starts_at)
      from public.appointments a
      where a.establishment_id = p_establishment_id
        and a.status in ('confirmed', 'attendance_confirmed')
        and a.ends_at <= p_now
        and exists (
          select 1 from public.appointment_items i where i.appointment_id = a.id and i.staff_member_id = any (v_scope)
        )
    ), '[]'::jsonb)
  );
end;
$$;

create function public.get_salon_agenda(
  p_establishment_id uuid,
  p_from date,
  p_days int default 1,
  p_staff_member_id uuid default null
)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.salon_agenda_at(p_establishment_id, p_from, p_days, p_staff_member_id, now());
$$;

-- ---------------------------------------------------------------------------
-- NEG-04: the detail of a time, with its history and the allowed actions
-- ---------------------------------------------------------------------------

create function private.salon_appointment_at(p_appointment_id uuid, p_now timestamptz)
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
        select jsonb_build_object('name', p.full_name, 'whatsapp_e164', p.phone_e164)
        from public.profiles p where p.id = v_row.client_profile_id
      )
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
      ) order by l.created_at, l.action)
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
        and p_now <= v_row.starts_at + interval '7 days'
    )
  );
end;
$$;

create function public.get_salon_appointment(p_appointment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.salon_appointment_at(p_appointment_id, now());
$$;

-- ---------------------------------------------------------------------------
-- Block and release (FR-024, P2)
-- ---------------------------------------------------------------------------

create function public.block_agenda_time(
  p_establishment_id uuid,
  p_staff_member_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_note text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.require_salon_member(p_establishment_id, '{owner,manager,professional}');
  v_id uuid;
begin
  if not exists (select 1 from public.staff_members s where s.id = p_staff_member_id and s.establishment_id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_ctx.role = 'professional' and p_staff_member_id is distinct from v_ctx.staff_member_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_starts_at is null or p_ends_at is null or p_ends_at <= p_starts_at then
    raise exception 'invalid_period';
  end if;
  perform private.set_audit_context(v_ctx.role::text);
  insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, note, created_by)
  values (p_establishment_id, p_staff_member_id, tstzrange(p_starts_at, p_ends_at, '[)'), 'block',
    nullif(btrim(p_note), ''), (select auth.uid()))
  returning id into v_id;
  perform private.clear_audit_context();
  return v_id;
exception
  when exclusion_violation then
    raise exception 'agenda_conflict' using detail = private.agenda_conflicts(
      private.agenda_owner_of(p_staff_member_id), tstzrange(p_starts_at, p_ends_at, '[)'), null, true, p_establishment_id)::text;
end;
$$;

create function public.release_agenda_block(p_block_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_block public.agenda_blocks;
  v_ctx record;
begin
  select * into v_block from public.agenda_blocks b where b.id = p_block_id and b.kind = 'block';
  if v_block.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_ctx := private.require_salon_member(v_block.establishment_id, '{owner,manager,professional}');
  if v_ctx.role = 'professional' and v_block.staff_member_id is distinct from v_ctx.staff_member_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not v_block.active then
    return;
  end if;
  perform private.set_audit_context(v_ctx.role::text);
  update public.agenda_blocks
  set active = false, released_at = now(), released_by = (select auth.uid())
  where id = p_block_id;
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- Cancel by the salon (FR-025): before the start, with a reason kept only in
-- the history (research R8)
-- ---------------------------------------------------------------------------

create function private.cancel_by_establishment_at(p_appointment_id uuid, p_reason text, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role text := private.assert_staff_action(p_appointment_id, '{owner,manager,professional}');
  v_reason text := nullif(btrim(p_reason), '');
  v_row public.appointments;
begin
  select * into v_row from public.appointments a where a.id = p_appointment_id for update;
  if v_row.status = 'cancelled_by_establishment' then
    return private.salon_appointment_at(v_row.id, p_now);
  end if;
  if v_reason is null then
    raise exception 'reason_required';
  end if;
  if char_length(v_reason) > (private.agenda_limits()).note_max_length then
    raise exception 'reason_too_long';
  end if;
  if v_row.status not in ('confirmed', 'attendance_confirmed') or p_now >= v_row.starts_at then
    raise exception 'invalid_appointment_status';
  end if;
  perform private.set_audit_context(v_role, v_reason);
  perform private.release_appointment_blocks(v_row.id, p_now);
  update public.appointments
  set status = 'cancelled_by_establishment', cancelled_at = p_now, cancelled_by = (select auth.uid())
  where id = v_row.id;
  perform private.clear_audit_context();
  return private.salon_appointment_at(v_row.id, p_now);
end;
$$;

create function public.cancel_appointment_by_establishment(p_appointment_id uuid, p_reason text)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.cancel_by_establishment_at(p_appointment_id, p_reason, now());
$$;

-- ---------------------------------------------------------------------------
-- Completed and no show (FR-054, Q4; research R8)
-- ---------------------------------------------------------------------------

create function private.close_appointment_at(p_appointment_id uuid, p_outcome public.close_outcome, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role text := private.assert_staff_action(p_appointment_id, '{owner,manager,professional}');
  v_row public.appointments;
begin
  select * into v_row from public.appointments a where a.id = p_appointment_id for update;
  if p_outcome is null then
    raise exception 'invalid_status_transition';
  end if;
  if v_row.status::text = p_outcome::text then
    return private.salon_appointment_at(v_row.id, p_now);
  end if;

  if v_row.status in ('confirmed', 'attendance_confirmed') then
    if p_now < v_row.starts_at then
      raise exception 'appointment_not_started';
    end if;
    if p_outcome = 'no_show' and p_now < v_row.starts_at + make_interval(mins => v_row.late_tolerance_minutes) then
      raise exception 'no_show_too_early';
    end if;
  elsif v_row.status in ('completed', 'no_show') then
    -- A correction: owner and manager, up to 7 days after the start.
    if v_role not in ('owner', 'manager') then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if p_now > v_row.starts_at + interval '7 days' then
      raise exception 'correction_window_passed';
    end if;
  else
    -- Closing a cancelled appointment (rpc-salao.md).
    raise exception 'invalid_appointment_status';
  end if;

  perform private.set_audit_context(v_role);
  -- No show frees the agenda; completed keeps it (FR-053).
  if p_outcome = 'no_show' then
    perform private.release_appointment_blocks(v_row.id, p_now);
  end if;
  update public.appointments
  set status = p_outcome::text::public.appointment_status, closed_at = p_now, closed_by = (select auth.uid()),
    closed_automatically = false
  where id = v_row.id;
  perform private.clear_audit_context();
  return private.salon_appointment_at(v_row.id, p_now);
end;
$$;

create function public.close_appointment(p_appointment_id uuid, p_outcome public.close_outcome)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.close_appointment_at(p_appointment_id, p_outcome, now());
$$;

-- ---------------------------------------------------------------------------
-- The rules (FR-002, P3): the owner; the admin in the beta, logged as
-- platform_admin
-- ---------------------------------------------------------------------------

create function public.update_booking_rules(p_establishment_id uuid, p_rules jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_capacity text;
  v_row public.establishment_booking_rules;
  v_key text;
  v_value jsonb;
  v_int int;
begin
  perform private.require_signed_in();
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if private.has_role(p_establishment_id, '{owner}') then
    v_capacity := 'owner';
  elsif private.is_platform_admin() then
    v_capacity := 'platform_admin';
  else
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_rules is null or jsonb_typeof(p_rules) <> 'object' then
    raise exception 'invalid_booking_rule';
  end if;

  select * into v_row from public.establishment_booking_rules r where r.establishment_id = p_establishment_id for update;
  for v_key, v_value in select * from jsonb_each(p_rules) loop
    if v_key = 'no_preference_enabled' then
      if jsonb_typeof(v_value) <> 'boolean' then
        raise exception 'invalid_booking_rule' using detail = v_key;
      end if;
      v_row.no_preference_enabled := v_value::boolean;
      continue;
    end if;
    if jsonb_typeof(v_value) <> 'number' or v_value::numeric <> trunc(v_value::numeric) then
      raise exception 'invalid_booking_rule' using detail = v_key;
    end if;
    v_int := v_value::int;
    case v_key
      when 'min_advance_minutes' then
        if v_int not between 0 and 1440 then raise exception 'invalid_booking_rule' using detail = v_key; end if;
        v_row.min_advance_minutes := v_int;
      when 'horizon_days' then
        if v_int not between 1 and 365 then raise exception 'invalid_booking_rule' using detail = v_key; end if;
        v_row.horizon_days := v_int;
      when 'slot_step_minutes' then
        if v_int not between 5 and 120 then raise exception 'invalid_booking_rule' using detail = v_key; end if;
        v_row.slot_step_minutes := v_int;
      when 'free_cancel_hours' then
        if v_int not between 0 and 168 then raise exception 'invalid_booking_rule' using detail = v_key; end if;
        v_row.free_cancel_hours := v_int;
      when 'late_tolerance_minutes' then
        if v_int not between 0 and 120 then raise exception 'invalid_booking_rule' using detail = v_key; end if;
        v_row.late_tolerance_minutes := v_int;
      when 'max_future_bookings_per_client' then
        if v_int not between 1 and 20 then raise exception 'invalid_booking_rule' using detail = v_key; end if;
        v_row.max_future_bookings_per_client := v_int;
      else
        raise exception 'invalid_booking_rule' using detail = v_key;
    end case;
  end loop;

  perform private.set_audit_context(v_capacity);
  update public.establishment_booking_rules
  set min_advance_minutes = v_row.min_advance_minutes,
    horizon_days = v_row.horizon_days,
    slot_step_minutes = v_row.slot_step_minutes,
    free_cancel_hours = v_row.free_cancel_hours,
    late_tolerance_minutes = v_row.late_tolerance_minutes,
    max_future_bookings_per_client = v_row.max_future_bookings_per_client,
    no_preference_enabled = v_row.no_preference_enabled
  where establishment_id = p_establishment_id
  returning * into v_row;
  perform private.clear_audit_context();
  return private.booking_rules_values(v_row);
end;
$$;

-- ---------------------------------------------------------------------------
-- SC-011: the attendance of a month, in the time zone of the salon
-- ---------------------------------------------------------------------------

create function private.attendance_metrics(p_establishment_id uuid, p_year int, p_month int)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'booked', count(*),
    'completed', count(*) filter (where a.status = 'completed'),
    'no_show', count(*) filter (where a.status = 'no_show'),
    'cancelled_by_client', count(*) filter (where a.status = 'cancelled_by_client'),
    'cancelled_late', count(*) filter (where a.status = 'cancelled_by_client' and a.cancelled_late),
    'cancelled_by_establishment', count(*) filter (where a.status = 'cancelled_by_establishment'),
    'no_show_rate', round(
      (count(*) filter (where a.status = 'no_show'))::numeric
        / nullif(count(*) filter (where a.status in ('completed', 'no_show')), 0), 4),
    'late_cancel_rate', round(
      (count(*) filter (where a.status = 'cancelled_by_client' and a.cancelled_late))::numeric / nullif(count(*), 0), 4)
  )
  from public.appointments a
  join public.establishments e on e.id = a.establishment_id
  where a.establishment_id = p_establishment_id
    and a.starts_at <@ tstzrange(
      private.local_day_start(make_date(p_year, p_month, 1), e.timezone),
      private.local_day_start((make_date(p_year, p_month, 1) + interval '1 month')::date, e.timezone), '[)');
$$;

create function public.get_attendance_metrics(p_establishment_id uuid, p_year int, p_month int)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_signed_in();
  if not (private.has_role(p_establishment_id, '{owner}') or private.is_platform_admin()) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_month is null or p_month not between 1 and 12 or p_year is null or p_year not between 2000 and 2200 then
    raise exception 'invalid_period';
  end if;
  return private.attendance_metrics(p_establishment_id, p_year, p_month);
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants: signed-in people; each function checks the role in the salon
-- ---------------------------------------------------------------------------

grant execute on function public.list_my_establishments() to authenticated;
grant execute on function public.get_salon_agenda(uuid, date, int, uuid) to authenticated;
grant execute on function public.get_salon_appointment(uuid) to authenticated;
grant execute on function public.block_agenda_time(uuid, uuid, timestamptz, timestamptz, text) to authenticated;
grant execute on function public.release_agenda_block(uuid) to authenticated;
grant execute on function public.cancel_appointment_by_establishment(uuid, text) to authenticated;
grant execute on function public.close_appointment(uuid, public.close_outcome) to authenticated;
grant execute on function public.update_booking_rules(uuid, jsonb) to authenticated;
grant execute on function public.get_attendance_metrics(uuid, int, int) to authenticated;
