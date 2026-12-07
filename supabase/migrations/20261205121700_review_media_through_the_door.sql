-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), security review F94, B6: the photos of the reviews of a salon,
-- taken down included, are read by its team only through the door of the
-- salon (live session, panel build, second step), as every other read of
-- the salon. Before, an active membership was enough. The public photos,
-- the author and the admin stay as they were.
-- FR-017, FR-023.

-- Recreated from spec 007.
create or replace function public.can_read_review_media(p_object_name text, p_owner_id text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_photo public.review_photos;
  v_review public.reviews;
  v_salon public.establishments;
begin
  if not private.is_review_media_name(p_object_name) then
    return false;
  end if;
  if v_uid is not null and p_owner_id = v_uid::text then
    return true;
  end if;
  if v_uid is not null and private.is_platform_admin() then
    return true;
  end if;
  select * into v_photo from public.review_photos p where p.path = regexp_replace(p_object_name, '\.sm\.jpg$', '.jpg');
  if v_photo.id is null then
    return false;
  end if;
  select * into v_review from public.reviews r where r.id = v_photo.review_id;
  select * into v_salon from public.establishments e where e.id = v_review.establishment_id;
  if v_review.status = 'published' and v_salon.status = 'approved' and v_review.author_profile_id is not null
    and v_photo.taken_down_at is null then
    return true;
  end if;
  if v_uid is null then
    return false;
  end if;
  return v_uid = v_review.author_profile_id
    -- Spec 010 (security review B6): the team only through the door.
    or (v_review.status in ('published', 'taken_down')
      and private.has_role(v_review.establishment_id, '{owner,manager,professional}'));
end;
$$;

revoke execute on function public.can_read_review_media(text, text) from public, service_role;
grant execute on function public.can_read_review_media(text, text) to anon, authenticated;
