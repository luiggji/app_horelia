-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M7: who receives what when the salon acts
-- (contracts/avisos.md; research R12). FR-026 to FR-029; US-085.
--
-- The salon books (source establishment): the client with an account gets
-- "Horário marcado pelo salão" instead of "Horário confirmado", with the
-- reminder; the salon gets nothing (FR-029: whoever acts is never told, and
-- spec 010 counts on it). The salon reschedules (horelia.salon_action =
-- 'reschedule'): the client gets "Seu horário mudou", the salon nothing.
-- Without an account, nobody is told (M3). The three new kinds go to the
-- list, the e-mail and the push by the keys of channel of the client, in
-- "Confirmações e lembretes" (always on, spec 006 FR-030), out of the quiet
-- hours with the exception of the same local day (spec 005, Q8). The texts
-- open with the name of the salon, without an article (decisions.md 6.5).
-- Nothing of the team goes to a text: no internal note, no note of the
-- record, no reason, no name of who acted (FR-026).


-- The texts (pt-BR, the time in the time zone of the salon): the three new
-- kinds, after the ones of specs 005 to 007.

create or replace function private.notification_text(p_kind public.notification_kind, p_payload jsonb, p_tz text, out title text, out body text)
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
  end case;
end;
$$;


-- The kinds that go by push (spec 006): the three new ones too.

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
    'review_invitation',
    -- Spec 008: booked and moved by the salon, the merge request.
    'appointment_booked_by_establishment', 'appointment_rescheduled_by_establishment', 'client_merge_request'
  ]::public.notification_kind[];
$$;


-- The data of a push (spec 006): the two notices of a time carry the
-- appointment and its start (expires_at, as the cancel of the salon); the
-- merge request carries the request and the end of its 7 days.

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
  if p_notification.kind in ('appointment_reminder', 'appointment_cancelled_by_establishment',
                             'appointment_booked_by_establishment', 'appointment_rescheduled_by_establishment') then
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
  elsif p_notification.kind = 'client_merge_request' then
    v_out := v_out || jsonb_build_object(
      'merge_request_id', p_notification.payload ->> 'merge_request_id',
      'expires_at', private.utc_text((p_notification.payload ->> 'expires_at')::timestamptz)
    );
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


-- A new appointment (spec 005; M3 of this spec): booked by the salon, the
-- client with an account gets "Horário marcado pelo salão" (out of the quiet
-- hours unless it is for the same local day) and the reminder; the salon
-- gets nothing.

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
    if v_row.source = 'establishment' then
      if v_row.client_profile_id is not null then
        perform private.notify('appointment_booked_by_establishment', v_row.establishment_id, v_row.client_profile_id, v_row.id, null,
          private.quiet_hours_adjust(v_row.establishment_id, v_now,
            private.local_date(v_row.starts_at, (select e.timezone from public.establishments e where e.id = v_row.establishment_id)), v_now),
          v_payload || jsonb_build_object('appointment_id', v_row.id), 'booked_by_establishment:' || v_row.id, v_now);
      end if;
    else
      if v_row.client_profile_id is not null then
        perform private.notify('appointment_confirmed', v_row.establishment_id, v_row.client_profile_id, v_row.id, null,
          v_now, v_payload, 'confirmed:' || v_row.id, v_now);
      end if;
      perform private.notify('establishment_new_appointment', v_row.establishment_id, null, v_row.id, null,
        v_now, v_payload, 'establishment_new:' || v_row.id, v_now);
    end if;
    perform private.schedule_reminder(v_row.id, v_now);
  end loop;
  return null;
end;
$$;


-- A change (spec 005; M3 of this spec): the rescheduling by the salon tells
-- the salon nothing and leaves the notice of the client and the reminder to
-- its function (it also covers a change of professional alone).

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

  if coalesce(current_setting('horelia.salon_action', true), '') = 'reschedule' then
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


-- The rescheduling by the salon (M6): after the reminder, "Seu horário
-- mudou" to the client with an account, with the time before; deduplicated
-- per request.

