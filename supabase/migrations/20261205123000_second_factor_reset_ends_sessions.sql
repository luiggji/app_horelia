-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), a finding of the independent review F94 of the front F109: after
-- the reset of the second factor (a recovery code or Horélia), a session
-- opened before it could still register the next factor of record. Now:
-- - The reset also signs her out everywhere, as "Sair de todos os lugares"
--   does (private.account_sign_outs): every session born before it is ended
--   at the door of the panel (private.session_is_live). Her sessions in
--   Auth are deleted too, so none of them creates or checks a factor there
--   after the reset (as account deletion does with auth.users).
-- - The factor of record is registered only with the session mark, and
--   only for a session born after her last sign-out (session_ended
--   otherwise). use_second_step_code no longer registers: with no factor of
--   record, it takes only her single verified factor.
-- - The mark takes the factor the function checked (p_factor_id), not the
--   factor Auth keeps on the session, which stays the first one verified
--   there. The old signature stays, with her single verified factor.
-- FR-023, FR-025, FR-026 of 010; ADR-0038.

-- ---------------------------------------------------------------------------
-- The factor of record, registering only when asked (by the mark).
-- ---------------------------------------------------------------------------

create function private.second_factor_of_record(p_profile_id uuid, p_factor_id uuid, p_register boolean)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row private.second_factor_registrations;
begin
  if p_profile_id is null or p_factor_id is null then
    return false;
  end if;
  if not exists (
    select 1 from auth.mfa_factors f
    where f.id = p_factor_id and f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified'
  ) then
    return false;
  end if;
  select * into v_row from private.second_factor_registrations r where r.profile_id = p_profile_id;
  if found then
    return v_row.factor_id is not distinct from p_factor_id;
  end if;
  -- No factor of record: only her single verified factor may become it.
  if (select count(*) from auth.mfa_factors f
      where f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified') <> 1 then
    return false;
  end if;
  if not p_register then
    return true;
  end if;
  insert into private.second_factor_registrations (profile_id, factor_id)
  values (p_profile_id, p_factor_id)
  on conflict (profile_id) do nothing;
  return exists (
    select 1 from private.second_factor_registrations r
    where r.profile_id = p_profile_id and r.factor_id = p_factor_id
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- The use of a code (20261205122900): checks, never registers.
-- ---------------------------------------------------------------------------

create or replace function private.use_second_step_code(p_profile_id uuid, p_factor_id uuid, p_now timestamptz default now())
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_step bigint;
  v_ok boolean;
begin
  if p_profile_id is null or p_factor_id is null or p_now is null then
    raise exception 'invalid_request';
  end if;
  if not exists (select 1 from auth.mfa_factors f where f.id = p_factor_id and f.user_id = p_profile_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.second_factor_of_record(p_profile_id, p_factor_id, false) then
    raise exception 'factor_not_registered';
  end if;
  v_step := floor(extract(epoch from p_now) / 30)::bigint;
  -- The row of the person and the factor is taken by the insert or the
  -- update: a call at the same time waits and then reads the step written.
  insert into private.second_step_used_codes (profile_id, factor_id, time_step, used_at)
  values (p_profile_id, p_factor_id, v_step, p_now)
  on conflict (profile_id, factor_id) do update
    set time_step = excluded.time_step, used_at = excluded.used_at
    where private.second_step_used_codes.time_step < excluded.time_step - 1
  returning true into v_ok;
  return coalesce(v_ok, false);
end;
$$;

-- ---------------------------------------------------------------------------
-- The mark, with the factor the function checked: a live session (born
-- after her last sign-out) and the factor of record, registered here the
-- first time.
-- ---------------------------------------------------------------------------

create function public.record_second_step_session(p_profile_id uuid, p_session_id uuid, p_factor_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_born timestamptz;
  v_out timestamptz;
begin
  if p_profile_id is null or p_session_id is null or p_factor_id is null then
    raise exception 'invalid_request';
  end if;
  perform private.assert_profile_active(p_profile_id);
  select s.created_at into v_born from auth.sessions s where s.id = p_session_id and s.user_id = p_profile_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select o.signed_out_at into v_out from private.account_sign_outs o where o.profile_id = p_profile_id;
  if v_out is not null and coalesce(v_born, '-infinity') <= v_out then
    raise exception 'session_ended';
  end if;
  if not private.second_factor_of_record(p_profile_id, p_factor_id, true) then
    raise exception 'factor_not_registered';
  end if;
  insert into private.second_step_sessions (session_id, profile_id, verified_at)
  values (p_session_id, p_profile_id, now())
  on conflict (session_id) do update set verified_at = excluded.verified_at
  where private.second_step_sessions.profile_id = excluded.profile_id;
end;
$$;

-- The old signature: her single verified factor, never the one Auth keeps
-- on the session.
create or replace function public.record_second_step_session(p_profile_id uuid, p_session_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_factor uuid;
begin
  if p_profile_id is null or p_session_id is null then
    raise exception 'invalid_request';
  end if;
  select (array_agg(f.id))[1] into v_factor
  from auth.mfa_factors f
  where f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified'
  having count(*) = 1;
  if v_factor is null then
    perform private.assert_profile_active(p_profile_id);
    if not exists (select 1 from auth.sessions s where s.id = p_session_id and s.user_id = p_profile_id) then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    raise exception 'factor_not_registered';
  end if;
  perform public.record_second_step_session(p_profile_id, p_session_id, v_factor);
end;
$$;

drop function private.second_factor_of_record(uuid, uuid);

-- ---------------------------------------------------------------------------
-- The reset (20261205122900): also signs her out everywhere.
-- ---------------------------------------------------------------------------

create or replace function private.reset_second_factor(p_profile_id uuid, p_reason text, p_actor uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request uuid;
begin
  if p_profile_id is null then
    raise exception 'invalid_request';
  end if;
  delete from private.second_factor_recovery_codes where profile_id = p_profile_id;
  delete from private.second_factor_attempts where profile_id = p_profile_id;
  -- B3: no session of hers keeps the second step done before the reset.
  delete from private.second_step_sessions where profile_id = p_profile_id;
  -- F94 of F109: the next factor checked by the function becomes hers, and
  -- only on a session born after this reset (signed out everywhere, as
  -- "Sair de todos os lugares").
  delete from private.second_factor_registrations where profile_id = p_profile_id;
  insert into private.account_sign_outs (profile_id, signed_out_at)
  values (p_profile_id, clock_timestamp())
  on conflict (profile_id) do update set signed_out_at = excluded.signed_out_at;
  update private.shared_device_sessions set ended_at = now() where profile_id = p_profile_id and ended_at is null;
  -- And in Auth: a session opened before the reset cannot create or check
  -- a factor there either (its refresh tokens go with it).
  delete from auth.sessions where user_id = p_profile_id;
  select r.id into v_request from private.second_factor_reset_requests r
  where r.profile_id = p_profile_id and r.done_at is null
  order by r.created_at desc limit 1
  for update;
  insert into public.audit_log (establishment_id, actor_id, actor_capacity, action, table_name, record_id, old_data, new_data, reason)
  values (
    null, p_actor,
    case when v_request is not null and p_actor is distinct from p_profile_id then 'platform_admin' else 'self' end,
    'second_factor.reset', 'profiles', p_profile_id, null, null,
    left(nullif(btrim(coalesce(p_reason, '')), ''), 300)
  );
  if v_request is not null and p_actor is distinct from p_profile_id then
    update private.second_factor_reset_requests set done_at = now()
    where profile_id = p_profile_id and done_at is null;
    insert into public.notifications (establishment_id, audience, recipient_profile_id, kind, deliver_at, payload, dedupe_key)
    values (null, 'invitee', p_profile_id, 'second_factor_reset', now(), '{}'::jsonb, 'second_factor_reset:' || v_request);
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.second_factor_of_record(uuid, uuid, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.use_second_step_code(uuid, uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.reset_second_factor(uuid, text, uuid) from public, anon, authenticated, service_role;
revoke execute on function public.record_second_step_session(uuid, uuid, uuid) from public, anon, authenticated;
grant execute on function public.record_second_step_session(uuid, uuid, uuid) to service_role;
revoke execute on function public.record_second_step_session(uuid, uuid) from public, anon, authenticated;
grant execute on function public.record_second_step_session(uuid, uuid) to service_role;
