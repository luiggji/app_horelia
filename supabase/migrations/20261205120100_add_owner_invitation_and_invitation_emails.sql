-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M2: the invitation of the owner and the e-mails of every
-- invitation (data-model.md, "Convites (migration 2)"; research R1 and R2).
-- Horélia opens a salon as a draft with no owner and invites her by e-mail;
-- every invitation by e-mail goes through the queue of spec 005 with the
-- audience `invitee`; "send again" makes a new invitation and cancels the old
-- one; the e-mail of who never came in is erased 30 days after the end.
-- The import of spec 004 is recreated here, once (orchestrator, 03/12/2026):
-- an owner with no account is invited, and the sending for review is the
-- owner's (end of the exception of spec 004, FR-059).
-- FR-001 to FR-005, FR-014, FR-015, FR-021, FR-047, FR-049, FR-059, FR-062.

-- ---------------------------------------------------------------------------
-- A salon with no owner yet: its organization waits for her too.
-- ---------------------------------------------------------------------------

alter table public.organizations alter column owner_profile_id drop not null;

-- ---------------------------------------------------------------------------
-- The new columns of an invitation
-- ---------------------------------------------------------------------------

alter table public.invitations
  add column issued_by_platform boolean not null default false,
  add column email_masked text,
  add column email_erased_at timestamptz,
  add column replaced_by uuid references public.invitations (id),
  add column last_email_at timestamptz;

-- The owner is invited only by Horélia, and only by e-mail (FR-001, FR-002);
-- a partner is still born from a change of role (spec 001).
alter table public.invitations drop constraint invitations_role_not_owner;
alter table public.invitations add constraint invitations_role_not_owner
  check (role <> 'owner' or issued_by_platform);
alter table public.invitations add constraint invitations_platform_by_email
  check (not issued_by_platform or token_hash is null);
alter table public.invitations add constraint invitations_erased_without_email
  check (email_erased_at is null or email is null);
-- An expired invitation whose e-mail was erased (FR-049) keeps neither
-- channel, like the ones the deletion of an account erased (spec 003).
alter table public.invitations drop constraint invitations_one_channel;
alter table public.invitations add constraint invitations_one_channel check (
  (email is null) <> (token_hash is null)
  or (email is null and token_hash is null
    and (status in ('accepted', 'declined', 'cancelled') or email_erased_at is not null))
);

create index invitations_replaced_by_idx on public.invitations (replaced_by);

-- The masked e-mail stays after the e-mail is erased (FR-049): written with
-- the e-mail, never cleared with it.
create function private.invitations_mask_email()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.email is not null then
    new.email_masked := private.mask_email(new.email);
  end if;
  return new;
end;
$$;

revoke execute on function private.invitations_mask_email() from public, anon, authenticated, service_role;

create trigger invitations_mask_email
  before insert or update of email on public.invitations
  for each row execute function private.invitations_mask_email();

-- The invitations that exist get theirs, closed salons included, with no
-- change of date.
alter table public.invitations disable trigger invitations_guard_open;
alter table public.invitations disable trigger invitations_set_updated_at;
update public.invitations set email_masked = private.mask_email(email) where email is not null;
alter table public.invitations enable trigger invitations_set_updated_at;
alter table public.invitations enable trigger invitations_guard_open;

-- The erasure of an e-mail (spec 003 and the retention of FR-049) may touch
-- an invitation of a closed salon: only the e-mail, its mask, its date and
-- the status. Recreated from spec 003.
create or replace function private.invitations_guard_open()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE'
    and coalesce(current_setting('horelia.erasure', true), '') = 'on'
    and (to_jsonb(new) - array['email', 'email_masked', 'email_erased_at', 'status', 'updated_at'])
      = (to_jsonb(old) - array['email', 'email_masked', 'email_erased_at', 'status', 'updated_at']) then
    return new;
  end if;
  if exists (
    select 1 from public.establishments e
    where e.id = new.establishment_id and e.status = 'closed'
  ) then
    raise exception 'establishment_closed';
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- The queue of spec 005 learns the e-mails of spec 010 (contracts of the
-- function dispatch-notifications): the text of each new kind, the e-mail to
-- the invitee and to Horélia, and the e-mail of an invitation that no longer
-- waits, skipped as stale. Recreated from the newest versions (spec 008, M7;
-- spec 007; spec 006).
-- ---------------------------------------------------------------------------

create or replace function private.notification_text(p_kind public.notification_kind, p_payload jsonb, p_tz text, OUT title text, OUT body text)
returns record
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
    -- Spec 008: what the salon booked, moved or asks to join.
    when 'appointment_booked_by_establishment' then
      title := 'Horário marcado pelo salão';
      body := v_place || ' marcou um horário para você: ' || v_services || v_with || ', ' || v_when || '.';
    when 'appointment_rescheduled_by_establishment' then
      title := 'Seu horário mudou';
      body := v_place || ' mudou o seu horário para ' || v_when || v_with || '. Antes era '
        || private.format_local_when((p_payload ->> 'old_starts_at')::timestamptz, p_tz) || '.';
    when 'client_merge_request' then
      title := 'Juntar o seu histórico';
      body := v_place || ' quer juntar o seu histórico de lá à sua conta'
        || coalesce(': ' || nullif(concat_ws(' e ',
             case (p_payload ->> 'completed_count')::int when 0 then null when 1 then '1 atendimento'
               else (p_payload ->> 'completed_count') || ' atendimentos' end,
             case (p_payload ->> 'upcoming_count')::int when 0 then null when 1 then '1 horário marcado'
               else (p_payload ->> 'upcoming_count') || ' horários marcados' end), ''), '')
        || '. Você decide até '
        || regexp_replace(private.format_local_day(private.local_date((p_payload ->> 'expires_at')::timestamptz, p_tz)), '^[^,]+, ', '')
        || '.';
    when 'establishment_unclosed_summary' then
      title := 'Horários sem fechar';
      body := (p_payload ->> 'count') || ' horário(s) de ' || coalesce(p_payload ->> 'days_label', 'hoje')
        || ' ficaram sem "concluído" ou "faltou". Serão concluídos sozinhos à meia-noite de '
        || coalesce(p_payload ->> 'auto_close_label', 'amanhã') || '.';
    -- Spec 010: the e-mails of the panel (the text of the list; the e-mail
    -- itself is written by dispatch-notifications). No data of a client.
    when 'invitation_sent' then
      title := 'Convite para ' || v_place;
      body := case when coalesce((p_payload ->> 'issued_by_platform')::boolean, false)
          then 'A Horélia convidou você para ' || v_place || ' no Horélia Negócios.'
          else coalesce(nullif(p_payload ->> 'invited_by_name', ''), 'A dona') || ' convidou você para '
            || v_place || ' no Horélia Negócios.' end;
    when 'establishment_submitted' then
      title := 'Salão enviado para análise';
      body := v_place || ' foi enviado para a análise da Horélia.';
    when 'establishment_approved' then
      title := 'Seu salão está no ar';
      body := v_place || ' foi aprovado pela Horélia.';
    when 'establishment_returned' then
      title := 'Seu salão voltou para ajustes';
      body := 'A Horélia devolveu ' || v_place || ' com um recado. Veja no Horélia Negócios.';
    when 'trial_ending' then
      title := 'Teste acabando';
      body := 'O teste de ' || v_place || ' termina em '
        || to_char((p_payload ->> 'trial_ends_on')::date, 'DD/MM') || '.';
    when 'trial_ended' then
      title := 'Teste terminou';
      body := 'O teste de ' || v_place || ' terminou em '
        || to_char((p_payload ->> 'trial_ends_on')::date, 'DD/MM') || '.';
    when 'second_factor_reset' then
      title := 'Segundo passo zerado';
      body := 'A Horélia zerou o segundo passo da sua entrada no Horélia Negócios. Crie outro no próximo acesso.';
  end case;
