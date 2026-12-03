-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M2:
-- the team actions the owner was missing (research R6 to R8): who does a
-- service, from the service, in one go; the order of the team; "Eu também
-- atendo" in one action; and erasing the personal data of a record that
-- left (choice 6B). US-091, US-098; FR-010, FR-016, FR-017, FR-024, FR-042,
-- FR-043.

-- ---------------------------------------------------------------------------
-- staff_members.data_erased_at (data-model.md, 2.1): written only by
-- erase_staff_member_data, never back to null. No index (read with the
-- record). No API role gains a privilege to write it; the public reads of
-- spec 004 never show it. The veto and limit triggers do not change.
-- ---------------------------------------------------------------------------

alter table public.staff_members add column data_erased_at timestamptz;

comment on column public.staff_members.data_erased_at is
  'When the owner erased the personal data of this record (spec 009, US-098). Never back to null.';

-- An erased portfolio photo keeps its row (the authorization points at it
-- and the clean-up reads its path) but loses its texts, the title included.
-- Live portfolio photos still need a title.
alter table public.catalog_photos drop constraint catalog_photos_kind_links;
alter table public.catalog_photos add constraint catalog_photos_kind_links check (
  case kind
    when 'service' then service_id is not null and staff_member_id is null
    when 'staff' then staff_member_id is not null and service_id is null
    when 'portfolio' then staff_member_id is not null and (title is not null or deleted_at is not null)
    else service_id is null and staff_member_id is null
  end
);

-- ---------------------------------------------------------------------------
-- The owner of a salon, for the new actions (policies.md, section 1): with
-- no bond, an unknown salon included, not_found; a member of another role,
-- support and the admin, forbidden; a closed salon, establishment_closed.
-- ---------------------------------------------------------------------------

create function private.require_salon_owner(p_establishment_id uuid)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_status public.establishment_status;
begin
  select e.status into v_status from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not exists (
    select 1 from public.memberships m
    where m.establishment_id = p_establishment_id and m.profile_id = v_uid and m.status = 'active'
  ) then
    if private.has_support_access(p_establishment_id) or private.is_platform_admin() then
      raise exception 'forbidden' using errcode = '42501';
    end if;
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

-- ---------------------------------------------------------------------------
-- Who does a service, from the service (R6, FR-010): the whole list in one
-- transaction, so a refusal writes nothing.
-- ---------------------------------------------------------------------------

