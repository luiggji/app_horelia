-- Spec 004 (catalog and team), migration C11: the import of the catalog in
-- the beta (Q1, US-025; contracts/import.md). The admin's tool sends the
-- sheet translated to a document; one function applies it with the same
-- internal rules as the owner's functions (FR-057), all or nothing, and
-- returns every error with sheet and row (FR-058, SC-008). The exception to
-- spec 001 (FR-059): the admin creates the salon, the owner's membership and
-- the team's invitations in her name, sends it for review and lists it,
-- only here and always as platform_admin in the history.

create table public.catalog_imports (
  -- Accepted from the tool.
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  imported_by uuid not null references public.profiles (id),
  file_name text not null,
  document_hash text not null,
  summary jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint catalog_imports_file_name_length check (char_length(file_name) between 1 and 200),
  constraint catalog_imports_document_hash_format check (document_hash ~ '^[0-9a-f]{64}$')
);

comment on table public.catalog_imports is
  'Successful catalog imports (spec 004, US-025). Written only by admin_import_catalog.';

create index catalog_imports_establishment_idx on public.catalog_imports (establishment_id, created_at desc);

create trigger catalog_imports_guard_open
  before insert or update on public.catalog_imports
  for each row execute function private.guard_establishment_open();
create trigger catalog_imports_set_updated_at
  before update on public.catalog_imports
  for each row execute function private.set_updated_at();

create function private.audit_catalog_imports()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.write_audit(
    new.establishment_id, 'catalog_import.applied', 'catalog_imports', new.id, null,
    jsonb_build_object('file_name', new.file_name, 'document_hash', new.document_hash, 'summary', new.summary)
  );
  return null;
end;
$$;

create trigger catalog_imports_audit
  after insert on public.catalog_imports
  for each row execute function private.audit_catalog_imports();

alter table public.catalog_imports enable row level security;
create policy catalog_imports_select_owner on public.catalog_imports
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));
create policy catalog_imports_select_admin on public.catalog_imports
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy catalog_imports_select_support on public.catalog_imports
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.catalog_imports to authenticated;

-- ---------------------------------------------------------------------------
-- Helpers of the import
-- ---------------------------------------------------------------------------

-- One error of the list: where in the sheet, which field, which code.
create function private.import_error(p_item jsonb, p_code text, p_field text default null)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'sheet', p_item -> 'source' ->> 'sheet',
    'row', (p_item -> 'source' ->> 'row')::int,
    'field', nullif(p_field, ''),
    'code', p_code
  );
$$;

-- The service type of a row: by id, by code, or by the niche (code or name)
-- and the name of the type, accents and case aside.
create function private.resolve_service_type(p_item jsonb)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select t.id from public.service_types t where t.id::text = p_item ->> 'service_type_id'),
    (select t.id from public.service_types t where t.code = p_item ->> 'service_type_code'),
    (select t.id from public.service_types t
     join public.niches n on n.id = t.niche_id
     where (n.code = p_item ->> 'niche' or private.search_doc(n.name) = private.search_doc(p_item ->> 'niche'))
       and private.search_doc(t.name) = private.search_doc(p_item ->> 'service_type')
     limit 1)
  );
$$;

-- The week of the salon, as the document of apply_week_hours.
create function private.business_week_json(p_establishment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'weekday', b.weekday,
    'starts_at', to_char(b.starts_at, 'HH24:MI'),
    'ends_at', case when b.ends_at = '24:00'::time then '24:00' else to_char(b.ends_at, 'HH24:MI') end
  ) order by b.weekday, b.starts_at), '[]'::jsonb)
  from public.business_hours b
  where b.establishment_id = p_establishment_id;
$$;

-- ---------------------------------------------------------------------------
-- Functions of the admin (contracts/import.md, "Funções do banco")
-- ---------------------------------------------------------------------------

