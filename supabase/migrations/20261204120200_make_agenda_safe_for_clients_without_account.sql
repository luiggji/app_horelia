-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M3: every piece that reads the account of the client
-- made safe for a record without one (research R3 and R4). Each function is
-- recreated from its newest version in the base and only gains what the
-- record without an account needs; the pgTAP of the specs that own them
-- stays green. FR-028, FR-030.
--
-- One point of contact for the reads of the salon,
-- private.client_contact: the name and the WhatsApp of the account, or of
-- the record when there is none (R4).

create function private.client_contact(p_client_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'name', case when c.profile_id is null then c.full_name else p.full_name end,
    'whatsapp_e164', case when c.profile_id is null then c.phone_e164 else p.phone_e164 end,
    'has_app', c.profile_id is not null and p.deleted_at is null,
    'account_deleted', p.deleted_at is not null
  )
  from public.clients c
  left join public.profiles p on p.id = c.profile_id
  where c.id = p_client_id;
$$;

-- The marks of a service (spec 005, Q5; spec 009, staff_service_removed):
-- the account is read with a left join (an inner join dropped the whole
-- service of a record without an account from the marks), and
-- outside_schedule holds also on a day the salon does not open (research R7).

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
  left join public.profiles p on p.id = a.client_profile_id
  cross join lateral (values
    (case when a.cancelled_late then 'late_cancel' end),
    (case when a.rescheduled_late_at is not null then 'late_reschedule' end),
    (case when a.status in ('confirmed', 'attendance_confirmed') and (private.is_closed_day(
        a.establishment_id, private.local_date(p_item.starts_at, e.timezone)) or not exists (
        select 1 from public.work_schedules w
        where w.staff_member_id = p_item.staff_member_id
          and w.weekday = extract(isodow from private.local_date(p_item.starts_at, e.timezone))
          and tstzrange(
                private.local_bound(private.local_date(p_item.starts_at, e.timezone), w.starts_at, e.timezone),
                private.local_bound(private.local_date(p_item.starts_at, e.timezone), w.ends_at, e.timezone), '[)')
              @> tstzrange(p_item.starts_at, p_item.ends_at, '[)')
      )) then 'outside_schedule' end),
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


-- The agenda of the salon (spec 005, M7): the contact comes from
-- private.client_contact, so the time of a record without an account shows
-- with the name and the WhatsApp of the record (it vanished with the inner
-- join on profiles); each appointment gains client_id, source, fit_in and
-- has_app; unclosed gains client_id.

create or replace function private.salon_agenda_at(p_establishment_id uuid, p_from date, p_days integer, p_staff_member_id uuid, p_now timestamptz)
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
          'client_id', a.client_id,
          'client', (select jsonb_build_object('name', k ->> 'name', 'whatsapp_e164', k ->> 'whatsapp_e164',
                       'has_app', (k ->> 'has_app')::boolean) from private.client_contact(a.client_id) as k),
          'source', a.source,
          'fit_in', a.fit_in,
          'status', a.status,
          'attendance', private.attendance_label(a, p_now),
          'note', a.note,
          'flags', private.appointment_flags(i, p_now)
        ) as entry
        from public.appointment_items i
        join public.appointments a on a.id = i.appointment_id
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
        'client_id', a.client_id,
        'client_name', private.client_contact(a.client_id) ->> 'name',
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


-- The detail of a time (spec 005, M7): the contact from the record, the
-- record, the source, the fit-in mark, who booked and the internal note; the
-- history names the booking of the salon (appointment.booked_by_establishment,
-- appointment.fit_in); can_open_record when the record is alive and the
-- caller sees it (the professional sees the records of her clients, spec
-- 005). can_reschedule comes with M6.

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
        and p_now <= v_row.starts_at + interval '7 days',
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


-- What stands in the way of a block (spec 005, M2): the name of the client
-- from the record.

create or replace function private.agenda_conflicts(p_owner uuid, p_period tstzrange, p_except uuid default null, p_time_off_too boolean default true, p_establishment_id uuid default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_names boolean := p_establishment_id is not null and private.has_role(p_establishment_id, '{owner,manager}');
begin
  return coalesce((
    select jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
      'starts_at', lower(b.period), 'ends_at', upper(b.period), 'kind', b.kind,
      'client_name', case
        when b.kind = 'appointment' and b.establishment_id = p_establishment_id
          and (v_names or b.staff_member_id in (select private.my_staff_member_ids()))
        then (select private.client_contact(a.client_id) ->> 'name' from public.appointments a
              where a.id = b.appointment_id)
      end
    )) order by lower(b.period))
    from public.agenda_blocks b
    where b.agenda_owner_id = p_owner
      and b.active
      and b.period && p_period
      and b.id is distinct from p_except
      and (p_time_off_too or b.kind <> 'time_off')
  ), '[]'::jsonb);
end;
$$;


