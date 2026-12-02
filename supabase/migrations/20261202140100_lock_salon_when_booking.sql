-- Spec 005 (agenda and booking), hardening suggested by the review of the
-- release of stale blocks: a booking sent while the salon is being closed
-- was kept out of the closed salon only by accident of the order of its
-- statements: the KEY SHARE of a foreign key to the salon waited for the
-- FOR UPDATE of close_establishment, and a later write then met the guard
-- of closed salons (guard_establishment_open), which answered
-- establishment_closed, a code the booking contract does not have. Now
-- booking locks the salon row by design and answers the code of its
-- contract (establishment_unavailable) in every order.
--
-- private.lock_bookable_establishment: the check of
-- private.assert_bookable_establishment (approved, else
-- establishment_unavailable) with FOR SHARE on the salon row. A closing or
-- a suspension being committed makes the booking wait and then refuse
-- (the row is read again: no longer approved); a booking holding the lock
-- makes the closing wait for it, and the closing then cancels it as every
-- future appointment (settle_agenda_before_closing). Never a confirmed
-- appointment ahead in a salon that is not approved.
--
-- Only book_appointment_at takes it, right after private.lock_client, as
-- its first lock of a row: lock_client (an advisory lock no closing takes),
-- then the salon, then the rows it writes. The same order as the INSERT of
-- a block or a time off (20261202130100: the salon FOR SHARE, then the
-- record FOR SHARE), and shared locks never wait for each other, so a
-- booking and a block never deadlock on the salon. The closing takes the
-- salon FOR UPDATE first and only then the appointments; the deactivation
-- of a record never locks the salon row.
--
-- assert_bookable_establishment itself is left as it is: it is STABLE and
-- serves the reads of free times, and the rescheduling calls it after
-- locking the appointment row. The roads that lock an appointment take the
-- salon FOR SHARE before it (second part of this migration, after the
-- review of this batch: they already locked the salon through a foreign
-- key, but after the appointment, and could deadlock with a closing).
--
-- book_appointment_at is recreated with `create or replace` (as
-- 20261126120500 left it, one line changed), which keeps its owner,
-- signature, SECURITY DEFINER, empty search_path and grants
-- (136_booking_locks_salon checks them).

create function private.lock_bookable_establishment(p_establishment_id uuid)
returns text
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_tz text;
begin
  select e.timezone into v_tz from public.establishments e
  where e.id = p_establishment_id and e.status = 'approved'
  for share;
  if v_tz is null then
    raise exception 'establishment_unavailable';
  end if;
  return v_tz;
end;
$$;

