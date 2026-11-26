-- Spec 005 (agenda and booking), migration M8: the notices are scheduled in
-- the database (ADR-0030): born from triggers on appointments, the reminder
-- by Q8 with the quiet hours, delivered to the list of the app when due, and
-- handed to the outside channels (e-mail first) through the deliveries the
-- Edge Function claims. FR-036, FR-045 to FR-050; research R14, R15, R17.

-- ---------------------------------------------------------------------------
-- Texts in pt-BR, with the hour in the time zone of the salon (research R17)
-- ---------------------------------------------------------------------------

-- "sexta-feira, 27 de novembro, às 15:00", with no dependence on the
-- language of the database.
create function private.format_local_when(p_at timestamptz, p_tz text)
returns text
language sql
stable
set search_path = ''
as $$
  select (array['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'])
      [extract(isodow from p_at at time zone p_tz)::int]
    || ', ' || extract(day from p_at at time zone p_tz)::int
    || ' de ' || (array['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro',
      'outubro', 'novembro', 'dezembro'])[extract(month from p_at at time zone p_tz)::int]
    || ', às ' || to_char(p_at at time zone p_tz, 'HH24:MI');
$$;

create function private.format_local_day(p_day date)
returns text
language sql
immutable
set search_path = ''
as $$
  select (array['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'])
      [extract(isodow from p_day)::int]
    || ', ' || extract(day from p_day)::int
    || ' de ' || (array['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro',
      'outubro', 'novembro', 'dezembro'])[extract(month from p_day)::int];
$$;

-- The services of a payload joined with " e ".
create function private.payload_services(p_payload jsonb)
returns text
language sql
immutable
set search_path = ''
as $$
  select coalesce(string_agg(s, ' e ' order by n), 'O seu horário')
  from jsonb_array_elements_text(
    case when jsonb_typeof(p_payload -> 'services') = 'array' then p_payload -> 'services' else '[]'::jsonb end
  ) with ordinality as x (s, n);
$$;

