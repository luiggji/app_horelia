-- Spec 005 (agenda and booking), migration M6: what the app of the client
-- calls (contracts/rpc-cliente.md): book, read, cancel, reschedule, confirm
-- attendance, the reminder lead, the waitlist and the notices. Every rule
-- with a clock is in a `private` function with p_now; the public one passes
-- now(). FR-012 to FR-021, FR-035 to FR-040, FR-043, FR-045, FR-051,
-- FR-055, FR-062; research R6, R7, R8, R16, R18.

-- ---------------------------------------------------------------------------
-- Who calls
-- ---------------------------------------------------------------------------

-- A signed-in person, or 42501.
create function private.require_signed_in()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return v_uid;
end;
$$;

-- The complete sign-up of spec 003 (FR-019): name and WhatsApp, account not
-- deleted.
create function private.require_complete_profile(p_profile_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.assert_profile_active(p_profile_id);
  if not exists (
    select 1 from public.profiles p
    where p.id = p_profile_id and p.full_name is not null and p.phone_e164 is not null and p.deleted_at is null
  ) then
    raise exception 'profile_incomplete';
  end if;
end;
$$;

-- One booking at a time per client (research R6): two confirmations of the
-- same account (two phones, a double tap that got through) go one after the
-- other, and the second sees the first in the limit and the overlap.
create function private.lock_client(p_profile_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select pg_advisory_xact_lock(hashtextextended('agenda:client:' || p_profile_id::text, 0));
$$;

-- ---------------------------------------------------------------------------
-- The shapes the app reads (contracts/rpc-cliente.md)
-- ---------------------------------------------------------------------------

create function private.place_address_line(p_establishment public.establishments)
returns text
language sql
immutable
set search_path = ''
as $$
  select nullif(concat_ws(' · ',
    nullif(concat_ws(', ', p_establishment.street, p_establishment.street_number), ''),
    p_establishment.district
  ), '');
$$;

create function private.appointment_json(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', a.id,
    'display_status', private.display_status(a, p_now),
    'starts_at', a.starts_at,
    'ends_at', a.ends_at,
    'timezone', e.timezone,
    'place', jsonb_build_object(
      'id', e.id,
      'slug', e.slug,
      'name', e.name,
      'initials', coalesce(e.initials, private.suggest_initials(e.name)),
      'accent_color', e.accent_color,
      'logo_path', e.logo_path,
      -- The full address, also of whoever goes to the client: she booked
      -- (FR-047 of 004).
      'address_line', private.place_address_line(e),
      'whatsapp_e164', e.whatsapp_e164,
      'accepts_bookings', e.status = 'approved'
    ),
    'services', coalesce((
      select jsonb_agg(jsonb_build_object(
        'name', i.service_name,
        'variant_name', i.variant_name,
        'addon_names', to_jsonb(i.addon_names),
        'starts_at', i.starts_at,
        'duration_minutes', i.duration_minutes,
        'price_cents', i.price_cents,
        'price_mode', i.price_mode,
        'professional_id', i.staff_member_id,
        'professional_name', s.display_name,
        'image_path', private.service_image_path(i.service_id)
      ) order by i.position)
      from public.appointment_items i
      join public.staff_members s on s.id = i.staff_member_id
      where i.appointment_id = a.id
    ), '[]'::jsonb),
    'total_cents', a.total_cents,
    'free_cancel_until', a.starts_at - make_interval(hours => a.cancel_notice_hours),
    'cancel_notice_hours', a.cancel_notice_hours,
    'reminder_lead', a.reminder_lead,
    'attendance_requested', a.status = 'confirmed' and p_now >= a.starts_at - interval '24 hours' and p_now < a.starts_at,
    'late_reschedule_available', not a.late_reschedule_used,
    'note', a.note,
    'rating', null
  )
  from public.appointments a
  join public.establishments e on e.id = a.establishment_id
  where a.id = p_appointment_id;
$$;

-- WaitlistItem: the names of the services joined with " e ", and the
-- professional when every line asked for the same one.
create function private.waitlist_item_json(p_entry public.waitlist_entries)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_entry.id,
    'place_name', e.name,
    'service_name', (
      select string_agg(s.name, ' e ' order by l.n)
      from jsonb_array_elements(p_entry.lines) with ordinality as l (line, n)
      join public.services s on s.id = nullif(l.line ->> 'service_id', '')::uuid
    ),
    'local_date', p_entry.local_date,
    'timezone', e.timezone,
    'periods', to_jsonb(p_entry.periods),
    'professional_name', (
      select case when count(distinct l.line ->> 'staff_member_id') = 1
          and bool_and(l.line ->> 'staff_member_id' is not null)
        then max(m.display_name) end
      from jsonb_array_elements(p_entry.lines) as l (line)
      left join public.staff_members m on m.id = nullif(l.line ->> 'staff_member_id', '')::uuid
    )
  )
  from public.establishments e
  where e.id = p_entry.establishment_id;
$$;

-- The lines of an appointment for the free times of a reschedule: the same
-- services and professionals (Q8, research R7).
create function private.appointment_lines(p_appointment_id uuid)
returns private.booking_line[]
language sql
stable
security definer
set search_path = ''
as $$
  select array_agg(row(
    i.position, i.service_id, i.variant_id, i.addon_ids, i.service_name, i.variant_name, i.addon_names,
    i.price_mode, i.price_cents, i.duration_minutes, i.buffer_after_minutes, i.staff_member_id,
    array[i.staff_member_id], (extract(epoch from i.starts_at - a.starts_at) / 60)::int
  )::private.booking_line order by i.position)
  from public.appointment_items i
  join public.appointments a on a.id = i.appointment_id
  where i.appointment_id = p_appointment_id;
$$;

-- The blocks of an appointment from its items: one per service, and the
-- cleaning after the last service of each professional (Q8, research R2).
create function private.write_appointment_blocks(p_appointment_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, appointment_id, appointment_item_id, created_by)
  select i.establishment_id, i.staff_member_id, tstzrange(i.starts_at, i.ends_at, '[)'), 'appointment'::public.agenda_block_kind, i.appointment_id, i.id,
    (select auth.uid())
  from public.appointment_items i
  where i.appointment_id = p_appointment_id
  union all
  select x.establishment_id, x.staff_member_id,
    tstzrange(x.ends_at, x.ends_at + make_interval(mins => x.buffer_after_minutes), '[)'), 'buffer'::public.agenda_block_kind, x.appointment_id, x.id,
    (select auth.uid())
  from (
    select distinct on (i.staff_member_id) i.*
    from public.appointment_items i
    where i.appointment_id = p_appointment_id
    order by i.staff_member_id, i.position desc
  ) as x
  where x.buffer_after_minutes > 0;
$$;

create function private.release_appointment_blocks(p_appointment_id uuid, p_at timestamptz)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.agenda_blocks
  set active = false, released_at = p_at, released_by = (select auth.uid())
  where appointment_id = p_appointment_id and active;
$$;

-- Another open appointment of the client at the same time, in any salon.
create function private.client_overlap(
  p_profile_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_except uuid default null
)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select a.id from public.appointments a
  where a.client_profile_id = p_profile_id
    and a.status in ('confirmed', 'attendance_confirmed')
    and a.starts_at < p_ends_at and p_starts_at < a.ends_at
    and a.id is distinct from p_except
  order by a.starts_at
  limit 1;
$$;

-- ---------------------------------------------------------------------------
-- Book (research R6)
-- ---------------------------------------------------------------------------

create function private.book_appointment_at(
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
  v_tz := private.assert_bookable_establishment(p_establishment_id);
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

-- p_request_id comes before p_note: Postgres does not take a parameter
-- without default after one with default. The app calls by name.
create function public.book_appointment(
  p_establishment_id uuid,
  p_lines jsonb,
  p_starts_at timestamptz,
  p_request_id uuid,
  p_note text default null,
  p_waitlist_entry_id uuid default null
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.book_appointment_at(p_establishment_id, p_lines, p_starts_at, p_request_id, p_note, p_waitlist_entry_id, now());
$$;

-- ---------------------------------------------------------------------------
-- Read (FR-055)
-- ---------------------------------------------------------------------------

create function private.my_appointment(p_appointment_id uuid, p_lock boolean default false)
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

create function private.list_my_appointments_at(p_scope text, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  if p_scope = 'upcoming' then
    return jsonb_build_object(
      'appointments', coalesce((
        select jsonb_agg(private.appointment_json(a.id, p_now) order by a.starts_at)
        from public.appointments a
        where a.client_profile_id = v_uid
          and a.status in ('confirmed', 'attendance_confirmed') and a.ends_at > p_now
      ), '[]'::jsonb),
      'waitlist', coalesce((
        select jsonb_agg(private.waitlist_item_json(w) order by w.local_date, w.created_at)
        from public.waitlist_entries w
        where w.client_profile_id = v_uid and w.status = 'active' and not private.waitlist_is_expired(w, p_now)
      ), '[]'::jsonb)
    );
  elsif p_scope = 'past' then
    return jsonb_build_object(
      'appointments', coalesce((
        select jsonb_agg(private.appointment_json(a.id, p_now) order by a.starts_at desc)
        from public.appointments a
        where a.client_profile_id = v_uid
          and not (a.status in ('confirmed', 'attendance_confirmed') and a.ends_at > p_now)
      ), '[]'::jsonb)
    );
  end if;
  raise exception 'invalid_scope';
end;
$$;

create function public.list_my_appointments(p_scope text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.list_my_appointments_at(p_scope, now());
$$;

create function public.get_my_appointment(p_appointment_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.my_appointment(p_appointment_id);
  return private.appointment_json(p_appointment_id, now());
end;
$$;

-- ---------------------------------------------------------------------------
-- Cancel (FR-035; research R8): before the start; after the deadline only
-- with p_accept_late, with no penalty.
-- ---------------------------------------------------------------------------

create function private.cancel_appointment_at(
  p_appointment_id uuid,
  p_reason public.cancel_reason,
  p_accept_late boolean,
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments := private.my_appointment(p_appointment_id, true);
  v_late boolean;
begin
  if v_row.status = 'cancelled_by_client' then
    return private.appointment_json(v_row.id, p_now);
  end if;
  if v_row.status not in ('confirmed', 'attendance_confirmed') or p_now >= v_row.starts_at then
    raise exception 'invalid_appointment_status';
  end if;
  v_late := p_now > v_row.starts_at - make_interval(hours => v_row.cancel_notice_hours);
  if v_late and not coalesce(p_accept_late, false) then
    raise exception 'cancel_notice_passed';
  end if;

  perform private.set_audit_context('client');
  perform private.release_appointment_blocks(v_row.id, p_now);
  update public.appointments
  set status = 'cancelled_by_client', cancellation_reason = p_reason, cancelled_late = v_late,
    cancelled_at = p_now, cancelled_by = v_row.client_profile_id
  where id = v_row.id;
  perform private.clear_audit_context();
  return private.appointment_json(v_row.id, p_now);
end;
$$;

create function public.cancel_appointment(
  p_appointment_id uuid,
  p_reason public.cancel_reason default null,
  p_accept_late boolean default false
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.cancel_appointment_at(p_appointment_id, p_reason, p_accept_late, now());
$$;

-- ---------------------------------------------------------------------------
-- Reschedule (FR-037 to FR-039; research R7)
-- ---------------------------------------------------------------------------

-- The appointment can still move: open, not started, salon approved, the
-- one late reschedule not used up once the deadline passed, and every
-- service still bookable with its professional still active, as a new
-- booking would require (FR-037).
create function private.assert_reschedulable(p_row public.appointments, p_now timestamptz)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
begin
  if p_row.status not in ('confirmed', 'attendance_confirmed') or p_now >= p_row.starts_at then
    raise exception 'invalid_appointment_status';
  end if;
  if p_row.late_reschedule_used and p_now > p_row.starts_at - make_interval(hours => p_row.cancel_notice_hours) then
    raise exception 'late_reschedule_used';
  end if;
  v_tz := private.assert_bookable_establishment(p_row.establishment_id);
  if exists (
    select 1 from public.appointment_items i
    where i.appointment_id = p_row.id and not private.is_bookable_service(i.service_id)
  ) then
    raise exception 'service_unavailable';
  end if;
  if exists (
    select 1 from public.appointment_items i
    join public.staff_members s on s.id = i.staff_member_id
    where i.appointment_id = p_row.id and not s.active
  ) then
    raise exception 'professional_unavailable';
  end if;
  return v_tz;
end;
$$;

create function private.reschedule_month_at(p_appointment_id uuid, p_year int, p_month int, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments := private.my_appointment(p_appointment_id);
begin
  perform private.assert_reschedulable(v_row, p_now);
  return private.availability_month(
    v_row.establishment_id, private.appointment_lines(v_row.id), p_year, p_month, p_now, v_row.id
  );
end;
$$;

create function private.reschedule_slots_at(p_appointment_id uuid, p_date date, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments := private.my_appointment(p_appointment_id);
  v_tz text;
begin
  if p_date is null then
    raise exception 'invalid_period';
  end if;
  v_tz := private.assert_reschedulable(v_row, p_now);
  return jsonb_build_object(
    'date', p_date,
    'timezone', v_tz,
    'slots', coalesce((
      select jsonb_agg(s.starts_at order by s.starts_at)
      from private.compute_slots(v_row.establishment_id, private.appointment_lines(v_row.id), p_date, p_date, p_now, v_row.id) as s
    ), '[]'::jsonb)
  );
end;
$$;

create function public.get_reschedule_month(p_appointment_id uuid, p_year int, p_month int)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.reschedule_month_at(p_appointment_id, p_year, p_month, now());
$$;

create function public.get_reschedule_slots(p_appointment_id uuid, p_date date)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.reschedule_slots_at(p_appointment_id, p_date, now());
$$;

create function private.reschedule_appointment_at(
  p_appointment_id uuid,
  p_starts_at timestamptz,
  p_accept_late boolean,
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_row public.appointments;
  v_tz text;
  v_late boolean;
  v_delta interval;
  v_overlap uuid;
begin
  if p_starts_at is null then
    raise exception 'invalid_period';
  end if;
  perform private.lock_client(v_uid);
  v_row := private.my_appointment(p_appointment_id, true);
  -- The same start again changes nothing.
  if p_starts_at = v_row.starts_at and v_row.status in ('confirmed', 'attendance_confirmed') then
    return private.appointment_json(v_row.id, p_now);
  end if;
  v_tz := private.assert_reschedulable(v_row, p_now);

  v_late := p_now > v_row.starts_at - make_interval(hours => v_row.cancel_notice_hours);
  if v_late and not coalesce(p_accept_late, false) then
    raise exception 'reschedule_notice_passed';
  end if;

  if not exists (
    select 1 from private.compute_slots(
      v_row.establishment_id, private.appointment_lines(v_row.id),
      private.local_date(p_starts_at, v_tz), private.local_date(p_starts_at, v_tz), p_now, v_row.id
    ) as s
    where s.starts_at = p_starts_at
  ) then
    raise exception 'slot_unavailable';
  end if;

  v_delta := p_starts_at - v_row.starts_at;
  v_overlap := private.client_overlap(v_uid, p_starts_at, v_row.ends_at + v_delta, v_row.id);
  if v_overlap is not null then
    raise exception 'client_overlap' using detail = v_overlap::text;
  end if;

  perform private.set_audit_context('client');
  -- The old blocks out and the new ones in, in one go: if the new time was
  -- taken meanwhile, nothing changes and she keeps the old one (FR-037).
  begin
    perform private.release_appointment_blocks(v_row.id, p_now);
    update public.appointment_items
    set starts_at = starts_at + v_delta, ends_at = ends_at + v_delta
    where appointment_id = v_row.id;
    update public.appointments
    set starts_at = p_starts_at,
      ends_at = ends_at + v_delta,
      status = 'confirmed',
      attendance_confirmed_at = null,
      late_reschedule_used = late_reschedule_used or v_late,
      rescheduled_late_at = case when v_late then p_now else rescheduled_late_at end
    where id = v_row.id;
    perform private.write_appointment_blocks(v_row.id);
  exception
    when exclusion_violation then
      raise exception 'slot_unavailable';
  end;
  perform private.clear_audit_context();
  return private.appointment_json(v_row.id, p_now);
end;
$$;

create function public.reschedule_appointment(
  p_appointment_id uuid,
  p_starts_at timestamptz,
  p_accept_late boolean default false
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.reschedule_appointment_at(p_appointment_id, p_starts_at, p_accept_late, now());
$$;

-- ---------------------------------------------------------------------------
-- Attendance (Q3, FR-051): from 24 h before the start until the start
-- ---------------------------------------------------------------------------

create function private.confirm_attendance_at(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments := private.my_appointment(p_appointment_id, true);
begin
  if v_row.status = 'attendance_confirmed' then
    return private.appointment_json(v_row.id, p_now);
  end if;
  if v_row.status <> 'confirmed' or p_now >= v_row.starts_at then
    raise exception 'invalid_appointment_status';
  end if;
  if p_now < v_row.starts_at - interval '24 hours' then
    raise exception 'attendance_not_open';
  end if;
  perform private.set_audit_context('client');
  update public.appointments set status = 'attendance_confirmed', attendance_confirmed_at = p_now where id = v_row.id;
  perform private.clear_audit_context();
  return private.appointment_json(v_row.id, p_now);
end;
$$;

create function public.confirm_attendance(p_appointment_id uuid)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.confirm_attendance_at(p_appointment_id, now());
$$;

-- ---------------------------------------------------------------------------
-- The reminder lead (FR-045, CLI-46, CLI-62)
-- ---------------------------------------------------------------------------

create function public.set_appointment_reminder(p_appointment_id uuid, p_lead public.reminder_lead)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments := private.my_appointment(p_appointment_id, true);
begin
  if p_lead is null then
    raise exception 'invalid_reminder_lead';
  end if;
  if v_row.status not in ('confirmed', 'attendance_confirmed') or now() >= v_row.starts_at then
    raise exception 'invalid_appointment_status';
  end if;
  perform private.set_audit_context('client');
  update public.appointments set reminder_lead = p_lead where id = v_row.id;
  perform private.clear_audit_context();
  return private.appointment_json(v_row.id, now());
end;
$$;

create function public.get_notification_preferences()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object('reminder_lead', coalesce((
    select p.reminder_lead from public.profile_notification_preferences p where p.profile_id = private.require_signed_in()
  ), 'hours_24'));
$$;

create function public.save_notification_preferences(p_reminder_lead public.reminder_lead)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  perform private.assert_profile_active(v_uid);
  if p_reminder_lead is null then
    raise exception 'invalid_reminder_lead';
  end if;
  insert into public.profile_notification_preferences (profile_id, reminder_lead)
  values (v_uid, p_reminder_lead)
  on conflict (profile_id) do update set reminder_lead = excluded.reminder_lead;
  return jsonb_build_object('reminder_lead', p_reminder_lead);
end;
$$;

-- The channels on (research R18): the app changes its texts with no new
-- board.
create function public.get_notification_channels()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'in_app', true,
    'email', coalesce(bool_or(c.enabled) filter (where c.channel = 'email'), false),
    'whatsapp', coalesce(bool_or(c.enabled) filter (where c.channel = 'whatsapp'), false),
    'push', coalesce(bool_or(c.enabled) filter (where c.channel = 'push'), false)
  )
  from private.notification_channels c;
$$;

-- ---------------------------------------------------------------------------
-- Notices of the client (CLI-51)
-- ---------------------------------------------------------------------------

create function private.list_my_notifications_at(p_limit int, p_before timestamptz, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(x.item order by x.delivered_at desc, x.id), '[]'::jsonb)
  from (
    select n.id, n.delivered_at, jsonb_build_object(
      'id', n.id,
      'kind', n.kind,
      'title', n.title,
      'body', n.body,
      'delivered_at', n.delivered_at,
      'timezone', e.timezone,
      'read', n.read_at is not null,
      'place_slug', e.slug,
      'appointment_id', n.appointment_id,
      'has_offer', n.kind = 'waitlist_opening' and exists (
        select 1 from public.waitlist_entries w
        where w.id = n.waitlist_entry_id and w.status = 'active' and not private.waitlist_is_expired(w, p_now)
      )
    ) as item
    from public.notifications n
    join public.establishments e on e.id = n.establishment_id
    where n.audience = 'client'
      and n.recipient_profile_id = private.require_signed_in()
      and n.status = 'delivered'
      and (p_before is null or n.delivered_at < p_before)
    order by n.delivered_at desc, n.id
    limit least(greatest(coalesce(p_limit, 50), 1), 100)
  ) as x;
$$;

create function public.list_my_notifications(p_limit int default 50, p_before timestamptz default null)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.list_my_notifications_at(p_limit, p_before, now());
$$;

create function public.count_my_unread_notifications()
returns int
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::int from public.notifications n
  where n.audience = 'client' and n.recipient_profile_id = private.require_signed_in()
    and n.status = 'delivered' and n.read_at is null;
$$;

create function public.mark_notification_read(p_notification_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  if not exists (
    select 1 from public.notifications n
    where n.id = p_notification_id and n.audience = 'client' and n.recipient_profile_id = v_uid and n.status = 'delivered'
  ) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  update public.notifications set read_at = now()
  where id = p_notification_id and read_at is null;
end;
$$;

create function public.mark_all_notifications_read()
returns void
language sql
security definer
set search_path = ''
as $$
  update public.notifications set read_at = now()
  where audience = 'client' and recipient_profile_id = private.require_signed_in()
    and status = 'delivered' and read_at is null;
$$;

-- ---------------------------------------------------------------------------
-- Waitlist (FR-040 to FR-044; research R16)
-- ---------------------------------------------------------------------------

create function private.join_waitlist_at(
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

create function public.join_waitlist(
  p_establishment_id uuid,
  p_lines jsonb,
  p_dates date[],
  p_periods public.day_period[]
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.join_waitlist_at(p_establishment_id, p_lines, p_dates, p_periods, now());
$$;

-- Leaving again, or leaving an expired entry, is not an error.
create function public.leave_waitlist(p_entry_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  if not exists (select 1 from public.waitlist_entries w where w.id = p_entry_id and w.client_profile_id = v_uid) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  update public.waitlist_entries set status = 'left' where id = p_entry_id and status = 'active';
end;
$$;

-- "Quero a vaga" (CLI-51): the request of the offer, or expired.
create function private.waitlist_offer_at(p_notification_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_entry public.waitlist_entries;
begin
  if not exists (
    select 1 from public.notifications n
    where n.id = p_notification_id and n.audience = 'client' and n.recipient_profile_id = v_uid
      and n.status = 'delivered' and n.kind = 'waitlist_opening'
  ) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select w.* into v_entry
  from public.notifications n
  join public.waitlist_entries w on w.id = n.waitlist_entry_id
  where n.id = p_notification_id;
  -- An entry already cleaned up (a past day, after 90 days) is expired too.
  if v_entry.id is null or v_entry.status <> 'active' or private.waitlist_is_expired(v_entry, p_now) then
    return jsonb_build_object('status', 'expired');
  end if;
  -- `date` is the local day in the salon's zone; local_date is the same
  -- value, kept for readers of the first shape.
  return (
    select jsonb_build_object(
      'status', 'open',
      'entry_id', v_entry.id,
      'establishment_id', v_entry.establishment_id,
      'slug', e.slug,
      'timezone', e.timezone,
      'lines', v_entry.lines,
      'date', v_entry.local_date,
      'local_date', v_entry.local_date,
      'periods', to_jsonb(v_entry.periods)
    )
    from public.establishments e where e.id = v_entry.establishment_id
  );
end;
$$;

create function public.get_waitlist_offer(p_notification_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.waitlist_offer_at(p_notification_id, now());
$$;

-- ---------------------------------------------------------------------------
-- Grants: signed-in people only (contracts/policies.md)
-- ---------------------------------------------------------------------------

grant execute on function public.book_appointment(uuid, jsonb, timestamptz, uuid, text, uuid) to authenticated;
grant execute on function public.list_my_appointments(text) to authenticated;
grant execute on function public.get_my_appointment(uuid) to authenticated;
grant execute on function public.cancel_appointment(uuid, public.cancel_reason, boolean) to authenticated;
grant execute on function public.get_reschedule_month(uuid, int, int) to authenticated;
grant execute on function public.get_reschedule_slots(uuid, date) to authenticated;
grant execute on function public.reschedule_appointment(uuid, timestamptz, boolean) to authenticated;
grant execute on function public.confirm_attendance(uuid) to authenticated;
grant execute on function public.set_appointment_reminder(uuid, public.reminder_lead) to authenticated;
grant execute on function public.get_notification_preferences() to authenticated;
grant execute on function public.save_notification_preferences(public.reminder_lead) to authenticated;
grant execute on function public.get_notification_channels() to authenticated;
grant execute on function public.list_my_notifications(int, timestamptz) to authenticated;
grant execute on function public.count_my_unread_notifications() to authenticated;
grant execute on function public.mark_notification_read(uuid) to authenticated;
grant execute on function public.mark_all_notifications_read() to authenticated;
grant execute on function public.join_waitlist(uuid, jsonb, date[], public.day_period[]) to authenticated;
grant execute on function public.leave_waitlist(uuid) to authenticated;
grant execute on function public.get_waitlist_offer(uuid) to authenticated;
