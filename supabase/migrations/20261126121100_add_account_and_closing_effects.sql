-- Spec 005 (agenda and booking), migration M12: what a deleted account and
-- a closed salon do to the agenda (research R20; CLAUDE.md, section 7, rule
-- 12), the two functions spec 003 left as stubs for the summary and the copy
-- of the data, and the weekly reports of SC-011 and SC-012 for the owner of
-- Horélia. FR-059, FR-060, FR-064; SC-012.

-- ---------------------------------------------------------------------------
-- A deleted account (spec 003, FR-064): in the same transaction as step 12
-- of private.erase_account, under its mark horelia.erasure (so the guards
-- of closed salons let the clean-up through).
-- ---------------------------------------------------------------------------

create function private.erase_agenda_of_profile()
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

create trigger profiles_erase_agenda
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.erase_agenda_of_profile();

-- The summary of the deletion (CLI-64) counts the times still to come.
create or replace function private.count_upcoming_appointments(p_profile_id uuid)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::int from public.appointments a
  where a.client_profile_id = p_profile_id
    and a.status in ('confirmed', 'attendance_confirmed')
    and a.starts_at > now();
$$;

-- The copy of the data: her appointments, waitlist, notices and lead.
create or replace function private.export_agenda_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'appointments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'establishment', e.name,
        'starts_at', a.starts_at,
        'ends_at', a.ends_at,
        'status', a.status,
        'services', (select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = a.id),
        'total_cents', a.total_cents,
        'note', a.note,
        'cancellation_reason', a.cancellation_reason,
        'created_at', a.created_at
      ) order by a.starts_at)
      from public.appointments a
      join public.establishments e on e.id = a.establishment_id
      where a.client_profile_id = p_profile_id
    ), '[]'::jsonb),
    'waitlist', coalesce((
      select jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'local_date', w.local_date, 'periods', to_jsonb(w.periods),
        'status', w.status, 'created_at', w.created_at
      ) order by w.created_at)
      from public.waitlist_entries w
      join public.establishments e on e.id = w.establishment_id
      where w.client_profile_id = p_profile_id
    ), '[]'::jsonb),
    'notifications', coalesce((
      select jsonb_agg(jsonb_build_object(
        'kind', n.kind, 'title', n.title, 'body', n.body, 'delivered_at', n.delivered_at, 'read_at', n.read_at
      ) order by n.delivered_at)
      from public.notifications n
      where n.recipient_profile_id = p_profile_id and n.status = 'delivered'
    ), '[]'::jsonb),
    'reminder_lead', (select p.reminder_lead from public.profile_notification_preferences p where p.profile_id = p_profile_id)
  );
$$;

-- ---------------------------------------------------------------------------
-- A closed salon (Q6, NEG-08): close_establishment of spec 001, recreated to
-- settle the agenda before the salon becomes read-only.
-- ---------------------------------------------------------------------------