-- The id of the salon with that address, if it was born by import, and the
-- id and source hash of each photo already imported. Null for a new
-- address; establishment_not_imported for a salon the owner created.
create function public.admin_get_import_state(p_slug text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_establishment uuid;
begin
  perform private.require_platform_admin();
  select e.id into v_establishment from public.establishments e where e.slug = lower(btrim(p_slug));
  if v_establishment is null then
    return null;
  end if;
  if not exists (select 1 from public.catalog_imports i where i.establishment_id = v_establishment) then
    raise exception 'establishment_not_imported';
  end if;
  return jsonb_build_object(
    'establishment_id', v_establishment,
    'services', coalesce((
      select jsonb_object_agg(s.import_key, s.id) from public.services s
      where s.establishment_id = v_establishment and s.import_key is not null
    ), '{}'::jsonb),
    'staff', coalesce((
      select jsonb_object_agg(m.import_key, m.id) from public.staff_members m
      where m.establishment_id = v_establishment and m.import_key is not null
    ), '{}'::jsonb),
    -- The photo of each code that the import writes on: the live one, or
    -- the one the admin took down (finding C), flagged.
    'photos', coalesce((
      select jsonb_object_agg(x.import_key, jsonb_build_object(
        'id', x.id, 'source_hash', x.source_hash, 'path', x.path, 'taken_down', x.taken_down_at is not null))
      from (
        select distinct on (p.import_key) p.import_key, p.id, p.source_hash, p.path, p.taken_down_at
        from public.catalog_photos p
        where p.establishment_id = v_establishment and p.import_key is not null and p.deleted_at is null
        order by p.import_key, p.taken_down_at is not null, p.created_at desc
      ) x
    ), '{}'::jsonb)
  );
end;
$$;

create function public.admin_import_catalog(p_document jsonb, p_submit boolean default false)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_admin uuid := (select auth.uid());
  v_doc jsonb := coalesce(p_document, '{}'::jsonb);
  v_est jsonb := coalesce(v_doc -> 'establishment', '{}'::jsonb);
  v_statement text := coalesce(nullif(v_doc ->> 'statement_version', ''), '2026-11');
  v_errors jsonb := '[]'::jsonb;
  v_owner uuid;
  v_id uuid;
  v_status public.establishment_status;
  v_new boolean := false;
  v_organization uuid;
  v_item jsonb;
  v_n int;
  v_service_keys jsonb := '{}'::jsonb;
  v_staff_keys jsonb := '{}'::jsonb;
  v_uuid uuid;
  v_uuids uuid[];
  v_type uuid;
  v_existed boolean;
  v_replaced text[] := '{}'::text[];
  v_paths text[];
  v_missing text[];
  v_email text;
  v_role public.membership_role;
  v_invitation public.invitations;
  v_summary jsonb := jsonb_build_object(
    'services_created', 0, 'services_updated', 0, 'services_paused', 0,
    'staff_created', 0, 'staff_updated', 0, 'staff_deactivated', 0,
    'photos_created', 0, 'photos_updated', 0, 'photos_deleted', 0, 'invitations_created', 0
  );
  v_code text;
  v_detail text;
begin
  perform private.require_platform_admin();
  if (v_doc ->> 'format_version') is distinct from '1'
    or nullif(btrim(v_doc ->> 'file_name'), '') is null
    or coalesce(v_doc ->> 'document_hash', '') !~ '^[0-9a-f]{64}$' then
    raise exception 'import_invalid' using detail = jsonb_build_array(
      jsonb_build_object('sheet', null, 'row', null, 'field', 'format_version', 'code', 'invalid_document')
    )::text;
  end if;

  -- 1. The owner: an account with that e-mail, confirmed (scenario 6).
  begin
    v_owner := private.confirmed_account_id(v_est ->> 'owner_email');
  exception
    when sqlstate 'P0002' then
      raise exception 'owner_account_not_found';
    when others then
      raise exception 'owner_account_not_eligible';
  end;

  perform private.set_audit_context('platform_admin', 'catalog_import');

  -- 2. The salon: the one born by import with that address, or a new one.
  select e.id, e.status into v_id, v_status from public.establishments e
  where e.slug = lower(btrim(v_est ->> 'slug'));
  if v_id is not null then
    if not exists (select 1 from public.catalog_imports i where i.establishment_id = v_id) then
      raise exception 'establishment_not_imported';
    end if;
    if v_status = 'closed' then
      raise exception 'establishment_closed';
    end if;
    if not exists (
      select 1 from public.memberships m
      where m.establishment_id = v_id and m.profile_id = v_owner and m.role = 'owner' and m.status = 'active'
    ) then
      raise exception 'owner_account_not_eligible';
    end if;
  else
    v_new := true;
    v_id := coalesce(nullif(v_est ->> 'id', '')::uuid, gen_random_uuid());
    select o.id into v_organization from public.organizations o
    where o.owner_profile_id = v_owner order by o.created_at, o.id limit 1;
    begin
      if v_organization is null then
        insert into public.organizations (name, owner_profile_id)
        values (btrim(v_est ->> 'name'), v_owner)
        returning id into v_organization;
      end if;
      -- Out of the search until the owner confirms (scenario 5).
      insert into public.establishments (id, organization_id, slug, name, kind, listed)
      values (
        v_id, v_organization, lower(btrim(v_est ->> 'slug')), btrim(v_est ->> 'name'),
        (v_est ->> 'kind')::public.establishment_kind, false
      );
      insert into public.establishments_private (establishment_id) values (v_id);
      insert into public.memberships (establishment_id, profile_id, role) values (v_id, v_owner, 'owner');
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      raise exception 'import_invalid' using detail = jsonb_build_array(
        private.import_error(v_est, v_code, coalesce(nullif(v_detail, ''), 'establishment'))
      )::text;
    end;
  end if;

  -- 3. The salon's data, its plan and the order of its categories.
  begin
    update public.establishments
    set name = coalesce(nullif(btrim(v_est ->> 'name'), ''), name),
      kind = coalesce((v_est ->> 'kind')::public.establishment_kind, kind),
      timezone = coalesce(nullif(v_est ->> 'timezone', ''), 'America/Sao_Paulo'),
      postal_code = v_est ->> 'postal_code',
      street = v_est ->> 'street',
      street_number = v_est ->> 'street_number',
      address_complement = v_est ->> 'address_complement',
      district = v_est ->> 'district',
      city = v_est ->> 'city',
      state = v_est ->> 'state',
      latitude = (v_est ->> 'latitude')::double precision,
      longitude = (v_est ->> 'longitude')::double precision,
      whatsapp_e164 = v_est ->> 'whatsapp_e164',
      accent_color = v_est ->> 'accent_color',
      tagline = v_est ->> 'tagline',
      initials = v_est ->> 'initials',
      description = v_est ->> 'description',
      instagram_handle = v_est ->> 'instagram_handle',
      amenities = coalesce((select array_agg(x::public.amenity) from jsonb_array_elements_text(v_est -> 'amenities') as x), '{}'),
      payment_methods = coalesce((select array_agg(x::public.payment_method) from jsonb_array_elements_text(v_est -> 'payment_methods') as x), '{}'),
      goes_to_client = coalesce((v_est ->> 'goes_to_client')::boolean, false)
    where id = v_id;
  exception when others then
    get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
    v_errors := v_errors || private.import_error(v_est, v_code, v_detail);
  end;
  begin
    update public.establishments_private
    set document_type = v_est ->> 'document_type',
      document_number = v_est ->> 'document_number',
      contact_email = v_est ->> 'contact_email',
      contact_phone_e164 = v_est ->> 'contact_phone_e164'
    where establishment_id = v_id;
  exception when others then
    get stacked diagnostics v_code = message_text;
    v_errors := v_errors || private.import_error(v_est, v_code, 'document');
  end;
  if nullif(v_est ->> 'plan_code', '') is not null then
    if not exists (select 1 from public.plans p where p.code = v_est ->> 'plan_code' and p.active) then
      v_errors := v_errors || private.import_error(v_est, 'plan_not_found', 'plan_code');
    else
      insert into public.subscriptions (establishment_id, plan_id, assigned_by)
      select v_id, p.id, v_admin from public.plans p where p.code = v_est ->> 'plan_code'
      on conflict (establishment_id) do update
        set plan_id = excluded.plan_id, assigned_by = excluded.assigned_by
        where public.subscriptions.plan_id is distinct from excluded.plan_id;
    end if;
  end if;
  begin
    select array_agg(n.id order by x.i) into v_uuids
    from jsonb_array_elements_text(coalesce(v_est -> 'niche_order', '[]'::jsonb)) with ordinality as x (v, i)
    left join public.niches n on n.code = x.v or private.search_doc(n.name) = private.search_doc(x.v);
    perform private.apply_niche_order(v_id, coalesce(v_uuids, '{}'::uuid[]));
  exception when others then
    get stacked diagnostics v_code = message_text;
    v_errors := v_errors || private.import_error(v_est, v_code, 'niche_order');
  end;

  -- 4. Hours of the salon, closures and holidays.
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'business_hours', '[]'::jsonb)) as e loop
    begin
      perform private.apply_week_hours(v_id, null, jsonb_build_array(v_item - 'source'));
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code);
    end;
  end loop;
  begin
    perform private.apply_week_hours(
      v_id, null,
      coalesce((select jsonb_agg(e - 'source') from jsonb_array_elements(v_doc -> 'business_hours') as e), '[]'::jsonb)
    );
  exception when others then
    get stacked diagnostics v_code = message_text;
    if v_code = 'hours_overlap' then
      v_errors := v_errors || jsonb_build_object('sheet', 'Horários', 'row', null, 'field', null, 'code', v_code);
    end if;
  end;
  -- Only what an import wrote is replaced; the owner's own stay.
  update public.establishment_closures set deleted_at = now()
  where establishment_id = v_id and deleted_at is null and import_key is not null;
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'closures', '[]'::jsonb)) as e loop
    begin
      perform private.apply_closure(v_id, (v_item ->> 'starts_on')::date, (v_item ->> 'ends_on')::date, v_item ->> 'note', 'import');
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code);
    end;
  end loop;
  delete from public.establishment_holiday_openings where establishment_id = v_id and import_key is not null;
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'holiday_openings', '[]'::jsonb)) as e loop
    select h.id into v_uuid from public.holidays h where h.holiday_date = (v_item ->> 'holiday_date')::date;
    if v_uuid is null then
      v_errors := v_errors || private.import_error(v_item, 'holiday_not_found', 'holiday_date');
    else
      insert into public.establishment_holiday_openings (establishment_id, holiday_id, import_key)
      values (v_id, v_uuid, 'import') on conflict do nothing;
    end if;
  end loop;

  -- 5. Services. What left the sheet is paused, not deleted (scenario 3).
  update public.services s set status = 'paused'
  where s.establishment_id = v_id and s.status = 'active' and s.import_key is not null
    and not exists (
      select 1 from jsonb_array_elements(coalesce(v_doc -> 'services', '[]'::jsonb)) as e
      where e ->> 'key' = s.import_key
    );
  get diagnostics v_n = row_count;
  v_summary := jsonb_set(v_summary, '{services_paused}', to_jsonb(v_n));
  for v_item in select e from jsonb_array_elements(coalesce(v_doc -> 'services', '[]'::jsonb)) as e loop
    v_type := private.resolve_service_type(v_item);
    if v_type is null then
      v_errors := v_errors || private.import_error(v_item, 'service_type_not_found', 'service_type');
      continue;
    end if;
    v_existed := exists (select 1 from public.services s where s.establishment_id = v_id and s.import_key = v_item ->> 'key');
    begin
      v_uuid := private.apply_service(
        v_id,
        (v_item - 'source' - 'photo' - 'id' - 'service_type_code' - 'niche' - 'service_type')
          || jsonb_build_object('service_type_id', v_type)
      );
      v_service_keys := v_service_keys || jsonb_build_object(v_item ->> 'key', v_uuid);
      v_summary := jsonb_set(v_summary, case when v_existed then '{services_updated}' else '{services_created}' end::text[],
        to_jsonb((v_summary ->> case when v_existed then 'services_updated' else 'services_created' end)::int + 1));
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, v_detail);
      continue;
    end;
    -- Its photo; a photo that left the sheet is deleted (P7).
    begin
      if v_item -> 'photo' is not null and jsonb_typeof(v_item -> 'photo') = 'object' then
        select p.replaced_paths into v_paths from private.apply_photo(
          v_id,
          ((v_item -> 'photo') - 'authorization')
            || jsonb_build_object('kind', 'service', 'service_id', v_uuid, 'key', 'service:' || (v_item ->> 'key'))
            || case when coalesce((v_item -> 'photo' ->> 'authorization')::boolean, false)
              then jsonb_build_object('authorization', jsonb_build_object('statement_version', v_statement)) else '{}'::jsonb end,
          v_owner, 'import') as p;
        v_replaced := v_replaced || v_paths;
      else
        select array_agg(x) into v_paths from (
          select unnest(private.delete_photo_row(p.id)) as x from public.catalog_photos p
          where p.service_id = v_uuid and p.kind = 'service' and p.deleted_at is null and p.import_key is not null
        ) d;
        v_replaced := v_replaced || coalesce(v_paths, '{}'::text[]);
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, coalesce(nullif(v_detail, ''), 'photo'));
    end;
  end loop;

  -- 6. Team. The ones that left are deactivated first, then the inactive
  -- rows, then the active ones, so the places of the plan are counted right.
  update public.staff_members m set active = false
  where m.establishment_id = v_id and m.active and m.import_key is not null
    and not exists (
      select 1 from jsonb_array_elements(coalesce(v_doc -> 'staff', '[]'::jsonb)) as e
      where e ->> 'key' = m.import_key
    );
  get diagnostics v_n = row_count;
  v_summary := jsonb_set(v_summary, '{staff_deactivated}', to_jsonb(v_n));
  for v_item, v_n in
    select e, i from jsonb_array_elements(coalesce(v_doc -> 'staff', '[]'::jsonb)) with ordinality as x (e, i)
    order by coalesce((e ->> 'active')::boolean, true), i
  loop
    v_existed := exists (select 1 from public.staff_members m where m.establishment_id = v_id and m.import_key = v_item ->> 'key');
    begin
      -- The tool sends the id of a new record (the path of her photos has
      -- it); a record imported before keeps its own.
      v_uuid := private.apply_staff_member(v_id, jsonb_build_object(
        'id', coalesce(
          (select m.id::text from public.staff_members m where m.establishment_id = v_id and m.import_key = v_item ->> 'key'),
          v_item ->> 'id'),
        'key', v_item ->> 'key', 'display_name', v_item ->> 'display_name', 'role_short', v_item ->> 'role_short',
        'role_long', v_item ->> 'role_long', 'bio', v_item ->> 'bio',
        'active', coalesce((v_item ->> 'active')::boolean, true), 'position', v_n
      ));
      v_staff_keys := v_staff_keys || jsonb_build_object(v_item ->> 'key', v_uuid);
      v_summary := jsonb_set(v_summary, case when v_existed then '{staff_updated}' else '{staff_created}' end::text[],
        to_jsonb((v_summary ->> case when v_existed then 'staff_updated' else 'staff_created' end)::int + 1));
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, case when v_code = 'staff_limit_reached' then 'plan' else v_detail end);
      continue;
    end;
    begin
      select array_agg((v_service_keys ->> k)::uuid) into v_uuids
      from jsonb_array_elements_text(coalesce(v_item -> 'service_keys', '[]'::jsonb)) as k;
      if exists (
        select 1 from jsonb_array_elements_text(coalesce(v_item -> 'service_keys', '[]'::jsonb)) as k
        where not v_service_keys ? k
      ) then
        raise exception 'staff_service_mismatch';
      end if;
      perform private.apply_staff_services(v_uuid, coalesce(v_uuids, '{}'::uuid[]));
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code, 'service_keys');
    end;
    begin
      -- No rows: the schedule equals the hours of the salon (FR-024).
      perform private.apply_week_hours(v_id, v_uuid, case
        when jsonb_array_length(coalesce(v_item -> 'work_schedule', '[]'::jsonb)) > 0
          then (select jsonb_agg(e - 'source') from jsonb_array_elements(v_item -> 'work_schedule') as e)
        else private.business_week_json(v_id)
      end);
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code, 'work_schedule');
    end;
    begin
      if v_item -> 'photo' is not null and jsonb_typeof(v_item -> 'photo') = 'object' then
        select p.replaced_paths into v_paths from private.apply_photo(
          v_id,
          (v_item -> 'photo') || jsonb_build_object('kind', 'staff', 'staff_member_id', v_uuid, 'key', 'staff:' || (v_item ->> 'key'))
            || case when coalesce((v_item ->> 'authorization')::boolean, false)
              then jsonb_build_object('authorization', jsonb_build_object('statement_version', v_statement)) else '{}'::jsonb end,
          v_owner, 'import') as p;
        v_replaced := v_replaced || v_paths;
      else
        select array_agg(x) into v_paths from (
          select unnest(private.delete_photo_row(p.id)) as x from public.catalog_photos p
          where p.staff_member_id = v_uuid and p.kind = 'staff' and p.deleted_at is null and p.import_key is not null
        ) d;
        v_replaced := v_replaced || coalesce(v_paths, '{}'::text[]);
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      v_errors := v_errors || private.import_error(v_item, v_code, coalesce(nullif(v_detail, ''), 'photo'));
    end;
    -- Access to the agenda of spec 005 (P8): the owner's own record is
    -- linked to her; an e-mail gets the invitation of spec 001, in her name.
    begin
      if coalesce((v_item ->> 'is_owner')::boolean, false) then
        if not exists (select 1 from public.staff_members m where m.id = v_uuid and m.profile_id = v_owner) then
          if exists (select 1 from public.staff_members m where m.id = v_uuid and m.profile_id is not null) then
            raise exception 'staff_member_already_linked';
          end if;
          if exists (select 1 from public.staff_members m where m.establishment_id = v_id and m.profile_id = v_owner) then
            raise exception 'account_already_linked';
          end if;
          update public.staff_members set profile_id = v_owner where id = v_uuid;
        end if;
      elsif nullif(btrim(v_item ->> 'email'), '') is not null then
        v_email := lower(btrim(v_item ->> 'email'));
        v_role := coalesce(nullif(v_item ->> 'role', ''), 'professional')::public.membership_role;
        if v_role = 'owner' then
          raise exception 'invalid_role';
        end if;
        if not private.is_valid_email(v_email) then
          raise exception 'invalid_email';
        end if;
        if not exists (select 1 from public.staff_members m where m.id = v_uuid and m.profile_id is not null) then
          select * into v_invitation from public.invitations i
          where i.staff_member_id = v_uuid and i.status = 'pending' and i.expires_at > now()
          order by i.created_at desc limit 1;
          if v_invitation.id is null or v_invitation.email is distinct from v_email or v_invitation.role <> v_role then
            if exists (
              select 1 from public.memberships m join auth.users u on u.id = m.profile_id
              where m.establishment_id = v_id and lower(u.email) = v_email
            ) then
              raise exception 'already_member';
            end if;
            update public.invitations set status = 'cancelled'
            where staff_member_id = v_uuid and status = 'pending';
            insert into public.invitations (establishment_id, role, email, invited_by, staff_member_id)
            values (v_id, v_role, v_email, v_owner, v_uuid);
            v_summary := jsonb_set(v_summary, '{invitations_created}', to_jsonb((v_summary ->> 'invitations_created')::int + 1));
          end if;
          v_invitation := null;
        end if;
      end if;
    exception when others then
      get stacked diagnostics v_code = message_text;
      v_errors := v_errors || private.import_error(v_item, v_code, 'email');
    end;
  end loop;
  -- Records that left the sheet follow the hours of the salon, so a smaller
  -- week does not leave them outside.
  for v_uuid in
    select m.id from public.staff_members m
    where m.establishment_id = v_id and m.import_key is not null
      and not (m.id::text in (select x from jsonb_each_text(v_staff_keys) as j (k, x)))
  loop
    perform private.apply_week_hours(v_id, v_uuid, private.business_week_json(v_id));
  end loop;

  -- 7. Gallery and portfolio. A photo that left the sheet is deleted (P7).
  select array_agg(x) into v_paths from (
    select unnest(private.delete_photo_row(p.id)) as x from public.catalog_photos p
    where p.establishment_id = v_id and p.deleted_at is null
      and (
        (p.kind in ('gallery', 'portfolio') and p.import_key is not null
          and not exists (
            select 1 from jsonb_array_elements(coalesce(v_doc -> 'photos', '[]'::jsonb)) as e where e ->> 'key' = p.import_key
          ))
        or (p.kind = 'logo' and p.import_key = 'logo' and jsonb_typeof(v_est -> 'logo') is distinct from 'object')
        or (p.kind = 'cover' and p.import_key = 'cover' and jsonb_typeof(v_est -> 'cover') is distinct from 'object')
      )
  ) d;
  v_replaced := v_replaced || coalesce(v_paths, '{}'::text[]);
  v_summary := jsonb_set(v_summary, '{photos_deleted}', to_jsonb(coalesce(cardinality(v_paths), 0) / 2));
  for v_item in
    select e from jsonb_array_elements(
      coalesce(v_doc -> 'photos', '[]'::jsonb)
      || case when jsonb_typeof(v_est -> 'logo') = 'object'
        then jsonb_build_array((v_est -> 'logo') || jsonb_build_object('kind', 'logo', 'key', 'logo', 'source', v_est -> 'source')) else '[]'::jsonb end
      || case when jsonb_typeof(v_est -> 'cover') = 'object'
        then jsonb_build_array((v_est -> 'cover') || jsonb_build_object('kind', 'cover', 'key', 'cover', 'source', v_est -> 'source')) else '[]'::jsonb end
    ) as e
  loop
    v_existed := exists (
      select 1 from public.catalog_photos p
      where p.establishment_id = v_id and p.import_key = v_item ->> 'key' and p.deleted_at is null
    );
    begin
      if nullif(v_item ->> 'staff_key', '') is not null and not v_staff_keys ? (v_item ->> 'staff_key') then
        raise exception 'not_found' using detail = 'staff_key';
      end if;
      if nullif(v_item ->> 'service_key', '') is not null and not v_service_keys ? (v_item ->> 'service_key') then
        raise exception 'portfolio_service_required' using detail = 'service_key';
      end if;
      select p.replaced_paths into v_paths from private.apply_photo(
        v_id,
        (v_item - 'source' - 'staff_key' - 'service_key' - 'authorization')
          || jsonb_strip_nulls(jsonb_build_object(
            'staff_member_id', v_staff_keys ->> (v_item ->> 'staff_key'),
            'service_id', v_service_keys ->> (v_item ->> 'service_key')
          ))
          || case when coalesce((v_item ->> 'authorization')::boolean, false)
            then jsonb_build_object('authorization', jsonb_build_object('statement_version', v_statement)) else '{}'::jsonb end,
        v_owner, 'import') as p;
      v_replaced := v_replaced || v_paths;
      v_summary := jsonb_set(v_summary, case when v_existed then '{photos_updated}' else '{photos_created}' end::text[],
        to_jsonb((v_summary ->> case when v_existed then 'photos_updated' else 'photos_created' end)::int + 1));
    exception when others then
      get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
      -- The logo and the cover are on the row of the salon: the field says which.
      v_errors := v_errors || private.import_error(v_item, v_code, coalesce(nullif(v_detail, ''),
        case when v_item ->> 'kind' in ('logo', 'cover') then v_item ->> 'kind' end));
    end;
  end loop;

  -- 8. Rules of the whole: the schedules inside the hours of the salon.
  begin
    perform private.check_schedules_now();
  exception when others then
    get stacked diagnostics v_code = message_text, v_detail = pg_exception_detail;
    v_errors := v_errors || jsonb_build_object('sheet', 'Horários', 'row', null, 'field', v_detail, 'code', v_code);
  end;

  -- 9. Sending for review, with what is missing (FR-060).
  if coalesce(p_submit, false) and jsonb_array_length(v_errors) = 0 then
    select e.status into v_status from public.establishments e where e.id = v_id;
    if v_status = 'draft' then
      v_missing := private.missing_requirements(v_id);
      if cardinality(v_missing) > 0 then
        v_errors := v_errors || jsonb_build_object(
          'sheet', 'Salão', 'row', null, 'field', array_to_string(v_missing, ','), 'code', 'establishment_incomplete'
        );
      else
        update public.establishments set status = 'pending_review' where id = v_id;
      end if;
    end if;
  end if;

  -- 10. Any error undoes everything, the new salon included (SC-008).
  if jsonb_array_length(v_errors) > 0 then
    raise exception 'import_invalid' using detail = v_errors::text;
  end if;

  insert into public.catalog_imports (id, establishment_id, imported_by, file_name, document_hash, summary)
  values (
    coalesce(nullif(v_doc ->> 'import_id', '')::uuid, gen_random_uuid()), v_id, v_admin,
    btrim(v_doc ->> 'file_name'), v_doc ->> 'document_hash', v_summary
  );
  perform private.clear_audit_context();

  return jsonb_build_object(
    'import_id', coalesce(nullif(v_doc ->> 'import_id', '')::uuid, (
      select i.id from public.catalog_imports i where i.establishment_id = v_id order by i.created_at desc limit 1)),
    'establishment_id', v_id,
    'created', v_new,
    'summary', v_summary,
    'replaced_paths', to_jsonb(v_replaced)
  );
end;
$$;

-- "Appear in the search" for an imported salon, in the owner's name, once
-- she confirmed the profile (scenario 5), with the reason in the history.
create function public.admin_set_listed(p_establishment_id uuid, p_listed boolean, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  if not exists (select 1 from public.catalog_imports i where i.establishment_id = p_establishment_id) then
    raise exception 'establishment_not_imported';
  end if;
  perform private.set_audit_context('platform_admin', p_reason);
  update public.establishments set listed = coalesce(p_listed, listed) where id = p_establishment_id;
  perform private.clear_audit_context();
end;
$$;

grant execute on function public.admin_get_import_state(text) to authenticated;
grant execute on function public.admin_import_catalog(jsonb, boolean) to authenticated;
grant execute on function public.admin_set_listed(uuid, boolean, text) to authenticated;
