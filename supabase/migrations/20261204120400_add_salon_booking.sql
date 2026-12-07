-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M5: booking by the salon
-- from the free times of the app, and the fit-in (encaixe) out of the public
-- rules (contracts/rpc-salao.md, "Marcar e encaixar"; research R5, R6, R8,
-- R9). FR-001 to FR-010, FR-036; US-080 to US-082.
--
-- One core, private.salon_book_at, with p_now for the test clock. The order
-- of the checks is the table of R6: what the screen can fix first, the
-- exclusion of agenda_blocks last and alone as the judge of a conflict
-- (ADR-0006); private.agenda_conflicts only explains it afterwards.
--
-- Locks, in the order of book_appointment_at (20261202140100): the client
-- first (an advisory lock no closing takes: the account's own lock of spec
-- 005, so the salon and the app queue for the same client, or the lock of a
-- record without an account), then the salon FOR SHARE
-- (lock_bookable_establishment), then the professionals of the lines FOR
-- SHARE, then the rows written. A closing (the salon FOR UPDATE) or a
-- deactivation being committed makes the booking wait and then refuse; a
-- booking holding its locks makes them wait for it.

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- The lock of the client (research R8): the account's lock of spec 005, or
-- one per record without an account.
create function private.lock_client_record(p_client_id uuid)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_profile uuid;
begin
  select c.profile_id into v_profile from public.clients c where c.id = p_client_id;
  if v_profile is not null then
    perform private.lock_client(v_profile);
  else
    perform pg_advisory_xact_lock(hashtextextended('agenda:client-record:' || p_client_id::text, 0));
  end if;
end;
$$;

-- Another open appointment of the client in the same salon that crosses the
-- period (research R9): of the record, or of another record of the same
-- account in the salon. Other salons are never read (choice 1).
create function private.client_overlap_in_salon(
  p_client_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_except uuid default null
)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object('appointment_id', a.id, 'starts_at', a.starts_at)
  from public.clients c
  join public.appointments a on a.establishment_id = c.establishment_id
  where c.id = p_client_id
    and (a.client_id = c.id or (c.profile_id is not null and a.client_profile_id = c.profile_id))
    and a.status in ('confirmed', 'attendance_confirmed')
    and a.starts_at < p_ends_at and p_starts_at < a.ends_at
    and a.id is distinct from p_except
  order by a.starts_at, a.id
  limit 1;
$$;

-- A local day and time of the salon as an instant (ADR-0016): a time that
-- does not exist (the gap of a daylight saving change) is refused; a
-- repeated one takes the first.
create function private.salon_local_start(p_establishment_id uuid, p_local_date date, p_local_time time)
returns timestamptz
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_at timestamptz;
begin
  if p_local_date is null or p_local_time is null then
    raise exception 'invalid_request';
  end if;
  select private.local_instant(p_local_date, p_local_time, e.timezone) into v_at
  from public.establishments e where e.id = p_establishment_id;
  if v_at is null then
    raise exception 'invalid_local_time';
  end if;
  return v_at;
end;
$$;

