-- Spec 004 (catalog and team), migration C3: the public profile of the
-- establishment (description, Instagram, amenities, payment methods, "goes
-- to the client", initials), the order of its categories and the reference
-- cities of the search. FR-011, FR-030, FR-031, FR-045; Q2a, Q7, Q9b, Q10a.

-- ---------------------------------------------------------------------------
-- New columns of establishments. The owner edits them directly, like the
-- common data of spec 001; none of them enters the history (FR-056).
-- ---------------------------------------------------------------------------

alter table public.establishments
  add column description text,
  add column instagram_handle text,
  add column amenities public.amenity[] not null default '{}',
  add column payment_methods public.payment_method[] not null default '{}',
  add column goes_to_client boolean not null default false,
  add column initials text,
  -- Second barrier behind the validation trigger.
  add constraint establishments_description_length check (char_length(description) <= 300),
  add constraint establishments_instagram_format check (
    instagram_handle ~ '^[a-z0-9._]{1,30}$'
    and instagram_handle !~ '^\.' and instagram_handle !~ '\.$' and instagram_handle !~ '\.\.'
  ),
  add constraint establishments_initials_format check (initials ~ '^[A-Z]{1,3}$');

-- The initials suggested by the name (Q9b): the first letter of the first
-- and of the last word, without accents, upper case.
create function private.suggest_initials(p_name text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case
    when cardinality(w) = 0 then null
    when cardinality(w) = 1 then w[1]
    else w[1] || w[cardinality(w)]
  end
  from (
    select array(
      select upper(left(x, 1))
      from regexp_split_to_table(
        extensions.unaccent('extensions.unaccent'::regdictionary, btrim(coalesce(p_name, ''))),
        '\s+'
      ) with ordinality as t (x, n)
      where x ~ '^[A-Za-z]'
      order by n
    ) as w
  ) s;
$$;

create function private.establishments_validate_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.description := nullif(btrim(new.description), '');
  if char_length(new.description) > 300 then
    raise exception 'invalid_description';
  end if;
  -- No harmonization nor injectable term in the name, the description or
  -- the phrase (FR-001; security re-check, finding D; the name: owner's
  -- decision of 26/11/2026), checked when they change. The trigger covers
  -- create_establishment, the owner's own update and the import.
  if (tg_op = 'INSERT' or new.name is distinct from old.name)
    and private.is_vetoed_text(new.name) then
    raise exception 'vetoed_term' using detail = 'name';
  end if;
  if (tg_op = 'INSERT' or new.description is distinct from old.description)
    and private.is_vetoed_text(new.description) then
    raise exception 'vetoed_term' using detail = 'description';
  end if;
  if (tg_op = 'INSERT' or new.tagline is distinct from old.tagline)
    and private.is_vetoed_text(new.tagline) then
    raise exception 'vetoed_term' using detail = 'tagline';
  end if;

  new.instagram_handle := nullif(lower(btrim(ltrim(btrim(new.instagram_handle), '@'))), '');
  if new.instagram_handle is not null and (
    new.instagram_handle !~ '^[a-z0-9._]{1,30}$'
    or new.instagram_handle ~ '^\.' or new.instagram_handle ~ '\.$' or new.instagram_handle ~ '\.\.'
  ) then
    raise exception 'invalid_instagram';
  end if;

  new.initials := nullif(
    upper(extensions.unaccent('extensions.unaccent'::regdictionary, btrim(coalesce(new.initials, '')))),
    ''
  );
  if new.initials is null then
    new.initials := private.suggest_initials(new.name);
  elsif new.initials !~ '^[A-Z]{1,3}$' then
    raise exception 'invalid_initials';
  end if;

  -- Lists without repeats, in the order of the type.
  new.amenities := coalesce(
    (select array_agg(distinct a order by a) from unnest(new.amenities) as a where a is not null),
    '{}'
  );
  new.payment_methods := coalesce(
    (select array_agg(distinct m order by m) from unnest(new.payment_methods) as m where m is not null),
    '{}'
  );
  new.goes_to_client := coalesce(new.goes_to_client, false);
  return new;
end;
$$;

create trigger establishments_validate_profile
  before insert or update on public.establishments
  for each row execute function private.establishments_validate_profile();

grant update (description, instagram_handle, amenities, payment_methods, goes_to_client, initials)
  on public.establishments to authenticated;

-- ---------------------------------------------------------------------------
-- establishment_niches: only the order of the categories (Q2a). The niches
-- of a salon come from its visible services; a niche without a row goes to
-- the end, in the Horélia order.
-- ---------------------------------------------------------------------------

create table public.establishment_niches (
  establishment_id uuid not null references public.establishments (id),
  niche_id uuid not null references public.niches (id),
  position int not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (establishment_id, niche_id)
);

create index establishment_niches_niche_id_idx on public.establishment_niches (niche_id);

create trigger establishment_niches_guard_open
  before insert or update on public.establishment_niches
  for each row execute function private.guard_establishment_open();

create trigger establishment_niches_set_updated_at
  before update on public.establishment_niches
  for each row execute function private.set_updated_at();

alter table public.establishment_niches enable row level security;

create policy establishment_niches_select_team on public.establishment_niches
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));

