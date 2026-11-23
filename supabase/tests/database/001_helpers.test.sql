-- Test helpers (specs/001-tenancy/research.md, R13). They live in a `tests`
-- schema that only exists in the local database and in the CI: this file is
-- not a migration, so none of it reaches the cloud project.
--
-- Unlike the other files, this one is not rolled back: the helpers stay for
-- the files that run after it (files run in name order). Every statement can
-- run again on the same database: the schema is rebuilt from scratch, so a
-- helper whose signature changed never leaves an old overload behind.

-- Never run against the cloud (`supabase test db --linked`): the helpers are
-- granted to anon and authenticated and one of them runs any SQL. The guard
-- below stops the whole file outside the local stack of the Supabase CLI,
-- the only database that has its well-known development JWT secret (checked
-- by fingerprint). Everything runs in one transaction, so nothing is left.

set client_min_messages = warning;
begin;

do $$
begin
  if md5(coalesce(current_setting('app.settings.jwt_secret', true), ''))
    <> '2a60121f68a3f2b1fb7de7040cb89646' then
    raise exception 'tests_helpers_local_only';
  end if;
end;
$$;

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

-- Scenario builders. They write as `postgres`, straight into the tables, so
-- the tests of each table do not depend on the functions of later migrations.

-- An establishment in draft, with its organization, empty private data and
-- the owner's membership.
create or replace function tests.create_establishment(
  p_owner uuid,
  p_name text,
  p_kind public.establishment_kind default 'salon',
  p_id uuid default null
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
  v_organization uuid;
begin
  select o.id into v_organization
  from public.organizations o
  where o.owner_profile_id = p_owner
  order by o.created_at
  limit 1;
  if v_organization is null then
    insert into public.organizations (name, owner_profile_id)
    values (p_name, p_owner)
    returning id into v_organization;
  end if;

  insert into public.establishments (id, organization_id, slug, name, kind)
  values (
    v_id, v_organization,
    private.slugify(p_name) || '-' || left(replace(v_id::text, '-', ''), 8),
    p_name, p_kind
  );
  insert into public.establishments_private (establishment_id) values (v_id);
  insert into public.memberships (establishment_id, profile_id, role)
  values (v_id, p_owner, 'owner');
  return v_id;
end;
$$;

-- Fills every field required to send the establishment for review.
create or replace function tests.complete_establishment(p_id uuid)
returns void
language plpgsql
as $$
begin
  update public.establishments
  set postal_code = '86430000',
    street = 'Rua das Flores',
    street_number = '100',
    district = 'Centro',
    city = 'Santo Antônio da Platina',
    state = 'PR',
    latitude = -23.295123,
    longitude = -50.076789,
    whatsapp_e164 = '+5543900000001'
  where id = p_id;
  update public.establishments_private
  set document_type = 'cpf',
    document_number = '52998224725',
    contact_email = 'contato@example.com'
  where establishment_id = p_id;
end;
$$;

-- Walks the valid transitions up to the status asked for.
create or replace function tests.set_establishment_status(
  p_id uuid,
  p_status public.establishment_status
)
returns void
language plpgsql
as $$
begin
  if p_status = 'closed' then
    update public.establishments set status = 'closed' where id = p_id;
    return;
  end if;
  if p_status in ('pending_review', 'approved', 'suspended') then
    update public.establishments set status = 'pending_review' where id = p_id and status = 'draft';
  end if;
  if p_status in ('approved', 'suspended') then
    update public.establishments set status = 'approved' where id = p_id and status = 'pending_review';
  end if;
  if p_status = 'suspended' then
    update public.establishments set status = 'suspended' where id = p_id and status = 'approved';
  end if;
end;
$$;

create or replace function tests.add_member(
  p_establishment uuid,
  p_profile uuid,
  p_role public.membership_role,
  p_status public.membership_status default 'active'
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid;
begin
  insert into public.memberships (establishment_id, profile_id, role, status)
  values (p_establishment, p_profile, p_role, p_status)
  returning id into v_id;
  return v_id;
end;
$$;

create or replace function tests.add_platform_role(p_profile uuid, p_role public.platform_role)
returns uuid
language plpgsql
as $$
declare
  v_id uuid;
begin
  insert into public.platform_roles (profile_id, role)
  values (p_profile, p_role)
  returning id into v_id;
  return v_id;
end;
$$;

-- An open support access, written straight into the table.
create or replace function tests.add_support_access(
  p_establishment uuid,
  p_support uuid,
  p_minutes int default 60
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid;
begin
  insert into public.support_access_grants (establishment_id, support_profile_id, reason, expires_at)
  values (p_establishment, p_support, 'Ajuda pedida pela dona', now() + make_interval(mins => p_minutes))
  returning id into v_id;
  return v_id;
end;
$$;

-- The hash the database keeps for a link token (research R7).
create or replace function tests.token_hash(p_token text)
returns text
language sql
immutable
as $$
  select encode(sha256(convert_to(p_token, 'UTF8')), 'hex');
$$;

-- A pending invitation written straight into the table: by e-mail when
-- p_email is given, else by link with p_token.
create or replace function tests.add_invitation(
  p_establishment uuid,
  p_invited_by uuid,
  p_role public.membership_role,
  p_email text default null,
  p_token text default null,
  p_expires_at timestamptz default now() + interval '7 days'
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid;
begin
  insert into public.invitations (establishment_id, role, email, token_hash, invited_by, expires_at)
  values (
    p_establishment, p_role, lower(p_email),
    case when p_email is null then tests.token_hash(p_token) end,
    p_invited_by, p_expires_at
  )
  returning id into v_id;
  return v_id;
end;
$$;

-- The DETAIL of the error a statement raises, or null if it raises none.
create or replace function tests.error_detail(p_sql text)
returns text
language plpgsql
as $$
declare
  v_detail text;
begin
  execute p_sql;
  return null;
exception
  when others then
    get stacked diagnostics v_detail = pg_exception_detail;
    return v_detail;
end;
$$;

grant execute on all functions in schema tests to anon, authenticated;

select plan(1);
select has_function('tests', 'act_as', array['uuid'], 'the test helpers are in place');
select * from finish();
commit;