create function public.set_service_staff(p_service_id uuid, p_staff_member_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_service public.services;
  v_ids uuid[] := coalesce(p_staff_member_ids, '{}'::uuid[]);
begin
  perform private.require_signed_in();
  -- A team is never thousands (security review, M2).
  if cardinality(v_ids) > 200 then
    raise exception 'too_many_items' using detail = 'staff_member_ids';
  end if;
  select * into v_service from public.services s where s.id = p_service_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_salon_owner(v_service.establishment_id);
  select * into v_service from public.services s where s.id = p_service_id for update;
  if v_service.deleted_at is not null then
    raise exception 'service_deleted';
  end if;
  -- A professional of another salon (or unknown) never enters the list.
  if exists (
    select 1 from unnest(v_ids) as x
    where not exists (
      select 1 from public.staff_members s where s.id = x and s.establishment_id = v_service.establishment_id
    )
  ) then
    raise exception 'staff_service_mismatch';
  end if;
  if exists (
    select 1 from unnest(v_ids) as x
    join public.staff_members s on s.id = x
    where not s.active
  ) then
    raise exception 'staff_member_inactive';
  end if;
  perform private.set_audit_context('owner');
  delete from public.staff_services
  where service_id = v_service.id and not (staff_member_id = any (v_ids));
  insert into public.staff_services (establishment_id, staff_member_id, service_id)
  select distinct v_service.establishment_id, x, v_service.id
  from unnest(v_ids) as x
  on conflict do nothing;
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- The order of the team (R6, FR-024): the list is exactly the team of the
-- salon, active and inactive, each record once.
-- ---------------------------------------------------------------------------

create function public.reorder_staff_members(p_establishment_id uuid, p_staff_member_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_salon_owner(p_establishment_id);
  if p_staff_member_ids is null
    or cardinality(p_staff_member_ids) > 200
    or cardinality(p_staff_member_ids) <> (select count(distinct x) from unnest(p_staff_member_ids) as x)
    or cardinality(p_staff_member_ids) <> (
      select count(*) from public.staff_members s where s.establishment_id = p_establishment_id
    )
    or exists (
      select 1 from unnest(p_staff_member_ids) as x
      where not exists (
        select 1 from public.staff_members s where s.id = x and s.establishment_id = p_establishment_id
      )
    ) then
    raise exception 'invalid_order';
  end if;
  perform private.set_audit_context('owner');
  update public.staff_members s
  set position = o.n
  from unnest(p_staff_member_ids) with ordinality as o (id, n)
  where s.id = o.id and s.position is distinct from o.n;
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- "Eu também atendo" (R7): the record of the owner, born linked to her
-- account in the same transaction, so a loose record never takes a place of
-- the plan. The limit (staff_limit_reached with the next plan) and the rules
-- of a record are the ones of spec 004.
-- ---------------------------------------------------------------------------

create function public.add_me_as_staff_member(p_establishment_id uuid, p_staff jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_id uuid;
begin
  perform private.require_salon_owner(p_establishment_id);
  -- The salon first, as every road takes: two calls at once wait here.
  perform 1 from public.establishments e where e.id = p_establishment_id for update;
  if exists (
    select 1 from public.staff_members s where s.establishment_id = p_establishment_id and s.profile_id = v_uid
  ) then
    raise exception 'account_already_linked';
  end if;
  perform private.set_audit_context('owner');
  v_id := private.apply_staff_member(
    p_establishment_id, coalesce(p_staff, '{}'::jsonb) - 'id' - 'key' - 'active' || jsonb_build_object('active', true)
  );
  update public.staff_members set profile_id = v_uid where id = v_id;
  perform private.clear_audit_context();
  return v_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Erasing the personal data of a record that left (R8, choice 6B; FR-042,
-- FR-043). Only the owner, only an inactive record. The specialties and the
-- presentation go; the photo and the whole portfolio, taken down ones
-- included, are deleted and lose their texts (the path stays on the row only
-- for the clean-up of the files); data_erased_at is written; the history
-- keeps the id of the record and nothing of what went. The name stays, for
-- past times and the history; the authorizations stay as the owner's proof.
-- Returns both files of each photo it deleted that is still in
-- catalog-media, for the app to delete; the files of photos taken down sit
-- in catalog-held and go with the daily reconcile of spec 004. Again on a
-- record with nothing left, it returns an empty list.
-- ---------------------------------------------------------------------------

create function public.erase_staff_member_data(p_staff_member_id uuid)
returns text[]
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members;
  v_now timestamptz := now();
  v_paths text[];
  v_changed int;
begin
  perform private.require_signed_in();
  select * into v_staff from public.staff_members s where s.id = p_staff_member_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_salon_owner(v_staff.establishment_id);
  select * into v_staff from public.staff_members s where s.id = p_staff_member_id for update;
  if v_staff.active then
    raise exception 'staff_member_active';
  end if;

  perform private.set_audit_context('owner');

  -- The files of the live photos (not taken down) that go now.
  select coalesce(array_agg(f order by p.id, f), '{}'::text[]) into v_paths
  from public.catalog_photos p
  cross join lateral (values (p.path), (private.small_path(p.path))) as v (f)
  where p.staff_member_id = v_staff.id
    and p.kind in ('staff', 'portfolio')
    and p.deleted_at is null
    and p.taken_down_at is null;

  update public.catalog_photos p
  set deleted_at = coalesce(p.deleted_at, v_now), description = null, title = null, tag = null
  where p.staff_member_id = v_staff.id
    and p.kind in ('staff', 'portfolio')
    and (p.deleted_at is null or p.description is not null or p.title is not null or p.tag is not null);
  get diagnostics v_changed = row_count;

  if v_changed > 0 or v_staff.data_erased_at is null
    or v_staff.role_short is not null or v_staff.role_long is not null or v_staff.bio is not null then
    update public.staff_members
    set role_short = null, role_long = null, bio = null,
      data_erased_at = coalesce(data_erased_at, v_now)
    where id = v_staff.id;
    -- Only the id: no name, no photo, no text (FR-043).
    perform private.write_audit(
      v_staff.establishment_id, 'staff_member.data_erased', 'staff_members', v_staff.id, null, null
    );
  end if;

  perform private.clear_audit_context();
  return v_paths;
end;
$$;

-- ---------------------------------------------------------------------------
-- The record as the team screens show it, now with data_erased_at (the
-- version of M1 with the column this migration adds).
-- ---------------------------------------------------------------------------

create or replace function private.salon_staff_json(p_staff public.staff_members, p_viewer_role text, p_full boolean)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', p_staff.id,
    'display_name', p_staff.display_name,
    'role_short', p_staff.role_short,
    'role_long', p_staff.role_long,
    'bio', case when p_full then p_staff.bio end,
    'active', p_staff.active,
    'position', p_staff.position,
    'access', private.staff_access(p_staff),
    'is_me', p_staff.profile_id is not null and p_staff.profile_id = (select auth.uid()),
    'can_edit_profile', p_viewer_role is not null and (
      (p_viewer_role = 'owner')
      or (p_staff.active and p_staff.id in (select private.my_staff_member_ids()))
    ) and exists (
      select 1 from public.establishments e where e.id = p_staff.establishment_id and e.status <> 'closed'
    ),
    'photo', private.salon_single_photo(p_staff.establishment_id, 'staff', null, p_staff.id),
    'service_ids', coalesce((
      select jsonb_agg(ss.service_id order by ss.service_id)
      from public.staff_services ss
      join public.services sv on sv.id = ss.service_id
      where ss.staff_member_id = p_staff.id and sv.deleted_at is null
    ), '[]'::jsonb),
    'portfolio_count', case when p_full then (
      select count(*)::int from public.catalog_photos p
      where p.staff_member_id = p_staff.id and p.kind = 'portfolio' and p.deleted_at is null
    ) end,
    'data_erased_at', p_staff.data_erased_at
  );
$$;

-- ---------------------------------------------------------------------------
-- The size of the lists (security review of the spec 009 database, M2): no
-- list of a salon has more than 200 items, so none is sent by the thousand
-- to keep the only database busy. The functions of spec 004 that take a
-- list, as they were, with the cap first: who does what (also the import),
-- the order of the services, of the categories and of the photos.
-- ---------------------------------------------------------------------------

create or replace function private.apply_staff_services(p_staff_member_id uuid, p_service_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_establishment uuid;
begin
  -- Spec 009 (security review, M2): a list of a salon, never thousands.
  if cardinality(coalesce(p_service_ids, '{}'::uuid[])) > 200 then
    raise exception 'too_many_items' using detail = 'service_ids';
  end if;
  select s.establishment_id into v_establishment from public.staff_members s where s.id = p_staff_member_id;
  if exists (
    select 1 from unnest(coalesce(p_service_ids, '{}'::uuid[])) as x
    where not exists (
      select 1 from public.services sv
      where sv.id = x and sv.establishment_id = v_establishment and sv.deleted_at is null
    )
  ) then
    raise exception 'staff_service_mismatch';
  end if;
  delete from public.staff_services
  where staff_member_id = p_staff_member_id
    and not (service_id = any (coalesce(p_service_ids, '{}'::uuid[])));
  insert into public.staff_services (establishment_id, staff_member_id, service_id)
  select distinct v_establishment, p_staff_member_id, x
  from unnest(coalesce(p_service_ids, '{}'::uuid[])) as x
  on conflict do nothing;
end;
$$;

create or replace function public.reorder_services(p_establishment_id uuid, p_niche_id uuid, p_service_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  if p_service_ids is null
    or cardinality(p_service_ids) > 200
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

create or replace function private.apply_niche_order(p_establishment_id uuid, p_niche_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_niche_ids is null
    or cardinality(p_niche_ids) > 200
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

create or replace function public.reorder_photos(
  p_establishment_id uuid,
  p_kind public.photo_kind,
  p_photo_ids uuid[],
  p_staff_member_id uuid default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_photo_actor(p_establishment_id, p_kind, p_staff_member_id);
  if p_kind not in ('gallery', 'portfolio') or (p_kind = 'portfolio' and p_staff_member_id is null)
    or p_photo_ids is null
    or cardinality(p_photo_ids) > 200
    or (select array_agg(x order by x) from unnest(p_photo_ids) as x) is distinct from (
      select array_agg(p.id order by p.id) from public.catalog_photos p
      where p.establishment_id = p_establishment_id and p.kind = p_kind and p.deleted_at is null
        and (p_kind = 'gallery' or p.staff_member_id = p_staff_member_id)
    ) then
    raise exception 'invalid_order';
  end if;
  update public.catalog_photos p
  set position = x.n
  from unnest(p_photo_ids) with ordinality as x (id, n)
  where p.id = x.id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (policies.md, section 3)
-- ---------------------------------------------------------------------------

revoke execute on function private.require_salon_owner(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.salon_staff_json(public.staff_members, text, boolean) from public, anon, authenticated, service_role;

revoke execute on function public.set_service_staff(uuid, uuid[]) from public, anon, service_role;
revoke execute on function public.reorder_staff_members(uuid, uuid[]) from public, anon, service_role;
revoke execute on function public.add_me_as_staff_member(uuid, jsonb) from public, anon, service_role;
revoke execute on function public.erase_staff_member_data(uuid) from public, anon, service_role;
-- The functions of spec 004 recreated keep their grants (create or replace).

grant execute on function public.set_service_staff(uuid, uuid[]) to authenticated;
grant execute on function public.reorder_staff_members(uuid, uuid[]) to authenticated;
grant execute on function public.add_me_as_staff_member(uuid, jsonb) to authenticated;
grant execute on function public.erase_staff_member_data(uuid) to authenticated;
