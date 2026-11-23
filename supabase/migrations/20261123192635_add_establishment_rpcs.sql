-- Spec 001 (tenancy), migration 7: the owner's establishment functions
-- (US-001; FR-002 to FR-006). contracts/rpc.md, "Dona: estabelecimento".
-- Order in every function: signed in (42501), record exists (P0002), role in
-- that establishment (42501), business rule (P0001 with a code), change.

-- What is still missing to send an establishment for review (FR-005), with
-- the keys the app translates. An empty array means ready.
create function private.missing_requirements(p_establishment_id uuid)
returns text[]
language sql
stable
set search_path = ''
as $$
  select array_remove(
    array[
      case when char_length(coalesce(e.name, '')) < 2 then 'name' end,
      case when p.document_type is null or p.document_number is null then 'document' end,
      case
        when e.postal_code is null or e.street is null or e.street_number is null
          or e.district is null or e.city is null or e.state is null then 'address'
      end,
      case when e.latitude is null or e.longitude is null then 'location' end,
      case when e.whatsapp_e164 is null then 'whatsapp' end,
      case when p.contact_email is null then 'contact_email' end,
      case when e.timezone is null then 'timezone' end
    ],
    null
  )
  from public.establishments e
  join public.establishments_private p on p.establishment_id = e.id
  where e.id = p_establishment_id;
$$;

-- Any signed-in person creates an establishment and becomes its owner
-- (FR-003), with at most 3 in draft at a time (too_many_drafts). Reuses her
-- organization, or creates one (FR-002). The web address comes from the
-- name; taken or reserved, it gets -2, -3 and so on up to -50, then
-- slug_unavailable (FR-006).
create function public.create_establishment(p_name text, p_kind public.establishment_kind)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_name text := btrim(p_name);
  v_organization uuid;
  v_id uuid;
  v_base text;
  v_slug text;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_name is null or char_length(v_name) not between 2 and 80 then
    raise exception 'invalid_name';
  end if;

  -- One account at a time, so two calls cannot both pass the draft limit.
  perform 1 from public.profiles p where p.id = v_uid for update;
  if (
    select count(*)
    from public.memberships m
    join public.establishments e on e.id = m.establishment_id
    where m.profile_id = v_uid
      and m.role = 'owner'
      and m.status = 'active'
      and e.status = 'draft'
  ) >= 3 then
    raise exception 'too_many_drafts';
  end if;

  perform private.set_audit_context('owner');

  select o.id into v_organization
  from public.organizations o
  where o.owner_profile_id = v_uid
  order by o.created_at, o.id
  limit 1;
  if v_organization is null then
    insert into public.organizations (name, owner_profile_id)
    values (v_name, v_uid)
    returning id into v_organization;
  end if;

  -- 56 characters leave room for the longest suffix (-50) within 60.
  v_base := coalesce(nullif(btrim(left(private.slugify(v_name), 56), '-'), ''), 'estabelecimento');
  for v_suffix in 1..50 loop
    v_slug := case when v_suffix = 1 then v_base else v_base || '-' || v_suffix end;
    if private.is_valid_slug(v_slug)
      and not private.is_reserved_slug(v_slug)
      and not exists (select 1 from public.establishments e where e.slug = v_slug) then
      begin
        insert into public.establishments (organization_id, slug, name, kind)
        values (v_organization, v_slug, v_name, p_kind)
        returning id into v_id;
        exit;
      exception
        -- Someone took the same address at the same time: try the next one.
        when unique_violation then
          null;
      end;
    end if;
  end loop;
  if v_id is null then
    raise exception 'slug_unavailable';
  end if;

  insert into public.establishments_private (establishment_id) values (v_id);
  insert into public.memberships (establishment_id, profile_id, role)
  values (v_id, v_uid, 'owner');

  perform private.clear_audit_context();
  return v_id;
end;
$$;

-- The owner (or the admin) sees what is missing before sending for review.
create function public.establishment_missing_requirements(p_establishment_id uuid)
returns text[]
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not (private.has_role(p_establishment_id, '{owner}') or private.is_platform_admin()) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return private.missing_requirements(p_establishment_id);
end;
$$;

-- draft → pending_review, only with every required field (FR-004, FR-005).
create function public.submit_establishment_for_review(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
  v_missing text[];
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status
  from public.establishments e
  where e.id = p_establishment_id
  for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status <> 'draft' then
    raise exception 'invalid_status_transition';
  end if;
  v_missing := private.missing_requirements(p_establishment_id);
  if cardinality(v_missing) > 0 then
    raise exception 'establishment_incomplete' using detail = array_to_string(v_missing, ',');
  end if;

  perform private.set_audit_context('owner');
  update public.establishments set status = 'pending_review' where id = p_establishment_id;
  perform private.clear_audit_context();
end;
$$;

-- Any status but closed → closed. No way back; the data stay read-only.
create function public.close_establishment(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status
  from public.establishments e
  where e.id = p_establishment_id
  for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status = 'closed' then
    raise exception 'invalid_status_transition';
  end if;

  perform private.set_audit_context('owner');
  update public.establishments set status = 'closed' where id = p_establishment_id;
  perform private.clear_audit_context();
end;
$$;

grant execute on function public.create_establishment(text, public.establishment_kind) to authenticated;
grant execute on function public.establishment_missing_requirements(uuid) to authenticated;
grant execute on function public.submit_establishment_for_review(uuid) to authenticated;
grant execute on function public.close_establishment(uuid) to authenticated;