create policy establishment_niches_select_admin on public.establishment_niches
  for select to authenticated
  using ((select private.is_platform_admin()));

create policy establishment_niches_select_support on public.establishment_niches
  for select to authenticated
  using (private.has_support_access(establishment_id));

grant select on public.establishment_niches to authenticated;

-- The owner checks in that establishment, which is not closed. Used by every
-- owner function of this spec.
create function private.require_owner(p_establishment_id uuid)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
end;
$$;

-- The order of the categories of the salon (FR-011). The list replaces the
-- previous one; a repeated or unknown niche is refused.
create function private.apply_niche_order(p_establishment_id uuid, p_niche_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_niche_ids is null
    or cardinality(p_niche_ids) <> (select count(distinct x) from unnest(p_niche_ids) as x)
    or exists (
      select 1 from unnest(p_niche_ids) as x
      where x is null or not exists (select 1 from public.niches n where n.id = x)
    ) then
    raise exception 'invalid_order';
  end if;
  delete from public.establishment_niches where establishment_id = p_establishment_id;
  insert into public.establishment_niches (establishment_id, niche_id, position)
  select p_establishment_id, x.id, x.n
  from unnest(p_niche_ids) with ordinality as x (id, n);
end;
$$;

create function public.reorder_niches(p_establishment_id uuid, p_niche_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  perform private.apply_niche_order(p_establishment_id, p_niche_ids);
end;
$$;

grant execute on function public.reorder_niches(uuid, uuid[]) to authenticated;

-- ---------------------------------------------------------------------------
-- cities: the reference of the search (Q10a, FR-045). Platform data; the
-- admin adds a city with a row, without a migration.
-- ---------------------------------------------------------------------------

create table public.cities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  state text not null,
  center extensions.geography(point, 4326) not null,
  is_default boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cities_name_length check (char_length(name) between 2 and 80),
  constraint cities_state_format check (state ~ '^[A-Z]{2}$'),
  constraint cities_name_state_key unique (name, state)
);

-- At most one default city; the load sets one.
create unique index cities_one_default_key on public.cities (is_default) where is_default;

create trigger cities_set_updated_at
  before update on public.cities
  for each row execute function private.set_updated_at();

alter table public.cities enable row level security;

create policy cities_select_signed_in on public.cities
  for select to authenticated
  using (true);

grant select on public.cities to authenticated;

-- Centers to be checked by the owner (plan, "O que o dono faz", item 3).
insert into public.cities (name, state, center, is_default)
values
  ('Santo Antônio da Platina', 'PR',
    extensions.st_setsrid(extensions.st_makepoint(-50.0778, -23.2958), 4326)::extensions.geography, true),
  ('Jacarezinho', 'PR',
    extensions.st_setsrid(extensions.st_makepoint(-49.9697, -23.1608), 4326)::extensions.geography, false);