create function private.settle_agenda_before_closing(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row record;
begin
  -- Not started: cancelled by the salon, with the reason establishment_closed;
  -- the clients are told (the trigger of the notices).
  perform private.set_audit_context('owner', 'establishment_closed');
  for v_row in
    select a.id from public.appointments a
    where a.establishment_id = p_establishment_id
      and a.status in ('confirmed', 'attendance_confirmed')
      and a.starts_at > now()
    for update
  loop
    perform private.release_appointment_blocks(v_row.id, now());
    update public.appointments
    set status = 'cancelled_by_establishment', cancelled_at = now(), cancelled_by = (select auth.uid())
    where id = v_row.id;
  end loop;

  -- Started and open: completed by the rule of Q4, as the system.
  perform private.set_audit_context('system', 'establishment_closed');
  update public.appointments
  set status = 'completed', closed_automatically = true, closed_at = now(), closed_by = null
  where establishment_id = p_establishment_id
    and status in ('confirmed', 'attendance_confirmed')
    and starts_at <= now();

  update public.waitlist_entries set status = 'removed'
  where establishment_id = p_establishment_id and status = 'active';
  -- The scheduled notices of the salon go, except the cancellations, which
  -- still have to reach the clients.
  update public.notifications set status = 'cancelled'
  where establishment_id = p_establishment_id and status = 'scheduled'
    and kind <> 'appointment_cancelled_by_establishment';
end;
$$;

create or replace function public.close_establishment(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status
  from public.establishments e
  where e.id = p_establishment_id
  for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status = 'closed' then
    raise exception 'invalid_status_transition';
  end if;

  perform private.settle_agenda_before_closing(p_establishment_id);
  perform private.set_audit_context('owner');
  update public.establishments set status = 'closed' where id = p_establishment_id;
  perform private.clear_audit_context();
end;
$$;

-- The notices of a cancellation carry the WhatsApp of the salon (public
-- data of the salon), for the discreet link of the e-mail.
create or replace function private.appointment_payload(p_appointment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'establishment_name', e.name,
    'establishment_whatsapp', e.whatsapp_e164,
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
-- The weekly reports of the beta (for the owner, in the SQL Editor)
-- ---------------------------------------------------------------------------

-- SC-011: the attendance of a month, salon by salon.
create function private.attendance_metrics_all(p_year int, p_month int)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(
    jsonb_build_object('establishment_id', e.id, 'name', e.name)
      || private.attendance_metrics(e.id, p_year, p_month)
    order by e.name), '[]'::jsonb)
  from public.establishments e
  where e.status in ('approved', 'suspended', 'closed');
$$;

-- SC-012: what the agenda and the appointments disagree on in a week; the
-- expected answer is no issue. Only ids and kinds of issue.
create function private.agenda_consistency_report(p_week_start date)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with week as (
    select tstzrange(p_week_start::timestamp at time zone 'UTC' - interval '1 day',
                     (p_week_start + 8)::timestamp at time zone 'UTC', '[)') as r
  ),
  issues as (
    -- An open service with no active block.
    select 'missing_block' as issue, i.appointment_id as record_id
    from public.appointment_items i
    join public.appointments a on a.id = i.appointment_id, week w
    where a.status in ('confirmed', 'attendance_confirmed', 'completed')
      and tstzrange(i.starts_at, i.ends_at) && w.r
      and not exists (
        select 1 from public.agenda_blocks b
        where b.appointment_item_id = i.id and b.kind = 'appointment' and b.active
      )
    union all
    -- A block still active for a cancelled time or a no show.
    select 'stale_block', b.appointment_id
    from public.agenda_blocks b
    join public.appointments a on a.id = b.appointment_id, week w
    where b.active and b.period && w.r
      and a.status in ('cancelled_by_client', 'cancelled_by_establishment', 'no_show')
    union all
    -- A block that does not match its service.
    select 'block_mismatch', b.appointment_id
    from public.agenda_blocks b
    join public.appointment_items i on i.id = b.appointment_item_id, week w
    where b.active and b.kind = 'appointment' and b.period && w.r
      and b.period <> tstzrange(i.starts_at, i.ends_at, '[)')
    union all
    -- An appointment whose times do not match its services.
    select 'item_mismatch', a.id
    from public.appointments a, week w
    where tstzrange(a.starts_at, a.ends_at) && w.r
      and (a.starts_at, a.ends_at) is distinct from (
        select (min(i.starts_at), max(i.ends_at)) from public.appointment_items i where i.appointment_id = a.id
      )
    union all
    -- A live time off of spec 004 without its block.
    select 'time_off_unmirrored', o.id
    from public.staff_time_off o, week w
    where o.deleted_at is null and tstzrange(o.starts_at, o.ends_at) && w.r
      and not exists (select 1 from public.agenda_blocks b where b.time_off_id = o.id and b.active)
  )
  select jsonb_build_object(
    'week_start', p_week_start,
    'issues', coalesce((select jsonb_agg(jsonb_build_object('issue', x.issue, 'record_id', x.record_id) order by x.issue, x.record_id)
      from (select distinct issue, record_id from issues) as x), '[]'::jsonb)
  );
$$;