end;
$$;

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
  -- WhatsApp: never in this slice.
end;
$$;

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


-- Who an e-mail goes to (spec 005), now with the invitee: the e-mail of the
-- invitation, read at delivery (erased: no address, skipped), or the account
-- of the person when the notice is hers (the reset of her second factor,
-- M5). Horélia's inbox is known only to the function: no address here.
create or replace function private.delivery_address(p_notification public.notifications, p_channel public.delivery_channel)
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
    when p_notification.audience = 'invitee' and p_notification.payload ? 'invitation_id' then (
      select i.email from public.invitations i
      where i.id = nullif(p_notification.payload ->> 'invitation_id', '')::uuid
    )
    when p_notification.audience = 'invitee' then (
      select lower(u.email) from auth.users u
      join public.profiles p on p.id = u.id
      where u.id = p_notification.recipient_profile_id and u.email_confirmed_at is not null and p.deleted_at is null
    )
    when p_notification.audience = 'platform' then null
    else (
      select lower(x.contact_email) from public.establishments_private x where x.establishment_id = p_notification.establishment_id
    )
  end;
$$;

-- ---------------------------------------------------------------------------
-- The e-mail of an invitation (FR-004): the fields the function
-- dispatch-notifications reads (testdata/README.md of spec 010), one per
-- invitation, never with the e-mail itself. The history records it when the
-- e-mail really goes (finish_notification_delivery, below).
-- ---------------------------------------------------------------------------

