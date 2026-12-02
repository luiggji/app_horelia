-- Spec 007 (favorites and reviews), migration M7: the two notices of the
-- reviews in the queue of spec 005 (ADR-0030) and the push of spec 006
-- (contracts/avisos.md). "Como foi?" (review_invitation) is born when a
-- visit becomes completed, two hours after its end or at once when later,
-- moved out of the quiet hours of the salon; "O salão respondeu"
-- (review_replied) goes only to the list of the app. The delivery and the
-- claim check again whether each one still holds. Built on the versions of
-- spec 006 of each function, which keep all they did. The new choice "Como
-- foi o atendimento" of CLI-62 turns off the e-mail and the push of the
-- invitation; the list keeps it. US-072, US-075; FR-032, FR-036; research R13.

-- ---------------------------------------------------------------------------
-- The choice of CLI-62, after the three of spec 006, on by default
-- ---------------------------------------------------------------------------

alter table public.profile_notification_preferences
  add column review_invitation boolean not null default true;

create or replace function private.notification_preferences_of(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'reminder_lead', coalesce(p.reminder_lead, 'hours_24'::public.reminder_lead),
    'waitlist_opening', coalesce(p.waitlist_opening, true),
    'push', coalesce(p.push_enabled, true),
    'email', coalesce(p.email_enabled, true),
    'review_invitation', coalesce(p.review_invitation, true)
  )
  from (select 1) as one
  left join public.profile_notification_preferences p on p.profile_id = p_profile_id;
$$;

create or replace function public.set_notification_preference(p_key text, p_value boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  perform private.assert_profile_active(v_uid);
  if p_key is null or p_key not in ('waitlist_opening', 'push', 'email', 'review_invitation') then
    raise exception 'invalid_preference_key';
  end if;
  if p_value is null then
    raise exception 'invalid_preference_value';
  end if;

  case p_key
    when 'waitlist_opening' then
      insert into public.profile_notification_preferences as x (profile_id, waitlist_opening)
      values (v_uid, p_value)
      on conflict (profile_id) do update set waitlist_opening = excluded.waitlist_opening;
    when 'push' then
      insert into public.profile_notification_preferences as x (profile_id, push_enabled)
      values (v_uid, p_value)
      on conflict (profile_id) do update set push_enabled = excluded.push_enabled;
    when 'email' then
      insert into public.profile_notification_preferences as x (profile_id, email_enabled)
      values (v_uid, p_value)
      on conflict (profile_id) do update set email_enabled = excluded.email_enabled;
    when 'review_invitation' then
      insert into public.profile_notification_preferences as x (profile_id, review_invitation)
      values (v_uid, p_value)
      on conflict (profile_id) do update set review_invitation = excluded.review_invitation;
  end case;

  return private.notification_preferences_of(v_uid);
end;
$$;

-- ---------------------------------------------------------------------------
-- What goes where
-- ---------------------------------------------------------------------------

-- The kinds that only go to the list of the app (answer 6): never an e-mail
-- nor a push is born for them.
create function private.in_app_only_kinds()
returns public.notification_kind[]
language sql
immutable
security definer
set search_path = ''
as $$
  select array['review_replied']::public.notification_kind[];
$$;

create or replace function private.push_kinds()
returns public.notification_kind[]
language sql
immutable
security definer
set search_path = ''
as $$
  select array[
    'appointment_reminder', 'appointment_cancelled_by_establishment', 'waitlist_opening',
    -- Spec 007: "Como foi?".
    'review_invitation'
  ]::public.notification_kind[];
$$;

-- Whether the "Como foi?" of a visit still holds at p_now: the visit is
-- completed, of a salon not closed, without a review, inside the 30 days,
-- and the account of the client is not deleted.
create function private.review_invitation_valid(p_appointment_id uuid, p_now timestamptz)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select a.status = 'completed'
      and e.status <> 'closed'
      and p.deleted_at is null
      and not exists (select 1 from public.reviews r where r.appointment_id = a.id)
      and p_now < private.review_deadline(a)
    from public.appointments a
    join public.establishments e on e.id = a.establishment_id
    join public.profiles p on p.id = a.client_profile_id
    where a.id = p_appointment_id
  ), false);
$$;

-- ---------------------------------------------------------------------------
-- The texts (contracts/avisos.md, "Textos"), written in pt-BR when the notice
-- is delivered
-- ---------------------------------------------------------------------------

create or replace function private.notification_text(
  p_kind public.notification_kind,
  p_payload jsonb,
  p_tz text,
  out title text,
  out body text
)
language plpgsql
stable
set search_path = ''
as $$
declare
  v_place text := coalesce(p_payload ->> 'establishment_name', 'o salão');
  v_when text := case when p_payload ? 'starts_at'
    then private.format_local_when((p_payload ->> 'starts_at')::timestamptz, p_tz) end;
  v_with text := case when nullif(p_payload ->> 'professionals', '') is not null
    then ' com ' || (p_payload ->> 'professionals') else '' end;
  v_services text := private.payload_services(p_payload);
