-- Spec 006 (push on Android and preferences), migration M3: the channel push
-- in the queue of the notices of spec 005 (ADR-0030). Which deliveries are
-- born now follows the type of the notice, the preferences of the client and
-- her devices; the claim checks each push again right before it goes, and
-- hands the sending function the devices and the short data of the push,
-- never the full text (Q7). The e-mail respects the new preferences (Q4).
-- US-060, US-064; FR-001 to FR-006, FR-010, FR-028, FR-032, FR-033, FR-035,
-- FR-036; research R6, R15. The claim holds a push inside the quiet hours
-- until 8h (security review, finding 1).

-- ---------------------------------------------------------------------------
-- What goes by push (Q1): the reminder, the cancel by the salon and the
-- waitlist opening. "Horário confirmado" stays in the list and the e-mail.
-- ---------------------------------------------------------------------------

create function private.push_kinds()
returns public.notification_kind[]
language sql
immutable
security definer
set search_path = ''
as $$
  select array[
    'appointment_reminder', 'appointment_cancelled_by_establishment', 'waitlist_opening'
  ]::public.notification_kind[];
$$;

-- An instant as text in UTC, as the links and the phone read it (FR-028).
create function private.utc_text(p_at timestamptz)
returns text
language sql
immutable
set search_path = ''
as $$
  select to_char(p_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
$$;

-- The short data of a push (data-model.md, "Dados curtos do push"): the
-- kind, the salon, its time zone, the start (or the day and period of the
-- opening) and when the push stops being worth showing. Never the services,
-- who serves, the address nor the note (Q7, FR-003). Every instant in UTC.
create function private.push_data(p_notification public.notifications)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_name text;
  v_starts timestamptz;
  v_day date;
  v_out jsonb;
begin
  select e.timezone, e.name into v_tz, v_name from public.establishments e where e.id = p_notification.establishment_id;
  v_out := jsonb_build_object(
    'notification_id', p_notification.id,
    'kind', p_notification.kind,
    'establishment_name', coalesce(nullif(p_notification.payload ->> 'establishment_name', ''), v_name),
    'timezone', v_tz
  );
  if p_notification.kind in ('appointment_reminder', 'appointment_cancelled_by_establishment') then
    v_starts := (p_notification.payload ->> 'starts_at')::timestamptz;
    v_out := v_out || jsonb_build_object(
      'appointment_id', p_notification.appointment_id,
      'starts_at', private.utc_text(v_starts),
      'expires_at', private.utc_text(v_starts)
    );
    if p_notification.kind = 'appointment_reminder' then
      -- "Você vem?" while the attendance is not confirmed, at the moment.
      v_out := v_out || jsonb_build_object('ask_attendance', coalesce(
        (select a.status = 'confirmed' from public.appointments a where a.id = p_notification.appointment_id),
        coalesce((p_notification.payload ->> 'ask_attendance')::boolean, false)
      ));
    end if;
  elsif p_notification.kind = 'waitlist_opening' then
    v_day := (p_notification.payload ->> 'local_date')::date;
    v_out := v_out || jsonb_build_object(
      'local_date', to_char(v_day, 'YYYY-MM-DD'),
      'period_label', p_notification.payload ->> 'period_label',
      -- The end of the day of the opening in the time zone of the salon.
      'expires_at', private.utc_text(private.local_day_start(v_day + 1, v_tz))
    );
  end if;
  return jsonb_strip_nulls(v_out);
end;
$$;

-- ---------------------------------------------------------------------------
-- Delivering a notice: the same moment and the same text as spec 005, and
-- one delivery per outside channel by the table of data-model.md ("Que
-- envios nascem"). Without a device, the push is born skipped (no_device).
-- ---------------------------------------------------------------------------

create or replace function private.deliver_notification(p_notification_id uuid, p_now timestamptz)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.notifications;
  v_tz text;
  v_text record;
  v_payload jsonb;
  v_prefs jsonb;
  v_kind_on boolean;
  v_has_device boolean;
begin
  select * into v_row from public.notifications n where n.id = p_notification_id and n.status = 'scheduled' for update;
  if v_row.id is null then
    return;
  end if;
  select e.timezone into v_tz from public.establishments e where e.id = v_row.establishment_id;
  v_payload := v_row.payload;
  -- "Você vem?" while the attendance is not confirmed (Q3).
  if v_row.kind = 'appointment_reminder' then
    v_payload := v_payload || jsonb_build_object('ask_attendance', exists (
      select 1 from public.appointments a where a.id = v_row.appointment_id and a.status = 'confirmed'
    ));
  end if;
  v_text := private.notification_text(v_row.kind, v_payload, v_tz);
  update public.notifications
  set status = 'delivered', delivered_at = p_now, title = v_text.title, body = v_text.body, payload = v_payload
  where id = v_row.id;

  if v_row.audience = 'client' then
    v_prefs := private.notification_preferences_of(v_row.recipient_profile_id);
    v_kind_on := case when v_row.kind = 'waitlist_opening' then (v_prefs ->> 'waitlist_opening')::boolean else true end;
  end if;

  -- E-mail: the salon always; the client with her e-mail and the type on.
  if exists (select 1 from private.notification_channels c where c.channel = 'email' and c.enabled)
    and (v_row.audience = 'establishment' or ((v_prefs ->> 'email')::boolean and v_kind_on)) then
    insert into public.notification_deliveries (notification_id, establishment_id, channel, next_attempt_at)
    values (v_row.id, v_row.establishment_id, 'email', p_now)
    on conflict (notification_id, channel) do nothing;
  end if;

  -- Push: a client, a type of Q1, her push and the type on.
  if exists (select 1 from private.notification_channels c where c.channel = 'push' and c.enabled)
    and v_row.audience = 'client'
    and v_row.kind = any (private.push_kinds())
    and (v_prefs ->> 'push')::boolean and v_kind_on then
    v_has_device := exists (select 1 from public.push_devices d where d.profile_id = v_row.recipient_profile_id);
    insert into public.notification_deliveries (notification_id, establishment_id, channel, next_attempt_at, status, last_error_code)
    values (
      v_row.id, v_row.establishment_id, 'push', p_now,
      case when v_has_device then 'queued' else 'skipped' end::public.delivery_status,
      case when v_has_device then null else 'no_device' end
    )
    on conflict (notification_id, channel) do nothing;
  end if;
  -- WhatsApp: never in this slice.
end;
$$;

-- ---------------------------------------------------------------------------
-- The claim (service role): the same order and locks as spec 005, with the
-- checks of data-model.md ("O que o envio confere antes de mandar") and the
-- clock as p_now.
-- ---------------------------------------------------------------------------

-- Why a delivery must not go out now, or null. In the order of data-model.md.
create function private.delivery_skip_reason(
  p_notification public.notifications,
  p_channel public.delivery_channel,
  p_now timestamptz
)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_prefs jsonb;
  v_kind_on boolean;
  v_data jsonb;
  v_appointment public.appointments;
  v_entry public.waitlist_entries;
begin
  if p_channel = 'push'
    and not exists (select 1 from private.notification_channels c where c.channel = 'push' and c.enabled) then
    return 'not_configured';
  end if;
  if p_notification.audience <> 'client' then
    return null;
  end if;
  if not exists (
    select 1 from public.profiles p where p.id = p_notification.recipient_profile_id and p.deleted_at is null
  ) then
    return 'account_deleted';
  end if;

  v_prefs := private.notification_preferences_of(p_notification.recipient_profile_id);
  v_kind_on := case when p_notification.kind = 'waitlist_opening'
    then (v_prefs ->> 'waitlist_opening')::boolean else true end;
  if not v_kind_on
    or (p_channel = 'push' and not (v_prefs ->> 'push')::boolean)
    or (p_channel = 'email' and not (v_prefs ->> 'email')::boolean) then
    return 'preference_off';
  end if;

  if p_channel <> 'push' then
    return null;
  end if;

  if p_notification.kind = 'appointment_reminder' then
    select * into v_appointment from public.appointments a where a.id = p_notification.appointment_id;
    -- The time changed situation, or was moved: only the reminder of the
    -- new time goes (spec 005, FR-047).
    if v_appointment.id is null
      or v_appointment.status not in ('confirmed', 'attendance_confirmed')
      or v_appointment.starts_at is distinct from (p_notification.payload ->> 'starts_at')::timestamptz then
      return 'stale';
    end if;
  elsif p_notification.kind = 'waitlist_opening' then
    select * into v_entry from public.waitlist_entries w where w.id = p_notification.waitlist_entry_id;
    if v_entry.id is null or v_entry.status <> 'active' then
      return 'stale';
    end if;
  end if;

  v_data := private.push_data(p_notification);
  if (v_data ->> 'expires_at') is null or (v_data ->> 'expires_at')::timestamptz <= p_now then
    return 'expired';
  end if;

  if not exists (select 1 from public.push_devices d where d.profile_id = p_notification.recipient_profile_id) then
    return 'no_device';
  end if;
  return null;
end;
$$;

-- The quiet hours at the claim (FR-036): a push still in the queue inside
-- 21h to 8h of the salon (a retry, the function stopped, the reaper) waits
-- until 8h, unless it is about a time of the same local day, as when the
-- notice is born (spec 005, quiet_hours_adjust). The reminder has no such
-- exception (research R15: it never goes in the night); if its time already
-- started at 8h, the checks of the claim skip it. Returns when it may go,
-- or null when it may go now.
create function private.push_quiet_until(p_notification public.notifications, p_now timestamptz)
returns timestamptz
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_local time;
  v_today date;
  v_event_day date;
begin
  select e.timezone into v_tz from public.establishments e where e.id = p_notification.establishment_id;
  v_local := (p_now at time zone v_tz)::time;
  if v_local < (private.agenda_limits()).quiet_starts and v_local >= (private.agenda_limits()).quiet_ends then
    return null;
  end if;
  v_today := private.local_date(p_now, v_tz);
  v_event_day := case
    when p_notification.kind = 'waitlist_opening' then (p_notification.payload ->> 'local_date')::date
    when p_notification.payload ? 'starts_at'
      then private.local_date((p_notification.payload ->> 'starts_at')::timestamptz, v_tz)
  end;
  if v_event_day = v_today and p_notification.kind <> 'appointment_reminder' then
    return null;
  end if;
  return private.local_bound(
    v_today + case when v_local >= (private.agenda_limits()).quiet_starts then 1 else 0 end,
    (private.agenda_limits()).quiet_ends, v_tz
  );
end;
$$;

create function private.claim_notification_deliveries_at(p_limit int, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_item record;
  v_notification public.notifications;
  v_cap int;
  v_used int;
  v_address text;
  v_reason text;
  v_hold timestamptz;
  v_out jsonb := '[]'::jsonb;
begin
  for v_item in
    select d.id, d.channel, d.notification_id, d.attempts, n.kind, n.audience, n.payload, n.title, n.establishment_id
    from public.notification_deliveries d
    join public.notifications n on n.id = d.notification_id
    where d.status = 'queued' and d.next_attempt_at <= p_now
    order by random()
    limit least(greatest(coalesce(p_limit, 20), 1), 50)
    for update of d skip locked
  loop
    select * into v_notification from public.notifications n where n.id = v_item.notification_id;

    v_reason := private.delivery_skip_reason(v_notification, v_item.channel, p_now);
    if v_reason is not null then
      update public.notification_deliveries set status = 'skipped', last_error_code = v_reason where id = v_item.id;
      continue;
    end if;

    -- A push inside the quiet hours goes back to the queue for 8h, with no
    -- attempt spent. The e-mail keeps spec 005.
    if v_item.channel = 'push' then
      v_hold := private.push_quiet_until(v_notification, p_now);
      if v_hold is not null then
        update public.notification_deliveries set next_attempt_at = v_hold where id = v_item.id;
        continue;
      end if;
    end if;

    -- The daily cap of a channel (e-mail: 80), counted per channel.
    select c.daily_cap into v_cap from private.notification_channels c where c.channel = v_item.channel::text;
    select count(*) into v_used from public.notification_deliveries x
    where x.channel = v_item.channel and x.status in ('sending', 'sent') and x.updated_at >= date_trunc('day', p_now);
    if v_cap is not null and v_used >= v_cap then
      update public.notification_deliveries set status = 'skipped', last_error_code = 'daily_cap' where id = v_item.id;
      continue;
    end if;

    if v_item.channel = 'push' then
      update public.notification_deliveries set status = 'sending' where id = v_item.id;
      v_out := v_out || jsonb_build_object(
        'delivery_id', v_item.id,
        'channel', v_item.channel,
        'kind', v_item.kind,
        'audience', v_item.audience,
        'attempts', v_item.attempts,
        'to', null,
        'payload', null,
        'title', null,
        'timezone', (select e.timezone from public.establishments e where e.id = v_item.establishment_id),
        'devices', (
          select coalesce(jsonb_agg(jsonb_build_object('device_id', d.id, 'token', d.token)
            order by d.last_seen_at desc, d.id), '[]'::jsonb)
          from public.push_devices d where d.profile_id = v_notification.recipient_profile_id
        ),
        'push', private.push_data(v_notification)
      );
      continue;
    end if;

    v_address := private.delivery_address(v_notification, v_item.channel);
    if v_item.channel = 'email' and v_address is null then
      update public.notification_deliveries set status = 'skipped', last_error_code = 'no_address' where id = v_item.id;
      continue;
    end if;

    update public.notification_deliveries set status = 'sending' where id = v_item.id;
    v_out := v_out || jsonb_build_object(
      'delivery_id', v_item.id,
      'channel', v_item.channel,
      'kind', v_item.kind,
      'audience', v_item.audience,
      'attempts', v_item.attempts,
      'to', v_address,
      'payload', v_item.payload,
      'title', v_item.title,
      'timezone', (select e.timezone from public.establishments e where e.id = v_item.establishment_id)
    );
  end loop;
  return v_out;
end;
$$;

-- Same signature as spec 005; the clock is now().
create or replace function public.claim_notification_deliveries(p_limit int default 20)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.claim_notification_deliveries_at(p_limit, now());
$$;

-- ---------------------------------------------------------------------------
-- The finish (service role): the same signature; fcm_unregistered and
-- fcm_invalid are final at once, like resend_4xx. The others (fcm_auth,
-- fcm_429, fcm_5xx, timeout) retry after 1, 2, 4, 8 and 16 minutes, and
-- fail on the sixth attempt.
-- ---------------------------------------------------------------------------

create or replace function public.finish_notification_delivery(
  p_delivery_id uuid,
  p_status text,
  p_provider_message_id text default null,
  p_error_code text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.notification_deliveries;
  v_code text := case when p_error_code ~ '^[a-z0-9_]{1,40}$' then p_error_code
    when p_error_code is null then null else 'unknown' end;
begin
  select * into v_row from public.notification_deliveries d where d.id = p_delivery_id for update;
  if v_row.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_row.status <> 'sending' then
    return;
  end if;
  case p_status
    when 'sent' then
      update public.notification_deliveries
      set status = 'sent', sent_at = now(), provider_message_id = left(p_provider_message_id, 200),
        attempts = attempts + 1, last_error_code = null
      where id = p_delivery_id;
    when 'failed' then
      if v_row.attempts + 1 >= 6 or v_code in ('resend_4xx', 'fcm_unregistered', 'fcm_invalid') then
        update public.notification_deliveries
        set status = 'failed', attempts = attempts + 1, last_error_code = coalesce(v_code, 'unknown')
        where id = p_delivery_id;
      else
        update public.notification_deliveries
        set status = 'queued', attempts = attempts + 1, last_error_code = coalesce(v_code, 'unknown'),
          next_attempt_at = now() + make_interval(mins => (2 ^ v_row.attempts)::int)
        where id = p_delivery_id;
      end if;
    when 'skipped' then
      update public.notification_deliveries
      set status = 'skipped', last_error_code = coalesce(v_code, 'not_configured')
      where id = p_delivery_id;
    else
      raise exception 'invalid_delivery_status';
  end case;
end;
$$;

-- ---------------------------------------------------------------------------
-- The reaper of spec 005, recreated with the same body only to correct its
-- comment (security review, finding 6): deliveries left in 'sending' (the
-- function died between the claim and the finish) go back to the queue
-- after 15 minutes, as one attempt; on the sixth attempt they end as
-- failed. The e-mail is not sent twice (Resend takes the delivery id as the
-- idempotency key), but Firebase has no such key: a push that did go out
-- before the function died goes out again. The phone shows it with the
-- identity of the notice, so it replaces the first one instead of adding a
-- second (research R7, R18).
-- ---------------------------------------------------------------------------

create or replace function private.reap_stuck_deliveries(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  update public.notification_deliveries d
  set attempts = d.attempts + 1,
    last_error_code = 'stuck_sending',
    status = case when d.attempts + 1 >= 6 then 'failed'::public.delivery_status else 'queued'::public.delivery_status end,
    next_attempt_at = p_now
  where d.status = 'sending' and d.updated_at < p_now - interval '15 minutes';
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

comment on function private.reap_stuck_deliveries(timestamptz) is
  'Sends deliveries stuck in sending for 15 minutes back to the queue. Idempotent for e-mail only: '
  'a push may go out twice (Firebase has no idempotency key); the phone replaces it by the notice id.';

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.push_kinds() from public, anon, authenticated, service_role;
revoke execute on function private.utc_text(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.push_data(public.notifications) from public, anon, authenticated, service_role;
revoke execute on function private.deliver_notification(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.delivery_skip_reason(public.notifications, public.delivery_channel, timestamptz)
  from public, anon, authenticated, service_role;
revoke execute on function private.push_quiet_until(public.notifications, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.reap_stuck_deliveries(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.claim_notification_deliveries_at(int, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.claim_notification_deliveries(int) from public, anon, authenticated;
revoke execute on function public.finish_notification_delivery(uuid, text, text, text) from public, anon, authenticated;

grant execute on function public.claim_notification_deliveries(int) to service_role;
grant execute on function public.finish_notification_delivery(uuid, text, text, text) to service_role;