create or replace function private.book_appointment_at(
  p_establishment_id uuid,
  p_lines jsonb,
  p_starts_at timestamptz,
  p_request_id uuid,
  p_note text,
  p_waitlist_entry_id uuid,
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_existing uuid;
  v_tz text;
  v_rules public.establishment_booking_rules;
  v_note text := nullif(btrim(p_note), '');
  v_lines private.booking_line[];
  v_line private.booking_line;
  v_options jsonb;
  v_day date;
  v_ends timestamptz;
  v_total bigint;
  v_lead public.reminder_lead;
  v_client uuid;
  v_overlap uuid;
  v_appointment uuid;
  v_choices uuid[];
  v_excluded jsonb := '{}'::jsonb;
  v_ranked uuid[];
  v_attempt int := 0;
  v_done boolean := false;
begin
  perform private.lock_client(v_uid);

  if p_request_id is null then
    raise exception 'invalid_request';
  end if;
  if p_starts_at is null then
    raise exception 'invalid_period';
  end if;
  -- The same request again answers the same appointment and writes nothing
  -- (FR-018).
  select a.id into v_existing from public.appointments a
  where a.client_profile_id = v_uid and a.request_id = p_request_id;
  if v_existing is not null then
    return private.appointment_json(v_existing, p_now);
  end if;

  perform private.require_complete_profile(v_uid);
  -- The salon row FOR SHARE (see the head of this migration).
  v_tz := private.lock_bookable_establishment(p_establishment_id);
  select * into v_rules from public.establishment_booking_rules r where r.establishment_id = p_establishment_id;

  if char_length(v_note) > (private.agenda_limits()).note_max_length then
    raise exception 'note_too_long';
  end if;

  v_lines := array(select l from private.resolve_booking_lines(p_establishment_id, p_lines) as l);
  v_day := private.local_date(p_starts_at, v_tz);
  select s.staff_options into v_options
  from private.compute_slots(p_establishment_id, v_lines, v_day, v_day, p_now) as s
  where s.starts_at = p_starts_at;
  if v_options is null then
    raise exception 'slot_unavailable';
  end if;

  v_ends := p_starts_at + make_interval(mins => (select sum(l.duration_minutes) from unnest(v_lines) as l)::int);
  v_total := coalesce((select sum(l.price_cents) from unnest(v_lines) as l), 0);

  if (
    select count(*) from public.appointments a
    where a.client_profile_id = v_uid and a.establishment_id = p_establishment_id
      and a.status in ('confirmed', 'attendance_confirmed') and a.starts_at > p_now
  ) >= v_rules.max_future_bookings_per_client then
    raise exception 'booking_limit_reached' using detail = v_rules.max_future_bookings_per_client::text;
  end if;

  v_overlap := private.client_overlap(v_uid, p_starts_at, v_ends);
  if v_overlap is not null then
    raise exception 'client_overlap' using detail = v_overlap::text;
  end if;

  if p_waitlist_entry_id is not null and not exists (
    select 1 from public.waitlist_entries w
    where w.id = p_waitlist_entry_id and w.client_profile_id = v_uid and w.establishment_id = p_establishment_id
  ) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- The entry named must be of the day booked: that is the one served below.
  if p_waitlist_entry_id is not null and not exists (
    select 1 from public.waitlist_entries w
    where w.id = p_waitlist_entry_id and w.local_date = v_day
  ) then
    raise exception 'invalid_request';
  end if;

  select coalesce((select p.reminder_lead from public.profile_notification_preferences p where p.profile_id = v_uid), 'hours_24')
  into v_lead;

  perform private.set_audit_context('client');

  -- The record of the client in the salon, born with the first booking.
  insert into public.clients (establishment_id, profile_id, first_booked_at)
  values (p_establishment_id, v_uid, p_now)
  on conflict (establishment_id, profile_id) do nothing;
  select c.id into v_client from public.clients c
  where c.establishment_id = p_establishment_id and c.profile_id = v_uid;

  -- "Sem preferência" (research R5): line by line, the least busy free
  -- professional; if the chosen one loses the time in the meantime, the next
  -- one, up to five tries.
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
        id, establishment_id, client_id, client_profile_id, status, source, starts_at, ends_at, total_cents, note,
        cancel_notice_hours, late_tolerance_minutes, reminder_lead, request_id, waitlist_entry_id
      )
      values (
        v_appointment, p_establishment_id, v_client, v_uid, 'confirmed', 'app', p_starts_at, v_ends, v_total, v_note,
        v_rules.free_cancel_hours, v_rules.late_tolerance_minutes, v_lead, p_request_id, p_waitlist_entry_id
      );
      insert into public.appointment_items (
        establishment_id, appointment_id, position, service_id, variant_id, addon_ids, service_name, variant_name,
        addon_names, price_mode, price_cents, duration_minutes, buffer_after_minutes, staff_member_id,
        assigned_by_system, starts_at, ends_at
      )
      select p_establishment_id, v_appointment, l."position", l.service_id, l.variant_id, l.addon_ids, l.service_name,
        l.variant_name, l.addon_names, l.price_mode, l.price_cents, l.duration_minutes, l.buffer_after_minutes,
        v_choices[l."position"], l.staff_member_id is null,
        p_starts_at + make_interval(mins => l.offset_minutes),
        p_starts_at + make_interval(mins => l.offset_minutes + l.duration_minutes)
      from unnest(v_lines) as l;
      perform private.write_appointment_blocks(v_appointment);
      v_done := true;
    exception
      when exclusion_violation then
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

  -- The entry of the waitlist of that salon and day is served (FR-043).
  update public.waitlist_entries
  set status = 'booked'
  where client_profile_id = v_uid and establishment_id = p_establishment_id
    and local_date = v_day and status = 'active';

  perform private.clear_audit_context();
  return private.appointment_json(v_appointment, p_now);
