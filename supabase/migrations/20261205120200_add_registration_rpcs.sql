-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M3: the data of the registration of the salon behind one
-- door (data-model.md, "Dados de cadastro do salão (migration 3)"). No new
-- table: reading by role, writing by the owner in one transaction with the
-- validations of spec 001, "appear in the search" by the owner once
-- approved, and the point on the map by Horélia while the map of the panel
-- is off (choice P1-A). Spec 010 writes only its columns (name, kind,
-- document, address, point, WhatsApp, contact e-mail, time zone and address
-- on the web); the identity of spec 009 stays with spec 009.
-- FR-055 to FR-058, SC-013.

-- ---------------------------------------------------------------------------
-- The shape of the registration, by role (FR-056): the owner reads all;
-- the manager reads the name, the address and the WhatsApp.
-- ---------------------------------------------------------------------------

create function private.registration_json(p_establishment_id uuid, p_full boolean)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
      'establishment_id', e.id,
      'name', e.name,
      'postal_code', e.postal_code,
      'street', e.street,
      'street_number', e.street_number,
      'address_complement', e.address_complement,
      'district', e.district,
      'city', e.city,
      'state', e.state,
      'whatsapp_e164', e.whatsapp_e164
    )
    || case when p_full then jsonb_build_object(
      'kind', e.kind,
      'slug', e.slug,
      'timezone', e.timezone,
      'latitude', e.latitude,
      'longitude', e.longitude,
      'status', e.status,
      'listed', e.listed,
      'document_type', x.document_type,
      'document_number', x.document_number,
      'contact_email', x.contact_email,
      'missing_requirements', to_jsonb(private.missing_requirements(e.id))
    ) else '{}'::jsonb end
  from public.establishments e
  join public.establishments_private x on x.establishment_id = e.id
  where e.id = p_establishment_id;
$$;

-- The door of the salon for the reads of this migration: a salon that does
-- not exist and one the caller is not in are both "not found" (FR-017).
create function private.registration_role(p_establishment_id uuid)
returns public.membership_role
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role public.membership_role;
begin
  perform private.require_signed_in();
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id)
    or p_establishment_id not in (select private.establishment_ids_for('{owner,manager,professional}')) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select m.role into v_role
  from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = (select auth.uid()) and m.status = 'active';
  return v_role;
end;
$$;

