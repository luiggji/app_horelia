-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), note R-N3 of the recheck of the security review: by the choice P1-A
-- of the owner, Horélia puts the point on the map during the review
-- (admin_set_establishment_location), but save_establishment_registration
-- still took latitude and longitude from the owner. The two keys leave the
-- list of the function: sent, they are refused as any key out of this
-- screen, invalid_request with the key in the detail. The rest of the
-- function stays as it was (recreated from 20261205120200); its grant
-- stays. Negócios does not send them (it only reads them).
-- FR-055, FR-058 of 010; choice P1-A; note R-N3.

create or replace function public.save_establishment_registration(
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
  -- Only the fields of this screen: the identity is spec 009's, and the
  -- point on the map is Horélia's (P1-A, admin_set_establishment_location).
  select k into v_unknown from jsonb_object_keys(v_public) as k
  where k not in ('name', 'kind', 'slug', 'timezone', 'postal_code', 'street', 'street_number',
    'address_complement', 'district', 'city', 'state', 'whatsapp_e164')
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

revoke execute on function public.save_establishment_registration(uuid, jsonb, jsonb, uuid) from public, anon, service_role;
grant execute on function public.save_establishment_registration(uuid, jsonb, jsonb, uuid) to authenticated;
