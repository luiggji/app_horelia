-- Spec 001 (tenancy), migration 4: organizations, establishments (the
-- tenant), their private data, memberships, support access grants, the
-- policy helpers and the public read (Q2). FR-002 to FR-013, FR-017, FR-018,
-- FR-021, FR-025; research R3, R5, R6, R10.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

-- Groups the establishments of one owner (multi-unit: schema now, screens
-- later). Above the tenant, so it has no establishment_id (ADR-0005).
create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  owner_profile_id uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint organizations_name_length check (char_length(name) between 2 and 80)
);

create index organizations_owner_profile_id_idx on public.organizations (owner_profile_id);

-- The tenant. Documents and internal contacts live in establishments_private.
-- Visitors and clients never read this table: they read through the public
-- read functions below, which drop the street address of home services (Q2).
create table public.establishments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id),
  slug text not null,
  name text not null,
  kind public.establishment_kind not null,
  status public.establishment_status not null default 'draft',
  listed boolean not null default true,
  timezone text not null default 'America/Sao_Paulo',
  postal_code text,
  street text,
  street_number text,
  address_complement text,
  district text,
  city text,
  state text,
  latitude double precision,
  longitude double precision,
  -- The public point, used by distance queries: exact, or rounded to two
  -- decimals (about 1 km) for home services, so no distance reveals a home.
  location extensions.geography(point, 4326) generated always as (
    case
      when latitude is null or longitude is null then null
      when kind = 'home_service' then
        extensions.st_setsrid(
          extensions.st_makepoint(
            round(longitude::numeric, 2)::double precision,
            round(latitude::numeric, 2)::double precision
          ),
          4326
        )::extensions.geography
      else extensions.st_setsrid(extensions.st_makepoint(longitude, latitude), 4326)::extensions.geography
    end
  ) stored,
  whatsapp_e164 text,
  accent_color text,
  tagline text,
  logo_path text,
  cover_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint establishments_slug_key unique (slug),
  -- Second barrier behind the validation trigger.
  constraint establishments_slug_format
    check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and char_length(slug) between 3 and 60),
  constraint establishments_name_length check (char_length(name) between 2 and 80),
  constraint establishments_tagline_length check (char_length(tagline) <= 80),
  constraint establishments_accent_color_format check (accent_color ~ '^#[0-9A-F]{6}$'),
  constraint establishments_postal_code_format check (postal_code ~ '^[0-9]{8}$'),
  constraint establishments_state_format check (state ~ '^[A-Z]{2}$'),
  constraint establishments_whatsapp_format check (whatsapp_e164 ~ '^\+55[1-9]{2}[0-9]{8,9}$'),
  constraint establishments_coordinates_pair check ((latitude is null) = (longitude is null)),
  constraint establishments_latitude_range check (latitude between -90 and 90),
  constraint establishments_longitude_range check (longitude between -180 and 180)
);

create index establishments_status_listed_idx on public.establishments (status, listed);

-- Document and contacts with Horélia: the owner reads them; Horélia staff read
-- them through a function that logs the read (Q1, ADR-0025).
create table public.establishments_private (
  establishment_id uuid primary key references public.establishments (id),
  document_type text,
  document_number text,
  contact_email text,
  contact_phone_e164 text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint establishments_private_document_type check (document_type in ('cpf', 'cnpj')),
  constraint establishments_private_document_pair
    check ((document_type is null) = (document_number is null))
);

create index establishments_private_document_number_idx
  on public.establishments_private (document_number);

-- Person × establishment × role. One role per person per establishment.
create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  profile_id uuid not null references public.profiles (id),
  role public.membership_role not null,
  status public.membership_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint memberships_establishment_profile_key unique (establishment_id, profile_id)
);

create index memberships_profile_status_idx on public.memberships (profile_id, status);

-- Read-only access of Horélia support to one establishment, with a reason and
-- at most one hour (FR-021).
create table public.support_access_grants (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  support_profile_id uuid not null references public.profiles (id),
  reason text not null,
  starts_at timestamptz not null default now(),
  expires_at timestamptz not null,
  ended_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint support_access_grants_reason_length check (char_length(btrim(reason)) >= 10),
  constraint support_access_grants_duration
    check (expires_at > starts_at and expires_at <= starts_at + interval '60 minutes'),
  constraint support_access_grants_ended_after_start check (ended_at >= starts_at)
);