create function private.enqueue_invitation_email(p_invitation_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_invitation public.invitations;
  v_name text;
begin
  select * into v_invitation from public.invitations i where i.id = p_invitation_id;
  if v_invitation.id is null or v_invitation.email is null or v_invitation.status <> 'pending' then
    return;
  end if;
  select e.name into v_name from public.establishments e where e.id = v_invitation.establishment_id;
  insert into public.notifications (establishment_id, audience, kind, deliver_at, payload, dedupe_key)
  values (
    v_invitation.establishment_id, 'invitee', 'invitation_sent', now(),
    jsonb_build_object(
      'invitation_id', v_invitation.id,
      'establishment_name', v_name,
      'invited_by_name', case when v_invitation.issued_by_platform then null else (
        select p.full_name from public.profiles p where p.id = v_invitation.invited_by
      ) end,
      'issued_by_platform', v_invitation.issued_by_platform,
      'role', v_invitation.role,
      'expires_at', v_invitation.expires_at
    ),
    'invitation_sent:' || v_invitation.id
  )
  on conflict (dedupe_key) do nothing;
  update public.invitations set last_email_at = now() where id = v_invitation.id;
end;
$$;

-- An invitation by e-mail whose e-mail did not go (FR-062): its notice was
-- handed to the queue and its e-mail failed, was skipped (no address to the
-- panel yet, no address, stale) or was never queued (the channel off).
create function private.invitation_email_failed(p_invitation_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.notifications n
    where n.dedupe_key = 'invitation_sent:' || p_invitation_id
      and n.status = 'delivered'
      and not exists (
        select 1 from public.notification_deliveries d
        where d.notification_id = n.id and d.channel = 'email' and d.status in ('queued', 'sending', 'sent')
      )
  );
$$;

-- The invitation of an owner, by Horélia (FR-001, FR-002): one pending at a
-- time per salon; a new one for another e-mail replaces the old.
create function private.invite_owner(p_establishment_id uuid, p_email text, p_actor uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_email text := nullif(lower(btrim(p_email)), '');
  v_status public.establishment_status;
  v_id uuid;
begin
  select e.status into v_status from public.establishments e where e.id = p_establishment_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  if v_email is null or not private.is_valid_email(v_email) then
    raise exception 'invalid_email';
  end if;
  -- A second owner is born from a change of role (spec 001).
  if exists (
    select 1 from public.memberships m
    where m.establishment_id = p_establishment_id and m.role = 'owner' and m.status = 'active'
  ) then
    raise exception 'invalid_role';
  end if;
  if exists (
    select 1 from public.invitations i
    where i.establishment_id = p_establishment_id and i.email = v_email
      and i.status = 'pending' and i.expires_at > now()
  ) then
    raise exception 'already_invited';
  end if;

  insert into public.invitations (establishment_id, role, email, invited_by, issued_by_platform)
  values (p_establishment_id, 'owner', v_email, p_actor, true)
  returning id into v_id;
  update public.invitations set status = 'cancelled', replaced_by = v_id
  where establishment_id = p_establishment_id and role = 'owner' and status = 'pending' and id <> v_id;
  perform private.enqueue_invitation_email(v_id);
  return v_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- create_invitation: recreated from spec 004 (FR-014, FR-047, FR-059). Also
-- refuses a second pending invitation for the same e-mail and a suspended
-- salon, and queues the e-mail. The limit of the plan is checked where a
-- record is created or activated (save_staff_member, spec 009, and the
-- trigger of spec 004, FR-021): a professional is always invited for a record.
-- ---------------------------------------------------------------------------

create or replace function public.create_invitation(
  p_establishment_id uuid,
  p_role public.membership_role,
  p_email text default null,
  p_staff_member_id uuid default null
)
returns table (invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_email text := nullif(lower(btrim(p_email)), '');
  v_status public.establishment_status;
  v_staff public.staff_members;
  v_token text;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  -- Spec 010 (FR-047): the team of a suspended salon keeps coming in, but
  -- nobody new is invited.
  if v_status = 'suspended' then
    raise exception 'establishment_suspended';
  end if;
  -- A second owner is born from a role change, never from an invitation.
  if p_role is null or p_role = 'owner' then
    raise exception 'invalid_role';
  end if;

  -- A professional is invited for her record; a manager may be (Q5e).
  if p_staff_member_id is null and p_role = 'professional' then
    raise exception 'staff_member_required';
  end if;
  if p_staff_member_id is not null then
    select * into v_staff from public.staff_members s where s.id = p_staff_member_id;
    if not found then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    if v_staff.establishment_id <> p_establishment_id then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if v_staff.profile_id is not null then
      raise exception 'staff_member_already_linked';
    end if;
  end if;

  if v_email is not null then
    if not private.is_valid_email(v_email) then
      raise exception 'invalid_email';
    end if;
    if exists (
      select 1
      from public.memberships m
      join auth.users u on u.id = m.profile_id
      where m.establishment_id = p_establishment_id
        and lower(u.email) = v_email
    ) then
      raise exception 'already_member';
    end if;
    -- Spec 010: one pending invitation per e-mail in a salon; "send again"
    -- is resend_invitation.
    if exists (
      select 1 from public.invitations i
      where i.establishment_id = p_establishment_id and i.email = v_email
        and i.status = 'pending' and i.expires_at > now()
    ) then
      raise exception 'already_invited';
    end if;
  else
    -- Two random UUIDs: 244 random bits, no extension needed.
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  end if;

  perform private.set_audit_context('owner');
  insert into public.invitations (establishment_id, role, email, token_hash, invited_by, staff_member_id)
  values (
    p_establishment_id,
    p_role,
    v_email,
    case when v_token is not null then encode(sha256(convert_to(v_token, 'UTF8')), 'hex') end,
    v_uid,
    p_staff_member_id
  )
  returning id into v_id;
  perform private.enqueue_invitation_email(v_id);
  perform private.clear_audit_context();

  invitation_id := v_id;
  token := v_token;
  return next;
end;
$$;

-- ---------------------------------------------------------------------------
-- resend_invitation (FR-002, FR-014; spec, Edge Cases): a new invitation with
-- 7 more days, the same role, record and channel; the old one is cancelled
-- and points to the new. The owner of the salon, or Horélia for the
-- invitation of an owner.
-- ---------------------------------------------------------------------------

create function public.resend_invitation(p_invitation_id uuid)
returns table (invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_old public.invitations;
  v_status public.establishment_status;
  v_token text;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_old from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_old.issued_by_platform then
    -- The admin first: nobody else learns whether the id exists.
    if not private.is_platform_admin() then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    perform private.require_platform_admin();
  elsif not private.has_role(v_old.establishment_id, '{owner}') then
    if v_old.establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')) then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select e.status into v_status from public.establishments e where e.id = v_old.establishment_id for update;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  if v_status = 'suspended' then
    raise exception 'establishment_suspended';
  end if;
  -- Accepted, waiting for the owner, declined, already replaced or erased:
  -- nothing to send again.
  if v_old.status not in ('pending', 'cancelled') or v_old.replaced_by is not null
    or (v_old.email is null and v_old.token_hash is null) then
    raise exception 'invitation_not_pending';
  end if;
  if v_old.staff_member_id is not null and exists (
    select 1 from public.staff_members s where s.id = v_old.staff_member_id and s.profile_id is not null
  ) then
    raise exception 'staff_member_already_linked';
  end if;
  if v_old.email is not null and exists (
    select 1
    from public.memberships m
    join auth.users u on u.id = m.profile_id
    where m.establishment_id = v_old.establishment_id and lower(u.email) = v_old.email
  ) then
    raise exception 'already_member';
  end if;
  if v_old.email is null then
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  end if;

  perform private.set_audit_context(case when v_old.issued_by_platform then 'platform_admin' else 'owner' end);
  insert into public.invitations (
    establishment_id, role, email, token_hash, invited_by, staff_member_id, issued_by_platform
  )
  values (
    v_old.establishment_id, v_old.role, v_old.email,
    case when v_token is not null then encode(sha256(convert_to(v_token, 'UTF8')), 'hex') end,
    v_uid, v_old.staff_member_id, v_old.issued_by_platform
  )
  returning id into v_id;
  update public.invitations
  set status = 'cancelled', replaced_by = v_id
  where id = v_old.id;
  perform private.write_audit(
    v_old.establishment_id, 'invitation.resent', 'invitations', v_id,
    jsonb_build_object('invitation_id', v_old.id),
    jsonb_build_object('invitation_id', v_id, 'role', v_old.role, 'email', v_old.email_masked)
  );
  perform private.enqueue_invitation_email(v_id);
  perform private.clear_audit_context();

  invitation_id := v_id;
  token := v_token;
  return next;
end;
$$;

-- ---------------------------------------------------------------------------
-- What the screen of an invitation shows (NGW-30, FR-005): its state and,
-- only while it waits for this person, the details. In any other state,
-- nothing of the salon but its name (and, when it is for another e-mail,
-- that e-mail masked, US-100 scenario 8; when it expired, who invited, for
-- "Peça um novo a {dona}").
-- ---------------------------------------------------------------------------

create function private.invitation_view(p_invitation public.invitations, p_check_email boolean)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_salon public.establishments;
  v_state text;
  v_email text := private.current_user_confirmed_email();
  v_invited_by text;
begin
  select * into v_salon from public.establishments e where e.id = p_invitation.establishment_id;
  v_invited_by := case when p_invitation.issued_by_platform then null else (
    select p.full_name from public.profiles p where p.id = p_invitation.invited_by
  ) end;
  v_state := case
    when v_salon.status = 'closed' then 'establishment_closed'
    when p_invitation.status in ('cancelled', 'declined') then 'cancelled'
    when p_invitation.status in ('accepted', 'awaiting_confirmation') then 'used'
    when p_check_email and p_invitation.email is not null and v_email is distinct from p_invitation.email
      then 'other_email'
    when p_invitation.expires_at <= now() then 'expired'
    else 'pending'
  end;
  if v_state = 'pending' then
    return jsonb_build_object(
      'state', v_state,
      'establishment_name', v_salon.name,
      'role', p_invitation.role,
      'expires_at', p_invitation.expires_at,
      'expires_on_local', private.local_date(p_invitation.expires_at, v_salon.timezone),
      'invited_by_name', v_invited_by,
      'issued_by_platform', p_invitation.issued_by_platform,
      'email_masked', p_invitation.email_masked
    );
  end if;
  return jsonb_build_object('state', v_state, 'establishment_name', v_salon.name)
    || case when v_state = 'other_email' then jsonb_build_object('email_masked', p_invitation.email_masked)
         else '{}'::jsonb end
    || case when v_state = 'expired' then jsonb_build_object(
         'invited_by_name', v_invited_by, 'issued_by_platform', p_invitation.issued_by_platform)
         else '{}'::jsonb end;
end;
$$;

create function public.get_invitation(p_invitation_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_invitation public.invitations;
begin
  perform private.require_signed_in();
  select * into v_invitation from public.invitations i where i.id = p_invitation_id;
  if v_invitation.id is null or v_invitation.token_hash is not null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return private.invitation_view(v_invitation, true);
end;
$$;

create function public.get_invitation_by_token(p_token text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_invitation public.invitations;
begin
  perform private.require_signed_in();
  select * into v_invitation from public.invitations i
  where i.token_hash = encode(sha256(convert_to(coalesce(p_token, ''), 'UTF8')), 'hex');
  if v_invitation.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return private.invitation_view(v_invitation, false);
end;
$$;

-- ---------------------------------------------------------------------------
-- list_team_access (FR-062, US-109): the access of each record and of each
-- person of the team, for the owner. One row per record (linked or not), per
-- person with no record (owner, manager) and per invitation for no record.
-- ---------------------------------------------------------------------------

create function public.list_team_access(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id)
    or p_establishment_id not in (select private.establishment_ids_for('{owner,manager,professional}')) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  return coalesce((
    select jsonb_agg(x.row order by x.sort_name, x.sort_id)
    from (
      -- Each record of a professional, with its account and its newest
      -- open invitation.
      select
        lower(s.display_name) as sort_name, s.id::text as sort_id,
        jsonb_build_object(
          'staff_member_id', s.id,
          'display_name', s.display_name,
          'membership_id', m.id,
          'role', coalesce(m.role, inv.role),
          'access', case
            when m.status = 'active' then 'active'
            when m.status = 'inactive' then 'inactive'
            when inv.status = 'awaiting_confirmation' then 'awaiting'
            when inv.status = 'pending' then 'invited'
            else 'none' end,
          'invitation', case when m.id is null and inv.id is not null then jsonb_build_object(
            'id', inv.id,
            'expires_at', inv.expires_at,
            'email_masked', inv.email_masked,
            'email_failed', inv.email is not null and private.invitation_email_failed(inv.id)
          ) end
        ) as row
      from public.staff_members s
      left join public.memberships m
        on m.establishment_id = s.establishment_id and s.profile_id is not null and m.profile_id = s.profile_id
      left join lateral (
        select i.* from public.invitations i
        where i.staff_member_id = s.id and i.status in ('pending', 'awaiting_confirmation')
        order by i.created_at desc, i.id desc limit 1
      ) inv on true
      where s.establishment_id = p_establishment_id
      union all
      -- Each person of the team with no record.
      select
        lower(coalesce(p.full_name, '')), m.id::text,
        jsonb_build_object(
          'staff_member_id', null,
          'display_name', p.full_name,
          'membership_id', m.id,
          'role', m.role,
          'access', case when m.status = 'active' then 'active' else 'inactive' end,
          'invitation', null
        )
      from public.memberships m
      join public.profiles p on p.id = m.profile_id
      where m.establishment_id = p_establishment_id
        and not exists (
          select 1 from public.staff_members s
          where s.establishment_id = m.establishment_id and s.profile_id = m.profile_id
        )
      union all
      -- Each open invitation for no record (a manager).
      select
        '~' || coalesce(i.email_masked, ''), i.id::text,
        jsonb_build_object(
          'staff_member_id', null,
          'display_name', null,
          'membership_id', null,
          'role', i.role,
          'access', case when i.status = 'awaiting_confirmation' then 'awaiting' else 'invited' end,
          'invitation', jsonb_build_object(
            'id', i.id,
            'expires_at', i.expires_at,
            'email_masked', i.email_masked,
            'email_failed', i.email is not null and private.invitation_email_failed(i.id)
          )
        )
      from public.invitations i
      where i.establishment_id = p_establishment_id and i.staff_member_id is null
        and i.status in ('pending', 'awaiting_confirmation')
    ) x
  ), '[]'::jsonb);
end;
$$;

-- ---------------------------------------------------------------------------
-- The admin opens a salon (FR-001, research R1): a draft with no owner and
-- the invitation of the owner by e-mail.
-- ---------------------------------------------------------------------------

create function public.admin_create_establishment_draft(
  p_name text,
  p_kind public.establishment_kind,
  p_owner_email text
)
returns table (establishment_id uuid, invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin uuid := (select auth.uid());
  v_name text := btrim(p_name);
  v_email text := nullif(lower(btrim(p_owner_email)), '');
  v_organization uuid;
  v_id uuid;
  v_base text;
  v_slug text;
begin
  perform private.require_platform_admin();
  if v_name is null or char_length(v_name) not between 2 and 80 then
    raise exception 'invalid_name';
  end if;
  if p_kind is null then
    raise exception 'invalid_kind';
  end if;
  if v_email is null or not private.is_valid_email(v_email) then
    raise exception 'invalid_email';
  end if;

  perform private.set_audit_context('platform_admin');
  insert into public.organizations (name, owner_profile_id)
  values (v_name, null)
  returning id into v_organization;

  -- The address on the web as create_establishment makes it (spec 001);
  -- out of the search until the owner chooses (FR-058).
  v_base := coalesce(nullif(btrim(left(private.slugify(v_name), 56), '-'), ''), 'estabelecimento');
  for v_suffix in 1..50 loop
    v_slug := case when v_suffix = 1 then v_base else v_base || '-' || v_suffix end;
    if private.is_valid_slug(v_slug)
      and not private.is_reserved_slug(v_slug)
      and not exists (select 1 from public.establishments e where e.slug = v_slug) then
      begin
        insert into public.establishments (organization_id, slug, name, kind, listed)
        values (v_organization, v_slug, v_name, p_kind, false)
        returning id into v_id;
        exit;
      exception
        when unique_violation then
          null;
      end;
    end if;
  end loop;
  if v_id is null then
    raise exception 'slug_unavailable';
  end if;
  insert into public.establishments_private (establishment_id) values (v_id);

  establishment_id := v_id;
  invitation_id := private.invite_owner(v_id, v_email, v_admin);
  token := null;
  perform private.clear_audit_context();
  return next;
end;
$$;

-- For a draft born by the import, or one whose invitation expired.
create function public.admin_invite_owner(p_establishment_id uuid, p_email text)
returns table (invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_platform_admin();
  perform private.set_audit_context('platform_admin');
  invitation_id := private.invite_owner(p_establishment_id, p_email, (select auth.uid()));
  token := null;
  perform private.clear_audit_context();
  return next;
end;
$$;

-- ---------------------------------------------------------------------------
-- accept_invitation: recreated from spec 001. The invitation of an owner
-- makes her an active owner at once (FR-002), and the organization of the
-- salon becomes hers if it had nobody.
-- ---------------------------------------------------------------------------

create or replace function public.accept_invitation(p_invitation_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_invitation public.invitations;
  v_email text;
  v_membership uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_invitation from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select lower(u.email) into v_email
  from auth.users u
  where u.id = v_uid and u.email_confirmed_at is not null;
  if v_invitation.email is null or v_email is null or v_email <> v_invitation.email then
    raise exception 'invitation_email_mismatch';
  end if;
  if v_invitation.status <> 'pending' then
    raise exception 'invitation_not_pending';
  end if;
  if v_invitation.expires_at <= now() then
    raise exception 'invitation_expired';
  end if;
  -- The invitation of an owner is Horélia's, not of an owner of the salon.
  if not v_invitation.issued_by_platform and not private.invited_by_active_owner(v_invitation) then
    raise exception 'invitation_revoked';
  end if;
  if exists (
    select 1 from public.memberships m
    where m.establishment_id = v_invitation.establishment_id and m.profile_id = v_uid
  ) then
    raise exception 'already_member';
  end if;

  perform private.set_audit_context('self');
  update public.invitations
  set status = 'accepted', accepted_by = v_uid, accepted_at = now()
  where id = p_invitation_id and status = 'pending' and expires_at > now();
  if not found then
    raise exception 'invitation_not_pending';
  end if;
  insert into public.memberships (establishment_id, profile_id, role)
  values (v_invitation.establishment_id, v_uid, v_invitation.role)
  returning id into v_membership;
  if v_invitation.role = 'owner' then
    update public.organizations o set owner_profile_id = v_uid
    from public.establishments e
    where e.id = v_invitation.establishment_id and o.id = e.organization_id and o.owner_profile_id is null;
  end if;
  perform private.clear_audit_context();
  return v_membership;
end;
$$;

-- ---------------------------------------------------------------------------
-- The retention of FR-049 (choice 6): the e-mail of an invitation that
-- expired, was cancelled or declined is erased 30 days after; the masked one
-- stays. Daily, 05:17 UTC.
-- ---------------------------------------------------------------------------

create function private.erase_expired_invitation_emails(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row record;
  v_count int := 0;
begin
  perform set_config('horelia.erasure', 'on', true);
  perform private.set_audit_context('system');
  for v_row in
    select i.id, i.establishment_id, i.email_masked
    from public.invitations i
    where i.email is not null
      and (
        (i.status = 'pending' and i.expires_at <= p_now - interval '30 days')
        or (i.status in ('cancelled', 'declined') and i.updated_at <= p_now - interval '30 days')
      )
    for update skip locked
  loop
    update public.invitations set email = null, email_erased_at = p_now where id = v_row.id;
    perform private.write_audit(
      v_row.establishment_id, 'invitation.email_erased', 'invitations', v_row.id, null,
      jsonb_build_object('email', v_row.email_masked)
    );
    v_count := v_count + 1;
  end loop;
  perform private.clear_audit_context();
  perform set_config('horelia.erasure', '', true);
  return v_count;
end;
$$;

select cron.schedule('invitations-erase-emails', '17 5 * * *', $$select private.erase_expired_invitation_emails()$$);

-- ---------------------------------------------------------------------------
-- The import of spec 004, recreated once (FR-003, research R1): an owner
-- e-mail with no account opens the salon with no owner and invites her;
-- sending for review is refused (submit_is_owner_only). The rest is the
-- version of spec 004.
-- ---------------------------------------------------------------------------

create or replace function public.admin_import_catalog(p_document jsonb, p_submit boolean default false)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin uuid := (select auth.uid());
  v_doc jsonb := coalesce(p_document, '{}'::jsonb);
  v_est jsonb := coalesce(v_doc -> 'establishment', '{}'::jsonb);
  v_statement text := coalesce(nullif(v_doc ->> 'statement_version', ''), '2026-11');
  v_errors jsonb := '[]'::jsonb;
  v_owner uuid;
  v_owner_email text := lower(btrim(coalesce(p_document -> 'establishment' ->> 'owner_email', '')));
  v_actor uuid;
  v_id uuid;
  v_status public.establishment_status;
  v_new boolean := false;
  v_organization uuid;
  v_item jsonb;
  v_n int;
  v_service_keys jsonb := '{}'::jsonb;
  v_staff_keys jsonb := '{}'::jsonb;
  v_uuid uuid;
  v_uuids uuid[];
  v_type uuid;
  v_existed boolean;
  v_replaced text[] := '{}'::text[];
  v_paths text[];
  v_email text;
  v_role public.membership_role;
  v_invitation public.invitations;
  v_summary jsonb := jsonb_build_object(
    'services_created', 0, 'services_updated', 0, 'services_paused', 0,
    'staff_created', 0, 'staff_updated', 0, 'staff_deactivated', 0,
    'photos_created', 0, 'photos_updated', 0, 'photos_deleted', 0, 'invitations_created', 0
  );
  v_code text;
  v_detail text;
begin
  perform private.require_platform_admin();
  -- Spec 010 (FR-003): sending for review is the owner's, in the panel.
  if coalesce(p_submit, false) then
    raise exception 'submit_is_owner_only';
  end if;
  if (v_doc ->> 'format_version') is distinct from '1'
    or nullif(btrim(v_doc ->> 'file_name'), '') is null
    or coalesce(v_doc ->> 'document_hash', '') !~ '^[0-9a-f]{64}$' then
    raise exception 'import_invalid' using detail = jsonb_build_array(
      jsonb_build_object('sheet', null, 'row', null, 'field', 'format_version', 'code', 'invalid_document')
    )::text;
  end if;

  -- 1. The owner: an account with that e-mail, confirmed (scenario 6).
  -- Spec 010 (FR-003, research R1): an e-mail with no account is no longer
  -- refused; the salon waits for its owner and she is invited.
  begin
    v_owner := private.confirmed_account_id(v_owner_email);
  exception
    when sqlstate 'P0002' then
      if not private.is_valid_email(v_owner_email) then
        raise exception 'invalid_email';
      end if;
      v_owner := null;
    when others then
      raise exception 'owner_account_not_eligible';
  end;

  perform private.set_audit_context('platform_admin', 'catalog_import');

  -- 2. The salon: the one born by import with that address, or a new one.
  select e.id, e.status into v_id, v_status from public.establishments e
  where e.slug = lower(btrim(v_est ->> 'slug'));
  if v_id is not null then
    if not exists (select 1 from public.catalog_imports i where i.establishment_id = v_id) then
      raise exception 'establishment_not_imported';
    end if;
    if v_status = 'closed' then
      raise exception 'establishment_closed';
    end if;
    if not exists (
      select 1 from public.memberships m
      where m.establishment_id = v_id and m.profile_id = v_owner and m.role = 'owner' and m.status = 'active'
    ) then
      -- Spec 010: a salon still waiting for its owner is imported again
      -- with her e-mail, account or not.
      if exists (
        select 1 from public.memberships m
        where m.establishment_id = v_id and m.role = 'owner' and m.status = 'active'
      ) then
        raise exception 'owner_account_not_eligible';
      end if;
      v_owner := null;
    end if;
  else
    v_new := true;
    v_id := coalesce(nullif(v_est ->> 'id', '')::uuid, gen_random_uuid());
    select o.id into v_organization from public.organizations o
    where v_owner is not null and o.owner_profile_id = v_owner order by o.created_at, o.id limit 1;
    begin
      if v_organization is null then
        insert into public.organizations (name, owner_profile_id)
        values (btrim(v_est ->> 'name'), v_owner)
        returning id into v_organization;
      end if;
      -- Out of the search until the owner confirms (scenario 5).
      insert into public.establishments (id, organization_id, slug, name, kind, listed)
      values (
        v_id, v_organization, lower(btrim(v_est ->> 'slug')), btrim(v_est ->> 'name'),
        (v_est ->> 'kind')::public.establishment_kind, false
      );
      insert into public.establishments_private (establishment_id) values (v_id);
      if v_owner is not null then
        insert into public.memberships (establishment_id, profile_id, role) values (v_id, v_owner, 'owner');
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      raise exception 'import_invalid' using detail = jsonb_build_array(
        private.import_error(v_est, v_code, coalesce(nullif(v_detail, ''), 'establishment'))
      )::text;
    end;
  end if;

  -- Who declares the photos: the owner, or the admin while the salon waits
  -- for its owner (spec 010).
  v_actor := coalesce(v_owner, v_admin);

  -- 3. The salon's data, its plan and the order of its categories.
  begin
    update public.establishments
    set name = coalesce(nullif(btrim(v_est ->> 'name'), ''), name),
      kind = coalesce((v_est ->> 'kind')::public.establishment_kind, kind),
      timezone = coalesce(nullif(v_est ->> 'timezone', ''), 'America/Sao_Paulo'),
      postal_code = v_est ->> 'postal_code',
      street = v_est ->> 'street',
      street_number = v_est ->> 'street_number',
      address_complement = v_est ->> 'address_complement',
      district = v_est ->> 'district',
      city = v_est ->> 'city',
      state = v_est ->> 'state',
      latitude = (v_est ->> 'latitude')::double precision,
      longitude = (v_est ->> 'longitude')::double precision,
      whatsapp_e164 = v_est ->> 'whatsapp_e164',
      accent_color = v_est ->> 'accent_color',
      tagline = v_est ->> 'tagline',
      initials = v_est ->> 'initials',
      description = v_est ->> 'description',
      instagram_handle = v_est ->> 'instagram_handle',
      amenities = coalesce((select array_agg(x::public.amenity) from jsonb_array_elements_text(v_est -> 'amenities') as x), '{}'),
      payment_methods = coalesce((select array_agg(x::public.payment_method) from jsonb_array_elements_text(v_est -> 'payment_methods') as x), '{}'),
      goes_to_client = coalesce((v_est ->> 'goes_to_client')::boolean, false)
    where id = v_id;
  exception when others then
    get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
    v_errors := v_errors || private.import_error(v_est, v_code, v_detail);
  end;
  begin
    update public.establishments_private
    set document_type = v_est ->> 'document_type',
      document_number = v_est ->> 'document_number',
      contact_email = v_est ->> 'contact_email',
      contact_phone_e164 = v_est ->> 'contact_phone_e164'
    where establishment_id = v_id;
  exception when others then
    get stacked diagnostics v_code = message_text;
    v_errors := v_errors || private.import_error(v_est, v_code, 'document');
  end;
  if nullif(v_est ->> 'plan_code', '') is not null then
    if not exists (select 1 from public.plans p where p.code = v_est ->> 'plan_code' and p.active) then
      v_errors := v_errors || private.import_error(v_est, 'plan_not_found', 'plan_code');
    else
      insert into public.subscriptions (establishment_id, plan_id, assigned_by)
      select v_id, p.id, v_admin from public.plans p where p.code = v_est ->> 'plan_code'
      on conflict (establishment_id) do update
        set plan_id = excluded.plan_id, assigned_by = excluded.assigned_by
        where public.subscriptions.plan_id is distinct from excluded.plan_id;
    end if;
  end if;
  begin
    select array_agg(n.id order by x.i) into v_uuids
    from jsonb_array_elements_text(coalesce(v_est -> 'niche_order', '[]'::jsonb)) with ordinality as x (v, i)
    left join public.niches n on n.code = x.v or private.search_doc(n.name) = private.search_doc(x.v);
    perform private.apply_niche_order(v_id, coalesce(v_uuids, '{}'::uuid[]));
  exception when others then
    get stacked diagnostics v_code = message_text;
    v_errors := v_errors || private.import_error(v_est, v_code, 'niche_order');
  end;

  -- 4. Hours of the salon, closures and holidays.
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'business_hours', '[]'::jsonb)) as e loop
    begin
      perform private.apply_week_hours(v_id, null, jsonb_build_array(v_item - 'source'));
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code);
    end;
  end loop;
  begin
    perform private.apply_week_hours(
      v_id, null,
      coalesce((select jsonb_agg(e - 'source') from jsonb_array_elements(v_doc -> 'business_hours') as e), '[]'::jsonb)
    );
  exception when others then
    get stacked diagnostics v_code = message_text;
    if v_code = 'hours_overlap' then
      v_errors := v_errors || jsonb_build_object('sheet', 'Horários', 'row', null, 'field', null, 'code', v_code);
    end if;
  end;
  -- Only what an import wrote is replaced; the owner's own stay.
  update public.establishment_closures set deleted_at = now()
  where establishment_id = v_id and deleted_at is null and import_key is not null;
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'closures', '[]'::jsonb)) as e loop
    begin
      perform private.apply_closure(v_id, (v_item ->> 'starts_on')::date, (v_item ->> 'ends_on')::date, v_item ->> 'note', 'import');
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code);
    end;
  end loop;
  delete from public.establishment_holiday_openings where establishment_id = v_id and import_key is not null;
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'holiday_openings', '[]'::jsonb)) as e loop
    select h.id into v_uuid from public.holidays h where h.holiday_date = (v_item ->> 'holiday_date')::date;
    if v_uuid is null then
      v_errors := v_errors || private.import_error(v_item, 'holiday_not_found', 'holiday_date');
    else
      insert into public.establishment_holiday_openings (establishment_id, holiday_id, import_key)
      values (v_id, v_uuid, 'import') on conflict do nothing;
    end if;
  end loop;

  -- 5. Services. What left the sheet is paused, not deleted (scenario 3).
  update public.services s set status = 'paused'
  where s.establishment_id = v_id and s.status = 'active' and s.import_key is not null
    and not exists (
      select 1 from jsonb_array_elements(coalesce(v_doc -> 'services', '[]'::jsonb)) as e
      where e ->> 'key' = s.import_key
    );
  get diagnostics v_n = row_count;
  v_summary := jsonb_set(v_summary, '{services_paused}', to_jsonb(v_n));
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'services', '[]'::jsonb)) as e loop
    v_type := private.resolve_service_type(v_item);
    if v_type is null then
      v_errors := v_errors || private.import_error(v_item, 'service_type_not_found', 'service_type');
      continue;
    end if;
    v_existed := exists (select 1 from public.services s where s.establishment_id = v_id and s.import_key = v_item ->> 'key');
    begin
      v_uuid := private.apply_service(
        v_id,
        (v_item - 'source' - 'photo' - 'id' - 'service_type_code' - 'niche' - 'service_type')
          || jsonb_build_object('service_type_id', v_type)
      );
      v_service_keys := v_service_keys || jsonb_build_object(v_item ->> 'key', v_uuid);
      v_summary := jsonb_set(v_summary, case when v_existed then '{services_updated}' else '{services_created}' end::text[],
        to_jsonb((v_summary ->> case when v_existed then 'services_updated' else 'services_created' end)::int + 1));
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, v_detail);
      continue;
    end;
    -- Its photo; a photo that left the sheet is deleted (P7).
    begin
      if v_item -> 'photo' is not null and jsonb_typeof(v_item -> 'photo') = 'object' then
        select p.replaced_paths into v_paths from private.apply_photo(
          v_id,
          ((v_item -> 'photo') - 'authorization')
            || jsonb_build_object('kind', 'service', 'service_id', v_uuid, 'key', 'service:' || (v_item ->> 'key'))
            || case when coalesce((v_item -> 'photo' ->> 'authorization')::boolean, false)
              then jsonb_build_object('authorization', jsonb_build_object('statement_version', v_statement)) else '{}'::jsonb end,
          v_actor, 'import') as p;
        v_replaced := v_replaced || v_paths;
      else
        select array_agg(x) into v_paths from (
          select unnest(private.delete_photo_row(p.id)) as x from public.catalog_photos p
          where p.service_id = v_uuid and p.kind = 'service' and p.deleted_at is null and p.import_key is not null
        ) d;
        v_replaced := v_replaced || coalesce(v_paths, '{}'::text[]);
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, coalesce(nullif(v_detail, ''), 'photo'));
    end;
  end loop;

  -- 6. Team. The ones that left are deactivated first, then the inactive
  -- rows, then the active ones, so the places of the plan are counted right.
  update public.staff_members m set active = false
  where m.establishment_id = v_id and m.active and m.import_key is not null
    and not exists (
      select 1 from jsonb_array_elements(coalesce(v_doc -> 'staff', '[]'::jsonb)) as e
      where e ->> 'key' = m.import_key
    );
  get diagnostics v_n = row_count;
  v_summary := jsonb_set(v_summary, '{staff_deactivated}', to_jsonb(v_n));
  for v_item, v_n in
    select e, i from jsonb_array_elements(coalesce(v_doc -> 'staff', '[]'::jsonb)) with ordinality as x (e, i)
    order by coalesce((e ->> 'active')::boolean, true), i
  loop
    v_existed := exists (select 1 from public.staff_members m where m.establishment_id = v_id and m.import_key = v_item ->> 'key');
    begin
      -- The tool sends the id of a new record (the path of her photos has
      -- it); a record imported before keeps its own.
      v_uuid := private.apply_staff_member(v_id, jsonb_build_object(
        'id', coalesce(
          (select m.id::text from public.staff_members m where m.establishment_id = v_id and m.import_key = v_item ->> 'key'),
          v_item ->> 'id'),
        'key', v_item ->> 'key', 'display_name', v_item ->> 'display_name', 'role_short', v_item ->> 'role_short',
        'role_long', v_item ->> 'role_long', 'bio', v_item ->> 'bio',
        'active', coalesce((v_item ->> 'active')::boolean, true), 'position', v_n
      ));
      v_staff_keys := v_staff_keys || jsonb_build_object(v_item ->> 'key', v_uuid);
      v_summary := jsonb_set(v_summary, case when v_existed then '{staff_updated}' else '{staff_created}' end::text[],
        to_jsonb((v_summary ->> case when v_existed then 'staff_updated' else 'staff_created' end)::int + 1));
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, case when v_code = 'staff_limit_reached' then 'plan' else v_detail end);
      continue;
    end;
    begin
      select array_agg((v_service_keys ->> k)::uuid) into v_uuids
      from jsonb_array_elements_text(coalesce(v_item -> 'service_keys', '[]'::jsonb)) as k;
      if exists (
        select 1 from jsonb_array_elements_text(coalesce(v_item -> 'service_keys', '[]'::jsonb)) as k
        where not v_service_keys ? k
      ) then
        raise exception 'staff_service_mismatch';
      end if;
      perform private.apply_staff_services(v_uuid, coalesce(v_uuids, '{}'::uuid[]));
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code, 'service_keys');
    end;
    begin
      -- No rows: the schedule equals the hours of the salon (FR-024).
      perform private.apply_week_hours(v_id, v_uuid, case
        when jsonb_array_length(coalesce(v_item -> 'work_schedule', '[]'::jsonb)) > 0
          then (select jsonb_agg(e - 'source') from jsonb_array_elements(v_item -> 'work_schedule') as e)
        else private.business_week_json(v_id)
      end);
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code, 'work_schedule');
    end;
    begin
      if v_item -> 'photo' is not null and jsonb_typeof(v_item -> 'photo') = 'object' then
        select p.replaced_paths into v_paths from private.apply_photo(
          v_id,
          (v_item -> 'photo') || jsonb_build_object('kind', 'staff', 'staff_member_id', v_uuid, 'key', 'staff:' || (v_item ->> 'key'))
            || case when coalesce((v_item ->> 'authorization')::boolean, false)
              then jsonb_build_object('authorization', jsonb_build_object('statement_version', v_statement)) else '{}'::jsonb end,
          v_actor, 'import') as p;
        v_replaced := v_replaced || v_paths;
      else
        select array_agg(x) into v_paths from (
          select unnest(private.delete_photo_row(p.id)) as x from public.catalog_photos p
          where p.staff_member_id = v_uuid and p.kind = 'staff' and p.deleted_at is null and p.import_key is not null
        ) d;
        v_replaced := v_replaced || coalesce(v_paths, '{}'::text[]);
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, coalesce(nullif(v_detail, ''), 'photo'));
    end;
    -- Access to the agenda of spec 005 (P8): the owner's own record is
    -- linked to her; an e-mail gets the invitation of spec 001, in her name.
    begin
      if coalesce((v_item ->> 'is_owner')::boolean, false) and v_owner is null then
        -- Spec 010: no owner yet; her record waits, linked by her later.
        null;
      elsif coalesce((v_item ->> 'is_owner')::boolean, false) then
        if not exists (select 1 from public.staff_members m where m.id = v_uuid and m.profile_id = v_owner) then
          if exists (select 1 from public.staff_members m where m.id = v_uuid and m.profile_id is not null) then
            raise exception 'staff_member_already_linked';
          end if;
          if exists (select 1 from public.staff_members m where m.establishment_id = v_id and m.profile_id = v_owner) then
            raise exception 'account_already_linked';
          end if;
          update public.staff_members set profile_id = v_owner where id = v_uuid;
        end if;
      elsif nullif(btrim(v_item ->> 'email'), '') is not null then
        v_email := lower(btrim(v_item ->> 'email'));
        v_role := coalesce(nullif(v_item ->> 'role', ''), 'professional')::public.membership_role;
        if v_role = 'owner' then
          raise exception 'invalid_role';
        end if;
        if not private.is_valid_email(v_email) then
          raise exception 'invalid_email';
        end if;
        if v_owner is null then
          -- Spec 010: the team is invited by the owner once she is in.
          v_summary := jsonb_set(v_summary, '{invitations_waiting_owner}',
            to_jsonb(coalesce((v_summary ->> 'invitations_waiting_owner')::int, 0) + 1));
        elsif not exists (select 1 from public.staff_members m where m.id = v_uuid and m.profile_id is not null) then
          select * into v_invitation from public.invitations i
          where i.staff_member_id = v_uuid and i.status = 'pending' and i.expires_at > now()
          order by i.created_at desc limit 1;
          if v_invitation.id is null or v_invitation.email is distinct from v_email or v_invitation.role <> v_role then
            if exists (
              select 1 from public.memberships m join auth.users u on u.id = m.profile_id
              where m.establishment_id = v_id and lower(u.email) = v_email
            ) then
              raise exception 'already_member';
            end if;
            update public.invitations set status = 'cancelled'
            where staff_member_id = v_uuid and status = 'pending';
            insert into public.invitations (establishment_id, role, email, invited_by, staff_member_id)
            values (v_id, v_role, v_email, v_owner, v_uuid);
            v_summary := jsonb_set(v_summary, '{invitations_created}', to_jsonb((v_summary ->> 'invitations_created')::int + 1));
          end if;
          v_invitation := null;
        end if;
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code, 'email');
    end;
  end loop;
  -- Records that left the sheet follow the hours of the salon, so a smaller
  -- week does not leave them outside.
  for v_uuid in
    select m.id from public.staff_members m
    where m.establishment_id = v_id and m.import_key is not null
      and not (m.id::text in (select x from jsonb_each_text(v_staff_keys) as j (k, x)))
  loop
    perform private.apply_week_hours(v_id, v_uuid, private.business_week_json(v_id));
  end loop;

  -- 7. Gallery and portfolio. A photo that left the sheet is deleted (P7).
  select array_agg(x) into v_paths from (
    select unnest(private.delete_photo_row(p.id)) as x from public.catalog_photos p
    where p.establishment_id = v_id and p.deleted_at is null
      and (
        (p.kind in ('gallery', 'portfolio') and p.import_key is not null
          and not exists (
            select 1 from jsonb_array_elements(coalesce(v_doc -> 'photos', '[]'::jsonb)) as e where e ->> 'key' = p.import_key
          ))
        or (p.kind = 'logo' and p.import_key = 'logo' and jsonb_typeof(v_est -> 'logo') is distinct from 'object')
        or (p.kind = 'cover' and p.import_key = 'cover' and jsonb_typeof(v_est -> 'cover') is distinct from 'object')
      )
  ) d;
  v_replaced := v_replaced || coalesce(v_paths, '{}'::text[]);
  v_summary := jsonb_set(v_summary, '{photos_deleted}', to_jsonb(coalesce(cardinality(v_paths), 0) / 2));
  for v_item in
    select e from jsonb_array_elements(
      coalesce(v_doc -> 'photos', '[]'::jsonb)
      || case when jsonb_typeof(v_est -> 'logo') = 'object'
        then jsonb_build_array((v_est -> 'logo') || jsonb_build_object('kind', 'logo', 'key', 'logo', 'source', v_est -> 'source')) else '[]'::jsonb end
      || case when jsonb_typeof(v_est -> 'cover') = 'object'
        then jsonb_build_array((v_est -> 'cover') || jsonb_build_object('kind', 'cover', 'key', 'cover', 'source', v_est -> 'source')) else '[]'::jsonb end
    ) as e
  loop
    v_existed := exists (
      select 1 from public.catalog_photos p
      where p.establishment_id = v_id and p.import_key = v_item ->> 'key' and p.deleted_at is null
    );
    begin
      if nullif(v_item ->> 'staff_key', '') is not null and not v_staff_keys ? (v_item ->> 'staff_key') then
        raise exception 'not_found' using detail = 'staff_key';
      end if;
      if nullif(v_item ->> 'service_key', '') is not null and not v_service_keys ? (v_item ->> 'service_key') then
        raise exception 'portfolio_service_required' using detail = 'service_key';
      end if;
      select p.replaced_paths into v_paths from private.apply_photo(
        v_id,
        (v_item - 'source' - 'staff_key' - 'service_key' - 'authorization')
          || jsonb_strip_nulls(jsonb_build_object(
            'staff_member_id', v_staff_keys ->> (v_item ->> 'staff_key'),
            'service_id', v_service_keys ->> (v_item ->> 'service_key')
          ))
          || case when coalesce((v_item ->> 'authorization')::boolean, false)
            then jsonb_build_object('authorization', jsonb_build_object('statement_version', v_statement)) else '{}'::jsonb end,
        v_actor, 'import') as p;
      v_replaced := v_replaced || v_paths;
      v_summary := jsonb_set(v_summary, case when v_existed then '{photos_updated}' else '{photos_created}' end::text[],
        to_jsonb((v_summary ->> case when v_existed then 'photos_updated' else 'photos_created' end)::int + 1));
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      -- The logo and the cover are on the row of the salon: the field says which.
      v_errors := v_errors || private.import_error(v_item, v_code, coalesce(nullif(v_detail, ''),
        case when v_item ->> 'kind' in ('logo', 'cover') then v_item ->> 'kind' end));
    end;
  end loop;

  -- 8. Rules of the whole: the schedules inside the hours of the salon.
  begin
    perform private.check_schedules_now();
  exception when others then
    get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
    v_errors := v_errors || jsonb_build_object('sheet', 'Horários', 'row', null, 'field', v_detail, 'code', v_code);
  end;

  -- 10. Any error undoes everything, the new salon included (SC-008).
  if jsonb_array_length(v_errors) > 0 then
    raise exception 'import_invalid' using detail = v_errors::text;
  end if;

  -- Spec 010: the salon waiting for its owner gets the invitation of the
  -- owner, unless one for that e-mail is still pending.
  if v_owner is null and not exists (
    select 1 from public.invitations i
    where i.establishment_id = v_id and i.role = 'owner' and i.email = v_owner_email
      and i.status = 'pending' and i.expires_at > now()
  ) then
    perform private.invite_owner(v_id, v_owner_email, v_admin);
    v_summary := v_summary || jsonb_build_object('owner_invitations_created', 1);
  end if;

  insert into public.catalog_imports (id, establishment_id, imported_by, file_name, document_hash, summary)
  values (
    coalesce(nullif(v_doc ->> 'import_id', '')::uuid, gen_random_uuid()), v_id, v_admin,
    btrim(v_doc ->> 'file_name'), v_doc ->> 'document_hash', v_summary
  );
  perform private.clear_audit_context();

  return jsonb_build_object(
    'import_id', coalesce(nullif(v_doc ->> 'import_id', '')::uuid, (
      select i.id from public.catalog_imports i where i.establishment_id = v_id order by i.created_at desc limit 1)),
    'establishment_id', v_id,
    'created', v_new,
    'summary', v_summary,
    'replaced_paths', to_jsonb(v_replaced)
  );
