-- Spec 005 (agenda and booking), migration M10: live sync by signals of the
-- database Broadcast (ADR-0029). Triggers send, on private channels, a
-- signal with only kinds, ids and local days; whoever receives reads again
-- through the functions, which apply the rules of access (FR-034). Who may
-- listen to a topic is decided by a policy on realtime.messages. FR-030,
-- FR-033, FR-034; research R13.

-- ---------------------------------------------------------------------------
-- Who listens (contracts/policies.md, "Autorização do tempo real")
-- ---------------------------------------------------------------------------

-- client:<profile_id>: the account itself, not deleted (the request guard of
-- spec 003 does not cover Realtime). agenda:<establishment_id>: owner and
-- manager with an active membership. agenda:<establishment_id>:<staff_id>:
-- owner and manager, and the person linked to that professional. Anything
-- else: refused.
create function private.can_listen_topic(p_topic text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_parts text[];
  v_first uuid;
  v_second uuid;
begin
  if v_uid is null or p_topic is null then
    return false;
  end if;
  v_parts := string_to_array(p_topic, ':');
  begin
    v_first := v_parts[2]::uuid;
    v_second := v_parts[3]::uuid;
  exception
    when invalid_text_representation then
      return false;
  end;
  if v_parts[1] = 'client' and cardinality(v_parts) = 2 then
    return v_first = v_uid and exists (
      select 1 from public.profiles p where p.id = v_uid and p.deleted_at is null
    );
  elsif v_parts[1] = 'agenda' and cardinality(v_parts) = 2 then
    return private.has_role(v_first, '{owner,manager}');
  elsif v_parts[1] = 'agenda' and cardinality(v_parts) = 3 then
    return exists (select 1 from public.staff_members s where s.id = v_second and s.establishment_id = v_first)
      and (
        private.has_role(v_first, '{owner,manager}')
        or v_second in (select private.my_staff_member_ids())
      );
  end if;
  return false;
end;
$$;

grant execute on function private.can_listen_topic(text) to authenticated;

-- Reading the private channels; no policy to insert: only the database
-- sends (the app never does).
create policy agenda_topics_select on realtime.messages
  for select to authenticated
  using ((select private.can_listen_topic((select realtime.topic()))));

-- ---------------------------------------------------------------------------
-- Sending (contracts/avisos-e-tarefas.md, "Sinais do tempo real")
-- ---------------------------------------------------------------------------

create function private.signal(p_topic text, p_event text, p_payload jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform realtime.send(coalesce(p_payload, '{}'::jsonb), p_event, p_topic, true);
end;
$$;

-- agenda_changed to the salon and to each professional touched.
create function private.signal_agenda(p_establishment_id uuid, p_dates date[], p_staff_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_payload jsonb := jsonb_build_object(
    'dates', to_jsonb(coalesce(p_dates, '{}'::date[])),
    'staff_member_ids', to_jsonb(coalesce(p_staff_ids, '{}'::uuid[]))
  );
  v_staff uuid;
begin
  perform private.signal('agenda:' || p_establishment_id, 'agenda_changed', v_payload);
  foreach v_staff in array coalesce(p_staff_ids, '{}'::uuid[]) loop
    perform private.signal('agenda:' || p_establishment_id || ':' || v_staff, 'agenda_changed', v_payload);
  end loop;
end;
$$;

-- The local days a period touches, in a time zone.
create function private.local_days_of(p_period tstzrange, p_tz text)
returns date[]
language sql
stable
set search_path = ''
as $$
  select array_agg(d::date order by d)
  from generate_series(
    private.local_date(lower(p_period), p_tz),
    private.local_date(upper(p_period) - interval '1 microsecond', p_tz),
    interval '1 day'
  ) as d;
$$;

-- Appointments: the client on all her phones, and the agenda of the salon.
create function private.signal_appointment()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_dates date[];
begin
  perform private.signal('client:' || new.client_profile_id, 'appointments_changed', jsonb_build_object('appointment_id', new.id));
  select e.timezone into v_tz from public.establishments e where e.id = new.establishment_id;
  v_dates := array[private.local_date(new.starts_at, v_tz)];
  if tg_op = 'UPDATE' and old.starts_at <> new.starts_at then
    v_dates := array_append(v_dates, private.local_date(old.starts_at, v_tz));
  end if;
  perform private.signal_agenda(
    new.establishment_id, v_dates,
    array(select distinct i.staff_member_id from public.appointment_items i where i.appointment_id = new.id)
  );
  return null;
end;
$$;

create trigger appointments_signal
  after insert or update on public.appointments
  for each row execute function private.signal_appointment();

-- Blocks: the salon of the block, and the other salons of the same
-- professional, only with the day and her id there ("ocupado", FR-028).
create function private.signal_agenda_block()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_salon record;
  v_periods tstzrange[] := array[new.period];
begin
  if tg_op = 'UPDATE' and old.period <> new.period then
    v_periods := array_append(v_periods, old.period);
  end if;
  for v_salon in
    select s.establishment_id, s.id as staff_member_id, e.timezone
    from public.staff_members s
    join public.establishments e on e.id = s.establishment_id
    where s.id = new.staff_member_id
       or (coalesce(s.profile_id, s.id) = new.agenda_owner_id and e.status <> 'closed')
  loop
    perform private.signal_agenda(
      v_salon.establishment_id,
      array(select distinct d from unnest(v_periods) as p, unnest(private.local_days_of(p, v_salon.timezone)) as d order by d),
      array[v_salon.staff_member_id]
    );
  end loop;
  return null;
end;
$$;

create trigger agenda_blocks_signal
  after insert or update on public.agenda_blocks
  for each row execute function private.signal_agenda_block();

create function private.signal_waitlist_entry()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.signal('client:' || new.client_profile_id, 'waitlist_changed', jsonb_build_object('entry_id', new.id));
  return null;
end;
$$;

create trigger waitlist_entries_signal
  after insert or update of status, lines, periods, local_date on public.waitlist_entries
  for each row execute function private.signal_waitlist_entry();

-- A notice delivered or read: the dot on the bell.
create function private.signal_notification()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.audience = 'client'
    and ((new.status = 'delivered' and old.status <> 'delivered') or new.read_at is distinct from old.read_at) then
    perform private.signal('client:' || new.recipient_profile_id, 'notifications_changed', '{}'::jsonb);
  end if;
  return null;
end;
$$;

create trigger notifications_signal
  after update of status, read_at on public.notifications
  for each row execute function private.signal_notification();