create index support_access_grants_lookup_idx
  on public.support_access_grants (support_profile_id, establishment_id, expires_at);

-- ---------------------------------------------------------------------------
-- Policy helpers (research R3). The role is always checked in one
-- establishment and read from the table on every query, so a deactivated
-- membership loses access on the next one (FR-018).
-- ---------------------------------------------------------------------------

create function private.establishment_ids_for(p_roles public.membership_role[])
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select m.establishment_id
  from public.memberships m
  where m.profile_id = (select auth.uid())
    and m.status = 'active'
    and m.role = any (p_roles);
$$;

create function private.has_role(p_establishment_id uuid, p_roles public.membership_role[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.establishment_id = p_establishment_id
      and m.profile_id = (select auth.uid())
      and m.status = 'active'
      and m.role = any (p_roles)
  );
$$;

create function private.has_support_access(p_establishment_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.is_platform_support()
    and exists (
      select 1
      from public.support_access_grants g
      where g.establishment_id = p_establishment_id
        and g.support_profile_id = (select auth.uid())
        and g.ended_at is null
        and g.starts_at <= now()
        and g.expires_at > now()
    );
$$;

grant execute on function private.establishment_ids_for(public.membership_role[]) to authenticated;
grant execute on function private.has_role(uuid, public.membership_role[]) to authenticated;
grant execute on function private.has_support_access(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Triggers. They run as their owner (security definer) so they can call the
-- validators, which no API role can execute.
-- ---------------------------------------------------------------------------

-- Status cycle (plan.md) and read-only when closed. The functions check who
-- may change the status; this trigger refuses any transition outside the
-- list, whoever asks (research R6).
create function private.establishments_guard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.status <> 'draft' then
      raise exception 'invalid_status_transition';
    end if;
    return new;
  end if;

  if old.status = 'closed' then
    raise exception 'establishment_closed';
  end if;

  if new.status is distinct from old.status
    and new.status <> 'closed'
    and old.status::text || '>' || new.status::text not in (
      'draft>pending_review',
      'pending_review>approved',
      'pending_review>draft',
      'approved>suspended',
      'suspended>approved'
    ) then
    raise exception 'invalid_status_transition';
  end if;
  return new;
end;
$$;

create function private.establishments_validate()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.name := btrim(new.name);
  if new.name is null or char_length(new.name) not between 2 and 80 then
    raise exception 'invalid_name';
  end if;

  new.slug := lower(btrim(new.slug));
  if not private.is_valid_slug(new.slug) then
    raise exception 'slug_invalid';
  end if;
  if private.is_reserved_slug(new.slug) then
    raise exception 'slug_reserved';
  end if;

  if new.timezone is null or not private.is_valid_timezone(new.timezone) then
    raise exception 'invalid_timezone';
  end if;

  new.accent_color := nullif(upper(btrim(new.accent_color)), '');
  if new.accent_color is not null and not private.is_valid_accent_color(new.accent_color) then
    raise exception 'invalid_accent_color';
  end if;

  new.whatsapp_e164 := nullif(btrim(new.whatsapp_e164), '');
  if new.whatsapp_e164 is not null and not private.is_valid_br_phone(new.whatsapp_e164) then
    raise exception 'invalid_phone';
  end if;

  new.tagline := nullif(btrim(new.tagline), '');
  if char_length(new.tagline) > 80 then
    raise exception 'invalid_tagline';
  end if;

  new.postal_code := nullif(regexp_replace(coalesce(new.postal_code, ''), '[\s.-]', '', 'g'), '');
  new.street := nullif(btrim(new.street), '');
  new.street_number := nullif(btrim(new.street_number), '');
  new.address_complement := nullif(btrim(new.address_complement), '');
  new.district := nullif(btrim(new.district), '');
  new.city := nullif(btrim(new.city), '');
  new.state := nullif(upper(btrim(new.state)), '');
  if (new.postal_code is not null and not private.is_valid_postal_code(new.postal_code))
    or (new.state is not null and not private.is_valid_state(new.state))
    or char_length(new.street) > 120
    or char_length(new.street_number) > 20
    or char_length(new.address_complement) > 80
    or char_length(new.district) > 80
    or char_length(new.city) > 80
    or (new.latitude is null) <> (new.longitude is null)
    or new.latitude not between -90 and 90
    or new.longitude not between -180 and 180 then
    raise exception 'invalid_address';
  end if;

  new.logo_path := nullif(btrim(new.logo_path), '');
  new.cover_path := nullif(btrim(new.cover_path), '');
  return new;
end;
$$;

create trigger establishments_guard
  before insert or update on public.establishments
  for each row execute function private.establishments_guard();

create trigger establishments_set_updated_at
  before update on public.establishments
  for each row execute function private.set_updated_at();

create trigger establishments_validate
  before insert or update on public.establishments
  for each row execute function private.establishments_validate();

-- A closed establishment is read-only in every table that belongs to it.
create function private.guard_establishment_open()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (
    select 1 from public.establishments e
    where e.id = new.establishment_id and e.status = 'closed'
  ) then
    raise exception 'establishment_closed';
  end if;
  return new;
end;
$$;

create function private.establishments_private_validate()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.document_type := nullif(lower(btrim(new.document_type)), '');
  new.document_number := private.normalize_document(new.document_number);
  if (new.document_type is null) <> (new.document_number is null)
    or (new.document_type is not null and new.document_type not in ('cpf', 'cnpj'))
    or (new.document_type = 'cpf' and not private.is_valid_cpf(new.document_number))
    or (new.document_type = 'cnpj' and not private.is_valid_cnpj(new.document_number)) then
    raise exception 'invalid_document';
  end if;

  new.contact_email := nullif(lower(btrim(new.contact_email)), '');
  if new.contact_email is not null and not private.is_valid_email(new.contact_email) then
    raise exception 'invalid_email';
  end if;

  new.contact_phone_e164 := nullif(btrim(new.contact_phone_e164), '');
  if new.contact_phone_e164 is not null and not private.is_valid_br_phone(new.contact_phone_e164) then
    raise exception 'invalid_phone';
  end if;
  return new;
end;
$$;

create trigger establishments_private_guard_open
  before insert or update on public.establishments_private
  for each row execute function private.guard_establishment_open();

create trigger establishments_private_set_updated_at
  before update on public.establishments_private
  for each row execute function private.set_updated_at();

create trigger establishments_private_validate
  before insert or update on public.establishments_private
  for each row execute function private.establishments_private_validate();

-- Always one active owner (FR-017). Locks the establishment row before
-- counting, so two changes at the same time cannot both pass.
create function private.memberships_keep_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.establishment_id is distinct from old.establishment_id
    or new.profile_id is distinct from old.profile_id then
    raise exception 'invalid_membership_state';
  end if;

  if old.role = 'owner' and old.status = 'active'
    and (new.role <> 'owner' or new.status <> 'active') then
    perform 1 from public.establishments e where e.id = old.establishment_id for update;
    if not exists (
      select 1
      from public.memberships m
      where m.establishment_id = old.establishment_id
        and m.id <> old.id
        and m.role = 'owner'
        and m.status = 'active'
    ) then
      raise exception 'last_owner';
    end if;
  end if;
  return new;
end;
$$;

create trigger memberships_guard_open
  before insert or update on public.memberships
  for each row execute function private.guard_establishment_open();

create trigger memberships_keep_owner
  before update on public.memberships
  for each row execute function private.memberships_keep_owner();

create trigger memberships_set_updated_at
  before update on public.memberships
  for each row execute function private.set_updated_at();

create trigger organizations_set_updated_at
  before update on public.organizations
  for each row execute function private.set_updated_at();

create trigger support_access_grants_set_updated_at
  before update on public.support_access_grants
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- RLS, policies and grants (contracts/policies.md). No insert or delete for
-- anyone: creating and removing only happen through the functions.
-- ---------------------------------------------------------------------------

alter table public.organizations enable row level security;

create policy organizations_select_owner on public.organizations
  for select to authenticated
  using (owner_profile_id = (select auth.uid()));

create policy organizations_select_admin on public.organizations
  for select to authenticated
  using ((select private.is_platform_admin()));

grant select on public.organizations to authenticated;

alter table public.establishments enable row level security;

create policy establishments_select_team on public.establishments
  for select to authenticated
  using (id in (select private.establishment_ids_for('{owner,manager,professional}')));

create policy establishments_select_admin on public.establishments
  for select to authenticated
  using ((select private.is_platform_admin()));

create policy establishments_select_support on public.establishments
  for select to authenticated
  using (private.has_support_access(id));

create policy establishments_update_owner on public.establishments
  for update to authenticated
  using (id in (select private.establishment_ids_for('{owner}')))
  with check (id in (select private.establishment_ids_for('{owner}')));

grant select on public.establishments to authenticated;
grant update (
  slug, name, kind, listed, timezone, postal_code, street, street_number,
  address_complement, district, city, state, latitude, longitude,
  whatsapp_e164, accent_color, tagline, logo_path, cover_path
) on public.establishments to authenticated;

alter table public.establishments_private enable row level security;

create policy establishments_private_select_owner on public.establishments_private
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));

create policy establishments_private_update_owner on public.establishments_private
  for update to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')))
  with check (establishment_id in (select private.establishment_ids_for('{owner}')));

grant select on public.establishments_private to authenticated;
grant update (document_type, document_number, contact_email, contact_phone_e164)
  on public.establishments_private to authenticated;

alter table public.memberships enable row level security;

create policy memberships_select_own on public.memberships
  for select to authenticated
  using (profile_id = (select auth.uid()));

create policy memberships_select_owner on public.memberships
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));

