-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), finding M2 of the security audit before the beta (F105): a code of
-- the authenticator app must open one session only. Auth takes a code more
-- than once inside its window, so the function second-step now records,
-- after Auth accepts a code, the time step it was used in (30 s, the
-- number floor(epoch / 30)) for the person and the factor, and refuses the
-- same step or the one before it (code_already_used): the session is then
-- not marked (private.second_step_ok asks the mark), so it does not open
-- the salon.
-- - One row per person and factor; the check and the write are one
--   statement (insert ... on conflict do update ... where), so two calls at
--   the same time with the same code cannot both pass.
-- - Only the service role calls it (the function second-step). The rows
--   keep no code and no personal data, and live for minutes: an hourly job
--   removes the rows older than 10 minutes and those of factors Auth no
--   longer has; they go with the account (on delete cascade).
-- FR-023, FR-025 of 010; ADR-0038; research R4.

-- ---------------------------------------------------------------------------
-- The table (no access by the API; written only by the function below)
-- ---------------------------------------------------------------------------

create table private.second_step_used_codes (
  profile_id uuid not null references public.profiles (id) on delete cascade,
  factor_id uuid not null,
  time_step bigint not null,
  used_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (profile_id, factor_id)
);
create index second_step_used_codes_used_at_idx on private.second_step_used_codes (used_at);
alter table private.second_step_used_codes enable row level security;
revoke all on private.second_step_used_codes from public, anon, authenticated, service_role;
create trigger second_step_used_codes_set_updated_at
  before update on private.second_step_used_codes
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- The use of a code: true when this step may be used (and is now recorded),
-- false when the same step or the one before it was already used.
-- ---------------------------------------------------------------------------

create function private.use_second_step_code(p_profile_id uuid, p_factor_id uuid, p_now timestamptz default now())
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

create function public.use_second_step_code(p_profile_id uuid, p_factor_id uuid)
returns boolean
language sql
security definer
set search_path = ''
as $$
  select private.use_second_step_code(p_profile_id, p_factor_id, now());
$$;

-- ---------------------------------------------------------------------------
-- The hourly cleaning
-- ---------------------------------------------------------------------------

create function private.purge_second_step_used_codes(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  delete from private.second_step_used_codes u
  where u.used_at < p_now - interval '10 minutes'
    or not exists (select 1 from auth.mfa_factors f where f.id = u.factor_id and f.user_id = u.profile_id);
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

select cron.schedule('second-step-used-codes-purge', '23 * * * *', $$select private.purge_second_step_used_codes()$$);

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------

revoke execute on function private.use_second_step_code(uuid, uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.purge_second_step_used_codes(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.use_second_step_code(uuid, uuid) from public, anon, authenticated;
grant execute on function public.use_second_step_code(uuid, uuid) to service_role;