-- The title and the text of a notice. Never the note of the client, data of
-- another client nor the internal reason of the salon (FR-049): the payload
-- has none of them.
create function private.notification_text(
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
    when 'appointment_confirmed' then
      title := 'Horário confirmado';
      body := v_services || v_with || ' no ' || v_place || ', ' || v_when || '.';
    when 'appointment_reminder' then
      title := 'Lembrete do seu horário';
      body := v_services || v_with || ' no ' || v_place || ', ' || v_when || '.'
        || case when nullif(p_payload ->> 'address_line', '') is not null
             then ' Endereço: ' || (p_payload ->> 'address_line') || '.' else '' end
        || case when coalesce((p_payload ->> 'ask_attendance')::boolean, false) then ' Você vem?' else '' end;
    when 'appointment_cancelled_by_establishment' then
      title := 'Horário cancelado pelo salão';
      body := 'O ' || v_place || ' cancelou o seu horário de ' || v_when
        || '. Que tal escolher outro horário? É só agendar de novo pelo app.';
    when 'waitlist_opening' then
      title := 'Abriu uma vaga';
      body := 'Abriu uma vaga no ' || v_place || ', '
        || private.format_local_day((p_payload ->> 'local_date')::date)
        || coalesce(', ' || (p_payload ->> 'period_label'), '')
        || '. Quem confirmar primeiro fica com ela.';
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
    when 'establishment_unclosed_summary' then
      title := 'Horários sem fechar';
      body := (p_payload ->> 'count') || ' horário(s) de ' || coalesce(p_payload ->> 'days_label', 'hoje')
        || ' ficaram sem "concluído" ou "faltou". Serão concluídos sozinhos à meia-noite de '
        || coalesce(p_payload ->> 'auto_close_label', 'amanhã') || '.';
  end case;
end;
$$;

-- The payload of a notice about an appointment: the salon, the services,
-- the start and who serves. No note, no data of another client.
create function private.appointment_payload(p_appointment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'establishment_name', e.name,
    'services', (select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = a.id),
    'professionals', (
      select string_agg(x.display_name, ' e ' order by x.first_position)
      from (
        select s.display_name, min(i.position) as first_position
        from public.appointment_items i join public.staff_members s on s.id = i.staff_member_id
        where i.appointment_id = a.id
        group by s.display_name
      ) as x
    ),
    'starts_at', a.starts_at
  )
  from public.appointments a
  join public.establishments e on e.id = a.establishment_id
  where a.id = p_appointment_id;
$$;

-- ---------------------------------------------------------------------------
-- Writing and delivering a notice
-- ---------------------------------------------------------------------------

-- Delivered to the list of the app: title and text written now, and one
-- delivery per outside channel switched on.
create function private.deliver_notification(p_notification_id uuid, p_now timestamptz)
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

  insert into public.notification_deliveries (notification_id, establishment_id, channel, next_attempt_at)
  select v_row.id, v_row.establishment_id, c.channel::public.delivery_channel, p_now
  from private.notification_channels c
  where c.enabled and c.channel <> 'in_app'
  on conflict (notification_id, channel) do nothing;
end;
$$;

-- Writes a notice once (the dedupe key); one already due is delivered in the
-- same transaction. A key cancelled before (the reminder of a lead the
-- client chose again) is scheduled again.
create function private.notify(
  p_kind public.notification_kind,
  p_establishment_id uuid,
  p_recipient_profile_id uuid,
  p_appointment_id uuid,
  p_waitlist_entry_id uuid,
  p_deliver_at timestamptz,
  p_payload jsonb,
  p_dedupe_key text,
  p_now timestamptz default now()
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  insert into public.notifications (
    establishment_id, audience, recipient_profile_id, kind, appointment_id, waitlist_entry_id,
    deliver_at, payload, dedupe_key
  )
  values (
    p_establishment_id,
    case when p_recipient_profile_id is null then 'establishment' else 'client' end::public.notification_audience,
    p_recipient_profile_id, p_kind, p_appointment_id, p_waitlist_entry_id, p_deliver_at,
    coalesce(p_payload, '{}'::jsonb), p_dedupe_key
  )
  on conflict (dedupe_key) do update
  set status = 'scheduled', deliver_at = excluded.deliver_at, payload = excluded.payload
  where public.notifications.status = 'cancelled'
  returning id into v_id;

  if v_id is not null and p_deliver_at <= p_now then
    perform private.deliver_notification(v_id, p_now);
  end if;
  return v_id;
end;
$$;

-- The quiet hours (21h to 8h in the salon): a notice of the same local day
-- as the time it is about goes at once; another one, at 8h (FR-044).
create function private.quiet_hours_adjust(
  p_establishment_id uuid,
  p_target timestamptz,
  p_event_local_date date,
  p_now timestamptz
)
returns timestamptz
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_local time;
  v_day date;
begin
  select e.timezone into v_tz from public.establishments e where e.id = p_establishment_id;
  if p_target < p_now then
    p_target := p_now;
  end if;
  if p_event_local_date is not null and private.local_date(p_target, v_tz) = p_event_local_date then
    return p_target;
  end if;
  v_local := (p_target at time zone v_tz)::time;
  v_day := private.local_date(p_target, v_tz);
  if v_local >= (private.agenda_limits()).quiet_starts then
    return private.local_bound(v_day + 1, (private.agenda_limits()).quiet_ends, v_tz);
  elsif v_local < (private.agenda_limits()).quiet_ends then
    return private.local_bound(v_day, (private.agenda_limits()).quiet_ends, v_tz);
  end if;
  return p_target;
end;
$$;

-- The reminder of an appointment by Q8 (research R15): the lead of the
-- appointment, or the next smaller one still in the future (6 h, 2 h, 30
-- min), none with less than 30 min; inside the quiet hours it goes to 8h if
-- 30 min still remain before the start, else to 20h of the eve; none when
-- both are past. The reminder scheduled before is cancelled.
create function private.schedule_reminder(p_appointment_id uuid, p_now timestamptz)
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
  if v_row.id is null or v_row.status not in ('confirmed', 'attendance_confirmed') then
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

-- ---------------------------------------------------------------------------
-- The notices that are born from an appointment (data-model.md, "Avisos")
-- ---------------------------------------------------------------------------

create function private.notify_appointment_change()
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
    elsif new.status = 'cancelled_by_establishment' then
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

create trigger appointments_notify
  after update of status, starts_at, reminder_lead on public.appointments
  for each row execute function private.notify_appointment_change();

-- A new appointment: "Horário confirmado", the notice to the salon and the
-- reminder. From the services, written right after the appointment in the
-- same statement, so the notice already knows them.
create function private.notify_appointment_created()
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
    perform private.notify('appointment_confirmed', v_row.establishment_id, v_row.client_profile_id, v_row.id, null,
      v_now, v_payload, 'confirmed:' || v_row.id, v_now);
    perform private.notify('establishment_new_appointment', v_row.establishment_id, null, v_row.id, null,
      v_now, v_payload, 'establishment_new:' || v_row.id, v_now);
    perform private.schedule_reminder(v_row.id, v_now);
  end loop;
  return null;
end;
$$;

create trigger appointment_items_notify_created
  after insert on public.appointment_items
  referencing new table as new_items
  for each statement execute function private.notify_appointment_created();

-- ---------------------------------------------------------------------------
-- The job of the minute: the notices due go to the list of the app, with
-- their deliveries (M11 schedules it).
-- ---------------------------------------------------------------------------

create function private.deliver_due_notifications(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_count int := 0;
begin
  for v_id in
    select n.id from public.notifications n
    where n.status = 'scheduled' and n.deliver_at <= p_now
    order by n.deliver_at, n.id
    limit 1000
    for update skip locked
  loop
    perform private.deliver_notification(v_id, p_now);
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

-- ---------------------------------------------------------------------------
-- The outside channels (research R14): claimed and finished by the Edge
-- Function, with the service role only.
-- ---------------------------------------------------------------------------

-- The address of a delivery, read at the moment (FR-050): the confirmed
-- e-mail of the account, or the contact of the salon.
create function private.delivery_address(p_notification public.notifications, p_channel public.delivery_channel)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when p_channel <> 'email' then null
    when p_notification.audience = 'client' then (
      select lower(u.email) from auth.users u
      join public.profiles p on p.id = u.id
      where u.id = p_notification.recipient_profile_id and u.email_confirmed_at is not null and p.deleted_at is null
    )
    else (
      select lower(x.contact_email) from public.establishments_private x where x.establishment_id = p_notification.establishment_id
    )
  end;
$$;

create function public.claim_notification_deliveries(p_limit int default 20)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_item record;
  v_cap int;
  v_used int;
  v_address text;
  v_out jsonb := '[]'::jsonb;
begin
  for v_item in
    select d.id, d.channel, d.notification_id, n.kind, n.audience, n.payload, n.title, n.establishment_id
    from public.notification_deliveries d
    join public.notifications n on n.id = d.notification_id
    where d.status = 'queued' and d.next_attempt_at <= now()
    order by random()
    limit least(greatest(coalesce(p_limit, 20), 1), 50)
    for update of d skip locked
  loop
    select c.daily_cap into v_cap from private.notification_channels c where c.channel = v_item.channel::text;
    select count(*) into v_used from public.notification_deliveries x
    where x.channel = v_item.channel and x.status in ('sending', 'sent') and x.updated_at >= date_trunc('day', now());
    if v_cap is not null and v_used >= v_cap then
      update public.notification_deliveries set status = 'skipped', last_error_code = 'daily_cap' where id = v_item.id;
      continue;
    end if;

    v_address := private.delivery_address(
      (select n from public.notifications n where n.id = v_item.notification_id), v_item.channel
    );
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
      'to', v_address,
      'payload', v_item.payload,
      'title', v_item.title,
      'timezone', (select e.timezone from public.establishments e where e.id = v_item.establishment_id)
    );
  end loop;
  return v_out;
end;
$$;

-- sent: done. failed: one more attempt after 1, 2, 4, 8 and 16 minutes, and
-- final on the sixth; a refused address (resend_4xx) is final at once.
-- skipped: the channel cannot send it (not_configured).
create function public.finish_notification_delivery(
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
      if v_row.attempts + 1 >= 6 or v_code = 'resend_4xx' then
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

grant execute on function public.claim_notification_deliveries(int) to service_role;
grant execute on function public.finish_notification_delivery(uuid, text, text, text) to service_role;

-- Wakes the Edge Function through pg_net, only when there is something to
-- send, with the address and the secret of the Vault. Without them, only
-- the list of the app works, and nothing fails.
create function private.kick_notification_dispatch()
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_url text;
  v_secret text;
  v_request bigint;
begin
  if not exists (
    select 1 from public.notification_deliveries d where d.status = 'queued' and d.next_attempt_at <= now()
  ) then
    return null;
  end if;
  select s.decrypted_secret into v_url from vault.decrypted_secrets s where s.name = 'notifications_dispatch_url';
  select s.decrypted_secret into v_secret from vault.decrypted_secrets s where s.name = 'notifications_dispatch_secret';
  if nullif(btrim(v_url), '') is null or nullif(btrim(v_secret), '') is null then
    return null;
  end if;
  select net.http_post(
    url := v_url,
    body := jsonb_build_object('limit', 20),
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-horelia-dispatch-secret', v_secret),
    timeout_milliseconds := 10000
  )
  into v_request;
  return v_request;
end;
$$;

-- The owner switches a channel on in the SQL Editor (quickstart.md, 8). The
-- list of the app is always on.
create function private.set_notification_channel(p_channel text, p_enabled boolean, p_daily_cap int default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_channel = 'in_app' and not p_enabled then
    raise exception 'channel_always_on';
  end if;
  update private.notification_channels
  set enabled = p_enabled,
    daily_cap = coalesce(p_daily_cap, daily_cap),
    enabled_at = case when p_enabled then coalesce(enabled_at, now()) else null end
  where channel = p_channel;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
end;
$$;
