-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M8: joining a record without an account to the record
-- of an account, only by the answer of the client (research R13;
-- contracts/rpc-salao.md, request_client_merge; contracts/rpc-cliente.md,
-- CLI-47). FR-023, FR-024; US-086.
--
-- The owner and the manager ask, only for the suggested pair (choice 3); the
-- request lasts 7 days ("expired" is computed, M4); the same pair again only
-- 30 days after a refusal or an expiry. The client sees numbers only, never
-- a detail, until she accepts (FR-024). Accepted, in one transaction and
-- under horelia.client_merge = 'on' (the only context in which the guard of
-- appointments lets the record and the account move): the appointments of
-- the record without an account move to the record of the account, the
-- future ones take her reminder, the two notes become one (hers first,
-- separated by a blank line; the limit of 500 is for editing, not for the
-- merge), and the old record loses its name and phone and points to the new
-- one. The live signal goes to the agenda and to her account for each
-- appointment moved (FR-030), by the trigger of spec 005.
--
-- Locks: the two clients (advisory, in the order of the record ids), the
-- salon FOR SHARE, then the rows. A booking for either record waits, and
-- reads the record again under its lock: never a new time on a record
-- merged meanwhile.

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- The two clients of a pair, in one order for everyone.
create function private.lock_client_pair(p_a uuid, p_b uuid)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  perform private.lock_client_record(least(p_a, p_b));
  perform private.lock_client_record(greatest(p_a, p_b));
end;
$$;

-- What the request shows to the client: counts only (FR-024).
create function private.merge_counts(p_unlinked_client_id uuid, p_now timestamptz, out completed_count int, out upcoming_count int)
returns record
language sql
stable
security definer
set search_path = ''
as $$
  select
    count(*) filter (where a.status = 'completed')::int,
    count(*) filter (where a.status in ('confirmed', 'attendance_confirmed') and a.starts_at > p_now)::int
  from public.appointments a
  where a.client_id = p_unlinked_client_id;
$$;

-- ---------------------------------------------------------------------------
-- request_client_merge: owner and manager, the suggested pair only.
-- ---------------------------------------------------------------------------

