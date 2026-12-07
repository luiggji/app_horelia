-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M8: the notices in the browser (data-model.md, "Avisos no
-- navegador (migration 8)"; research R8 and R9; ADR-0040). A subscription
-- of the standard Web Push is the person's (no salon: nobody of a salon
-- reads it, FR-054). Who receives a new appointment or a cancellation by the
-- client is decided when it goes: the owner and the managers always, a
-- professional only for her own record, never who did it, nobody of a
-- closed salon; losing the access takes her out without deleting anything
-- (FR-046). The message carries only the kind, the ids, the instant, the
-- time zone and the service (FR-044). The channel is born off.
-- FR-043 to FR-046, FR-054, SC-008.

create table public.web_push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  endpoint text not null,
  p256dh text not null,
  auth_secret text not null,
  device_label text,
  last_success_at timestamptz,
  failure_count int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint web_push_subscriptions_endpoint_key unique (endpoint),
  constraint web_push_subscriptions_endpoint_format check (endpoint ~ '^https://' and char_length(endpoint) <= 2048),
  constraint web_push_subscriptions_p256dh_format check (p256dh ~ '^[A-Za-z0-9_-]{40,140}={0,2}$'),
  constraint web_push_subscriptions_auth_format check (auth_secret ~ '^[A-Za-z0-9_-]{8,64}={0,2}$'),
  constraint web_push_subscriptions_label_length check (device_label is null or char_length(device_label) between 1 and 60),
  constraint web_push_subscriptions_failures check (failure_count >= 0)
);

create index web_push_subscriptions_profile_idx on public.web_push_subscriptions (profile_id);

create trigger web_push_subscriptions_set_updated_at
  before update on public.web_push_subscriptions
  for each row execute function private.set_updated_at();

-- The person's: read and written only by the functions below.
alter table public.web_push_subscriptions enable row level security;
revoke all on public.web_push_subscriptions from public, anon, authenticated;

-- The channel, off until the owner sets the VAPID key in the secrets and
-- calls private.set_notification_channel('web_push', true).
insert into private.notification_channels (channel, enabled) values ('web_push', false)
on conflict (channel) do nothing;

-- ---------------------------------------------------------------------------
-- The subscription of this browser (US-107)
-- ---------------------------------------------------------------------------