-- The professionals out of their schedule, or every one of them on a day the
-- salon does not open (its weekly day off, a closure, a holiday), for the
-- services of p_lines starting at p_starts_at (research R6).
create function private.outside_hours(p_establishment_id uuid, p_lines private.booking_line[], p_starts_at timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with salon as (
    select e.timezone as tz, private.local_date(p_starts_at, e.timezone) as day
    from public.establishments e where e.id = p_establishment_id
  ),
  closed as (
    select private.is_closed_day(p_establishment_id, s.day) or not exists (
      select 1 from public.business_hours h
      where h.establishment_id = p_establishment_id and h.weekday = extract(isodow from s.day)
    ) as is_closed
    from salon s
  ),
  lines as (
    select l.staff_member_id,
      tstzrange(p_starts_at + make_interval(mins => l.offset_minutes),
                p_starts_at + make_interval(mins => l.offset_minutes + l.duration_minutes), '[)') as period
    from unnest(p_lines) as l
  ),
  outside as (
    select l.staff_member_id, case when (select is_closed from closed) then 'closed_day' else 'outside_schedule' end as reason
    from lines l, salon s
    where (select is_closed from closed) or not exists (
      select 1 from public.work_schedules w
      where w.staff_member_id = l.staff_member_id
        and w.weekday = extract(isodow from s.day)
        and tstzrange(private.local_bound(s.day, w.starts_at, s.tz), private.local_bound(s.day, w.ends_at, s.tz), '[)') @> l.period
    )
  )
  select coalesce(jsonb_agg(jsonb_build_object('staff_member_id', o.staff_member_id, 'display_name', st.display_name, 'reason', o.reason)
                            order by st.position, o.staff_member_id), '[]'::jsonb)
  from (select distinct on (staff_member_id) * from outside order by staff_member_id, reason) as o
  join public.staff_members st on st.id = o.staff_member_id;
$$;

-- The notice period of what the salon books (answer P2A): the rule of the
-- salon when it is booked with the hours of the rule still ahead; booked
-- inside the rule, the client never had those hours, so she may cancel in
-- time up to the start (0 hours): the example the owner approved (booked at
-- 14h for 15h with a rule of 24 hours, she cancels at 14h20 "no prazo").
create function private.salon_cancel_notice_hours(p_rule int, p_starts_at timestamptz, p_now timestamptz)
returns int
language sql
immutable
set search_path = ''
as $$
  select case when p_starts_at - make_interval(hours => p_rule) >= p_now then p_rule else 0 end;
$$;

-- What stands in the way of services about to be written (p_staff[n] over
-- p_periods[n]), to explain a refusal of the exclusion: as
-- private.agenda_conflicts of spec 005 (the name of the client only for the
-- team that sees it), and a time of the professional in another salon only as
-- busy, never its kind (FR-028). p_except: the appointment being moved.
create function private.lines_conflicts(p_establishment_id uuid, p_staff uuid[], p_periods tstzrange[], p_except uuid default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_names boolean := private.has_role(p_establishment_id, '{owner,manager}');
begin
  return coalesce((
    select jsonb_agg(x.j order by x.starts_at, x.j ->> 'kind')
    from (
      select distinct lower(b.period) as starts_at, jsonb_strip_nulls(jsonb_build_object(
        'starts_at', lower(b.period), 'ends_at', upper(b.period),
        'kind', case when b.establishment_id = p_establishment_id then b.kind::text else 'busy_elsewhere' end,
        'client_name', case
          when b.kind = 'appointment' and b.establishment_id = p_establishment_id
            and (v_names or b.staff_member_id in (select private.my_staff_member_ids()))
          then (select private.client_contact(a.client_id) ->> 'name' from public.appointments a where a.id = b.appointment_id)
        end
      )) as j
      from unnest(p_staff, p_periods) as l (staff_member_id, period)
      join public.agenda_blocks b
        on b.agenda_owner_id = private.agenda_owner_of(l.staff_member_id)
       and b.active
       and b.period && l.period
      where p_except is null or b.appointment_id is distinct from p_except
    ) as x
  ), '[]'::jsonb);
end;
$$;

-- ---------------------------------------------------------------------------
-- The core (research R6). p_fit_in: the start comes as a local day and time
-- (p_local_date, p_local_time) and the public rules are skipped as in R6;
-- otherwise p_starts_at must be one of the free times of the app
-- (compute_slots, the same calculation, FR-002), without the limit of times
-- per client.
-- ---------------------------------------------------------------------------

create function private.salon_book_at(
  p_establishment_id uuid,
  p_client_id uuid,
  p_lines jsonb,
  p_starts_at timestamptz,
  p_local_date date,
  p_local_time time,
  p_fit_in boolean,
  p_confirm_outside_hours boolean,
  p_request_id uuid,
  p_staff_note text,
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_ctx record := private.require_salon_member(p_establishment_id, '{owner,manager,professional}');
  v_note text := nullif(btrim(p_staff_note), '');
  v_client public.clients;
  v_existing uuid;
  v_tz text;
  v_rules public.establishment_booking_rules;
  v_lines private.booking_line[];
  v_line private.booking_line;
  v_options jsonb;
  v_start timestamptz;
  v_day date;
  v_ends timestamptz;
  v_total bigint;
  v_lead public.reminder_lead;
  v_overlap jsonb;
  v_outside jsonb;
  v_appointment uuid;
  v_choices uuid[];
  v_excluded jsonb := '{}'::jsonb;
  v_ranked uuid[];
  v_attempt int := 0;
  v_done boolean := false;
  v_n int;
begin
  if p_request_id is null then
    raise exception 'invalid_request';
  end if;
  if char_length(p_staff_note) > 2000 or char_length(v_note) > (private.agenda_limits()).note_max_length then
    raise exception 'note_too_long' using detail = (private.agenda_limits()).note_max_length::text;
  end if;
  select * into v_client from public.clients c where c.id = p_client_id and c.establishment_id = p_establishment_id;
  if v_client.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  -- The client first (advisory), then the salon (see the head).
  perform private.lock_client_record(v_client.id);

  -- The same request of the same person answers the same appointment and
  -- writes nothing (FR-005).
  select a.id into v_existing from public.appointments a
  where a.establishment_id = p_establishment_id and a.source = 'establishment'
    and a.booked_by = v_uid and a.request_id = p_request_id;
  if v_existing is not null then
    return private.salon_appointment_at(v_existing, p_now);
  end if;

  v_tz := private.lock_bookable_establishment(p_establishment_id);
  select * into v_rules from public.establishment_booking_rules r where r.establishment_id = p_establishment_id;

  -- The record is read again under the lock of the client: never a new time
  -- on a record erased, merged or of a deleted account.
  select * into v_client from public.clients c where c.id = p_client_id;
  if v_client.erased_at is not null or v_client.merged_into_client_id is not null
    or coalesce((private.client_contact(v_client.id) ->> 'account_deleted')::boolean, false) then
    raise exception 'client_unavailable';
  end if;

  if p_fit_in then
    -- Out of the public rules there is no "sem preferência": each service
    -- names its professional (the position counts from 1).
    if p_lines is not null and jsonb_typeof(p_lines) = 'array' then
      select min(n)::int into v_n from jsonb_array_elements(p_lines) with ordinality as x (e, n)
      where jsonb_typeof(x.e) <> 'object' or nullif(x.e ->> 'staff_member_id', '') is null;
      if v_n is not null then
        raise exception 'professional_required' using detail = jsonb_build_object('position', v_n)::text;
      end if;
    end if;
    v_start := private.salon_local_start(p_establishment_id, p_local_date, p_local_time);
    if v_start < p_now - interval '1 minute' then
      raise exception 'start_in_past';
    end if;
    -- Only a technical ceiling against a typing error, as the time off of
    -- spec 004.
    if v_start > p_now + interval '366 days' then
      raise exception 'invalid_period';
    end if;
  else
    if p_starts_at is null or p_local_date is not null or p_local_time is not null then
      raise exception 'invalid_period';
    end if;
    v_start := p_starts_at;
  end if;

  v_lines := array(select l from private.resolve_booking_lines(p_establishment_id, p_lines) as l);

  -- A professional books only on her own agenda.
  if v_ctx.role = 'professional' and (v_ctx.staff_member_id is null or exists (
    select 1 from unnest(v_lines) as l where l.staff_member_id is distinct from v_ctx.staff_member_id
  )) then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  v_day := private.local_date(v_start, v_tz);
  if p_fit_in then
    v_outside := private.outside_hours(p_establishment_id, v_lines, v_start);
    if jsonb_array_length(v_outside) > 0 and not coalesce(p_confirm_outside_hours, false) then
      raise exception 'outside_hours' using detail = v_outside::text;
    end if;
  else
    select s.staff_options into v_options
    from private.compute_slots(p_establishment_id, v_lines, v_day, v_day, p_now) as s
    where s.starts_at = v_start;
    if v_options is null then
      raise exception 'slot_unavailable';
    end if;
  end if;

  v_ends := v_start + make_interval(mins => (select sum(l.duration_minutes) from unnest(v_lines) as l)::int);
  v_total := coalesce((select sum(l.price_cents) from unnest(v_lines) as l), 0);

  v_overlap := private.client_overlap_in_salon(v_client.id, v_start, v_ends);
  if v_overlap is not null then
    raise exception 'client_overlap' using detail = v_overlap::text;
  end if;

  -- The professionals the lines may take, FOR SHARE (in the order of their
  -- ids): a deactivation being committed waits for this booking, or this
  -- booking waits and is refused.
  perform 1 from public.staff_members s
  where s.id in (select unnest(l.eligible_staff_ids) from unnest(v_lines) as l)
  order by s.id
  for share;
  if exists (
    select 1 from unnest(v_lines) as l
    where l.staff_member_id is not null
      and not exists (select 1 from public.staff_members s where s.id = l.staff_member_id and s.active)
  ) then
    raise exception 'professional_unavailable';
  end if;

  select coalesce((select p.reminder_lead from public.profile_notification_preferences p where p.profile_id = v_client.profile_id), 'hours_24')
  into v_lead;

  perform private.set_audit_context(v_ctx.role::text);

  -- "Sem preferência" (spec 005, R5): line by line, the least busy free
  -- professional; if the chosen one loses the time in the meantime, the next
  -- one, up to five tries. With every professional named (and always in the
  -- fit-in), the exclusion decides at once.
  while not v_done loop
    v_attempt := v_attempt + 1;
    v_choices := '{}';
    foreach v_line in array v_lines loop
      if v_line.staff_member_id is not null then
        v_choices := v_choices || v_line.staff_member_id;
      else
        v_ranked := private.assign_staff(
          array(
            select x::uuid from jsonb_array_elements_text(v_options -> (v_line."position" - 1)) as x
            where not coalesce(v_excluded -> v_line."position"::text, '[]'::jsonb) ? x
              and exists (select 1 from public.staff_members s where s.id = x::uuid and s.active)
          ),
          v_day, v_tz
        );
        if cardinality(v_ranked) = 0 then
          raise exception 'slot_unavailable';
        end if;
        v_choices := v_choices || v_ranked[1];
      end if;
    end loop;

    begin
      v_appointment := gen_random_uuid();
      insert into public.appointments (
        id, establishment_id, client_id, client_profile_id, status, source, booked_by, fit_in, staff_note,
        starts_at, ends_at, total_cents, cancel_notice_hours, late_tolerance_minutes, reminder_lead, request_id
      )
      values (
        v_appointment, p_establishment_id, v_client.id, v_client.profile_id, 'confirmed', 'establishment', v_uid,
        coalesce(p_fit_in, false), v_note, v_start, v_ends, v_total,
        private.salon_cancel_notice_hours(v_rules.free_cancel_hours, v_start, p_now),
        v_rules.late_tolerance_minutes, v_lead, p_request_id
      );
      insert into public.appointment_items (
        establishment_id, appointment_id, position, service_id, variant_id, addon_ids, service_name, variant_name,
        addon_names, price_mode, price_cents, duration_minutes, buffer_after_minutes, staff_member_id,
        assigned_by_system, starts_at, ends_at
      )
      select p_establishment_id, v_appointment, l."position", l.service_id, l.variant_id, l.addon_ids, l.service_name,
        l.variant_name, l.addon_names, l.price_mode, l.price_cents, l.duration_minutes, l.buffer_after_minutes,
        v_choices[l."position"], l.staff_member_id is null,
        v_start + make_interval(mins => l.offset_minutes),
        v_start + make_interval(mins => l.offset_minutes + l.duration_minutes)
      from unnest(v_lines) as l;
      perform private.write_appointment_blocks(v_appointment);
      v_done := true;
    exception
      when deadlock_detected then
        -- Two sessions wrote the same moment at once and each waited for
        -- the other in the exclusion; this one was chosen to give way. Once
        -- more, now waiting for the other to finish (then the exclusion
        -- answers as usual).
        if v_attempt >= 5 then
          if p_fit_in then
            raise exception 'agenda_conflict' using detail = '[]';
          end if;
          raise exception 'slot_unavailable';
        end if;
      when exclusion_violation then
        if p_fit_in then
          raise exception 'agenda_conflict' using detail = private.lines_conflicts(
            p_establishment_id, v_choices,
            array(select tstzrange(v_start + make_interval(mins => l.offset_minutes),
                                   v_start + make_interval(mins => l.offset_minutes + l.duration_minutes + l.buffer_after_minutes), '[)')
                  from unnest(v_lines) as l order by l."position"))::text;
        end if;
        -- Which line lost its professional: drop her from the options of
        -- the lines without preference that had her, and try again.
        if v_attempt >= 5 or not exists (select 1 from unnest(v_lines) as l where l.staff_member_id is null) then
          raise exception 'slot_unavailable';
        end if;
        foreach v_line in array v_lines loop
          if v_line.staff_member_id is null then
            v_excluded := jsonb_set(
              v_excluded, array[v_line."position"::text],
              coalesce(v_excluded -> v_line."position"::text, '[]'::jsonb) || to_jsonb(v_choices[v_line."position"]::text)
            );
          end if;
        end loop;
    end;
  end loop;

  perform private.clear_audit_context();
  return private.salon_appointment_at(v_appointment, p_now);
end;
$$;

-- ---------------------------------------------------------------------------
-- The public functions
-- ---------------------------------------------------------------------------

create function public.book_appointment_by_establishment(
  p_establishment_id uuid,
  p_client_id uuid,
  p_lines jsonb,
  p_starts_at timestamptz,
  p_request_id uuid,
  p_staff_note text default null
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.salon_book_at(p_establishment_id, p_client_id, p_lines, p_starts_at, null, null, false, false,
    p_request_id, p_staff_note, now());
$$;

create function public.fit_in_appointment(
  p_establishment_id uuid,
  p_client_id uuid,
  p_lines jsonb,
  p_local_date date,
  p_local_time time,
  p_confirm_outside_hours boolean,
  p_request_id uuid,
  p_staff_note text default null
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.salon_book_at(p_establishment_id, p_client_id, p_lines, null, p_local_date, p_local_time, true,
    p_confirm_outside_hours, p_request_id, p_staff_note, now());
$$;

-- ---------------------------------------------------------------------------
-- History (spec 005, research R12): appointment.created carries the source
-- and the fit-in mark, and that there is an internal note, never its text.
-- ---------------------------------------------------------------------------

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

revoke execute on function private.lock_client_record(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.client_overlap_in_salon(uuid, timestamptz, timestamptz, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.salon_local_start(uuid, date, time) from public, anon, authenticated, service_role;
revoke execute on function private.outside_hours(uuid, private.booking_line[], timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.salon_cancel_notice_hours(int, timestamptz, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.lines_conflicts(uuid, uuid[], tstzrange[], uuid) from public, anon, authenticated, service_role;
revoke execute on function private.salon_book_at(uuid, uuid, jsonb, timestamptz, date, time, boolean, boolean, uuid, text, timestamptz)
  from public, anon, authenticated, service_role;

revoke execute on function public.book_appointment_by_establishment(uuid, uuid, jsonb, timestamptz, uuid, text) from public, anon, service_role;
revoke execute on function public.fit_in_appointment(uuid, uuid, jsonb, date, time, boolean, uuid, text) from public, anon, service_role;
grant execute on function public.book_appointment_by_establishment(uuid, uuid, jsonb, timestamptz, uuid, text) to authenticated;
grant execute on function public.fit_in_appointment(uuid, uuid, jsonb, date, time, boolean, uuid, text) to authenticated;