end;
$$;


revoke execute on function public.admin_import_catalog(jsonb, boolean) from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Grants (contracts/rpc.md): the screens and the admin call the public
-- functions as authenticated; the helpers are for nobody.
-- ---------------------------------------------------------------------------

revoke execute on function private.delivery_address(public.notifications, public.delivery_channel) from public, anon, authenticated, service_role;
revoke execute on function private.enqueue_invitation_email(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.invitation_email_failed(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.invite_owner(uuid, text, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.invitation_view(public.invitations, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.erase_expired_invitation_emails(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.invitations_guard_open() from public, anon, authenticated, service_role;
revoke execute on function private.notification_text(public.notification_kind, jsonb, text) from public, anon, authenticated, service_role;
revoke execute on function private.deliver_notification(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.delivery_skip_reason(public.notifications, public.delivery_channel, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.claim_notification_deliveries_at(int, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.finish_notification_delivery(uuid, text, text, text) from public, anon, authenticated;
grant execute on function public.finish_notification_delivery(uuid, text, text, text) to service_role;

revoke execute on function public.create_invitation(uuid, public.membership_role, text, uuid) from public, anon, service_role;
revoke execute on function public.resend_invitation(uuid) from public, anon, service_role;
revoke execute on function public.get_invitation(uuid) from public, anon, service_role;
revoke execute on function public.get_invitation_by_token(text) from public, anon, service_role;
revoke execute on function public.list_team_access(uuid) from public, anon, service_role;
revoke execute on function public.admin_create_establishment_draft(text, public.establishment_kind, text) from public, anon, service_role;
revoke execute on function public.admin_invite_owner(uuid, text) from public, anon, service_role;
revoke execute on function public.accept_invitation(uuid) from public, anon, service_role;

grant execute on function public.create_invitation(uuid, public.membership_role, text, uuid) to authenticated;
grant execute on function public.resend_invitation(uuid) to authenticated;
grant execute on function public.get_invitation(uuid) to authenticated;
grant execute on function public.get_invitation_by_token(text) to authenticated;
grant execute on function public.list_team_access(uuid) to authenticated;
grant execute on function public.admin_create_establishment_draft(text, public.establishment_kind, text) to authenticated;
grant execute on function public.admin_invite_owner(uuid, text) to authenticated;
grant execute on function public.accept_invitation(uuid) to authenticated;
