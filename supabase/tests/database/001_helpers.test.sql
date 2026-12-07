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

-- Spec 003: acts as a signed-in person whose token carries the sign-in
-- methods in p_amr, as the Auth server writes them
-- (`[{"method": "otp", "timestamp": 1700000000}]`), plus a session id.
create or replace function tests.act_as(p_user_id uuid, p_amr jsonb)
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
      'email', v_email,
      'session_id', gen_random_uuid(),
      'amr', p_amr
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_user_id::text, true);
  perform set_config('role', 'authenticated', true);
end;
$$;

-- The amr of a session born from a code by e-mail checked p_minutes_ago
-- minutes ago (spec 003, research R2).
create or replace function tests.email_code_amr(p_minutes_ago int default 0, p_method text default 'otp')
returns jsonb
language sql
as $$
  select jsonb_build_array(
    jsonb_build_object(
      'method', p_method,
      'timestamp', floor(extract(epoch from now() - make_interval(mins => p_minutes_ago)))::bigint
    )
  );
$$;

-- A way to sign in linked to the account (auth.identities), such as google
-- or apple.
create or replace function tests.add_identity(p_user_id uuid, p_provider text)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := gen_random_uuid();
begin
  insert into auth.identities (id, provider_id, user_id, identity_data, provider, created_at, updated_at)
  values (
    v_id,
    p_provider || '-' || p_user_id,
    p_user_id,
    jsonb_build_object('sub', p_provider || '-' || p_user_id),
    p_provider,
    now(),
    now()
  );
  return v_id;
end;
$$;

-- What the Auth server leaves behind for an account that signed in: a
-- session with a refresh token, a pending code and two entries of its own
-- log (a sign-in and a refresh), with the e-mail in the payload and an IP.
create or replace function tests.add_auth_traces(p_user_id uuid)
returns void
language plpgsql
as $$
declare
  v_session uuid := gen_random_uuid();
  v_email text;
begin
  select u.email into v_email from auth.users u where u.id = p_user_id;
  insert into auth.sessions (id, user_id, created_at, updated_at)
  values (v_session, p_user_id, now(), now());
  insert into auth.refresh_tokens (instance_id, token, user_id, revoked, created_at, updated_at, session_id)
  values (
    '00000000-0000-0000-0000-000000000000', md5(random()::text), p_user_id::text, false,
    now(), now(), v_session
  );
  insert into auth.one_time_tokens (id, user_id, token_type, token_hash, relates_to)
  values (gen_random_uuid(), p_user_id, 'confirmation_token', md5(random()::text), v_email);
  insert into auth.audit_log_entries (instance_id, id, payload, created_at, ip_address)
  values
    (
      '00000000-0000-0000-0000-000000000000', gen_random_uuid(),
      json_build_object(
        'actor_id', p_user_id, 'actor_username', v_email, 'action', 'login',
        'log_type', 'account', 'traits', json_build_object('provider', 'email')
      ),
      now() - interval '1 day', '203.0.113.10'
    ),
    (
      '00000000-0000-0000-0000-000000000000', gen_random_uuid(),
      json_build_object(
        'actor_id', p_user_id, 'actor_username', v_email, 'action', 'token_refreshed',
        'log_type', 'token'
      ),
      now() - interval '1 hour', '203.0.113.11'
    );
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