end;
$$;


-- Only `postgres` (the default privileges already keep EXECUTE from PUBLIC
-- and the API roles; said again so no reader has to know that).
revoke execute on function private.lock_bookable_establishment(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.book_appointment_at(uuid, jsonb, timestamptz, uuid, text, uuid, timestamptz)
  from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- The other roads that lock an appointment (review of this batch, findings 1
-- and 2): the salon FOR SHARE before the appointment row, as the closing
-- does (the salon FOR UPDATE, then the appointments). Without it, the client
-- or the salon locked the appointment and a foreign key of a later write
-- (audit_log, agenda_blocks) then asked KEY SHARE on the salon held by the
-- closing, while the closing waited for the appointment: 40P01. Roads:
--   * private.my_appointment(p_lock => true): cancel_appointment,
--     reschedule_appointment, confirm_attendance and set_appointment_reminder
--     of the client. A plain share lock with no check of the status, so
--     cancelling still works in a suspended salon; the rescheduling then
--     checks that the salon is approved (assert_reschedulable) under the
--     lock, so a closing can no longer slip in between;
--   * cancel_by_establishment_at and close_appointment_at (completed, no
--     show and their correction) of the salon;
--   * auto_close_appointments (the job): the salon FOR SHARE SKIP LOCKED with
--     each appointment, the salon first in the join;
--   * erase_agenda_of_profile (the deletion of the account): the salons of
--     her future times FOR SHARE, ordered by id, before her appointments.
-- Not changed, no inversion: submit_review and delete_my_review lock a
-- completed appointment, which the closing never locks (it locks only the
-- open ones); appointments_review_effects runs inside close_appointment_at;
-- booking locks no appointment before the salon; the reads lock nothing.
-- join_waitlist_at takes the bookable lock right after lock_client (finding
-- 2): it locks no row before it.
-- ---------------------------------------------------------------------------

-- The salon row FOR SHARE, whatever its status (an unknown id or null locks
-- nothing).
create function private.lock_salon_share(p_establishment_id uuid)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  perform 1 from public.establishments e where e.id = p_establishment_id for share;
end;
$$;

create or replace function private.my_appointment(p_appointment_id uuid, p_lock boolean default false)
returns public.appointments
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_row public.appointments;
begin
  if p_lock then
    -- The salon first, then the appointment: the order of the closing.
    perform private.lock_salon_share((
      select a.establishment_id from public.appointments a
      where a.id = p_appointment_id and a.client_profile_id = v_uid));
    select * into v_row from public.appointments a
    where a.id = p_appointment_id and a.client_profile_id = v_uid
    for update;
  else
    select * into v_row from public.appointments a
    where a.id = p_appointment_id and a.client_profile_id = v_uid;
  end if;
  if v_row.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return v_row;
end;
$$;

create or replace function private.cancel_by_establishment_at(p_appointment_id uuid, p_reason text, p_now timestamptz)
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
  -- The salon first, then the appointment: the order of the closing.
  perform private.lock_salon_share((select a.establishment_id from public.appointments a where a.id = p_appointment_id));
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

create or replace function private.close_appointment_at(p_appointment_id uuid, p_outcome public.close_outcome, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role text := private.assert_staff_action(p_appointment_id, '{owner,manager,professional}');
  v_row public.appointments;
begin
  -- The salon first, then the appointment: the order of the closing.
  perform private.lock_salon_share((select a.establishment_id from public.appointments a where a.id = p_appointment_id));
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

create or replace function private.auto_close_appointments(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row record;
  v_count int := 0;
  v_salon record;
begin
  perform private.set_audit_context('system');
  for v_row in
    select a.id
    from public.establishments e
    join public.appointments a on a.establishment_id = e.id
    where a.status in ('confirmed', 'attendance_confirmed')
      and a.ends_at < p_now
      and private.local_date(a.ends_at - interval '1 microsecond', e.timezone) + 2 <= private.local_date(p_now, e.timezone)
      and e.status <> 'closed'
    -- The salon (FOR SHARE) with each appointment, and nothing of a salon
    -- being closed or edited right now (skipped until the next run): the
    -- job never waits for a salon while holding its appointments.
    for share of e skip locked
    for update of a skip locked
  loop
    update public.appointments
    set status = 'completed', closed_automatically = true, closed_at = p_now, closed_by = null
    where id = v_row.id;
    v_count := v_count + 1;
  end loop;

  -- 21h in the salon: what is still open, and when it closes by itself.
  for v_salon in
    select e.id, e.timezone, count(*) as n,
      array_agg(distinct private.local_date(a.ends_at - interval '1 microsecond', e.timezone)) as days
    from public.establishments e
    join public.appointments a on a.establishment_id = e.id
    where e.status = 'approved'
      and extract(hour from p_now at time zone e.timezone) = 21
      and a.status in ('confirmed', 'attendance_confirmed')
      and a.ends_at <= p_now
    group by e.id, e.timezone
  loop
    perform private.notify(
      'establishment_unclosed_summary', v_salon.id, null, null, null, p_now,
      jsonb_build_object(
        'count', v_salon.n,
        'days_label', (select string_agg(private.format_local_day(d), ', ' order by d) from unnest(v_salon.days) as d),
        'auto_close_label', (select private.format_local_day(min(d) + 1) from unnest(v_salon.days) as d)
      ),
      'unclosed:' || v_salon.id || ':' || private.local_date(p_now, v_salon.timezone),
      p_now
    );
  end loop;
  perform private.clear_audit_context();
  return v_count;
end;
$$;

create or replace function private.erase_agenda_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_capacity text := current_setting('horelia.actor_capacity', true);
  v_reason text := current_setting('horelia.audit_reason', true);
  v_row record;
begin
  -- Her times still to come are cancelled, as the system, and each salon is
  -- told (the trigger of the notices). The ones already started stay for the
  -- salon to close.
  perform private.set_audit_context('system', 'account_deleted');
  -- The salons of those times first (FOR SHARE, in the order of their ids),
  -- then the appointments: the order of the closing.
  perform 1 from public.establishments e
  where e.id in (
    select a.establishment_id from public.appointments a
    where a.client_profile_id = new.id and a.status in ('confirmed', 'attendance_confirmed') and a.starts_at > now()
  )
  order by e.id
  for share of e;
  for v_row in
    select a.id from public.appointments a
    where a.client_profile_id = new.id
      and a.status in ('confirmed', 'attendance_confirmed')
      and a.starts_at > now()
    for update
  loop
    perform private.release_appointment_blocks(v_row.id, now());
    update public.appointments
    set status = 'cancelled_by_client', cancelled_at = now(), cancelled_by = null
    where id = v_row.id;
  end loop;

  -- The note may hold health data: gone from every appointment of hers, in
  -- closed salons too.
  update public.appointments set note = null where client_profile_id = new.id and note is not null;
  update public.waitlist_entries set status = 'removed' where client_profile_id = new.id and status = 'active';
  delete from public.notifications where recipient_profile_id = new.id;
  delete from public.profile_notification_preferences where profile_id = new.id;

  perform set_config('horelia.actor_capacity', coalesce(v_capacity, ''), true);
  perform set_config('horelia.audit_reason', coalesce(v_reason, ''), true);
  return null;
end;
$$;

create or replace function private.join_waitlist_at(
  p_establishment_id uuid,
  p_lines jsonb,
  p_dates date[],
  p_periods public.day_period[],
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_tz text;
  v_today date;
  v_horizon int;
  v_day date;
  v_periods public.day_period[];
  v_ids uuid[] := '{}'::uuid[];
  v_id uuid;
  v_lines jsonb;
begin
  perform private.require_complete_profile(v_uid);
  v_tz := private.assert_bookable_establishment(p_establishment_id);
  select array_agg(distinct p order by p) into v_periods from unnest(p_periods) as p where p is not null;
  if v_periods is null then
    raise exception 'waitlist_periods_required';
  end if;
  -- Stored as resolved, never as sent: only the four keys of p_lines.
  select jsonb_agg(jsonb_build_object(
      'service_id', l.service_id, 'variant_id', l.variant_id,
      'addon_ids', to_jsonb(l.addon_ids), 'staff_member_id', l.staff_member_id
    ) order by l."position")
  into v_lines
  from private.resolve_booking_lines(p_establishment_id, p_lines) as l;

  v_today := private.local_date(p_now, v_tz);
  select r.horizon_days into v_horizon from public.establishment_booking_rules r where r.establishment_id = p_establishment_id;
  if p_dates is null or cardinality(p_dates) = 0 or cardinality(p_dates) > 31 then
    raise exception 'waitlist_date_invalid';
  end if;
  foreach v_day in array p_dates loop
    if v_day is null or v_day < v_today or v_day > v_today + v_horizon
      or private.is_closed_day(p_establishment_id, v_day)
      or not exists (
        select 1 from public.business_hours h
        where h.establishment_id = p_establishment_id and h.weekday = extract(isodow from v_day)
      ) then
      raise exception 'waitlist_date_invalid';
    end if;
  end loop;

  -- One join of hers at a time, so the caps below hold.
  perform private.lock_client(v_uid);
  -- The salon row FOR SHARE (as booking): a closing in progress makes the
  -- join wait and then refuse; a join in progress makes the closing wait,
  -- and the closing then removes the entry.
  perform private.lock_bookable_establishment(p_establishment_id);
  -- One entry per day; the same day again changes the request (idempotent).
  foreach v_day in array (select array_agg(distinct d order by d) from unnest(p_dates) as d) loop
    update public.waitlist_entries
    set lines = v_lines, periods = v_periods
    where client_profile_id = v_uid and establishment_id = p_establishment_id and local_date = v_day and status = 'active'
    returning id into v_id;
    if v_id is null then
      insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
      values (p_establishment_id, v_uid, v_day, v_periods, v_lines)
      returning id into v_id;
    end if;
    v_ids := v_ids || v_id;
    v_id := null;
  end loop;

  -- The caps of active entries of an account, in the salon and in all
  -- (abuse of the openings round); over one, nothing of this call stays.
  -- Only the live ones count: a past day no longer holds a place.
  if (select count(*) from public.waitlist_entries w
      where w.client_profile_id = v_uid and w.establishment_id = p_establishment_id and w.status = 'active'
        and not private.waitlist_is_expired(w, p_now))
     > (private.agenda_limits()).waitlist_per_salon then
    raise exception 'waitlist_limit_reached' using detail = (private.agenda_limits()).waitlist_per_salon::text;
  end if;
  if (select count(*) from public.waitlist_entries w
      where w.client_profile_id = v_uid and w.status = 'active' and not private.waitlist_is_expired(w, p_now))
     > (private.agenda_limits()).waitlist_total then
    raise exception 'waitlist_limit_reached' using detail = (private.agenda_limits()).waitlist_total::text;
  end if;

  return jsonb_build_object('entries', (
    select jsonb_agg(private.waitlist_item_json(w) order by w.local_date)
    from public.waitlist_entries w where w.id = any (v_ids)
  ));
end;
$$;

revoke execute on function private.lock_salon_share(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.my_appointment(uuid, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.cancel_by_establishment_at(uuid, text, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.close_appointment_at(uuid, public.close_outcome, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.auto_close_appointments(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.erase_agenda_of_profile() from public, anon, authenticated, service_role;
revoke execute on function private.join_waitlist_at(uuid, jsonb, date[], public.day_period[], timestamptz) from public, anon, authenticated, service_role;