begin
  case p_kind
    -- The owner, 01/12/2026 (decisions.md 6.5): no preposition nor article
    -- before the name of the salon; a middle dot between the time and it.
    when 'appointment_confirmed' then
      title := 'Horário confirmado';
      body := v_services || v_with || ', ' || v_when || ' · ' || v_place || '.';
    when 'appointment_reminder' then
      title := 'Lembrete do seu horário';
      body := v_services || v_with || ', ' || v_when || ' · ' || v_place || '.'
        || case when nullif(p_payload ->> 'address_line', '') is not null
             then ' Endereço: ' || (p_payload ->> 'address_line') || '.' else '' end
        || case when coalesce((p_payload ->> 'ask_attendance')::boolean, false) then ' Você vem?' else '' end;
    when 'appointment_cancelled_by_establishment' then
      title := 'Horário cancelado pelo salão';
      body := v_place || ' cancelou o seu horário de ' || v_when
        || '. Que tal escolher outro horário? É só agendar de novo pelo app.';
    when 'waitlist_opening' then
      title := 'Abriu uma vaga';
      body := 'Abriu uma vaga: '
        || private.format_local_day((p_payload ->> 'local_date')::date)
        || coalesce(', ' || (p_payload ->> 'period_label'), '')
        || ' · ' || v_place || '. Quem confirmar primeiro fica com ela.';
    when 'establishment_new_appointment' then
      title := 'Novo horário marcado';
      body := v_services || v_with || ', ' || v_when || '.';
    when 'establishment_appointment_cancelled' then
      title := 'Horário cancelado pela cliente';
      body := v_services || v_with || ', ' || v_when || ', foi cancelado'
        || case when coalesce((p_payload ->> 'late')::boolean, false) then ' fora do prazo' else '' end || '.';
    when 'establishment_appointment_rescheduled' then
      title := 'Horário remarcado';
      body := v_services || v_with || ' passou de '
        || private.format_local_when((p_payload ->> 'old_starts_at')::timestamptz, p_tz) || ' para ' || v_when
        || case when coalesce((p_payload ->> 'late')::boolean, false) then ', fora do prazo' else '' end || '.';
    when 'review_invitation' then
      -- Neutral to the gender of the service and with no preposition before
      -- the name of the salon (owner, 01/12/2026).
      title := 'Como foi?';
      body := case
        when jsonb_typeof(p_payload -> 'services') = 'array' and jsonb_array_length(p_payload -> 'services') = 1
          then v_place || ': como foi o seu atendimento de ' || lower(p_payload -> 'services' ->> 0) || '? Conte em poucos toques.'
        else v_place || ': como foi o seu atendimento? Conte em poucos toques.'
      end;
    when 'review_replied' then
      title := 'Resposta do salão';
      body := v_place || ' respondeu à sua avaliação.';
    when 'establishment_unclosed_summary' then
      title := 'Horários sem fechar';
      body := (p_payload ->> 'count') || ' horário(s) de ' || coalesce(p_payload ->> 'days_label', 'hoje')
        || ' ficaram sem "concluído" ou "faltou". Serão concluídos sozinhos à meia-noite de '
        || coalesce(p_payload ->> 'auto_close_label', 'amanhã') || '.';
  end case;
end;
$$;

-- ---------------------------------------------------------------------------
-- Delivering, the short data of the push, and the claim (versions of spec
-- 006 with the kinds of spec 007)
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

create or replace function private.push_data(p_notification public.notifications)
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
  elsif p_notification.kind = 'review_invitation' then
    -- The visit, and the end of the window to review it (spec 007): after
    -- it, the notice leaves the tray. Never the service (Q7).
    v_out := v_out || jsonb_build_object(
      'appointment_id', p_notification.appointment_id,
      'expires_at', private.utc_text(coalesce(
        (select private.review_deadline(a) from public.appointments a where a.id = p_notification.appointment_id),
        (p_notification.payload ->> 'review_deadline')::timestamptz
      ))
    );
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