create policy memberships_select_admin on public.memberships
  for select to authenticated
  using ((select private.is_platform_admin()));

create policy memberships_select_support on public.memberships
  for select to authenticated
  using (private.has_support_access(establishment_id));

grant select on public.memberships to authenticated;

alter table public.support_access_grants enable row level security;

create policy support_access_grants_select_owner on public.support_access_grants
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));

create policy support_access_grants_select_own on public.support_access_grants
  for select to authenticated
  using (support_profile_id = (select auth.uid()));

create policy support_access_grants_select_admin on public.support_access_grants
  for select to authenticated
  using ((select private.is_platform_admin()));

grant select on public.support_access_grants to authenticated;

-- ---------------------------------------------------------------------------
-- Public read (FR-010, FR-011, Q2). The only way visitors and clients read an
-- establishment. Both functions return the same public columns; for home
-- services the street address is null and the point is rounded to two
-- decimals. The rounding is fixed, so asking again never gets closer.
-- ---------------------------------------------------------------------------

create function public.list_public_establishments()
returns table (
  id uuid,
  slug text,
  name text,
  kind public.establishment_kind,
  timezone text,
  postal_code text,
  street text,
  street_number text,
  address_complement text,
  district text,
  city text,
  state text,
  latitude double precision,
  longitude double precision,
  whatsapp_e164 text,
  accent_color text,
  tagline text,
  logo_path text,
  cover_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    e.id, e.slug, e.name, e.kind, e.timezone,
    case when e.kind = 'home_service' then null else e.postal_code end,
    case when e.kind = 'home_service' then null else e.street end,
    case when e.kind = 'home_service' then null else e.street_number end,
    case when e.kind = 'home_service' then null else e.address_complement end,
    e.district, e.city, e.state,
    case when e.kind = 'home_service' then round(e.latitude::numeric, 2)::double precision else e.latitude end,
    case when e.kind = 'home_service' then round(e.longitude::numeric, 2)::double precision else e.longitude end,
    e.whatsapp_e164, e.accent_color, e.tagline, e.logo_path, e.cover_path
  from public.establishments e
  where e.status = 'approved' and e.listed
  order by e.name, e.id;
$$;

create function public.get_public_establishment(p_slug text)
returns table (
  id uuid,
  slug text,
  name text,
  kind public.establishment_kind,
  timezone text,
  postal_code text,
  street text,
  street_number text,
  address_complement text,
  district text,
  city text,
  state text,
  latitude double precision,
  longitude double precision,
  whatsapp_e164 text,
  accent_color text,
  tagline text,
  logo_path text,
  cover_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    e.id, e.slug, e.name, e.kind, e.timezone,
    case when e.kind = 'home_service' then null else e.postal_code end,
    case when e.kind = 'home_service' then null else e.street end,
    case when e.kind = 'home_service' then null else e.street_number end,
    case when e.kind = 'home_service' then null else e.address_complement end,
    e.district, e.city, e.state,
    case when e.kind = 'home_service' then round(e.latitude::numeric, 2)::double precision else e.latitude end,
    case when e.kind = 'home_service' then round(e.longitude::numeric, 2)::double precision else e.longitude end,
    e.whatsapp_e164, e.accent_color, e.tagline, e.logo_path, e.cover_path
  from public.establishments e
  where e.slug = lower(btrim(p_slug)) and e.status = 'approved';
$$;

grant execute on function public.list_public_establishments() to anon, authenticated;
grant execute on function public.get_public_establishment(text) to anon, authenticated;
