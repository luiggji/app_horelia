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
-- locking the appointment row (my_appointment FOR UPDATE), so a lock there
-- would invert the order of the closing (salon, then appointments) and could
-- deadlock. The rescheduling is already kept out by that row lock: a closing
-- first cancels the appointment, and the rescheduling, which waits for the
-- row, then finds it cancelled (invalid_appointment_status).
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