create or replace function private.delivery_skip_reason(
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

create or replace function private.claim_notification_deliveries_at(p_limit int, p_now timestamptz)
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

-- ---------------------------------------------------------------------------
-- "Como foi?" (FR-036; answer P2): scheduled when the visit becomes
-- completed (the salon marks it, the automatic close of spec 005 completes
-- it, or the salon goes back from "faltou"). One per visit by the dedupe
-- key: the notify of spec 005 schedules again one cancelled before and never
-- repeats one already delivered.
-- ---------------------------------------------------------------------------

create function private.schedule_review_invitation(p_appointment_id uuid, p_now timestamptz)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.appointments;
  v_deadline timestamptz;
  v_deliver_at timestamptz;
begin
  select * into v_row from public.appointments a where a.id = p_appointment_id;
  -- 1. Already reviewed, a deleted account or out of the window: none.
  if v_row.id is null or not private.review_invitation_valid(v_row.id, p_now) then
    return null;
  end if;
  v_deadline := private.review_deadline(v_row);
  -- 2. Two hours after the end, or now when later, out of the quiet hours of
  -- the salon (no exception of the same day: it is not about a time to come).
  v_deliver_at := private.quiet_hours_adjust(v_row.establishment_id, greatest(v_row.ends_at + interval '2 hours', p_now), null, p_now);
  -- 3. Never after the window.
  if v_deliver_at >= v_deadline then
    return null;
  end if;
  -- 4. One per visit.
  return private.notify(
    'review_invitation', v_row.establishment_id, v_row.client_profile_id, v_row.id, null, v_deliver_at,
    (select jsonb_build_object(
      'appointment_id', v_row.id,
      'establishment_id', e.id,
      'establishment_name', e.name,
      'services', (select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = v_row.id),
      'review_deadline', v_deadline
    ) from public.establishments e where e.id = v_row.establishment_id),
    'review_invitation:' || v_row.id,
    p_now
  );
end;
$$;

create function private.appointments_schedule_review_invitation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.schedule_review_invitation(new.id, now());
  return null;
end;
$$;

-- After appointments_review_effects (names in order): a review brought back
-- from "faltou" is already live, so no invitation is born for it.
create trigger appointments_schedule_review_invitation
  after update of status on public.appointments
  for each row
  when (new.status = 'completed' and old.status is distinct from new.status)
  execute function private.appointments_schedule_review_invitation();

-- ---------------------------------------------------------------------------
-- "O salão respondeu" (FR-032): the reply of M6 now tells the author on the
-- first publication. Publishes or edits the reply (FR-030); the same text
-- again changes nothing (double tap, rule 13).
-- ---------------------------------------------------------------------------

create or replace function public.save_review_reply(p_review_id uuid, p_body text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_role public.membership_role;
  v_body text := nullif(btrim(p_body), '');
  v_first boolean;
begin
  v_role := private.require_review_member(p_review_id, array['owner', 'manager']::public.membership_role[]);
  select * into v_review from public.reviews r where r.id = p_review_id;
  perform private.assert_profile_active((select auth.uid()));
  if v_review.status <> 'published' then
    raise exception 'review_not_published';
  end if;
  if v_body is null or char_length(v_body) > 500 then
    raise exception 'invalid_request';
  end if;
  perform private.set_audit_context(v_role::text);
  insert into public.review_replies as x (review_id, establishment_id, body, written_by)
  values (v_review.id, v_review.establishment_id, v_body, (select auth.uid()))
  on conflict (review_id) do update
  set body = excluded.body, written_by = excluded.written_by
  where x.body is distinct from excluded.body
  returning (xmax = 0) into v_first;
  -- The first publication tells the author, once per review (FR-032): the
  -- dedupe key keeps an edit, a deletion and a new publication from telling
  -- her again. Only the list of the app (in_app_only_kinds).
  if coalesce(v_first, false) and v_review.author_profile_id is not null then
    perform private.notify(
      'review_replied', v_review.establishment_id, v_review.author_profile_id, v_review.appointment_id, null, now(),
      (select jsonb_build_object(
        'review_id', v_review.id, 'appointment_id', v_review.appointment_id, 'establishment_id', e.id,
        'establishment_slug', e.slug, 'establishment_name', e.name
      ) from public.establishments e where e.id = v_review.establishment_id),
      'review_replied:' || v_review.id, now()
    );
  end if;
  return private.review_json(v_review, 'salon');
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md), the same as before for each function
-- recreated
-- ---------------------------------------------------------------------------

revoke execute on function private.notification_preferences_of(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.set_notification_preference(text, boolean) from public, anon, service_role;
revoke execute on function private.in_app_only_kinds() from public, anon, authenticated, service_role;
revoke execute on function private.push_kinds() from public, anon, authenticated, service_role;
revoke execute on function private.review_invitation_valid(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.notification_text(public.notification_kind, jsonb, text) from public, anon, authenticated, service_role;
revoke execute on function private.deliver_notification(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.push_data(public.notifications) from public, anon, authenticated, service_role;
revoke execute on function private.delivery_skip_reason(public.notifications, public.delivery_channel, timestamptz)
  from public, anon, authenticated, service_role;
revoke execute on function private.claim_notification_deliveries_at(int, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.schedule_review_invitation(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.appointments_schedule_review_invitation() from public, anon, authenticated, service_role;
revoke execute on function public.save_review_reply(uuid, text) from public, anon, service_role;

grant execute on function public.set_notification_preference(text, boolean) to authenticated;
grant execute on function public.save_review_reply(uuid, text) to authenticated;