-- Idempotent by the endpoint; an endpoint of another account (another
-- person in the same browser) passes to the account of now.
create function public.register_web_push_subscription(
  p_endpoint text,
  p_p256dh text,
  p_auth text,
  p_device_label text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_id uuid;
begin
  if exists (select 1 from public.profiles p where p.id = v_uid and p.deleted_at is not null) then
    raise exception 'account_deleted';
  end if;
  if p_endpoint is null or p_endpoint !~ '^https://' or char_length(p_endpoint) > 2048
    or coalesce(p_p256dh, '') !~ '^[A-Za-z0-9_-]{40,140}={0,2}$'
    or coalesce(p_auth, '') !~ '^[A-Za-z0-9_-]{8,64}={0,2}$'
    or char_length(btrim(p_device_label)) > 60 then
    raise exception 'invalid_request';
  end if;
  insert into public.web_push_subscriptions (profile_id, endpoint, p256dh, auth_secret, device_label)
  values (v_uid, p_endpoint, p_p256dh, p_auth, nullif(btrim(p_device_label), ''))
  on conflict (endpoint) do update
    set profile_id = excluded.profile_id, p256dh = excluded.p256dh, auth_secret = excluded.auth_secret,
      device_label = excluded.device_label, failure_count = 0
  returning id into v_id;
  return jsonb_build_object('id', v_id);
end;
$$;

-- Before signing out of the account (only her own).
create function public.unregister_web_push_subscription(p_endpoint text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  delete from public.web_push_subscriptions where endpoint = p_endpoint and profile_id = v_uid;
end;
$$;

-- ---------------------------------------------------------------------------
-- Who receives and what (research R8; FR-043, FR-044)
-- ---------------------------------------------------------------------------

create function private.web_push_targets(p_notification_id uuid)
returns setof jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object('subscription_id', w.id, 'endpoint', w.endpoint, 'p256dh', w.p256dh, 'auth', w.auth_secret)
  from public.notifications n
  join public.appointments a on a.id = n.appointment_id
  join public.establishments e on e.id = n.establishment_id and e.status <> 'closed'
  join public.memberships m on m.establishment_id = n.establishment_id and m.status = 'active'
  join public.profiles p on p.id = m.profile_id and p.deleted_at is null
  join public.web_push_subscriptions w on w.profile_id = m.profile_id
  where n.id = p_notification_id
    and n.audience = 'establishment'
    and n.kind in ('establishment_new_appointment', 'establishment_appointment_cancelled')
    -- Never who did it (the client herself, or whoever of the salon booked
    -- or cancelled, spec 008).
    and m.profile_id is distinct from case
      when n.kind = 'establishment_appointment_cancelled' then coalesce(a.cancelled_by, a.client_profile_id)
      else coalesce(a.booked_by, a.client_profile_id)
    end
    and (
      m.role in ('owner', 'manager')
      or exists (
        select 1 from public.appointment_items i
        join public.staff_members s on s.id = i.staff_member_id
        where i.appointment_id = a.id and s.profile_id = m.profile_id and s.active
      )
    )
  order by w.created_at, w.id;
$$;

create function private.web_push_data(p_notification_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'kind', n.kind,
    'establishment_id', n.establishment_id,
    'appointment_id', n.appointment_id,
    'starts_at', private.utc_text(a.starts_at),
    'time_zone', e.timezone,
    'service_name', (
      select i.service_name from public.appointment_items i where i.appointment_id = a.id order by i.position limit 1
    )
  )
  from public.notifications n
  join public.appointments a on a.id = n.appointment_id
  join public.establishments e on e.id = n.establishment_id
  where n.id = p_notification_id;
$$;

-- The outcome of one browser (dispatch-notifications, F86): sent, gone (404
-- or 410: deleted) or failed.
create function public.finish_web_push_target(p_subscription_id uuid, p_result text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_result is null or p_result not in ('sent', 'gone', 'failed') then
    raise exception 'invalid_request';
  end if;
  if p_result = 'gone' then
    delete from public.web_push_subscriptions where id = p_subscription_id;
  elsif p_result = 'sent' then
    update public.web_push_subscriptions set last_success_at = now(), failure_count = 0 where id = p_subscription_id;
  else
    update public.web_push_subscriptions set failure_count = failure_count + 1 where id = p_subscription_id;
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- The queue learns the browsers (recreated from M2)
-- ---------------------------------------------------------------------------

-- deliver_notification: recreated from M2 with the browsers of the team.
create or replace function private.deliver_notification(p_notification_id uuid, p_now timestamp with time zone)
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
  -- Spec 007: a notice that no longer holds is cancelled instead of
  -- delivered: the "Como foi?" of a visit no longer completed, already
  -- reviewed, out of the window or of a deleted account; "O salão respondeu"
  -- of a review or reply that no longer exists.
  if (v_row.kind = 'review_invitation' and not private.review_invitation_valid(v_row.appointment_id, p_now))
    or (v_row.kind = 'review_replied' and not exists (
      select 1 from public.review_replies x where x.review_id = nullif(v_row.payload ->> 'review_id', '')::uuid
    )) then
    update public.notifications set status = 'cancelled' where id = v_row.id;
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
    v_kind_on := case
      when v_row.kind = 'waitlist_opening' then (v_prefs ->> 'waitlist_opening')::boolean
      when v_row.kind = 'review_invitation' then (v_prefs ->> 'review_invitation')::boolean
      else true end;
  end if;

  -- Spec 007: these kinds only go to the list of the app (answer 6).
  if v_row.kind = any (private.in_app_only_kinds()) then
    return;
  end if;

  -- E-mail: the salon, the invitee and Horélia always (spec 010); the
  -- client with her e-mail and the type on.
  if exists (select 1 from private.notification_channels c where c.channel = 'email' and c.enabled)
    and (v_row.audience in ('establishment', 'invitee', 'platform') or ((v_prefs ->> 'email')::boolean and v_kind_on)) then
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
  -- Spec 010: the browsers of the team, with the channel on, like the push
  -- (who receives is decided at the claim; a channel turned off later skips
  -- it as not_configured).
  if exists (select 1 from private.notification_channels c where c.channel = 'web_push' and c.enabled)
    and v_row.audience = 'establishment'
    and v_row.kind in ('establishment_new_appointment', 'establishment_appointment_cancelled') then
    insert into public.notification_deliveries (notification_id, establishment_id, channel, next_attempt_at)
    values (v_row.id, v_row.establishment_id, 'web_push', p_now)
    on conflict (notification_id, channel) do nothing;
  end if;
  -- WhatsApp: never in this slice.
end;
$$;

-- delivery_skip_reason: recreated from M2 with the browsers.
create or replace function private.delivery_skip_reason(p_notification public.notifications, p_channel public.delivery_channel, p_now timestamp with time zone)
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
  -- Spec 010: the browsers of the panel, off until the VAPID key is set
  -- (SC-008); a closed salon tells nobody.
  if p_channel = 'web_push' then
    if not exists (select 1 from private.notification_channels c where c.channel = 'web_push' and c.enabled) then
      return 'not_configured';
    end if;
    if exists (select 1 from public.establishments e where e.id = p_notification.establishment_id and e.status = 'closed') then
      return 'stale';
    end if;
    if not exists (select 1 from private.web_push_targets(p_notification.id)) then
      return 'no_target';
    end if;
    return null;
  end if;
  -- Spec 010: the e-mail of an invitation that no longer waits for its
  -- invitee (accepted, cancelled, sent again or past its date) does not go.
  if p_notification.kind = 'invitation_sent' and not exists (
    select 1 from public.invitations i
    where i.id = nullif(p_notification.payload ->> 'invitation_id', '')::uuid
      and i.status = 'pending' and i.expires_at > p_now
  ) then
    return 'stale';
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
  v_kind_on := case
    when p_notification.kind = 'waitlist_opening' then (v_prefs ->> 'waitlist_opening')::boolean
    when p_notification.kind = 'review_invitation' then (v_prefs ->> 'review_invitation')::boolean
    else true end;
  if not v_kind_on
    or (p_channel = 'push' and not (v_prefs ->> 'push')::boolean)
    or (p_channel = 'email' and not (v_prefs ->> 'email')::boolean) then
    return 'preference_off';
  end if;

  -- Spec 007: only the list of the app shows these kinds.
  if p_notification.kind = any (private.in_app_only_kinds()) then
    return 'preference_off';
  end if;
  -- Spec 007: the "Como foi?" of a visit already reviewed, corrected to a
  -- no show or out of the window does not go, by e-mail nor by push.
  if p_notification.kind = 'review_invitation'
    and not private.review_invitation_valid(p_notification.appointment_id, p_now) then
    return 'stale';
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

-- claim_notification_deliveries_at: recreated from M2 with the browsers.
create or replace function private.claim_notification_deliveries_at(p_limit integer, p_now timestamp with time zone)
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
    -- attempt spent. The e-mail keeps spec 005, except the "Como foi?" of
    -- spec 007, which never needs to go at night either.
    if v_item.channel = 'push' or v_item.kind = 'review_invitation' then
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

    -- Spec 010: a browser item carries its targets and its short data.
    if v_item.channel = 'web_push' then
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
        'web_push_targets', (select coalesce(jsonb_agg(t), '[]'::jsonb) from private.web_push_targets(v_item.notification_id) t),
        'web_push_data', private.web_push_data(v_item.notification_id)
      );
      continue;
    end if;

    v_address := private.delivery_address(v_notification, v_item.channel);
    -- Spec 010: the inbox of Horélia is known only to the function.
    if v_item.channel = 'email' and v_address is null and v_item.audience <> 'platform' then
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

-- finish_notification_delivery: recreated from M2 with the final codes of
-- the browsers (contracts of dispatch-notifications, F86).
create or replace function public.finish_notification_delivery(p_delivery_id uuid, p_status text, p_provider_message_id text DEFAULT NULL::text, p_error_code text DEFAULT NULL::text)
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
      -- Spec 010: the history of an invitation records its e-mail when it
      -- really went (FR-022), with the e-mail masked.
      if v_row.channel = 'email' then
        perform private.write_audit(i.establishment_id, 'invitation.email_sent', 'invitations', i.id, null,
          jsonb_build_object('email', i.email_masked))
        from public.notifications n
        join public.invitations i on i.id = nullif(n.payload ->> 'invitation_id', '')::uuid
        where n.id = v_row.notification_id and n.kind = 'invitation_sent';
      end if;
    when 'failed' then
      if v_row.attempts + 1 >= 6 or v_code in ('resend_4xx', 'fcm_unregistered', 'fcm_invalid',
        'web_push_4xx', 'web_push_gone', 'web_push_invalid_target', 'web_push_key_invalid') then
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

-- The recommended "web_notifications" of the first steps (M4) is done when
-- the owner has a browser subscribed.
create or replace function private.onboarding_recommended_done(p_establishment_id uuid, p_profile_id uuid, p_item text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case p_item
    when 'invite_team' then exists (
      select 1 from public.memberships m
      where m.establishment_id = p_establishment_id and m.profile_id <> p_profile_id and m.status = 'active'
    ) or exists (
      select 1 from public.invitations i
      where i.establishment_id = p_establishment_id
        and ((i.status = 'pending' and i.expires_at > now()) or i.status = 'awaiting_confirmation')
    )
    when 'web_notifications' then exists (
      select 1 from public.web_push_subscriptions w where w.profile_id = p_profile_id
    )
    else false
  end;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function public.register_web_push_subscription(text, text, text, text) from public, anon, service_role;
revoke execute on function public.unregister_web_push_subscription(text) from public, anon, service_role;
revoke execute on function private.web_push_targets(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.web_push_data(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.finish_web_push_target(uuid, text) from public, anon, authenticated;
revoke execute on function private.deliver_notification(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.delivery_skip_reason(public.notifications, public.delivery_channel, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.claim_notification_deliveries_at(int, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.finish_notification_delivery(uuid, text, text, text) from public, anon, authenticated;
revoke execute on function private.onboarding_recommended_done(uuid, uuid, text) from public, anon, authenticated, service_role;

grant execute on function public.register_web_push_subscription(text, text, text, text) to authenticated;
grant execute on function public.unregister_web_push_subscription(text) to authenticated;
grant execute on function public.finish_web_push_target(uuid, text) to service_role;
grant execute on function public.finish_notification_delivery(uuid, text, text, text) to service_role;