-- The live signals (spec 005, M10): without an account there is no topic of
-- the client (a null topic made realtime.send fail), only the agenda.

create or replace function private.signal_appointment()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_dates date[];
begin
  if new.client_profile_id is not null then
    perform private.signal('client:' || new.client_profile_id, 'appointments_changed', jsonb_build_object('appointment_id', new.id));
  end if;
  select e.timezone into v_tz from public.establishments e where e.id = new.establishment_id;
  v_dates := array[private.local_date(new.starts_at, v_tz)];
  if tg_op = 'UPDATE' and old.starts_at <> new.starts_at then
    v_dates := array_append(v_dates, private.local_date(old.starts_at, v_tz));
  end if;
  perform private.signal_agenda(
    new.establishment_id, v_dates,
    array(select distinct i.staff_member_id from public.appointment_items i where i.appointment_id = new.id)
  );
  return null;
end;
$$;


-- The reminder (spec 005, M8): without an account there is nobody to remind
-- (private.notify writes a notice with a null recipient as a notice of the
-- salon).

create or replace function private.schedule_reminder(p_appointment_id uuid, p_now timestamptz)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments;
  v_tz text;
  v_address text;
  v_leads int[] := array[1440, 360, 120, 30];
  v_chosen int;
  v_lead int;
  v_target timestamptz;
  v_day date;
  v_eight timestamptz;
  v_eve timestamptz;
begin
  update public.notifications
  set status = 'cancelled'
  where appointment_id = p_appointment_id and kind = 'appointment_reminder' and status = 'scheduled';

  select * into v_row from public.appointments a where a.id = p_appointment_id;
  if v_row.id is null or v_row.status not in ('confirmed', 'attendance_confirmed') or v_row.client_profile_id is null then
    return null;
  end if;
  select e.timezone, private.place_address_line(e) into v_tz, v_address
  from public.establishments e where e.id = v_row.establishment_id;

  v_chosen := case v_row.reminder_lead
    when 'hours_24' then 1440 when 'hours_6' then 360 when 'hours_2' then 120 else 30 end;
  v_target := null;
  foreach v_lead in array v_leads loop
    if v_lead <= v_chosen and v_row.starts_at - make_interval(mins => v_lead) > p_now then
      v_target := v_row.starts_at - make_interval(mins => v_lead);
      exit;
    end if;
  end loop;
  if v_target is null then
    return null;
  end if;

  -- The quiet hours.
  if (v_target at time zone v_tz)::time >= (private.agenda_limits()).quiet_starts
    or (v_target at time zone v_tz)::time < (private.agenda_limits()).quiet_ends then
    v_day := private.local_date(v_target, v_tz)
      + case when (v_target at time zone v_tz)::time >= (private.agenda_limits()).quiet_starts then 1 else 0 end;
    v_eight := private.local_bound(v_day, (private.agenda_limits()).quiet_ends, v_tz);
    v_eve := private.local_bound(v_day - 1, time '20:00', v_tz);
    if v_eight <= v_row.starts_at - interval '30 minutes' and v_eight > p_now then
      v_target := v_eight;
    elsif v_eve > p_now and v_eve < v_row.starts_at then
      v_target := v_eve;
    else
      return null;
    end if;
  end if;

  return private.notify(
    'appointment_reminder', v_row.establishment_id, v_row.client_profile_id, v_row.id, null, v_target,
    private.appointment_payload(v_row.id) || jsonb_build_object('address_line', v_address),
    'reminder:' || v_row.id || ':' || extract(epoch from v_row.starts_at)::bigint || ':' || extract(epoch from v_target)::bigint,
    p_now
  );
end;
$$;


-- The notices of a change (spec 005, M8): "cancelado pelo salão" only to a
-- client with an account.

create or replace function private.notify_appointment_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_now timestamptz := now();
  v_payload jsonb := private.appointment_payload(new.id);
  v_tz text;
begin
  select e.timezone into v_tz from public.establishments e where e.id = new.establishment_id;

  if new.status <> old.status and new.status not in ('confirmed', 'attendance_confirmed') then
    -- Cancelled, completed or no show: the reminder never goes out. No show
    -- tells the client nothing (she sees it in "Anteriores").
    update public.notifications
    set status = 'cancelled'
    where appointment_id = new.id and kind = 'appointment_reminder' and status = 'scheduled';
    if new.status = 'cancelled_by_client' then
      perform private.notify('establishment_appointment_cancelled', new.establishment_id, null, new.id, null,
        v_now, v_payload || jsonb_build_object('late', new.cancelled_late), 'establishment_cancelled:' || new.id, v_now);
    elsif new.status = 'cancelled_by_establishment' and new.client_profile_id is not null then
      perform private.notify('appointment_cancelled_by_establishment', new.establishment_id, new.client_profile_id,
        new.id, null,
        private.quiet_hours_adjust(new.establishment_id, v_now, private.local_date(new.starts_at, v_tz), v_now),
        v_payload, 'cancelled_by_establishment:' || new.id, v_now);
    end if;
    return null;
  end if;

  if new.starts_at <> old.starts_at then
    perform private.notify('establishment_appointment_rescheduled', new.establishment_id, null, new.id, null,
      v_now, v_payload || jsonb_build_object('old_starts_at', old.starts_at, 'late', new.rescheduled_late_at is distinct from old.rescheduled_late_at),
      'establishment_rescheduled:' || new.id || ':' || extract(epoch from new.starts_at)::bigint, v_now);
    perform private.schedule_reminder(new.id, v_now);
  elsif new.reminder_lead <> old.reminder_lead then
    perform private.schedule_reminder(new.id, v_now);
  end if;
  return null;