create function private.request_client_merge_at(p_unlinked_client_id uuid, p_linked_client_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ctx record := private.client_record_access(p_unlinked_client_id);
  v_unlinked public.clients;
  v_linked public.clients;
  v_last public.client_merge_requests;
  v_request public.client_merge_requests;
  v_counts record;
begin
  if v_ctx.role not in ('owner', 'manager') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_linked_client_id is null then
    raise exception 'merge_not_suggested';
  end if;

  perform private.lock_client_pair(p_unlinked_client_id, p_linked_client_id);
  perform private.lock_salon_share(v_ctx.establishment_id);
  select * into v_unlinked from public.clients c where c.id = p_unlinked_client_id;
  select * into v_linked from public.clients c where c.id = p_linked_client_id and c.establishment_id = v_ctx.establishment_id;
  if v_unlinked.erased_at is not null or v_unlinked.merged_into_client_id is not null then
    raise exception 'client_unavailable';
  end if;
  if v_linked.id is null or (private.client_merge_pair(v_unlinked.id)).linked_client_id is distinct from v_linked.id then
    raise exception 'merge_not_suggested';
  end if;

  -- One open request per record without an account; an expired one leaves
  -- its place.
  select * into v_last from public.client_merge_requests r
  where r.unlinked_client_id = v_unlinked.id and r.status = 'pending';
  if v_last.id is not null then
    if private.merge_request_state(v_last, p_now) = 'pending' then
      raise exception 'merge_request_open' using detail = jsonb_build_object('expires_at', v_last.expires_at)::text;
    end if;
    update public.client_merge_requests set status = 'cancelled' where id = v_last.id;
  end if;
  -- The same pair again only 30 days after a refusal or an expiry.
  select * into v_last from public.client_merge_requests r
  where r.unlinked_client_id = v_unlinked.id and r.linked_client_id = v_linked.id
    and (r.status = 'declined' or (r.status = 'cancelled' and r.responded_at is null and r.expires_at <= p_now))
  order by r.requested_at desc, r.id desc limit 1;
  if v_last.id is not null and p_now < private.merge_next_request_at(v_last) then
    raise exception 'merge_request_too_soon'
      using detail = jsonb_build_object('next_request_at', private.merge_next_request_at(v_last))::text;
  end if;

  perform private.set_audit_context(v_ctx.role);
  insert into public.client_merge_requests (
    establishment_id, unlinked_client_id, linked_client_id, profile_id, requested_by, requested_at, expires_at
  )
  values (
    v_ctx.establishment_id, v_unlinked.id, v_linked.id, v_linked.profile_id, (select auth.uid()), p_now, p_now + interval '7 days'
  )
  returning * into v_request;
  perform private.write_audit(
    v_ctx.establishment_id, 'client.merge_requested', 'clients', v_unlinked.id, null,
    jsonb_build_object('merge_request_id', v_request.id, 'linked_client_id', v_linked.id)
  );

  -- "Juntar o seu histórico" to her account, at 8h when asked in the quiet
  -- hours.
  v_counts := private.merge_counts(v_unlinked.id, p_now);
  perform private.notify(
    'client_merge_request', v_ctx.establishment_id, v_linked.profile_id, null, null,
    private.quiet_hours_adjust(v_ctx.establishment_id, p_now, null, p_now),
    jsonb_build_object(
      'establishment_name', (select e.name from public.establishments e where e.id = v_ctx.establishment_id),
      'merge_request_id', v_request.id,
      'completed_count', v_counts.completed_count,
      'upcoming_count', v_counts.upcoming_count,
      'expires_at', v_request.expires_at
    ),
    'merge_request:' || v_request.id,
    p_now
  );
  perform private.clear_audit_context();
  return jsonb_build_object('merge', jsonb_build_object('state', 'pending', 'expires_at', v_request.expires_at));
end;
$$;

create function public.request_client_merge(p_unlinked_client_id uuid, p_linked_client_id uuid)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.request_client_merge_at(p_unlinked_client_id, p_linked_client_id, now());
$$;

-- ---------------------------------------------------------------------------
-- get_merge_request: the account of the request reads it (CLI-47): numbers
-- computed now, the salon with its logo and its district and city, the
-- state and when it was answered. Another account: not_found.
-- ---------------------------------------------------------------------------

create function private.merge_request_json(p_request public.client_merge_requests, p_now timestamptz)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_request.id,
    'state', private.merge_request_state(p_request, p_now),
    'establishment', jsonb_build_object(
      'id', e.id, 'name', e.name, 'logo_path', e.logo_path, 'district', e.district, 'city', e.city
    ),
    'completed_count', k.completed_count,
    'upcoming_count', k.upcoming_count,
    'expires_at', p_request.expires_at,
    'answered_at', p_request.responded_at,
    'timezone', e.timezone
  )
  from public.establishments e
  cross join lateral private.merge_counts(p_request.unlinked_client_id, p_now) as k
  where e.id = p_request.establishment_id;
$$;

