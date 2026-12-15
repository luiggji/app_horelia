-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), a finding of the independent review F94 of the front F109: the mark
-- of the second step did not say which factor of the person it came from,
-- so a session at aal2 in Auth could change the set of factors and then
-- pass the function with another factor. Now each person has one factor of
-- record, and only it opens the second step:
-- - private.second_factor_registrations keeps it. It is written only by the
--   function second-step (service role): at the first check of a factor
--   when she has none (and it is her only verified factor), and it is
--   removed with her marks by the reset of the second factor (a recovery
--   code or Horélia). Changing the factors straight in Auth changes nothing
--   here.
-- - use_second_step_code and record_second_step_session refuse any other
--   factor with factor_not_registered. The session mark takes the factor
--   Auth wrote on the session (auth.sessions.factor_id) or, when Auth wrote
--   none, her only verified factor.
-- - The people who already have factors: the oldest verified TOTP factor
--   when there is just one; with more than one, no factor is chosen (a row
--   with no factor) and her second step is refused until the reset.
-- FR-023, FR-025, FR-026 of 010; ADR-0038.

-- ---------------------------------------------------------------------------
-- The table (no access by the API)
-- ---------------------------------------------------------------------------

create table private.second_factor_registrations (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  -- Null: more than one verified factor when this was created; nothing
  -- passes until the reset.
  factor_id uuid,
  registered_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table private.second_factor_registrations enable row level security;
revoke all on private.second_factor_registrations from public, anon, authenticated, service_role;
create trigger second_factor_registrations_set_updated_at
  before update on private.second_factor_registrations
  for each row execute function private.set_updated_at();

-- The people who already have factors (item 5 of the review).
insert into private.second_factor_registrations (profile_id, factor_id)
select f.user_id, case when count(*) = 1 then (array_agg(f.id order by f.created_at))[1] end
from auth.mfa_factors f
join public.profiles p on p.id = f.user_id
where f.factor_type = 'totp' and f.status = 'verified'
group by f.user_id;

-- ---------------------------------------------------------------------------
-- The factor of record: true when p_factor_id is it (and still a verified
-- factor of hers). With no row, her only verified factor becomes it.
-- ---------------------------------------------------------------------------

create function private.second_factor_of_record(p_profile_id uuid, p_factor_id uuid)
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
  if not found then
    if (select count(*) from auth.mfa_factors f
        where f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified') <> 1 then
      return false;
    end if;
    insert into private.second_factor_registrations (profile_id, factor_id)
    values (p_profile_id, p_factor_id)
    on conflict (profile_id) do nothing;
    select * into v_row from private.second_factor_registrations r where r.profile_id = p_profile_id;
  end if;
  return v_row.factor_id is not distinct from p_factor_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- The use of a code (20261205122800), now only with the factor of record.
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
  if not private.second_factor_of_record(p_profile_id, p_factor_id) then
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
-- The mark (20261205121200), now only for a session of the factor of record.
-- ---------------------------------------------------------------------------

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
  perform private.assert_profile_active(p_profile_id);
  if not exists (select 1 from auth.sessions s where s.id = p_session_id and s.user_id = p_profile_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- The factor Auth wrote on the session at aal2; with none, her only
  -- verified factor.
  select s.factor_id into v_factor from auth.sessions s where s.id = p_session_id;
  if v_factor is null then
    select (array_agg(f.id))[1] into v_factor
    from auth.mfa_factors f
    where f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified'
    having count(*) = 1;
  end if;
  if not private.second_factor_of_record(p_profile_id, v_factor) then
    raise exception 'factor_not_registered';
  end if;
  insert into private.second_step_sessions (session_id, profile_id, verified_at)
  values (p_session_id, p_profile_id, now())
  on conflict (session_id) do update set verified_at = excluded.verified_at
  where private.second_step_sessions.profile_id = excluded.profile_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- The reset (20261205121200): the factor of record goes with the marks.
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
  -- F94 of F109: the next factor checked by the function becomes hers.
  delete from private.second_factor_registrations where profile_id = p_profile_id;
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
-- Grants (create or replace keeps those of the functions recreated)
-- ---------------------------------------------------------------------------

revoke execute on function private.second_factor_of_record(uuid, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.use_second_step_code(uuid, uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.reset_second_factor(uuid, text, uuid) from public, anon, authenticated, service_role;
revoke execute on function public.record_second_step_session(uuid, uuid) from public, anon, authenticated;
grant execute on function public.record_second_step_session(uuid, uuid) to service_role;