end;
$$;


-- The notices of a new appointment (spec 005, M8): "Horário confirmado" only
-- to a client with an account.

create or replace function private.notify_appointment_created()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_now timestamptz := now();
  v_row public.appointments;
  v_payload jsonb;
begin
  for v_row in
    select a.* from public.appointments a
    where a.id in (select distinct n.appointment_id from new_items n)
      and a.status in ('confirmed', 'attendance_confirmed')
  loop
    v_payload := private.appointment_payload(v_row.id);
    if v_row.client_profile_id is not null then
      perform private.notify('appointment_confirmed', v_row.establishment_id, v_row.client_profile_id, v_row.id, null,
        v_now, v_payload, 'confirmed:' || v_row.id, v_now);
    end if;
    perform private.notify('establishment_new_appointment', v_row.establishment_id, null, v_row.id, null,
      v_now, v_payload, 'establishment_new:' || v_row.id, v_now);
    perform private.schedule_reminder(v_row.id, v_now);
  end loop;
  return null;
end;
$$;


-- The card of the client (spec 007, M4): booked_by_establishment, the label
-- "Marcado pelo salão" (contracts/rpc-cliente.md). Nothing else of the salon
-- goes to the client.

create or replace function private.appointment_json(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.appointment_json_without_review(a.id, p_now) || jsonb_build_object(
    'rating', case when r.status = 'published' then r.rating end,
    'can_review', private.review_eligibility(a.id, a.client_profile_id, p_now) = 'ok',
    'review_deadline', private.review_deadline(a),
    'booked_by_establishment', a.source = 'establishment',
    'review', case when r.id is null then null else jsonb_build_object(
      'id', r.id,
      'status', r.status,
      'rating', r.rating,
      'published_at', r.published_at,
      'taken_down_reason', case when r.status = 'taken_down' then r.taken_down_reason end,
      'replaced_by_published_at', (select x.published_at from public.reviews x where x.id = r.replaced_by_review_id)
    ) end
  )
  from public.appointments a
  left join public.reviews r on r.appointment_id = a.id
  where a.id = p_appointment_id;
$$;


-- The times a change of the salon touches (spec 009, M3) and the list to
-- decide (spec 009, M7): the client named from the record, so a record
-- without an account is named too ("Cliente" only for the professional, as
-- before, or when there is no name).

create or replace function private.affected_appointments(p_establishment_id uuid, p_item_ids uuid[], p_names boolean)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with touched as (
    select a.id, a.starts_at, a.ends_at, a.client_id,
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
            then coalesce(private.client_contact(t.client_id) ->> 'name', 'Cliente')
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

create or replace function private.flagged_appointments_at(p_establishment_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
begin
  if v_viewer.role not in ('owner', 'manager') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return (
    with open_times as (
      select a.id, a.starts_at, a.ends_at, a.client_id, private.decision_flags(a.id, p_now) as flags
      from public.appointments a
      where a.establishment_id = p_establishment_id
        and a.status in ('confirmed', 'attendance_confirmed')
        and a.ends_at > p_now
    ),
    to_decide as (
      select t.*
      from open_times t
      left join public.appointment_flag_reviews r on r.appointment_id = t.id
      where cardinality(t.flags) > 0
        and (r.appointment_id is null or not (t.flags <@ r.flags))
    )
    select jsonb_build_object(
      'total', (select count(*)::int from to_decide),
      'appointments', coalesce((
        select jsonb_agg(jsonb_build_object(
          'appointment_id', d.id,
          'starts_at', d.starts_at,
          'ends_at', d.ends_at,
          'client_label', coalesce(private.client_contact(d.client_id) ->> 'name', 'Cliente'),
          'staff', (
            select jsonb_agg(distinct jsonb_build_object('id', s.id, 'display_name', s.display_name))
            from public.appointment_items i join public.staff_members s on s.id = i.staff_member_id
            where i.appointment_id = d.id
          ),
          'services', (
            select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = d.id
          ),
          'flags', to_jsonb(d.flags)
        ) order by d.starts_at, d.id)
        from to_decide d
      ), '[]'::jsonb)
    )
  );
end;
$$;


revoke execute on function private.client_contact(uuid) from public, anon, authenticated, service_role;
