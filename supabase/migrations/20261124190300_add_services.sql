-- Spec 004 (catalog and team), migration C4: services with variants
-- (options) and add-ons, written only through functions, whole document at
-- a time (research R1). FR-004 to FR-012, US-021; research R2, R17.

-- ---------------------------------------------------------------------------
-- Tables. Children point at the parent by (establishment_id, id), so an item
-- of salon B can never become part of a service of salon A (R2).
-- ---------------------------------------------------------------------------

create table public.services (
  -- Accepted from the client on creation: saving again does not duplicate.
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  niche_id uuid not null,
  service_type_id uuid not null,
  name text not null,
  description text,
  preparation_note text,
  price_mode public.price_mode not null,
  -- Null with variants (the variant's applies) and in on_evaluation.
  price_cents bigint,
  duration_minutes int,
  options_title text,
  buffer_after_minutes int not null default 0,
  maintenance_cycle_days int,
  status public.service_status not null default 'active',
  position int not null,
  taken_down_at timestamptz,
  taken_down_reason text,
  import_key text,
  deleted_at timestamptz,
  -- A harmonization or injectable term in any text (FR-001, security
  -- review, finding 6), kept with the row so the public reads check a flag
  -- instead of a regular expression per row (T089).
  -- The folded name the search compares, kept with the row (T089).
  search_name text generated always as (private.search_doc(name)) stored,
  search_tsv tsvector generated always as (
    to_tsvector('pg_catalog.portuguese'::regconfig, coalesce(private.search_doc(name), ''))
  ) stored,
  is_vetoed boolean generated always as (
    private.is_vetoed_query(private.search_doc(name))
    or private.is_vetoed_query(private.search_doc(description))
    or private.is_vetoed_query(private.search_doc(preparation_note))
    or private.is_vetoed_query(private.search_doc(options_title))
  ) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint services_establishment_id_key unique (establishment_id, id),
  -- The type is always of the niche of the service.
  constraint services_service_type_fkey foreign key (service_type_id, niche_id)
    references public.service_types (id, niche_id),
  -- Second barrier behind private.apply_service.
  constraint services_name_length check (char_length(name) between 2 and 60),
  constraint services_description_length check (char_length(description) <= 300),
  constraint services_preparation_note_length check (char_length(preparation_note) <= 200),
  constraint services_options_title_length check (char_length(options_title) <= 60),
  constraint services_price_positive check (price_cents > 0),
  constraint services_no_price_on_evaluation check (price_mode <> 'on_evaluation' or price_cents is null),
  constraint services_duration_range check (duration_minutes between 5 and 720),
  constraint services_buffer_range check (buffer_after_minutes between 0 and 120),
  constraint services_maintenance_range check (maintenance_cycle_days between 1 and 365),
  constraint services_deleted_pair check ((status = 'deleted') = (deleted_at is not null)),
  constraint services_taken_down_pair check ((taken_down_at is null) = (taken_down_reason is null)),
  constraint services_taken_down_reason_length check (char_length(btrim(taken_down_reason)) >= 10)
);

comment on table public.services is
  'Services of an establishment (spec 004, US-021). Written only by the functions.';

create index services_niche_position_idx
  on public.services (establishment_id, niche_id, position) where deleted_at is null;
create unique index services_name_key
  on public.services (establishment_id, niche_id, private.search_fold(name)) where deleted_at is null;
create index services_name_trgm_idx
  on public.services using gin (private.search_fold(name) extensions.gin_trgm_ops) where deleted_at is null;
create unique index services_import_key on public.services (establishment_id, import_key);
create index services_service_type_id_idx on public.services (service_type_id);

create table public.service_variants (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  service_id uuid not null,
  name text not null,
  duration_minutes int not null,
  price_cents bigint not null,
  position int not null,
  import_key text,
  -- A variant that leaves the service is soft deleted: spec 005 points at it.
  deleted_at timestamptz,
  is_vetoed boolean generated always as (private.is_vetoed_query(private.search_doc(name))) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint service_variants_service_fkey foreign key (establishment_id, service_id)
    references public.services (establishment_id, id),
  constraint service_variants_name_length check (char_length(name) between 1 and 40),
  constraint service_variants_duration_range check (duration_minutes between 5 and 720),
  constraint service_variants_price_positive check (price_cents > 0)
);

create index service_variants_service_position_idx
  on public.service_variants (service_id, position) where deleted_at is null;
create unique index service_variants_name_key
  on public.service_variants (service_id, private.search_fold(name)) where deleted_at is null;
create unique index service_variants_import_key on public.service_variants (service_id, import_key);
create index service_variants_establishment_service_idx on public.service_variants (establishment_id, service_id);

create table public.service_addons (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  service_id uuid not null,
  name text not null,
  -- What the add-on adds to the choice.
  duration_minutes int not null,
  price_cents bigint not null,
  position int not null,
  import_key text,
  deleted_at timestamptz,
  is_vetoed boolean generated always as (private.is_vetoed_query(private.search_doc(name))) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint service_addons_service_fkey foreign key (establishment_id, service_id)
    references public.services (establishment_id, id),
  constraint service_addons_name_length check (char_length(name) between 1 and 40),
  constraint service_addons_duration_range check (duration_minutes between 0 and 240),
  constraint service_addons_price_range check (price_cents >= 0)
);

create index service_addons_service_position_idx
  on public.service_addons (service_id, position) where deleted_at is null;
create unique index service_addons_name_key
  on public.service_addons (service_id, private.search_fold(name)) where deleted_at is null;
create unique index service_addons_import_key on public.service_addons (service_id, import_key);
create index service_addons_establishment_service_idx on public.service_addons (establishment_id, service_id);

create trigger services_guard_open
  before insert or update on public.services
  for each row execute function private.guard_establishment_open();
create trigger services_set_updated_at
  before update on public.services
  for each row execute function private.set_updated_at();
create trigger service_variants_guard_open
  before insert or update on public.service_variants
  for each row execute function private.guard_establishment_open();
create trigger service_variants_set_updated_at
  before update on public.service_variants
  for each row execute function private.set_updated_at();
create trigger service_addons_guard_open
  before insert or update on public.service_addons
  for each row execute function private.guard_establishment_open();
create trigger service_addons_set_updated_at
  before update on public.service_addons
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- RLS: the team, the admin and support with access read everything of the
-- salon, paused, deleted and taken down included. Nobody writes directly.
-- ---------------------------------------------------------------------------

alter table public.services enable row level security;
create policy services_select_team on public.services
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy services_select_admin on public.services
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy services_select_support on public.services
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.services to authenticated;

alter table public.service_variants enable row level security;
create policy service_variants_select_team on public.service_variants
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy service_variants_select_admin on public.service_variants
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy service_variants_select_support on public.service_variants
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.service_variants to authenticated;

alter table public.service_addons enable row level security;
create policy service_addons_select_team on public.service_addons
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy service_addons_select_admin on public.service_addons
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy service_addons_select_support on public.service_addons
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.service_addons to authenticated;

-- ---------------------------------------------------------------------------
-- The rules of a service, in one place (FR-057): the owner's function and
-- the import call this. The document: id or key, service_type_id, name,
-- description, preparation_note, price_mode, price_cents, duration_minutes,
-- options_title, buffer_after_minutes, maintenance_cycle_days, variants[]
-- and addons[] (id or key, name, duration_minutes, price_cents), status
-- (import only: active or paused). The order of the lists is the order kept.
-- ---------------------------------------------------------------------------

create function private.apply_service(p_establishment_id uuid, p_service jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_key text := nullif(btrim(p_service ->> 'key'), '');
  v_id uuid := nullif(p_service ->> 'id', '')::uuid;
  v_existing public.services;
  v_type public.service_types;
  v_name text := btrim(p_service ->> 'name');
  v_description text;
  v_preparation text;
  v_options_title text;
  v_mode text := p_service ->> 'price_mode';
  v_price bigint := (p_service ->> 'price_cents')::bigint;
  v_duration int := (p_service ->> 'duration_minutes')::int;
  v_buffer int := coalesce((p_service ->> 'buffer_after_minutes')::int, 0);
  v_cycle int := (p_service ->> 'maintenance_cycle_days')::int;
  v_status public.service_status := coalesce(nullif(p_service ->> 'status', ''), 'active')::public.service_status;
  v_variants jsonb := coalesce(p_service -> 'variants', '[]'::jsonb);
  v_addons jsonb := coalesce(p_service -> 'addons', '[]'::jsonb);
  v_item jsonb;
  v_n int;
  v_item_id uuid;
  v_kept uuid[] := '{}'::uuid[];
begin
  if jsonb_typeof(v_variants) <> 'array' or jsonb_typeof(v_addons) <> 'array' then
    raise exception 'variant_incomplete';
  end if;

  -- The same service: by id, or by its import key in the salon.
  if v_id is null and v_key is not null then
    select s.id into v_id from public.services s
    where s.establishment_id = p_establishment_id and s.import_key = v_key;
  end if;
  v_id := coalesce(v_id, gen_random_uuid());
  select * into v_existing from public.services s where s.id = v_id;
  if v_existing.id is not null and v_existing.establishment_id <> p_establishment_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_existing.status = 'deleted' then
    raise exception 'service_deleted';
  end if;
  if v_status not in ('active', 'paused') then
    raise exception 'invalid_status_transition';
  end if;

  select * into v_type from public.service_types t where t.id = nullif(p_service ->> 'service_type_id', '')::uuid;
  if v_type.id is null then
    raise exception 'not_found' using errcode = 'P0002', detail = 'service_type_id';
  end if;
  -- A deactivated type keeps the services that already use it (FR-003).
  if not v_type.active and v_type.id is distinct from v_existing.service_type_id then
    raise exception 'service_type_inactive';
  end if;

  if v_name is null or char_length(v_name) not between 2 and 60 then
    raise exception 'invalid_service_name';
  end if;
  if exists (
    select 1 from public.services s
    where s.establishment_id = p_establishment_id
      and s.niche_id = v_type.niche_id
      and s.deleted_at is null
      and s.id <> v_id
      and private.search_fold(s.name) = private.search_fold(v_name)
  ) then
    raise exception 'service_name_taken';
  end if;
  v_description := private.clean_text(p_service ->> 'description', 300, 'description');
  v_preparation := private.clean_text(p_service ->> 'preparation_note', 200, 'preparation_note');
  v_options_title := private.clean_text(p_service ->> 'options_title', 60, 'options_title');

  if v_mode is null or v_mode not in ('fixed', 'from', 'on_evaluation') then
    raise exception 'invalid_price';
  end if;
  if jsonb_array_length(v_variants) > 20 then
    raise exception 'too_many_items' using detail = 'variants';
  end if;
  if jsonb_array_length(v_addons) > 20 then
    raise exception 'too_many_items' using detail = 'addons';
  end if;

  if v_mode = 'on_evaluation' then
    if jsonb_array_length(v_variants) > 0 then
      raise exception 'variants_not_allowed';
    end if;
    if jsonb_array_length(v_addons) > 0 then
      raise exception 'addons_not_allowed';
    end if;
    if v_price is not null then
      raise exception 'price_not_allowed';
    end if;
    if v_duration is null or v_duration not between 5 and 720 then
      raise exception 'invalid_duration';
    end if;
    v_options_title := null;
  elsif jsonb_array_length(v_variants) > 0 then
    if jsonb_array_length(v_variants) < 2 then
      raise exception 'variants_too_few';
    end if;
    for v_item, v_n in select e, n from jsonb_array_elements(v_variants) with ordinality as x (e, n) loop
      if nullif(btrim(v_item ->> 'name'), '') is null
        or v_item ->> 'duration_minutes' is null
        or v_item ->> 'price_cents' is null then
        raise exception 'variant_incomplete' using detail = 'variants.' || v_n;
      end if;
      if char_length(btrim(v_item ->> 'name')) > 40 then
        raise exception 'text_too_long' using detail = 'variants.' || v_n || '.name';
      end if;
      if (v_item ->> 'duration_minutes')::int not between 5 and 720 then
        raise exception 'invalid_duration' using detail = 'variants.' || v_n;
      end if;
      if (v_item ->> 'price_cents')::bigint <= 0 then
        raise exception 'invalid_price' using detail = 'variants.' || v_n;
      end if;
    end loop;
    if (select count(distinct private.search_fold(e ->> 'name')) from jsonb_array_elements(v_variants) as e)
      <> jsonb_array_length(v_variants) then
      raise exception 'variant_incomplete' using detail = 'variants.name';
    end if;
    if v_options_title is null then
      raise exception 'variant_incomplete' using detail = 'options_title';
    end if;
    -- With variants, the variant's price and duration apply.
    v_price := null;
    v_duration := null;
  else
    if v_price is null then
      raise exception 'price_required';
    end if;
    if v_price <= 0 then
      raise exception 'invalid_price';
    end if;
    if v_duration is null or v_duration not between 5 and 720 then
      raise exception 'invalid_duration';
    end if;
    v_options_title := null;
  end if;

  for v_item, v_n in select e, n from jsonb_array_elements(v_addons) with ordinality as x (e, n) loop
    if nullif(btrim(v_item ->> 'name'), '') is null
      or v_item ->> 'duration_minutes' is null
      or v_item ->> 'price_cents' is null then
      raise exception 'variant_incomplete' using detail = 'addons.' || v_n;
    end if;
    if char_length(btrim(v_item ->> 'name')) > 40 then
      raise exception 'text_too_long' using detail = 'addons.' || v_n || '.name';
    end if;
    if (v_item ->> 'duration_minutes')::int not between 0 and 240 then
      raise exception 'invalid_duration' using detail = 'addons.' || v_n;
    end if;
    if (v_item ->> 'price_cents')::bigint < 0 then
      raise exception 'invalid_price' using detail = 'addons.' || v_n;
    end if;
  end loop;
  if (select count(distinct private.search_fold(e ->> 'name')) from jsonb_array_elements(v_addons) as e)
    <> jsonb_array_length(v_addons) then
    raise exception 'variant_incomplete' using detail = 'addons.name';
  end if;

  -- No harmonization nor injectables under any name (FR-001, finding 6).
  if exists (
    select 1
    from unnest(array[v_name, v_description, v_preparation, v_options_title]) as t (v)
    where private.is_vetoed_query(private.search_doc(t.v))
  ) or exists (
    select 1 from jsonb_array_elements(v_variants || v_addons) as e
    where private.is_vetoed_query(private.search_doc(e ->> 'name'))
  ) then
    raise exception 'vetoed_term';
  end if;

  if v_buffer not between 0 and 120 then
    raise exception 'invalid_buffer';
  end if;
  if v_cycle is not null and v_cycle not between 1 and 365 then
    raise exception 'invalid_maintenance_cycle';
  end if;

  if v_existing.id is null then
    insert into public.services (
      id, establishment_id, niche_id, service_type_id, name, description, preparation_note,
      price_mode, price_cents, duration_minutes, options_title, buffer_after_minutes,
      maintenance_cycle_days, status, position, import_key
    )
    values (
      v_id, p_establishment_id, v_type.niche_id, v_type.id, v_name, v_description, v_preparation,
      v_mode::public.price_mode, v_price, v_duration, v_options_title, v_buffer,
      v_cycle, v_status,
      -- A new service goes to the end of its niche.
      (select coalesce(max(s.position), 0) + 1 from public.services s
       where s.establishment_id = p_establishment_id and s.niche_id = v_type.niche_id and s.deleted_at is null),
      v_key
    );
  else
    update public.services
    set niche_id = v_type.niche_id,
      service_type_id = v_type.id,
      name = v_name,
      description = v_description,
      preparation_note = v_preparation,
      price_mode = v_mode::public.price_mode,
      price_cents = v_price,
      duration_minutes = v_duration,
      options_title = v_options_title,
      buffer_after_minutes = v_buffer,
      maintenance_cycle_days = v_cycle,
      status = case when p_service ? 'status' then v_status else status end,
      import_key = coalesce(v_key, import_key),
      position = case
        when niche_id = v_type.niche_id then position
        else (select coalesce(max(s.position), 0) + 1 from public.services s
              where s.establishment_id = p_establishment_id and s.niche_id = v_type.niche_id and s.deleted_at is null)
      end
    where id = v_id;
  end if;

  -- Variants: the ones that came stay (in this order), the rest leave.
  for v_item, v_n in select e, n from jsonb_array_elements(v_variants) with ordinality as x (e, n) loop
    v_item_id := nullif(v_item ->> 'id', '')::uuid;
    if v_item_id is null and nullif(v_item ->> 'key', '') is not null then
      select sv.id into v_item_id from public.service_variants sv
      where sv.service_id = v_id and sv.import_key = v_item ->> 'key';
    end if;
    v_item_id := coalesce(v_item_id, gen_random_uuid());
    if exists (select 1 from public.service_variants sv where sv.id = v_item_id and sv.service_id <> v_id) then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    v_kept := v_kept || v_item_id;
  end loop;
  update public.service_variants set deleted_at = now()
  where service_id = v_id and deleted_at is null and not (id = any (v_kept));
  for v_item, v_n in select e, n from jsonb_array_elements(v_variants) with ordinality as x (e, n) loop
    insert into public.service_variants (
      id, establishment_id, service_id, name, duration_minutes, price_cents, position, import_key
    )
    values (
      v_kept[v_n], p_establishment_id, v_id, btrim(v_item ->> 'name'),
      (v_item ->> 'duration_minutes')::int, (v_item ->> 'price_cents')::bigint, v_n,
      nullif(v_item ->> 'key', '')
    )
    on conflict (id) do update
      set name = excluded.name, duration_minutes = excluded.duration_minutes,
        price_cents = excluded.price_cents, position = excluded.position,
        import_key = coalesce(excluded.import_key, public.service_variants.import_key),
        deleted_at = null;
  end loop;

  v_kept := '{}'::uuid[];
  for v_item, v_n in select e, n from jsonb_array_elements(v_addons) with ordinality as x (e, n) loop
    v_item_id := nullif(v_item ->> 'id', '')::uuid;
    if v_item_id is null and nullif(v_item ->> 'key', '') is not null then
      select sa.id into v_item_id from public.service_addons sa
      where sa.service_id = v_id and sa.import_key = v_item ->> 'key';
    end if;
    v_item_id := coalesce(v_item_id, gen_random_uuid());
    if exists (select 1 from public.service_addons sa where sa.id = v_item_id and sa.service_id <> v_id) then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    v_kept := v_kept || v_item_id;
  end loop;
  update public.service_addons set deleted_at = now()
  where service_id = v_id and deleted_at is null and not (id = any (v_kept));
  for v_item, v_n in select e, n from jsonb_array_elements(v_addons) with ordinality as x (e, n) loop
    insert into public.service_addons (
      id, establishment_id, service_id, name, duration_minutes, price_cents, position, import_key
    )
    values (
      v_kept[v_n], p_establishment_id, v_id, btrim(v_item ->> 'name'),
      (v_item ->> 'duration_minutes')::int, (v_item ->> 'price_cents')::bigint, v_n,
      nullif(v_item ->> 'key', '')
    )
    on conflict (id) do update
      set name = excluded.name, duration_minutes = excluded.duration_minutes,
        price_cents = excluded.price_cents, position = excluded.position,
        import_key = coalesce(excluded.import_key, public.service_addons.import_key),
        deleted_at = null;
  end loop;

  return v_id;
end;
$$;

-- Whether a stored service carries a vetoed term in its texts or in the
-- names of its live variants and add-ons; the public reads hide it.
create function private.service_is_vetoed(p_service_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.services s where s.id = p_service_id and s.is_vetoed)
    or exists (
      select 1 from public.service_variants v
      where v.service_id = p_service_id and v.deleted_at is null and v.is_vetoed
    )
    or exists (
      select 1 from public.service_addons a
      where a.service_id = p_service_id and a.deleted_at is null and a.is_vetoed
    );
$$;

-- The service a function acts on, locked, after the checks every owner
-- function makes: signed in, exists, owner of its salon, salon not closed.
create function private.owned_service(p_service_id uuid)
returns public.services
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_service public.services;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_service from public.services s where s.id = p_service_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_owner(v_service.establishment_id);
  return v_service;
end;
$$;

-- ---------------------------------------------------------------------------
-- Owner functions (contracts/rpc.md, "Serviços")
-- ---------------------------------------------------------------------------

create function public.save_service(p_establishment_id uuid, p_service jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  -- The status changes only through set_service_status.
  return private.apply_service(p_establishment_id, p_service - 'status' - 'key');
end;
$$;

-- Pause, reactivate (same place in the order) or delete (no way back).
create function public.set_service_status(p_service_id uuid, p_status public.service_status)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_service public.services := private.owned_service(p_service_id);
begin
  if v_service.status = 'deleted' then
    raise exception 'service_deleted';
  end if;
  if p_status is null then
    raise exception 'invalid_status_transition';
  end if;
  if p_status = v_service.status then
    return;
  end if;
  -- A service the admin took down stays until she restores it: deleting it
  -- would take it out of the moderation (security review, finding 5).
  if p_status = 'deleted' and v_service.taken_down_at is not null then
    raise exception 'taken_down';
  end if;
  update public.services
  set status = p_status,
    deleted_at = case when p_status = 'deleted' then now() end
  where id = p_service_id;
end;
$$;

-- The order of the services of one niche: exactly its live services.
create function public.reorder_services(p_establishment_id uuid, p_niche_id uuid, p_service_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  if p_service_ids is null
    or cardinality(p_service_ids) <> (select count(distinct x) from unnest(p_service_ids) as x)
    or (select array_agg(x order by x) from unnest(p_service_ids) as x) is distinct from (
      select array_agg(s.id order by s.id) from public.services s
      where s.establishment_id = p_establishment_id and s.niche_id = p_niche_id and s.deleted_at is null
    ) then
    raise exception 'invalid_order';
  end if;
  update public.services s
  set position = x.n
  from unnest(p_service_ids) with ordinality as x (id, n)
  where s.id = x.id;
end;
$$;

grant execute on function public.save_service(uuid, jsonb) to authenticated;
grant execute on function public.set_service_status(uuid, public.service_status) to authenticated;
grant execute on function public.reorder_services(uuid, uuid, uuid[]) to authenticated;
