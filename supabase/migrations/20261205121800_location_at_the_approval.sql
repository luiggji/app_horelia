-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), choice P1-A (checklists/escolhas-do-plano.md, P1): while Negócios
-- has no map (the keys of Google Maps wait for the owner), Horélia puts the
-- point on the map during the review (admin_set_establishment_location).
-- So the point no longer stops the sending: it leaves the required items of
-- get_onboarding_state (now 10, with has_location as information) and the
-- missing requirements of the sending; the approval asks for it, refused
-- with location_required.
-- FR-006, FR-012.

-- What sending for review needs (recreated from spec 004): the point on the
-- map is no longer one of them.
create or replace function private.missing_requirements(p_establishment_id uuid)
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
      case when e.whatsapp_e164 is null then 'whatsapp' end,
      case when p.contact_email is null then 'contact_email' end,
      case when e.timezone is null then 'timezone' end,
      -- Spec 004.
      case when not exists (
        select 1 from public.services s
        where s.establishment_id = e.id and s.status = 'active' and s.deleted_at is null and s.taken_down_at is null
          and exists (
            select 1 from public.staff_services ss
            join public.staff_members m on m.id = ss.staff_member_id
            where ss.service_id = s.id and m.active
          )
      ) then 'service' end,
      case when not exists (select 1 from public.business_hours b where b.establishment_id = e.id)
        then 'business_hours' end,
      case when not exists (
        select 1 from public.catalog_photos c
        where c.establishment_id = e.id and c.kind = 'cover' and c.deleted_at is null and c.taken_down_at is null
      ) then 'cover' end,
      case when e.accent_color is null then 'accent_color' end
    ],
    null
  )
  from public.establishments e
  join public.establishments_private p on p.establishment_id = e.id
  where e.id = p_establishment_id;
$$;

-- The first steps (recreated from M5): the point is information, not a
-- required item.
create or replace function public.get_onboarding_state(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_salon public.establishments;
  v_missing text[];
  v_required jsonb;
begin
  perform private.salon_door(p_establishment_id);
  select * into v_salon from public.establishments e where e.id = p_establishment_id;
  if not private.has_role(p_establishment_id, '{owner}') then
    return jsonb_build_object('status', v_salon.status);
  end if;

  v_missing := private.missing_requirements(p_establishment_id);
  select jsonb_object_agg(g.grp, g.items) into v_required
  from (
    select x.grp, jsonb_agg(jsonb_build_object('key', x.key, 'done', not (x.key = any (v_missing))) order by x.ord) as items
    from (values
      ('registration', 'name', 1), ('registration', 'document', 2), ('registration', 'address', 3),
      ('registration', 'whatsapp', 5), ('registration', 'contact_email', 6),
      ('registration', 'timezone', 7), ('catalog', 'service', 8), ('hours', 'business_hours', 9),
      ('identity', 'cover', 10), ('identity', 'accent_color', 11)
    ) as x (grp, key, ord)
    group by x.grp
  ) g;

  return jsonb_build_object(
    'status', v_salon.status,
    'required', v_required,
    'required_total', 10,
    'required_done', 10 - cardinality(v_missing),
    -- Choice P1-A: the point on the map is Horélia's, in the review; only
    -- information, so the screen says "A Horélia confere o ponto no mapa
    -- para você".
    'has_location', v_salon.latitude is not null and v_salon.longitude is not null,
    'missing', to_jsonb(v_missing),
    'recommended', (
      select jsonb_agg(jsonb_build_object(
        'item', r.item,
        'done', private.onboarding_recommended_done(p_establishment_id, v_uid, r.item),
        'skipped', exists (
          select 1 from public.onboarding_skips s
          where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.item = r.item
        )
      ) order by r.ord)
      from (values ('invite_team', 1), ('web_notifications', 2), ('install', 3), ('agenda_rules', 4)) as r (item, ord)
    ),
    'return_reason', private.onboarding_return_reason(p_establishment_id),
    'submitted_at', private.onboarding_status_at(p_establishment_id, 'pending_review'),
    'approved_at', private.onboarding_status_at(p_establishment_id, 'approved'),
    'listed', v_salon.listed
  );
end;
$$;

-- The approval (recreated from M7): a salon without the point on the map is
-- refused, so the search can measure the distance.
create or replace function public.approve_establishment(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.admin_change_status(p_establishment_id, 'pending_review', 'approved', null, false, true);
  if exists (
    select 1 from public.establishments e
    where e.id = p_establishment_id and (e.latitude is null or e.longitude is null)
  ) then
    raise exception 'location_required';
  end if;
  perform private.enqueue_review_email(
    p_establishment_id, 'establishment_approved',
    jsonb_build_object('trial_ends_on', (
      select s.trial_ends_on from public.subscriptions s where s.establishment_id = p_establishment_id
    ))
  );
end;
$$;

revoke execute on function public.get_onboarding_state(uuid) from public, anon, service_role;
grant execute on function public.get_onboarding_state(uuid) to authenticated;
revoke execute on function public.approve_establishment(uuid) from public, anon, service_role;
grant execute on function public.approve_establishment(uuid) to authenticated;
