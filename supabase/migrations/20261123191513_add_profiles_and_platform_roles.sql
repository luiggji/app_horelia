-- Spec 001 (tenancy), migration 3: the global account (`profiles`) and the
-- Horélia staff roles (`platform_roles`). FR-001, FR-019; research R9.

-- ---------------------------------------------------------------------------
-- profiles: one per account, the same in every establishment.
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  phone_e164 text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_full_name_length
    check (full_name is null or char_length(full_name) between 2 and 120),
  constraint profiles_phone_format
    check (phone_e164 is null or phone_e164 ~ '^\+55[1-9]{2}9[0-9]{8}$')
);

comment on table public.profiles is
  'Global account of a person (spec 001). Created by a trigger on auth.users.';

-- Validation with a code the app can translate (ADR-0019). The check
-- constraints above are the second barrier.
create function private.profiles_validate()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.full_name := nullif(btrim(new.full_name), '');
  new.phone_e164 := nullif(btrim(new.phone_e164), '');
  if new.full_name is not null and char_length(new.full_name) not between 2 and 120 then
    raise exception 'invalid_name';
  end if;
  if new.phone_e164 is not null and not private.is_valid_br_phone(new.phone_e164, true) then
    raise exception 'invalid_phone';
  end if;
  return new;
end;
$$;

create trigger profiles_validate
  before insert or update on public.profiles
  for each row execute function private.profiles_validate();

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

-- The profile is born with the account (research R9). It copies the name
-- Google or Apple sent when it fits the rule, and never fails: if it did,
-- nobody could create an account.
create function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := nullif(
    btrim(coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', '')),
    ''
  );
begin
  if v_name is not null and char_length(v_name) not between 2 and 120 then
    v_name := null;
  end if;
  insert into public.profiles (id, full_name)
  values (new.id, v_name)
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

alter table public.profiles enable row level security;

create policy profiles_select_own on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

grant select on public.profiles to authenticated;
grant update (full_name, phone_e164) on public.profiles to authenticated;

-- ---------------------------------------------------------------------------
-- platform_roles: admin and support, never mixed with memberships (FR-019).
-- Written only by the platform functions (migration 9) and by the one-off
-- command for the first admin.
-- ---------------------------------------------------------------------------
create table public.platform_roles (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  role public.platform_role not null,
  granted_by uuid references public.profiles (id),
  revoked_at timestamptz,
  revoked_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint platform_roles_revoked_by_needs_revoked_at
    check (revoked_by is null or revoked_at is not null)
);

comment on table public.platform_roles is
  'Horélia admin and support roles (spec 001). Kept apart from memberships.';

-- One active role of each kind per person; the same person can hold both.
create unique index platform_roles_active_key
  on public.platform_roles (profile_id, role)
  where revoked_at is null;

create trigger platform_roles_set_updated_at
  before update on public.platform_roles
  for each row execute function private.set_updated_at();

-- Policy helpers (research R3): read the table on every query, so a revoked
-- role stops working on the next one.
create function private.is_platform_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.platform_roles r
    where r.profile_id = (select auth.uid())
      and r.role = 'admin'
      and r.revoked_at is null
  );
$$;

create function private.is_platform_support()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.platform_roles r
    where r.profile_id = (select auth.uid())
      and r.role = 'support'
      and r.revoked_at is null
  );
$$;

grant execute on function private.is_platform_admin() to authenticated;
grant execute on function private.is_platform_support() to authenticated;

alter table public.platform_roles enable row level security;

create policy platform_roles_select_own on public.platform_roles
  for select to authenticated
  using (profile_id = (select auth.uid()));

create policy platform_roles_select_admin on public.platform_roles
  for select to authenticated
  using ((select private.is_platform_admin()));

grant select on public.platform_roles to authenticated;