create or replace function private.salon_reschedule_at(p_appointment_id uuid, p_moves jsonb, p_starts_at timestamptz, p_local_date date, p_local_time time without time zone, p_confirm_outside_hours boolean, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role text := private.salon_reschedule_role(p_appointment_id);
  v_fit_in boolean := p_local_date is not null or p_local_time is not null;
  v_row public.appointments;
  v_tz text;
  v_rule int;
  v_before private.booking_line[];
  v_lines private.booking_line[];
  v_start timestamptz;
  v_delta interval;
  v_overlap jsonb;
  v_outside jsonb;
begin
  if (p_starts_at is null) = (not v_fit_in) then
    raise exception 'invalid_request';
  end if;

  -- The client (advisory), the salon, then the appointment (see the head).
  perform private.lock_client_record((select a.client_id from public.appointments a where a.id = p_appointment_id));
  perform private.lock_salon_share((select a.establishment_id from public.appointments a where a.id = p_appointment_id));
  select * into v_row from public.appointments a where a.id = p_appointment_id for update;
  v_tz := private.assert_salon_reschedulable(v_row, p_now);
  v_before := private.appointment_lines(v_row.id);
  v_lines := private.moved_lines(v_row.id, p_moves, v_role);

  if v_fit_in then
    v_start := private.salon_local_start(v_row.establishment_id, p_local_date, p_local_time);
    if v_start < p_now - interval '1 minute' then
      raise exception 'start_in_past';
    end if;
    if v_start > p_now + interval '366 days' then
      raise exception 'invalid_period';
    end if;
  else
    v_start := p_starts_at;
  end if;

  -- The same destination again (the same start and the same professionals)
  -- changes nothing.
  if v_start = v_row.starts_at and not exists (
    select 1 from unnest(v_lines) as l join unnest(v_before) as b on b."position" = l."position"
    where l.staff_member_id is distinct from b.staff_member_id
  ) then
    return private.salon_appointment_at(v_row.id, p_now);
  end if;

  if v_fit_in then
    v_outside := private.outside_hours(v_row.establishment_id, v_lines, v_start);
    if jsonb_array_length(v_outside) > 0 and not coalesce(p_confirm_outside_hours, false) then
      raise exception 'outside_hours' using detail = v_outside::text;
    end if;
  elsif not exists (
    select 1 from private.compute_slots(v_row.establishment_id, v_lines, private.local_date(v_start, v_tz),
      private.local_date(v_start, v_tz), p_now, v_row.id) as s
    where s.starts_at = v_start
  ) then
    raise exception 'slot_unavailable';
  end if;

  v_delta := v_start - v_row.starts_at;
  v_overlap := private.client_overlap_in_salon(v_row.client_id, v_start, v_row.ends_at + v_delta, v_row.id);
  if v_overlap is not null then
    raise exception 'client_overlap' using detail = v_overlap::text;
  end if;

  -- The professionals FOR SHARE, in the order of their ids, then active
  -- again under the lock.
  perform 1 from public.staff_members s
  where s.id in (select l.staff_member_id from unnest(v_lines) as l)
  order by s.id
  for share;
  if exists (
    select 1 from unnest(v_lines) as l
    where not exists (select 1 from public.staff_members s where s.id = l.staff_member_id and s.active)
  ) then
    raise exception 'professional_unavailable';
  end if;

  select r.free_cancel_hours into v_rule from public.establishment_booking_rules r where r.establishment_id = v_row.establishment_id;

  perform set_config('horelia.salon_action', 'reschedule', true);
  perform private.set_audit_context(v_role);
  -- Up to five tries: a deadlock in the exclusion (two sessions writing the
  -- same moment at once) gives way and tries again, now waiting for the
  -- other.
  for v_try in 1..5 loop
  begin
    perform private.release_appointment_blocks(v_row.id, p_now);
    update public.appointment_items i
    set starts_at = i.starts_at + v_delta,
      ends_at = i.ends_at + v_delta,
      staff_member_id = l.staff_member_id,
      assigned_by_system = case when l.staff_member_id = i.staff_member_id then i.assigned_by_system else false end
    from unnest(v_lines) as l
    where i.appointment_id = v_row.id and i.position = l."position";
    update public.appointments
    set starts_at = v_start,
      ends_at = ends_at + v_delta,
      status = 'confirmed',
      attendance_confirmed_at = null,
      fit_in = v_fit_in,
      cancel_notice_hours = private.salon_cancel_notice_hours(v_rule, v_start, p_now)
    where id = v_row.id;
    perform private.write_appointment_blocks(v_row.id);
    exit;
  exception
    when deadlock_detected then
      if v_try = 5 then
        perform set_config('horelia.salon_action', '', true);
        raise exception 'slot_unavailable';
      end if;
    when exclusion_violation then
      perform set_config('horelia.salon_action', '', true);
      if v_fit_in then
        raise exception 'agenda_conflict' using detail = private.lines_conflicts(
          v_row.establishment_id,
          array(select l.staff_member_id from unnest(v_lines) as l order by l."position"),
          array(select tstzrange(v_start + make_interval(mins => l.offset_minutes),
                                 v_start + make_interval(mins => l.offset_minutes + l.duration_minutes + l.buffer_after_minutes), '[)')
                from unnest(v_lines) as l order by l."position"),
          v_row.id)::text;
      end if;
      raise exception 'slot_unavailable';
  end;
  end loop;

  -- One record (SC-007): the start and the professionals before and after.
  perform private.write_audit(
    v_row.establishment_id, 'appointment.rescheduled_by_establishment', 'appointments', v_row.id,
    jsonb_build_object('status', v_row.status, 'starts_at', v_row.starts_at, 'ends_at', v_row.ends_at,
      'staff', private.lines_staff_json(v_before)),
    jsonb_build_object('status', 'confirmed', 'starts_at', v_start, 'ends_at', v_row.ends_at + v_delta,
      'staff', private.lines_staff_json(v_lines), 'fit_in', v_fit_in)
  );
  -- The reminder with the new time and the new name (also when only the
  -- professional changed).
  perform private.schedule_reminder(v_row.id, p_now);
  if v_row.client_profile_id is not null then
    perform private.notify('appointment_rescheduled_by_establishment', v_row.establishment_id, v_row.client_profile_id, v_row.id, null,
      private.quiet_hours_adjust(v_row.establishment_id, p_now, private.local_date(v_start, v_tz), p_now),
      private.appointment_payload(v_row.id) || jsonb_build_object('appointment_id', v_row.id, 'old_starts_at', v_row.starts_at),
      'rescheduled_by_establishment:' || v_row.id || ':' || floor(extract(epoch from p_now))::bigint, p_now);
  end if;
  perform set_config('horelia.salon_action', '', true);
  perform private.clear_audit_context();
  return private.salon_appointment_at(v_row.id, p_now);
end;
$$;