-- Spec 005: the token claims of a person, keeping the role of the tests
-- (`postgres`), to call the private functions that take the clock as p_now.
create or replace function tests.claims_as(p_user_id uuid)
returns void
language plpgsql
as $$
begin
  perform set_config('role', 'none', true);
  perform set_config('request.jwt.claims', json_build_object('sub', p_user_id, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', p_user_id::text, true);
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

-- The message (the code of a business rule) of the error a statement
-- raises, or null if it raises none.
create or replace function tests.error_message(p_sql text)
returns text
language plpgsql
as $$
declare
  v_message text;
begin
  execute p_sql;
  return null;
exception
  when others then
    get stacked diagnostics v_message = message_text;
    return v_message;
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

-- ---------------------------------------------------------------------------
-- Spec 004 (catalog): scenario builders, written as `postgres` straight into
-- the tables, like the ones above.
-- ---------------------------------------------------------------------------

-- The plan of an establishment, assigned by its owner (in the tests only).
create or replace function tests.set_plan(p_establishment uuid, p_plan_code text)
returns void
language plpgsql
as $$
begin
  insert into public.subscriptions (establishment_id, plan_id, assigned_by)
  values (
    p_establishment,
    (select p.id from public.plans p where p.code = p_plan_code),
    (select m.profile_id from public.memberships m
     where m.establishment_id = p_establishment and m.role = 'owner' order by m.created_at limit 1)
  )
  on conflict (establishment_id) do update set plan_id = excluded.plan_id;
end;
$$;

-- The id of a service type by its code (`cabelo-corte`).
create or replace function tests.type_id(p_code text)
returns uuid
language sql
stable
as $$
  select t.id from public.service_types t where t.code = p_code;
$$;

-- A service with a fixed price, at the end of its niche.
create or replace function tests.add_service(
  p_establishment uuid,
  p_type_code text,
  p_name text,
  p_price_cents bigint default 10000,
  p_duration int default 60,
  p_id uuid default null,
  p_status public.service_status default 'active'
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
  v_type public.service_types;
begin
  select * into v_type from public.service_types t where t.code = p_type_code;
  insert into public.services (
    id, establishment_id, niche_id, service_type_id, name, price_mode, price_cents,
    duration_minutes, status, deleted_at, position
  )
  values (
    v_id, p_establishment, v_type.niche_id, v_type.id, p_name, 'fixed', p_price_cents,
    p_duration, p_status, case when p_status = 'deleted' then now() end,
    (select coalesce(max(s.position), 0) + 1 from public.services s
     where s.establishment_id = p_establishment and s.niche_id = v_type.niche_id)
  );
  return v_id;
end;
$$;

-- A professional of a salon, with or without a linked account. Inactive
-- records do not count for the limit of the plan.
create or replace function tests.add_staff(
  p_establishment uuid,
  p_display_name text,
  p_profile uuid default null,
  p_active boolean default true,
  p_id uuid default null
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  insert into public.staff_members (id, establishment_id, profile_id, display_name, active, position)
  values (
    v_id, p_establishment, p_profile, p_display_name, p_active,
    (select coalesce(max(s.position), 0) + 1 from public.staff_members s where s.establishment_id = p_establishment)
  );
  return v_id;
end;
$$;

create or replace function tests.add_staff_service(p_staff uuid, p_service uuid)
returns void
language sql
as $$
  insert into public.staff_services (establishment_id, staff_member_id, service_id)
  select s.establishment_id, s.id, p_service from public.staff_members s where s.id = p_staff;
$$;

-- What an establishment needs in the catalog to be public and to go for
-- review (spec 004, FR-041, FR-060): Monday hours, a service done by an
-- active professional, a cover and a color.
create or replace function tests.complete_catalog(p_establishment uuid)
returns void
language plpgsql
as $$
declare
  v_service uuid;
  v_staff uuid;
begin
  insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
  select p_establishment, 1, '09:00', '18:00'
  where not exists (select 1 from public.business_hours b where b.establishment_id = p_establishment);
  v_service := tests.add_service(p_establishment, 'cabelo-corte', 'Corte completo', 9000, 60);
  v_staff := tests.add_staff(p_establishment, 'Equipe completa');
  perform tests.add_staff_service(v_staff, v_service);
  insert into public.catalog_photos (establishment_id, kind, path, width, height, byte_size, created_by)
  values (
    p_establishment, 'cover', p_establishment || '/brand/' || gen_random_uuid() || '.jpg', 2048, 1365, 400000,
    (select m.profile_id from public.memberships m
     where m.establishment_id = p_establishment and m.role = 'owner' order by m.created_at limit 1)
  );
  update public.establishments set accent_color = coalesce(accent_color, '#B63B64') where id = p_establishment;
end;
$$;

-- ---------------------------------------------------------------------------
-- Spec 005 (agenda): scenario builders. Dates are always in the future and
-- relative to today, so the files keep passing as the calendar moves on.
-- ---------------------------------------------------------------------------

-- A stable id derived from a scope and a label: tests.ref(salon, 'ana').
create or replace function tests.ref(p_scope uuid, p_label text)
returns uuid
language sql
immutable
as $$
  select (substr(h, 1, 8) || '-' || substr(h, 9, 4) || '-4' || substr(h, 14, 3) || '-8'
          || substr(h, 18, 3) || '-' || substr(h, 21, 12))::uuid
  from (select md5(p_scope::text || ':' || p_label) as h) as x;
$$;

-- A future local day of the given ISO weekday, at least p_weeks weeks from
-- today in São Paulo (never the session's current_date) and never a
-- national holiday.
create or replace function tests.agenda_day(p_weeks int default 1, p_isodow int default 3)
returns date
language plpgsql
stable
as $$
declare
  v_day date := private.local_date(now(), 'America/Sao_Paulo') + 7 * p_weeks;
begin
  v_day := v_day + ((p_isodow - extract(isodow from v_day)::int + 7) % 7);
  while exists (select 1 from public.holidays h where h.holiday_date = v_day and h.active) loop
    v_day := v_day + 7;
  end loop;
  return v_day;
end;
$$;

-- A local wall-clock time of a day as an instant, in a salon's time zone.
create or replace function tests.at(p_day date, p_time time, p_tz text default 'America/Sao_Paulo')
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select private.local_instant(p_day, p_time, p_tz);
$$;

-- The Studio Bela Flor of the scenarios: approved, open Monday to Saturday
-- from 9h to 18h; Ana Paula and Juliana do the escova (45 min, R$ 80),
-- Bianca the manicure (60 min, R$ 50); every schedule from 9h to 18h with
-- lunch from 12h to 13h. Ids by tests.ref(salon, 'ana' | 'juliana' |
-- 'bianca' | 'escova' | 'manicure').
create or replace function tests.create_agenda_salon(
  p_owner uuid,
  p_id uuid,
  p_name text default 'Studio Bela Flor',
  p_tz text default 'America/Sao_Paulo'
)
returns uuid
language plpgsql
as $$
declare
  v_staff uuid;
begin
  perform tests.create_establishment(p_owner, p_name, 'salon', p_id);
  perform tests.complete_establishment(p_id);
  update public.establishments set timezone = p_tz, accent_color = '#B63B64' where id = p_id;
  perform tests.set_plan(p_id, 'jardim');
  insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
  select p_id, d, '09:00', '18:00' from generate_series(1, 6) as d;
  perform tests.add_service(p_id, 'cabelo-escova', 'Escova', 8000, 45, tests.ref(p_id, 'escova'));
  perform tests.add_service(p_id, 'unhas-manicure', 'Manicure', 5000, 60, tests.ref(p_id, 'manicure'));
  perform tests.add_staff(p_id, 'Ana Paula', null, true, tests.ref(p_id, 'ana'));
  perform tests.add_staff(p_id, 'Juliana', null, true, tests.ref(p_id, 'juliana'));
  perform tests.add_staff(p_id, 'Bianca', null, true, tests.ref(p_id, 'bianca'));
  perform tests.add_staff_service(tests.ref(p_id, 'ana'), tests.ref(p_id, 'escova'));
  perform tests.add_staff_service(tests.ref(p_id, 'juliana'), tests.ref(p_id, 'escova'));
  perform tests.add_staff_service(tests.ref(p_id, 'bianca'), tests.ref(p_id, 'manicure'));
  delete from public.work_schedules where establishment_id = p_id;
  insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
  select p_id, s.id, d, r.starts_at, r.ends_at
  from public.staff_members s
  cross join generate_series(1, 6) as d
  cross join (values (time '09:00', time '12:00'), (time '13:00', time '18:00')) as r (starts_at, ends_at)
  where s.establishment_id = p_id;
  insert into public.catalog_photos (establishment_id, kind, path, width, height, byte_size, created_by)
  values (p_id, 'cover', p_id || '/brand/' || gen_random_uuid() || '.jpg', 2048, 1365, 400000, p_owner);
  perform tests.set_establishment_status(p_id, 'approved');
  return p_id;
end;
$$;

-- A client with the complete sign-up (spec 003: name and WhatsApp).
create or replace function tests.create_client(
  p_email text,
  p_full_name text,
  p_phone text default '+5543990000000',
  p_id uuid default null
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := tests.create_user(p_email, p_full_name, p_id);
begin
  update public.profiles set full_name = p_full_name, phone_e164 = p_phone where id = v_id;
  return v_id;
end;
$$;

-- Links an account to a professional, with an active professional
-- membership in her salon (the login of spec 004).
create or replace function tests.link_staff_login(p_staff_member_id uuid, p_profile_id uuid)
returns void
language plpgsql
as $$
declare
  v_establishment uuid;
begin
  select s.establishment_id into v_establishment from public.staff_members s where s.id = p_staff_member_id;
  insert into public.memberships (establishment_id, profile_id, role)
  values (v_establishment, p_profile_id, 'professional')
  on conflict (establishment_id, profile_id) do nothing;
  update public.staff_members set profile_id = p_profile_id where id = p_staff_member_id;
end;
$$;

-- An appointment written as `postgres`, with its service and its blocks
-- (attendance and cleaning), for the tests that do not go through
-- book_appointment. The service is the first one the professional does; the
-- end is the start plus its duration unless p_ends_at is given.
create or replace function tests.add_appointment(
  p_client uuid,
  p_staff_member_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz default null,
  p_service uuid default null,
  p_status public.appointment_status default 'confirmed',
  p_note text default null
)
returns uuid
language plpgsql
as $$
declare
  v_staff public.staff_members;
  v_service public.services;
  v_rules public.establishment_booking_rules;
  v_client uuid;
  v_appointment uuid := gen_random_uuid();
  v_item uuid := gen_random_uuid();
  v_ends timestamptz;
begin
  select * into v_staff from public.staff_members s where s.id = p_staff_member_id;
  select * into v_service from public.services sv
  where sv.id = coalesce(p_service, (
    select ss.service_id from public.staff_services ss where ss.staff_member_id = v_staff.id
    order by ss.service_id limit 1
  ), (select x.id from public.services x where x.establishment_id = v_staff.establishment_id order by x.position limit 1));
  select * into v_rules from public.establishment_booking_rules r where r.establishment_id = v_staff.establishment_id;
  v_ends := coalesce(p_ends_at, p_starts_at + make_interval(mins => coalesce(v_service.duration_minutes, 60)));

  insert into public.clients (establishment_id, profile_id) values (v_staff.establishment_id, p_client)
  on conflict (establishment_id, profile_id) do nothing;
  select c.id into v_client from public.clients c
  where c.establishment_id = v_staff.establishment_id and c.profile_id = p_client;

  insert into public.appointments (
    id, establishment_id, client_id, client_profile_id, status, starts_at, ends_at, total_cents, note,
    cancel_notice_hours, late_tolerance_minutes, request_id
  )
  values (
    v_appointment, v_staff.establishment_id, v_client, p_client, 'confirmed', p_starts_at, v_ends,
    coalesce(v_service.price_cents, 0), p_note, v_rules.free_cancel_hours, v_rules.late_tolerance_minutes,
    gen_random_uuid()
  );
  insert into public.appointment_items (
    id, establishment_id, appointment_id, position, service_id, service_name, price_mode, price_cents,
    duration_minutes, buffer_after_minutes, staff_member_id, starts_at, ends_at
  )
  values (
    v_item, v_staff.establishment_id, v_appointment, 1, v_service.id, v_service.name, v_service.price_mode,
    v_service.price_cents, greatest(1, (extract(epoch from v_ends - p_starts_at) / 60)::int),
    v_service.buffer_after_minutes, v_staff.id, p_starts_at, v_ends
  );
  insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, appointment_id, appointment_item_id)
  values (v_staff.establishment_id, v_staff.id, tstzrange(p_starts_at, v_ends, '[)'), 'appointment', v_appointment, v_item);
  if v_service.buffer_after_minutes > 0 then
    insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, appointment_id, appointment_item_id)
    values (v_staff.establishment_id, v_staff.id,
            tstzrange(v_ends, v_ends + make_interval(mins => v_service.buffer_after_minutes), '[)'),
            'buffer', v_appointment, v_item);
  end if;
  if p_status <> 'confirmed' then
    update public.appointments set status = p_status where id = v_appointment;
  end if;
  return v_appointment;
end;
$$;

-- The client who fills the agenda in the tests that only need it busy.
create or replace function tests.busy_client()
returns uuid
language plpgsql
as $$
declare
  v_id uuid := 'b0000000-0000-4000-8000-0000000b05c1';
begin
  if not exists (select 1 from public.profiles p where p.id = v_id) then
    perform tests.create_client('ocupada@agenda.test', 'Cliente Ocupada', '+5543990000001', v_id);
  end if;
  return v_id;
end;
$$;

-- An appointment block on the agenda of a professional: an appointment of
-- the busy client from p_starts_at to p_ends_at. Returns the block.
create or replace function tests.add_busy(p_staff_member_id uuid, p_starts_at timestamptz, p_ends_at timestamptz)
returns uuid
language plpgsql
as $$
declare
  v_appointment uuid := tests.add_appointment(tests.busy_client(), p_staff_member_id, p_starts_at, p_ends_at);
begin
  return (select b.id from public.agenda_blocks b where b.appointment_id = v_appointment and b.kind = 'appointment');
end;
$$;

-- ---------------------------------------------------------------------------
-- Spec 008: the record of a client without an account and an appointment of
-- any record, booked by the salon when p_booked_by is given.
-- ---------------------------------------------------------------------------

-- A record without an account in a salon, written as `postgres`.
create or replace function tests.add_salon_client(
  p_establishment uuid,
  p_full_name text,
  p_phone text,
  p_id uuid default null,
  p_created_by uuid default null
)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
begin
  insert into public.clients (id, establishment_id, profile_id, full_name, phone_e164, created_by)
  values (v_id, p_establishment, null, p_full_name, p_phone, p_created_by);
  return v_id;
end;
$$;

-- An appointment of a record (with or without an account), with its service
-- and its blocks, as tests.add_appointment; booked by the salon (source
-- establishment) when p_booked_by is given.
create or replace function tests.add_record_appointment(
  p_client_id uuid,
  p_staff_member_id uuid,
  p_starts_at timestamptz,
  p_ends_at timestamptz default null,
  p_booked_by uuid default null,
  p_status public.appointment_status default 'confirmed',
  p_staff_note text default null
)
returns uuid
language plpgsql
as $$
declare
  v_staff public.staff_members;
  v_service public.services;
  v_rules public.establishment_booking_rules;
  v_profile uuid;
  v_appointment uuid := gen_random_uuid();
  v_item uuid := gen_random_uuid();
  v_ends timestamptz;
begin
  select * into v_staff from public.staff_members s where s.id = p_staff_member_id;
  select * into v_service from public.services sv
  where sv.id = coalesce((
    select ss.service_id from public.staff_services ss where ss.staff_member_id = v_staff.id
    order by ss.service_id limit 1
  ), (select x.id from public.services x where x.establishment_id = v_staff.establishment_id order by x.position limit 1));
  select * into v_rules from public.establishment_booking_rules r where r.establishment_id = v_staff.establishment_id;
  select c.profile_id into v_profile from public.clients c where c.id = p_client_id;
  v_ends := coalesce(p_ends_at, p_starts_at + make_interval(mins => coalesce(v_service.duration_minutes, 60)));

  insert into public.appointments (
    id, establishment_id, client_id, client_profile_id, status, source, booked_by, starts_at, ends_at, total_cents,
    staff_note, cancel_notice_hours, late_tolerance_minutes, request_id
  )
  values (
    v_appointment, v_staff.establishment_id, p_client_id, v_profile, 'confirmed',
    case when p_booked_by is null then 'app' else 'establishment' end::public.appointment_source, p_booked_by,
    p_starts_at, v_ends, coalesce(v_service.price_cents, 0), p_staff_note, v_rules.free_cancel_hours,
    v_rules.late_tolerance_minutes, gen_random_uuid()
  );
  insert into public.appointment_items (
    id, establishment_id, appointment_id, position, service_id, service_name, price_mode, price_cents,
    duration_minutes, buffer_after_minutes, staff_member_id, starts_at, ends_at
  )
  values (
    v_item, v_staff.establishment_id, v_appointment, 1, v_service.id, v_service.name, v_service.price_mode,
    v_service.price_cents, greatest(1, (extract(epoch from v_ends - p_starts_at) / 60)::int),
    v_service.buffer_after_minutes, v_staff.id, p_starts_at, v_ends
  );
  insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, appointment_id, appointment_item_id)
  values (v_staff.establishment_id, v_staff.id, tstzrange(p_starts_at, v_ends, '[)'), 'appointment', v_appointment, v_item);
  if v_service.buffer_after_minutes > 0 then
    insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, appointment_id, appointment_item_id)
    values (v_staff.establishment_id, v_staff.id,
            tstzrange(v_ends, v_ends + make_interval(mins => v_service.buffer_after_minutes), '[)'),
            'buffer', v_appointment, v_item);
  end if;
  if p_status <> 'confirmed' then
    update public.appointments set status = p_status where id = v_appointment;
  end if;
  return v_appointment;
end;
$$;

-- ---------------------------------------------------------------------------
-- Spec 010 (M5, the door of the salon): a token with a session is alive only
-- while its session is in auth.sessions, as the Auth server keeps it. The
-- act_as with the sign-in methods registers the session it makes up;
-- act_as_session builds a token with a given session, aal and amr (the
-- second step) and, when given, the build of the panel in the headers.
-- ---------------------------------------------------------------------------

create or replace function tests.act_as(p_user_id uuid, p_amr jsonb)
returns void
language plpgsql
as $$
begin
  perform tests.act_as_session(p_user_id, gen_random_uuid(), 'aal1', p_amr);
end;
$$;

create or replace function tests.act_as_session(
  p_user_id uuid,
  p_session_id uuid,
  p_aal text default 'aal1',
  p_amr jsonb default null,
  p_build text default null
)
returns void
language plpgsql
as $$
declare
  v_email text;
begin
  perform set_config('role', 'none', true);
  select u.email into v_email from auth.users u where u.id = p_user_id;
  -- A deleted account (spec 003) keeps no session.
  insert into auth.sessions (id, user_id, created_at, updated_at, aal)
  select p_session_id, p_user_id, clock_timestamp(), clock_timestamp(), p_aal::auth.aal_level
  where exists (select 1 from auth.users u where u.id = p_user_id)
  on conflict (id) do nothing;
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', p_user_id,
      'role', 'authenticated',
      'aud', 'authenticated',
      'email', v_email,
      'session_id', p_session_id,
      'aal', p_aal,
      'amr', coalesce(p_amr, tests.email_code_amr())
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_user_id::text, true);
  perform set_config('request.headers',
    case when p_build is null then '{}' else json_build_object('x-horelia-build', p_build)::text end, true);
  perform set_config('role', 'authenticated', true);
end;
$$;

-- Auth deletes a session (signing out, "Sair de todos os lugares"): the
-- token of the caller stays as it was.
create or replace function tests.end_session(p_session_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  delete from auth.sessions where id = p_session_id;
$$;

-- Spec 010 (M7): the trial has no limit of professionals; the plan a test
-- sets is an activated one (no trial), as the tests of spec 004 meant.
-- tests.start_trial gives a salon its trial.
create or replace function tests.set_plan(p_establishment uuid, p_plan_code text)
returns void
language plpgsql
as $$
begin
  insert into public.subscriptions (establishment_id, plan_id, assigned_by, activated_at)
  values (
    p_establishment,
    (select p.id from public.plans p where p.code = p_plan_code),
    (select m.profile_id from public.memberships m
     where m.establishment_id = p_establishment and m.role = 'owner' order by m.created_at limit 1),
    now()
  )
  on conflict (establishment_id) do update
    set plan_id = excluded.plan_id, activated_at = coalesce(public.subscriptions.activated_at, excluded.activated_at);
end;
$$;

create or replace function tests.start_trial(p_establishment uuid, p_plan_code text, p_starts_on date)
returns void
language plpgsql
as $$
begin
  insert into public.subscriptions (establishment_id, plan_id, assigned_by, trial_starts_on, trial_ends_on)
  values (
    p_establishment,
    (select p.id from public.plans p where p.code = p_plan_code),
    (select m.profile_id from public.memberships m
     where m.establishment_id = p_establishment and m.role = 'owner' order by m.created_at limit 1),
    p_starts_on, p_starts_on + 30
  )
  on conflict (establishment_id) do update
    set plan_id = excluded.plan_id, trial_starts_on = excluded.trial_starts_on,
      trial_ends_on = excluded.trial_ends_on, activated_at = null;
end;
$$;

-- The amr of a session whose second step (TOTP) was checked p_days_ago days
-- ago, after the code by e-mail.
create or replace function tests.totp_amr(p_days_ago int default 0)
returns jsonb
language sql
as $$
  select tests.email_code_amr(p_days_ago * 1440 + 1) || jsonb_build_array(
    jsonb_build_object('method', 'totp',
      'timestamp', floor(extract(epoch from now() - make_interval(days => p_days_ago)))::bigint)
  );
$$;

-- Security review of spec 010 (M1): the second step of a session is the
-- mark the function second-step writes after a right code. A token aal2
-- with a totp in its amr stands for a session that went through the
-- function, so the helper writes the mark too; tests.forget_second_step
-- takes it away (a session aal2 obtained from Auth straight).
create or replace function tests.act_as_session(
  p_user_id uuid,
  p_session_id uuid,
  p_aal text default 'aal1',
  p_amr jsonb default null,
  p_build text default null
)
returns void
language plpgsql
as $$
declare
  v_email text;
begin
  perform set_config('role', 'none', true);
  select u.email into v_email from auth.users u where u.id = p_user_id;
  -- A deleted account (spec 003) keeps no session.
  insert into auth.sessions (id, user_id, created_at, updated_at, aal)
  select p_session_id, p_user_id, clock_timestamp(), clock_timestamp(), p_aal::auth.aal_level
  where exists (select 1 from auth.users u where u.id = p_user_id)
  on conflict (id) do nothing;
  if p_aal = 'aal2' and coalesce(p_amr, '[]'::jsonb) @> '[{"method": "totp"}]'::jsonb
    and exists (select 1 from auth.sessions s where s.id = p_session_id and s.user_id = p_user_id) then
    insert into private.second_step_sessions (session_id, profile_id)
    values (p_session_id, p_user_id)
    on conflict (session_id) do nothing;
  end if;
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', p_user_id,
      'role', 'authenticated',
      'aud', 'authenticated',
      'email', v_email,
      'session_id', p_session_id,
      'aal', p_aal,
      'amr', coalesce(p_amr, tests.email_code_amr())
    )::text,
    true
  );
  perform set_config('request.jwt.claim.sub', p_user_id::text, true);
  perform set_config('request.headers',
    case when p_build is null then '{}' else json_build_object('x-horelia-build', p_build)::text end, true);
  perform set_config('role', 'authenticated', true);
end;
$$;

create or replace function tests.forget_second_step(p_session_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  delete from private.second_step_sessions where session_id = p_session_id;
$$;

grant execute on all functions in schema tests to anon, authenticated;

select plan(1);
select has_function('tests', 'act_as', array['uuid'], 'the test helpers are in place');
select * from finish();
commit;