create function public.get_establishment_registration(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role public.membership_role := private.registration_role(p_establishment_id);
begin
  if v_role = 'owner' then
    return private.registration_json(p_establishment_id, true);
  end if;
  if v_role = 'manager' then
    return private.registration_json(p_establishment_id, false);
  end if;
  raise exception 'forbidden' using errcode = '42501';
end;
$$;

-- ---------------------------------------------------------------------------
-- save_establishment_registration (FR-055, FR-057): the owner writes the two
-- tables in one transaction; the triggers of spec 001 validate (document,
-- address, time zone, address on the web) and the history keeps the
-- document and the e-mail masked. A key the panel already sent is not
-- written again: the answer is the registration as it is.
-- ---------------------------------------------------------------------------

create function public.save_establishment_registration(
  p_establishment_id uuid,
  p_public jsonb,
  p_private jsonb,
  p_request_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role public.membership_role := private.registration_role(p_establishment_id);
  v_public jsonb := coalesce(p_public, '{}'::jsonb);
  v_private jsonb := coalesce(p_private, '{}'::jsonb);
  v_before public.establishments;
  v_after public.establishments;
  v_before_private public.establishments_private;
  v_after_private public.establishments_private;
  v_unknown text;
begin
  if v_role is distinct from 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_request_id is null then
    raise exception 'invalid_request';
  end if;
  select * into v_before from public.establishments e where e.id = p_establishment_id for update;
  if v_before.status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  -- The same key twice writes once (regra 13: a double tap repeats nothing).
  if exists (
    select 1 from public.audit_log a
    where a.table_name = 'establishments' and a.record_id = p_establishment_id
      and a.action = 'establishment.registration_updated'
      and a.new_data ->> 'request_id' = p_request_id::text
  ) then
    return private.registration_json(p_establishment_id, true);
  end if;
  -- Only the fields of this screen: the identity is spec 009's.
  select k into v_unknown from jsonb_object_keys(v_public) as k
  where k not in ('name', 'kind', 'slug', 'timezone', 'postal_code', 'street', 'street_number',
    'address_complement', 'district', 'city', 'state', 'latitude', 'longitude', 'whatsapp_e164')
  limit 1;
  if v_unknown is null then
    select k into v_unknown from jsonb_object_keys(v_private) as k
    where k not in ('document_type', 'document_number', 'contact_email')
    limit 1;
  end if;
  if v_unknown is not null then
    raise exception 'invalid_request' using detail = v_unknown;
  end if;

  select * into v_before_private from public.establishments_private x where x.establishment_id = p_establishment_id;
  perform private.set_audit_context('owner');
  begin
    update public.establishments e set
      name = case when v_public ? 'name' then v_public ->> 'name' else e.name end,
      kind = case when v_public ? 'kind' then (v_public ->> 'kind')::public.establishment_kind else e.kind end,
      slug = case when v_public ? 'slug' then v_public ->> 'slug' else e.slug end,
      timezone = case when v_public ? 'timezone' then v_public ->> 'timezone' else e.timezone end,
      postal_code = case when v_public ? 'postal_code' then v_public ->> 'postal_code' else e.postal_code end,
      street = case when v_public ? 'street' then v_public ->> 'street' else e.street end,
      street_number = case when v_public ? 'street_number' then v_public ->> 'street_number' else e.street_number end,
      address_complement = case when v_public ? 'address_complement' then v_public ->> 'address_complement' else e.address_complement end,
      district = case when v_public ? 'district' then v_public ->> 'district' else e.district end,
      city = case when v_public ? 'city' then v_public ->> 'city' else e.city end,
      state = case when v_public ? 'state' then v_public ->> 'state' else e.state end,
      latitude = case when v_public ? 'latitude' then (v_public ->> 'latitude')::double precision else e.latitude end,
      longitude = case when v_public ? 'longitude' then (v_public ->> 'longitude')::double precision else e.longitude end,
      whatsapp_e164 = case when v_public ? 'whatsapp_e164' then v_public ->> 'whatsapp_e164' else e.whatsapp_e164 end
    where e.id = p_establishment_id
    returning * into v_after;
  exception
    when unique_violation then
      raise exception 'slug_unavailable';
    when invalid_text_representation or numeric_value_out_of_range then
      raise exception 'invalid_request';
  end;
  update public.establishments_private x set
    document_type = case when v_private ? 'document_type' then v_private ->> 'document_type' else x.document_type end,
    document_number = case when v_private ? 'document_number' then v_private ->> 'document_number' else x.document_number end,
    contact_email = case when v_private ? 'contact_email' then v_private ->> 'contact_email' else x.contact_email end
  where x.establishment_id = p_establishment_id
  returning * into v_after_private;

  perform private.write_audit(
    p_establishment_id, 'establishment.registration_updated', 'establishments', p_establishment_id,
    jsonb_build_object(
      'name', v_before.name, 'kind', v_before.kind, 'slug', v_before.slug, 'timezone', v_before.timezone,
      'city', v_before.city, 'state', v_before.state,
      'document_type', v_before_private.document_type,
      'document_number', case when v_before_private.document_number is null then null
        else '***' || right(v_before_private.document_number, 2) end,
      'contact_email', private.mask_email(v_before_private.contact_email)
    ),
    jsonb_build_object(
      'request_id', p_request_id,
      'name', v_after.name, 'kind', v_after.kind, 'slug', v_after.slug, 'timezone', v_after.timezone,
      'city', v_after.city, 'state', v_after.state,
      'document_type', v_after_private.document_type,
      'document_number', case when v_after_private.document_number is null then null
        else '***' || right(v_after_private.document_number, 2) end,
      'contact_email', private.mask_email(v_after_private.contact_email)
    )
  );
  perform private.clear_audit_context();
  return private.registration_json(p_establishment_id, true);
end;
$$;

-- ---------------------------------------------------------------------------
-- "Aparecer na busca" (FR-058, EST-10): the owner's, once approved.
-- ---------------------------------------------------------------------------

create function public.set_establishment_listed(p_establishment_id uuid, p_listed boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role public.membership_role := private.registration_role(p_establishment_id);
  v_salon public.establishments;
begin
  if v_role is distinct from 'owner' then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_listed is null then
    raise exception 'invalid_request';
  end if;
  select * into v_salon from public.establishments e where e.id = p_establishment_id for update;
  if v_salon.status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  if v_salon.status <> 'approved' then
    raise exception 'establishment_not_approved';
  end if;
  if v_salon.listed is distinct from p_listed then
    perform private.set_audit_context('owner');
    update public.establishments set listed = p_listed where id = p_establishment_id;
    perform private.write_audit(
      p_establishment_id, 'establishment.listed_changed', 'establishments', p_establishment_id,
      jsonb_build_object('listed', v_salon.listed), jsonb_build_object('listed', p_listed)
    );
    perform private.clear_audit_context();
  end if;
  return jsonb_build_object('establishment_id', p_establishment_id, 'listed', p_listed);
end;
$$;

-- ---------------------------------------------------------------------------
-- The point on the map by Horélia (choice P1-A): while the map of the panel
-- is off, the admin puts the point, with the reason in the history.
-- ---------------------------------------------------------------------------

create function public.admin_set_establishment_location(
  p_establishment_id uuid,
  p_lat double precision,
  p_lng double precision,
  p_reason text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
begin
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select e.status into v_status from public.establishments e where e.id = p_establishment_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  if p_lat is null or p_lng is null or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'invalid_address';
  end if;
  perform private.set_audit_context('platform_admin', btrim(p_reason));
  update public.establishments set latitude = p_lat, longitude = p_lng where id = p_establishment_id;
  perform private.clear_audit_context();
end;
$$;

revoke execute on function private.registration_json(uuid, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.registration_role(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_establishment_registration(uuid) from public, anon, service_role;
revoke execute on function public.save_establishment_registration(uuid, jsonb, jsonb, uuid) from public, anon, service_role;
revoke execute on function public.set_establishment_listed(uuid, boolean) from public, anon, service_role;
revoke execute on function public.admin_set_establishment_location(uuid, double precision, double precision, text) from public, anon, service_role;

grant execute on function public.get_establishment_registration(uuid) to authenticated;
grant execute on function public.save_establishment_registration(uuid, jsonb, jsonb, uuid) to authenticated;
grant execute on function public.set_establishment_listed(uuid, boolean) to authenticated;
grant execute on function public.admin_set_establishment_location(uuid, double precision, double precision, text) to authenticated;
