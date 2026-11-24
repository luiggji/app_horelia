-- Spec 004 (catalog and team), migration C8: the admin takes a photo or a
-- service down and restores it, with a reason the owner reads and cannot
-- undo. FR-036, US-028; research R11, R12. The file of a photo moves to
-- catalog-held by the admin tool; here only the row is marked, so it leaves
-- every public read at once.

-- moderation.taken_down and moderation.restored, with the reason (FR-056).
create function private.audit_moderation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.taken_down_at is null and new.taken_down_at is not null then
    perform private.write_audit(
      new.establishment_id, 'moderation.taken_down', tg_table_name, new.id,
      jsonb_build_object('taken_down_at', null),
      jsonb_build_object('taken_down_at', new.taken_down_at),
      new.taken_down_reason
    );
  elsif old.taken_down_at is not null and new.taken_down_at is null then
    perform private.write_audit(
      new.establishment_id, 'moderation.restored', tg_table_name, new.id,
      jsonb_build_object('taken_down_at', old.taken_down_at, 'taken_down_reason', old.taken_down_reason),
      jsonb_build_object('taken_down_at', null)
    );
  end if;
  return null;
end;
$$;

create trigger services_audit_moderation
  after update of taken_down_at on public.services
  for each row execute function private.audit_moderation();

create trigger catalog_photos_audit_moderation
  after update of taken_down_at on public.catalog_photos
  for each row execute function private.audit_moderation();

-- The reason: required, at least 10 characters.
create function private.moderation_reason(p_reason text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_reason text := nullif(btrim(p_reason), '');
begin
  if v_reason is null then
    raise exception 'reason_required';
  end if;
  if char_length(v_reason) < 10 then
    raise exception 'reason_too_short';
  end if;
  return v_reason;
end;
$$;

create function public.admin_take_down_photo(p_photo_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.catalog_photos;
  v_reason text;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select * into v_photo from public.catalog_photos p where p.id = p_photo_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  v_reason := private.moderation_reason(p_reason);
  if v_photo.taken_down_at is not null then
    raise exception 'already_taken_down';
  end if;
  perform private.set_audit_context('platform_admin', v_reason);
  update public.catalog_photos
  set taken_down_at = now(), taken_down_reason = v_reason
  where id = p_photo_id;
  perform private.clear_audit_context();
end;
$$;

create function public.admin_restore_photo(p_photo_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.catalog_photos;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select * into v_photo from public.catalog_photos p where p.id = p_photo_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  if v_photo.taken_down_at is null then
    raise exception 'not_taken_down';
  end if;
  perform private.set_audit_context('platform_admin');
  update public.catalog_photos set taken_down_at = null, taken_down_reason = null where id = p_photo_id;
  perform private.clear_audit_context();
end;
$$;

-- A service taken down keeps its status; the owner cannot undo it, and it
-- shows again only when the admin restores it.
create function public.admin_take_down_service(p_service_id uuid, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_service public.services;
  v_reason text;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select * into v_service from public.services s where s.id = p_service_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  v_reason := private.moderation_reason(p_reason);
  if v_service.taken_down_at is not null then
    raise exception 'already_taken_down';
  end if;
  perform private.set_audit_context('platform_admin', v_reason);
  update public.services
  set taken_down_at = now(), taken_down_reason = v_reason
  where id = p_service_id;
  perform private.clear_audit_context();
end;
$$;

create function public.admin_restore_service(p_service_id uuid)
returns void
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
  -- The admin first: nobody else learns whether the id exists.
  perform private.require_platform_admin();
  select * into v_service from public.services s where s.id = p_service_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_platform_admin();
  if v_service.taken_down_at is null then
    raise exception 'not_taken_down';
  end if;
  perform private.set_audit_context('platform_admin');
  update public.services set taken_down_at = null, taken_down_reason = null where id = p_service_id;
  perform private.clear_audit_context();
end;
$$;

grant execute on function public.admin_take_down_photo(uuid, text) to authenticated;
grant execute on function public.admin_restore_photo(uuid) to authenticated;
grant execute on function public.admin_take_down_service(uuid, text) to authenticated;
grant execute on function public.admin_restore_service(uuid) to authenticated;