create function private.merge_request_at(p_request_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_request public.client_merge_requests;
begin
  select * into v_request from public.client_merge_requests r where r.id = p_request_id and r.profile_id = v_uid;
  if v_request.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return private.merge_request_json(v_request, p_now);
end;
$$;

create function public.get_merge_request(p_request_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.merge_request_at(p_request_id, now());
$$;

-- ---------------------------------------------------------------------------
-- answer_merge_request: only a pending request within its 7 days, with the
-- phone of the account still the phone of the record without an account. The
-- same answer again answers the same state and writes nothing.
-- ---------------------------------------------------------------------------

create function private.answer_merge_request_at(p_request_id uuid, p_accept boolean, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_request public.client_merge_requests;
  v_state text;
  v_unlinked public.clients;
  v_phone text;
  v_lead public.reminder_lead;
  v_moved int := 0;
  v_note_unlinked text;
  v_note_linked text;
  v_row record;
begin
  perform private.assert_profile_active(v_uid);
  if p_accept is null then
    raise exception 'invalid_request';
  end if;
  select * into v_request from public.client_merge_requests r where r.id = p_request_id and r.profile_id = v_uid;
  if v_request.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  perform private.lock_client_pair(v_request.unlinked_client_id, v_request.linked_client_id);
  perform private.lock_salon_share(v_request.establishment_id);
  select * into v_request from public.client_merge_requests r where r.id = p_request_id for update;
  v_state := private.merge_request_state(v_request, p_now);

  if v_state in ('accepted', 'declined', 'cancelled') then
    if v_state = (case when p_accept then 'accepted' else 'declined' end) then
      return jsonb_build_object('state', v_state, 'moved_appointments', 0);
    end if;
    raise exception 'merge_request_answered' using detail = v_state;
  end if;
  if v_state = 'expired' then
    raise exception 'merge_request_expired';
  end if;

  if not p_accept then
    update public.client_merge_requests set status = 'declined', responded_at = p_now where id = v_request.id;
    perform private.set_audit_context('client');
    perform private.write_audit(
      v_request.establishment_id, 'client.merge_declined', 'clients', v_request.unlinked_client_id, null,
      jsonb_build_object('merge_request_id', v_request.id)
    );
    perform private.clear_audit_context();
    return jsonb_build_object('state', 'declined', 'moved_appointments', 0);
  end if;

  -- The phone is checked again: never a record whose phone changed meanwhile.
  select * into v_unlinked from public.clients c where c.id = v_request.unlinked_client_id for update;
  select p.phone_e164 into v_phone from public.profiles p where p.id = v_uid;
  if v_unlinked.erased_at is not null or v_unlinked.merged_into_client_id is not null
    or v_unlinked.phone_e164 is distinct from v_phone then
    raise exception 'merge_not_suggested';
  end if;
  perform 1 from public.clients c where c.id = v_request.linked_client_id for update;

  select coalesce((select p.reminder_lead from public.profile_notification_preferences p where p.profile_id = v_uid), 'hours_24')
  into v_lead;

  perform private.set_audit_context('client');
  perform set_config('horelia.client_merge', 'on', true);
  -- Every appointment of the record moves; the future ones take her
  -- reminder.
  for v_row in
    select a.id, a.status in ('confirmed', 'attendance_confirmed') and a.starts_at > p_now as upcoming
    from public.appointments a where a.client_id = v_unlinked.id
    order by a.starts_at, a.id
    for update
  loop
    update public.appointments
    set client_id = v_request.linked_client_id,
      client_profile_id = v_uid,
      reminder_lead = case when v_row.upcoming then v_lead else reminder_lead end
    where id = v_row.id;
    if v_row.upcoming then
      perform private.schedule_reminder(v_row.id, p_now);
    end if;
    v_moved := v_moved + 1;
  end loop;
  perform set_config('horelia.client_merge', '', true);

  -- The two notes become one: hers first, then the one of the record.
  select n.body into v_note_unlinked from public.client_notes n where n.client_id = v_unlinked.id;
  select n.body into v_note_linked from public.client_notes n where n.client_id = v_request.linked_client_id;
  if v_note_unlinked is not null then
    if v_note_linked is null then
      insert into public.client_notes (client_id, establishment_id, body, updated_by)
      select v_request.linked_client_id, n.establishment_id, n.body, n.updated_by from public.client_notes n where n.client_id = v_unlinked.id;
    else
      update public.client_notes set body = v_note_linked || E'\n\n' || v_note_unlinked
      where client_id = v_request.linked_client_id;
    end if;
    delete from public.client_notes where client_id = v_unlinked.id;
  end if;

  update public.clients
  set full_name = null, phone_e164 = null, merged_into_client_id = v_request.linked_client_id
  where id = v_unlinked.id;
  update public.client_merge_requests set status = 'accepted', responded_at = p_now where id = v_request.id;
  perform private.write_audit(
    v_request.establishment_id, 'client.merge_accepted', 'clients', v_unlinked.id, null,
    jsonb_build_object('merge_request_id', v_request.id, 'linked_client_id', v_request.linked_client_id, 'moved_appointments', v_moved)
  );
  perform private.clear_audit_context();
  return jsonb_build_object('state', 'accepted', 'moved_appointments', v_moved);
end;
$$;

create function public.answer_merge_request(p_request_id uuid, p_accept boolean)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.answer_merge_request_at(p_request_id, p_accept, now());
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.lock_client_pair(uuid, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.merge_counts(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.request_client_merge_at(uuid, uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.merge_request_json(public.client_merge_requests, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.merge_request_at(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.answer_merge_request_at(uuid, boolean, timestamptz) from public, anon, authenticated, service_role;

revoke execute on function public.request_client_merge(uuid, uuid) from public, anon, service_role;
revoke execute on function public.get_merge_request(uuid) from public, anon, service_role;
revoke execute on function public.answer_merge_request(uuid, boolean) from public, anon, service_role;
grant execute on function public.request_client_merge(uuid, uuid) to authenticated;
grant execute on function public.get_merge_request(uuid) to authenticated;
grant execute on function public.answer_merge_request(uuid, boolean) to authenticated;
