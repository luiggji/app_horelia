-- Test helpers (specs/001-tenancy/research.md, R13). They live in a `tests`
-- schema that only exists in the local database and in the CI: this file is
-- not a migration, so none of it reaches the cloud project.
--
-- Unlike the other files, this one is not rolled back: the helpers stay for
-- the files that run after it (files run in name order). Every statement can
-- run again on the same database: the schema is rebuilt from scratch, so a
-- helper whose signature changed never leaves an old overload behind.

set client_min_messages = warning;
drop schema if exists tests cascade;
create schema tests;
grant usage on schema tests to anon, authenticated;

-- A confirmed account, as the email code or Google login would create it.
-- The profile is created by the trigger on auth.users. Tests pass fixed ids,
-- so they can name each person without looking the id up.
create or replace function tests.create_user(
  p_email text,
  p_full_name text default null,
  p_id uuid default null
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  insert into auth.users (
    id, instance_id, aud, role, email, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at
  )
  values (
    v_id,
    '00000000-0000-0000-0000-000000000000',
    'authenticated',
    'authenticated',
    lower(p_email),
    now(),
    '{"provider": "email", "providers": ["email"]}'::jsonb,
    case
      when p_full_name is null then '{}'::jsonb
      else jsonb_build_object('full_name', p_full_name)
    end,
    now(),
    now()
  );
  return v_id;
end;
$$;

-- Acts as a signed-in person: the `authenticated` role and the token claims
-- the Data API would set. Lasts until the end of the transaction or until
-- another act_as_* call.
create or replace function tests.act_as(p_user_id uuid)
returns void
language plpgsql
as $$
declare
  v_email text;
begin
  perform set_config('role', 'none', true);
  select u.email into v_email from auth.users u where u.id = p_user_id;
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', p_user_id,
      'role', 'authenticated',
      'aud', 'authenticated',
      'email', v_email
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_user_id::text, true);
  perform set_config('role', 'authenticated', true);
end;
$$;

-- Acts as a visitor without an account.
create or replace function tests.act_as_anon()
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'none', true);
  perform set_config('request.jwt.claims', '{"role": "anon"}', true);
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('role', 'anon', true);
end;
$$;

-- Back to the role that runs the tests (`postgres`), with no token.
create or replace function tests.act_as_postgres()
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'none', true);
  perform set_config('request.jwt.claims', '', true);
  perform set_config('request.jwt.claim.sub', '', true);
end;
$$;

-- Runs a write as the current role and returns how many rows it changed. A
-- write that RLS filters out changes zero rows without an error.
create or replace function tests.affected(p_sql text)
returns int
language plpgsql
as $$
declare
  v_count int;
begin
  execute p_sql;
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

grant execute on all functions in schema tests to anon, authenticated;

select plan(1);
select has_function('tests', 'act_as', array['uuid'], 'the test helpers are in place');
select * from finish();
