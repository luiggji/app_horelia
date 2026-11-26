-- Spec 004 (catalog and team), migration C7: the catalog photos, in the
-- Storage and in the database, with the same limits in every plan, the
-- authorization statement and the logo and cover kept by trigger. FR-031 to
-- FR-038, FR-055, US-028; research R11; ADR-0028 (part 4).
--
-- Paths: <establishment_id>/<area>/<random uuid>.jpg, with the small version
-- beside it (<same name>.sm.jpg). Areas: brand (logo and cover), gallery,
-- services, staff/<staff_member_id> (her photo and portfolio). Niche images:
-- niches/<code>.jpg. The random name makes the address impossible to guess
-- (FR-038): the ids are canonical uuids, and the file name has the shape of
-- a random one (version 4, lower case), so 36 hyphens or a word do not pass
-- (security re-check, finding F). The database cannot tell a random name
-- from a chosen one of that shape; the uploader draws it.

-- ---------------------------------------------------------------------------
-- Buckets and Storage policies (policies.md, "Storage")
-- ---------------------------------------------------------------------------

-- 5 MB per file (security re-check, finding A). The buckets keep only the
-- published versions, never the source the owner sends (up to 15 MB, Q8d):
-- the uploader resizes to 2,048 px and 800 px JPEG first (data-model.md). A
-- 2,048 x 2,048 JPEG at quality 82 is 1 to 2 MB for a real photo; even pure
-- noise, the worst case, is 2.9 MB with 4:2:0 chroma (6.1 MB with 4:4:4),
-- measured with the image package of the import tool, which encodes 4:2:0
-- and lowers the quality if a version would still not fit.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('catalog-media', 'catalog-media', true, 5242880, array['image/jpeg', 'image/png', 'image/webp']),
  ('catalog-held', 'catalog-held', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- The establishment of a catalog path, or null when the path has none.
create function private.media_establishment_id(p_object_name text)
returns uuid
language sql
immutable
set search_path = ''
as $$
  select case
    when split_part(p_object_name, '/', 1) ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then split_part(p_object_name, '/', 1)::uuid
  end;
$$;

-- Whether the caller may upload or delete that file: the owner of the salon
-- of the first segment (not closed); the professional herself in
-- staff/<her id>/; the admin anywhere, niches/ included.
create function private.can_write_catalog_media(p_object_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_establishment uuid := private.media_establishment_id(p_object_name);
  v_staff text := split_part(p_object_name, '/', 3);
begin
  if (select auth.uid()) is null then
    return false;
  end if;
  if private.is_platform_admin() then
    return true;
  end if;
  if v_establishment is null
    or p_object_name !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(brand|gallery|services|staff/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})/[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}(\.sm)?\.jpg$'
    or exists (select 1 from public.establishments e where e.id = v_establishment and e.status = 'closed') then
    return false;
  end if;
  if private.has_role(v_establishment, '{owner}') then
    return true;
  end if;
  return split_part(p_object_name, '/', 2) = 'staff'
    and exists (
      select 1 from public.staff_members s
      where s.id::text = v_staff
        and s.establishment_id = v_establishment
        and s.id in (select private.my_staff_member_ids())
    );
end;
$$;

-- Whether the caller may list that file: the team of the salon and the
-- admin. The public opens it by its address, without listing.
create function private.can_read_catalog_media(p_object_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (select auth.uid()) is not null and (
    private.is_platform_admin()
    or private.media_establishment_id(p_object_name) in (
      select private.establishment_ids_for('{owner,manager,professional}')
    )
  );
$$;

-- The account a catalog file counts against: the owner of the organization
-- of its salon (spec 001 keeps every salon of an owner in her organization).
create function private.media_owner_id(p_establishment_id uuid)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select o.owner_profile_id
  from public.establishments e
  join public.organizations o on o.id = e.organization_id
  where e.id = p_establishment_id;
$$;

-- How much an owner may keep in catalog-media, all her salons together,
-- closed ones included (security re-check, finding A: with a quota per
-- salon, closing a draft freed a place in the limit of 3 drafts and gave a
-- new quota). Before any of her salons is approved: 400 files and 300 MB,
-- well above the import of a typical salon (about 120 photos, both versions,
-- under 200 MB; research R11). Once one is approved or suspended: 3,000
-- files and 2 GB, room for a full catalog (750 photos) and a second salon.
-- What no live photo uses is deleted by the admin tool's reconcile, closed
-- salons included (admin_list_unregistered_media, admin_list_closed_media),
-- so the quota bounds what an account keeps for a day, not forever.
create function private.catalog_media_quota(p_owner_id uuid)
returns table (max_files int, max_bytes bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select case when x.approved then 3000 else 400 end,
    case when x.approved then 2147483648 else 314572800 end::bigint
  from (
    select exists (
      select 1
      from public.establishments e
      join public.organizations o on o.id = e.organization_id
      where o.owner_profile_id = p_owner_id and e.status in ('approved', 'suspended')
    ) as approved
  ) x;
$$;

-- The size the Storage declares for a file: its size once uploaded, the
-- content length while the upload is checked, or the largest the bucket
-- takes when it says neither.
create function private.media_object_size(p_metadata jsonb)
returns bigint
language sql
immutable
set search_path = ''
as $$
  select coalesce(
    case when p_metadata ->> 'size' ~ '^[0-9]{1,12}$' then (p_metadata ->> 'size')::bigint end,
    case when p_metadata ->> 'contentLength' ~ '^[0-9]{1,12}$' then (p_metadata ->> 'contentLength')::bigint end,
    5242880
  );
$$;

-- What an owner keeps in catalog-media now, in files and bytes, closed
-- salons included. The range on the name (the prefix "<salon id>/" in the
-- C collation) reads the Storage index on (bucket_id, name).
create function private.catalog_media_usage(p_owner_id uuid)
returns table (files int, bytes bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select count(o.id)::int, coalesce(sum(private.media_object_size(o.metadata)), 0)::bigint
  from public.establishments e
  join public.organizations g on g.id = e.organization_id
  join storage.objects o
    on o.bucket_id = 'catalog-media'
    and o.name collate "C" >= (e.id::text || '/') collate "C"
    and o.name collate "C" < (e.id::text || '0') collate "C"
  where g.owner_profile_id = p_owner_id;
$$;

-- Upload: who may write that path, a name never used, and the owner has
-- room left for this file. The Storage API checks the policy twice, with
-- the declared content length before the upload and with the real size
-- after, so the file counts at its size. The content type is the bucket's
-- (allowed_mime_types).
--
-- Volatile, so it reads what other uploads committed after the lock: one
-- upload of an owner is checked at a time. The Storage API checks the
-- policy in a savepoint it rolls back and writes the row right after, as
-- its own role (storage-api, uploader.completeUpload), so the lock lasts
-- only the check: two uploads that pass it before either commits can still
-- go over the quota by one file each (at most 5 MB). Closing that window
-- needs a trigger on storage.objects, a table of the Storage service that
-- migrations do not change.
create function private.can_upload_catalog_media(p_object_name text, p_metadata jsonb default null)
returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_owner uuid;
  v_usage record;
  v_quota record;
begin
  if not private.can_write_catalog_media(p_object_name) then
    return false;
  end if;
  if private.is_platform_admin() then
    return true;
  end if;
  -- A name any photo row used, live or deleted, large or small version, is
  -- never uploaded again: nobody swaps an approved photo under the same
  -- address (security review, finding 4).
  if exists (
    select 1 from public.catalog_photos p
    where p.path = regexp_replace(p_object_name, '\.sm\.jpg$', '.jpg')
  ) then
    return false;
  end if;
  v_owner := private.media_owner_id(private.media_establishment_id(p_object_name));
  if v_owner is null then
    return false;
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('catalog-media-quota:' || v_owner::text, 0));
  select * into v_usage from private.catalog_media_usage(v_owner);
  select * into v_quota from private.catalog_media_quota(v_owner);
  return v_usage.files < v_quota.max_files
    and v_usage.bytes + private.media_object_size(p_metadata) <= v_quota.max_bytes;
end;
$$;

-- Delete: who may write that path, no live photo uses the file and no
-- photo the admin took down does, deleted or not (security re-check,
-- finding C): what she took down stays with her. The row goes first
-- (delete_photo), the file after. The admin is exempt, to move what she
-- took down.
create function private.can_delete_catalog_media(p_object_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not private.can_write_catalog_media(p_object_name) then
    return false;
  end if;
  return private.is_platform_admin() or not exists (
    select 1 from public.catalog_photos p
    where (p.deleted_at is null or p.taken_down_at is not null)
      and p.path = regexp_replace(p_object_name, '\.sm\.jpg$', '.jpg')
  );
end;
$$;

grant execute on function private.can_upload_catalog_media(text, jsonb) to authenticated;
grant execute on function private.can_delete_catalog_media(text) to authenticated;
grant execute on function private.can_read_catalog_media(text) to authenticated;

-- No update policy: no file is ever overwritten (each version has a new
-- name), so nobody swaps an approved photo at the same address. No policy
-- for anon: visitors open files by address and never list (FR-038).
create policy catalog_media_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'catalog-media' and private.can_upload_catalog_media(name, metadata));

create policy catalog_media_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'catalog-media' and private.can_delete_catalog_media(name));

create policy catalog_media_select on storage.objects
  for select to authenticated
  using (bucket_id = 'catalog-media' and private.can_read_catalog_media(name));

create policy catalog_held_select on storage.objects
  for select to authenticated
  using (bucket_id = 'catalog-held' and (select private.is_platform_admin()));

create policy catalog_held_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'catalog-held' and (select private.is_platform_admin()));

create policy catalog_held_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'catalog-held' and (select private.is_platform_admin()));

-- ---------------------------------------------------------------------------
-- catalog_photos and photo_authorizations
-- ---------------------------------------------------------------------------

create table public.catalog_photos (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  kind public.photo_kind not null,
  service_id uuid,
  staff_member_id uuid,
  -- The large version; the small one is the same name with .sm.jpg.
  path text not null,
  width int not null,
  height int not null,
  byte_size int not null,
  -- SHA-256 of the source file, so the import does not upload it again.
  source_hash text,
  description text,
  title text,
  tag text,
  position int not null default 0,
  taken_down_at timestamptz,
  taken_down_reason text,
  import_key text,
  created_by uuid not null references public.profiles (id),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint catalog_photos_establishment_id_key unique (establishment_id, id),
  -- A file belongs to one photo, forever (finding 4).
  constraint catalog_photos_path_key unique (path),
  constraint catalog_photos_service_fkey foreign key (establishment_id, service_id)
    references public.services (establishment_id, id),
  constraint catalog_photos_staff_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id),
  constraint catalog_photos_path_format check (
    path ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/(brand|gallery|services|staff/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})/[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$'
    and split_part(path, '/', 1) = establishment_id::text
  ),
  constraint catalog_photos_size check (
    width between 1 and 2048 and height between 1 and 2048 and byte_size between 1 and 5242880
  ),
  constraint catalog_photos_source_hash_format check (source_hash ~ '^[0-9a-f]{64}$'),
  constraint catalog_photos_description_length check (char_length(description) <= 150),
  constraint catalog_photos_title_length check (char_length(title) <= 40),
  constraint catalog_photos_tag_length check (char_length(tag) <= 16),
  constraint catalog_photos_kind_links check (
    case kind
      when 'service' then service_id is not null and staff_member_id is null
      when 'staff' then staff_member_id is not null and service_id is null
      when 'portfolio' then staff_member_id is not null and title is not null
      else service_id is null and staff_member_id is null
    end
  ),
  constraint catalog_photos_taken_down_pair check ((taken_down_at is null) = (taken_down_reason is null)),
  constraint catalog_photos_taken_down_reason_length check (char_length(btrim(taken_down_reason)) >= 10)
);

comment on table public.catalog_photos is
  'Catalog photos (spec 004, US-028; ADR-0028). Files in the catalog-media bucket.';

create index catalog_photos_kind_position_idx
  on public.catalog_photos (establishment_id, kind, position) where deleted_at is null;
create index catalog_photos_staff_idx on public.catalog_photos (staff_member_id) where deleted_at is null;
create index catalog_photos_service_idx on public.catalog_photos (service_id);
-- One live photo per code of the import, one logo, one cover, one photo per
-- service and one per professional. A photo the admin took down stays (it
-- is never deleted from under her) and does not hold the place: the owner
-- publishes another, and the one taken down comes back retired if the
-- admin restores it (admin_restore_photo; security re-check, finding C).
create unique index catalog_photos_import_key
  on public.catalog_photos (establishment_id, import_key) where deleted_at is null and taken_down_at is null;
create unique index catalog_photos_one_logo on public.catalog_photos (establishment_id)
  where kind = 'logo' and deleted_at is null and taken_down_at is null;
create unique index catalog_photos_one_cover on public.catalog_photos (establishment_id)
  where kind = 'cover' and deleted_at is null and taken_down_at is null;
create unique index catalog_photos_one_per_service on public.catalog_photos (service_id)
  where kind = 'service' and deleted_at is null and taken_down_at is null;
create unique index catalog_photos_one_per_staff on public.catalog_photos (staff_member_id)
  where kind = 'staff' and deleted_at is null and taken_down_at is null;

-- The statement "I have the authorization of whoever appears in this photo
-- to publish it on Horélia" (FR-035). Never public; kept while the photo
-- exists, deleted or not. One row per photo (a photo never changes its
-- file), never changed: saving the same photo again keeps who declared and
-- when.
create table public.photo_authorizations (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  photo_id uuid not null,
  -- The file declared (the large version).
  path text not null,
  declared_by uuid not null references public.profiles (id),
  recorded_by uuid not null references public.profiles (id),
  source text not null,
  statement_version text not null,
  declared_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint photo_authorizations_photo_fkey foreign key (establishment_id, photo_id)
    references public.catalog_photos (establishment_id, id),
  constraint photo_authorizations_photo_path_key unique (photo_id, path),
  constraint photo_authorizations_source check (source in ('app', 'import')),
  constraint photo_authorizations_statement_version_length check (char_length(statement_version) between 1 and 20)
);

create index photo_authorizations_declared_by_idx on public.photo_authorizations (declared_by);

create trigger catalog_photos_guard_open
  before insert or update on public.catalog_photos
  for each row execute function private.guard_establishment_open();
create trigger catalog_photos_set_updated_at
  before update on public.catalog_photos
  for each row execute function private.set_updated_at();
create trigger photo_authorizations_guard_open
  before insert or update on public.photo_authorizations
  for each row execute function private.guard_establishment_open();
-- Insert-only, like the history: no API role writes it, and these refuse
-- plain changes by `postgres` too.
create function private.photo_authorizations_refuse_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  raise exception 'photo_authorization_immutable';
end;
$$;

create trigger photo_authorizations_refuse_update_delete
  before update or delete on public.photo_authorizations
  for each row execute function private.photo_authorizations_refuse_change();

-- The second barrier of finding B: no write moves a photo to another file,
-- not even by `postgres`.
create function private.catalog_photos_keep_path()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.path is distinct from old.path then
    raise exception 'invalid_media_path' using detail = 'path_changed';
  end if;
  return new;
end;
$$;

create trigger catalog_photos_keep_path
  before update of path on public.catalog_photos
  for each row execute function private.catalog_photos_keep_path();

-- The same limits in every plan (Q8d), counting live photos only: 12 in the
-- gallery, 30 in each portfolio. The others are one each (unique indexes).
create function private.enforce_photo_limits()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.deleted_at is not null or (tg_op = 'UPDATE' and old.deleted_at is null) then
    return new;
  end if;
  if new.kind = 'gallery' then
    perform 1 from public.establishments e where e.id = new.establishment_id for update;
    if (select count(*) from public.catalog_photos p
        where p.establishment_id = new.establishment_id and p.kind = 'gallery'
          and p.deleted_at is null and p.id <> new.id) >= 12 then
      raise exception 'photo_limit_reached' using detail = 'gallery';
    end if;
  elsif new.kind = 'portfolio' then
    perform 1 from public.establishments e where e.id = new.establishment_id for update;
    if (select count(*) from public.catalog_photos p
        where p.staff_member_id = new.staff_member_id and p.kind = 'portfolio'
          and p.deleted_at is null and p.id <> new.id) >= 30 then
      raise exception 'photo_limit_reached' using detail = 'portfolio';
    end if;
  end if;
  return new;
end;
$$;

create trigger catalog_photos_enforce_limits
  before insert or update of deleted_at on public.catalog_photos
  for each row execute function private.enforce_photo_limits();

-- establishments.logo_path and cover_path follow the published logo and
-- cover, not taken down (R11). The public reads of spec 001 stay right.
create function private.sync_brand_paths()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.kind not in ('logo', 'cover') then
    return null;
  end if;
  update public.establishments e
  set logo_path = (
      select p.path from public.catalog_photos p
      where p.establishment_id = e.id and p.kind = 'logo' and p.deleted_at is null and p.taken_down_at is null
      order by p.created_at desc limit 1
    ),
    cover_path = (
      select p.path from public.catalog_photos p
      where p.establishment_id = e.id and p.kind = 'cover' and p.deleted_at is null and p.taken_down_at is null
      order by p.created_at desc limit 1
    )
  where e.id = new.establishment_id;
  return null;
end;
$$;

create trigger catalog_photos_sync_brand_paths
  after insert or update on public.catalog_photos
  for each row execute function private.sync_brand_paths();

-- The two columns now come from the photos.
revoke update (logo_path, cover_path) on public.establishments from authenticated;

alter table public.catalog_photos enable row level security;
create policy catalog_photos_select_team on public.catalog_photos
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy catalog_photos_select_admin on public.catalog_photos
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy catalog_photos_select_support on public.catalog_photos
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.catalog_photos to authenticated;

alter table public.photo_authorizations enable row level security;
create policy photo_authorizations_select_owner on public.photo_authorizations
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));
create policy photo_authorizations_select_declarant on public.photo_authorizations
  for select to authenticated
  using (declared_by = (select auth.uid()));
create policy photo_authorizations_select_admin on public.photo_authorizations
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy photo_authorizations_select_support on public.photo_authorizations
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.photo_authorizations to authenticated;

-- ---------------------------------------------------------------------------
-- Helpers spec 005 and the public reads call (no EXECUTE for the API)
-- ---------------------------------------------------------------------------

create function private.small_path(p_path text)
returns text
language sql
immutable
set search_path = ''
as $$
  select regexp_replace(p_path, '\.jpg$', '.sm.jpg');
$$;

-- The photo of a service, or the image of its niche (FR-012).
create function private.service_image_path(p_service_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (select p.path from public.catalog_photos p
     where p.service_id = p_service_id and p.kind = 'service'
       and p.deleted_at is null and p.taken_down_at is null),
    (select n.image_path from public.services s join public.niches n on n.id = s.niche_id
     where s.id = p_service_id)
  );
$$;

create function private.staff_photo_path(p_staff_member_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select p.path from public.catalog_photos p
  where p.staff_member_id = p_staff_member_id and p.kind = 'staff'
    and p.deleted_at is null and p.taken_down_at is null;
$$;

-- ---------------------------------------------------------------------------
-- The rules of a photo (FR-057). The document: id or key, kind, path, width,
-- height, byte_size, source_hash, description, service_id, staff_member_id,
-- title, tag, position, authorization ({statement_version}, required for
-- every kind: decisão do dono em 26/11/2026, toda foto publicada). Logo, cover, service photo and staff photo replace
-- the previous one, whose paths come back to be deleted from the Storage.
-- ---------------------------------------------------------------------------

create function private.apply_photo(
  p_establishment_id uuid,
  p_photo jsonb,
  p_declared_by uuid,
  p_source text
)
returns table (photo_id uuid, replaced_paths text[])
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_key text := nullif(btrim(p_photo ->> 'key'), '');
  v_id uuid := nullif(p_photo ->> 'id', '')::uuid;
  v_existing public.catalog_photos;
  v_kind public.photo_kind := (p_photo ->> 'kind')::public.photo_kind;
  v_path text := btrim(p_photo ->> 'path');
  v_service uuid := nullif(p_photo ->> 'service_id', '')::uuid;
  v_staff uuid := nullif(p_photo ->> 'staff_member_id', '')::uuid;
  v_area text;
  v_title text := private.clean_text(p_photo ->> 'title', 40, 'title');
  v_statement text := nullif(btrim(p_photo -> 'authorization' ->> 'statement_version'), '');
  v_replaced text[] := '{}'::text[];
  v_old public.catalog_photos;
  v_by_key boolean := false;
begin
  if v_id is null and v_key is not null then
    select p.id into v_id from public.catalog_photos p
    where p.establishment_id = p_establishment_id and p.import_key = v_key and p.deleted_at is null
    order by p.taken_down_at is not null, p.created_at desc
    limit 1;
    v_by_key := v_id is not null;
  end if;
  v_id := coalesce(v_id, gen_random_uuid());
  select * into v_existing from public.catalog_photos p where p.id = v_id;
  if v_existing.id is not null and v_existing.establishment_id <> p_establishment_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_kind is null then
    raise exception 'invalid_media_path' using detail = 'kind';
  end if;

  v_area := case v_kind
    when 'logo' then 'brand' when 'cover' then 'brand'
    when 'gallery' then 'gallery' when 'service' then 'services'
    else 'staff/' || coalesce(v_staff::text, '')
  end;
  if v_path is null
    or v_path !~ ('^' || p_establishment_id::text || '/' || v_area || '/[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$')
    or (p_photo ->> 'width')::int not between 1 and 2048
    or (p_photo ->> 'height')::int not between 1 and 2048
    or (p_photo ->> 'byte_size')::int not between 1 and 5242880
    or (p_photo ->> 'source_hash' is not null and p_photo ->> 'source_hash' !~ '^[0-9a-f]{64}$') then
    raise exception 'invalid_media_path';
  end if;
  -- Every published photo carries the statement, whatever its kind and
  -- without asking whether someone appears (FR-035, CHK015; owner's
  -- decision of 26/11/2026).
  if v_statement is null then
    raise exception 'photo_authorization_required';
  end if;

  if v_kind = 'service' then
    if v_service is null or not exists (
      select 1 from public.services s
      where s.id = v_service and s.establishment_id = p_establishment_id and s.deleted_at is null
    ) then
      raise exception 'not_found' using errcode = 'P0002', detail = 'service_id';
    end if;
    v_staff := null;
  elsif v_kind in ('staff', 'portfolio') then
    if v_staff is null or not exists (
      select 1 from public.staff_members s where s.id = v_staff and s.establishment_id = p_establishment_id
    ) then
      raise exception 'not_found' using errcode = 'P0002', detail = 'staff_member_id';
    end if;
    if v_kind = 'portfolio' then
      if v_service is null then
        raise exception 'portfolio_service_required';
      end if;
      if not private.staff_does_service(v_staff, v_service) then
        raise exception 'portfolio_service_not_done';
      end if;
      if v_title is null then
        raise exception 'title_required';
      end if;
    else
      v_service := null;
    end if;
  else
    v_service := null;
    v_staff := null;
  end if;
  if v_kind <> 'portfolio' then
    v_title := null;
  end if;

  -- Saving a photo again never moves it: the kind, the professional and the
  -- service of a row stay. Whoever may act on the request (add_photo) may
  -- then act on the row, and a colleague's photo cannot be taken over.
  if v_existing.id is not null and v_existing.deleted_at is null and (
    v_existing.kind <> v_kind
    or v_existing.staff_member_id is distinct from v_staff
    or (v_kind = 'service' and v_existing.service_id is distinct from v_service)
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  -- A photo has one file for life, and a file one photo (security re-check,
  -- finding B): a row moved from file X to Y and back would let X be
  -- deleted, uploaded again with other content and shown under the approved
  -- photo. A new file is a new photo: from the app, changing the file of a
  -- photo is refused; the import retires the photo of that key (its files
  -- come back to be deleted) and writes a new one.
  if v_existing.id is not null and v_existing.deleted_at is null and v_existing.path <> v_path then
    if not v_by_key then
      raise exception 'invalid_media_path' using detail = 'path_changed';
    end if;
    -- One the admin took down stays as it is (finding C), and its source
    -- does not come back under another name.
    if v_existing.taken_down_at is not null and v_existing.source_hash = p_photo ->> 'source_hash' then
      raise exception 'taken_down';
    end if;
    if v_existing.taken_down_at is null then
      update public.catalog_photos set deleted_at = now() where id = v_existing.id;
      v_replaced := v_replaced || v_existing.path || private.small_path(v_existing.path);
    end if;
    v_id := gen_random_uuid();
    v_existing := null;
  end if;

  if exists (select 1 from public.catalog_photos p where p.path = v_path and p.id <> v_id) then
    raise exception 'invalid_media_path' using detail = 'path_used';
  end if;

  -- The photo it replaces leaves; its files come back to be deleted. One
  -- the admin took down is skipped: replacing it would delete it from
  -- under her and free its file (security re-check, finding C).
  if v_kind in ('logo', 'cover', 'service', 'staff') then
    for v_old in
      select * from public.catalog_photos p
      where p.establishment_id = p_establishment_id
        and p.kind = v_kind
        and p.deleted_at is null
        and p.taken_down_at is null
        and p.id <> v_id
        and (v_kind in ('logo', 'cover')
          or (v_kind = 'service' and p.service_id = v_service)
          or (v_kind = 'staff' and p.staff_member_id = v_staff))
    loop
      update public.catalog_photos set deleted_at = now() where id = v_old.id;
      v_replaced := v_replaced || v_old.path || private.small_path(v_old.path);
    end loop;
  end if;

  if v_existing.id is null or v_existing.deleted_at is not null then
    if v_existing.id is not null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    insert into public.catalog_photos (
      id, establishment_id, kind, service_id, staff_member_id, path, width, height, byte_size,
      source_hash, description, title, tag, position, import_key, created_by
    )
    values (
      v_id, p_establishment_id, v_kind, v_service, v_staff, v_path,
      (p_photo ->> 'width')::int, (p_photo ->> 'height')::int, (p_photo ->> 'byte_size')::int,
      p_photo ->> 'source_hash',
      private.clean_text(p_photo ->> 'description', 150, 'description'),
      v_title,
      private.clean_text(p_photo ->> 'tag', 16, 'tag'),
      coalesce((p_photo ->> 'position')::int, case
        when v_kind = 'gallery' then (
          select coalesce(max(p.position), 0) + 1 from public.catalog_photos p
          where p.establishment_id = p_establishment_id and p.kind = 'gallery' and p.deleted_at is null)
        when v_kind = 'portfolio' then (
          select coalesce(max(p.position), 0) + 1 from public.catalog_photos p
          where p.staff_member_id = v_staff and p.kind = 'portfolio' and p.deleted_at is null)
        else 0
      end),
      v_key,
      coalesce((select auth.uid()), p_declared_by)
    );
  else
    -- The same photo and file again: only its data change.
    update public.catalog_photos
    set service_id = v_service,
      staff_member_id = v_staff,
      width = (p_photo ->> 'width')::int,
      height = (p_photo ->> 'height')::int,
      byte_size = (p_photo ->> 'byte_size')::int,
      source_hash = p_photo ->> 'source_hash',
      description = private.clean_text(p_photo ->> 'description', 150, 'description'),
      title = v_title,
      tag = private.clean_text(p_photo ->> 'tag', 16, 'tag'),
      position = coalesce((p_photo ->> 'position')::int, position),
      import_key = coalesce(v_key, import_key)
    where id = v_id;
  end if;

  -- A new declaration only for a file not declared yet.
  insert into public.photo_authorizations (
    establishment_id, photo_id, path, declared_by, recorded_by, source, statement_version
  )
  values (
    p_establishment_id, v_id, v_path, p_declared_by, coalesce((select auth.uid()), p_declared_by),
    p_source, v_statement
  )
  on conflict (photo_id, path) do nothing;

  photo_id := v_id;
  replaced_paths := v_replaced;
  return next;
end;
$$;

-- Who acts on the photos of a salon: the owner for every kind; the
-- professional with login only for her own staff and portfolio photos.
create function private.require_photo_actor(
  p_establishment_id uuid,
  p_kind public.photo_kind,
  p_staff_member_id uuid
)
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
  if not (
    private.has_role(p_establishment_id, '{owner}')
    or (
      p_kind in ('staff', 'portfolio')
      and p_staff_member_id in (
        select s.id from public.staff_members s
        where s.establishment_id = p_establishment_id and s.id in (select private.my_staff_member_ids())
      )
    )
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Functions (contracts/rpc.md, "Fotos"). The file goes to the Storage first;
-- the function writes the row.
-- ---------------------------------------------------------------------------

create function public.add_photo(p_establishment_id uuid, p_photo jsonb)
returns table (photo_id uuid, replaced_paths text[])
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_photo_actor(
    p_establishment_id,
    (p_photo ->> 'kind')::public.photo_kind,
    nullif(p_photo ->> 'staff_member_id', '')::uuid
  );
  return query select * from private.apply_photo(p_establishment_id, p_photo - 'key', (select auth.uid()), 'app');
end;
$$;

-- Description, title, tag and, in the portfolio, the service (same rule).
create function public.update_photo(p_photo_id uuid, p_fields jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.catalog_photos;
  v_service uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_photo from public.catalog_photos p where p.id = p_photo_id and p.deleted_at is null for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_photo_actor(v_photo.establishment_id, v_photo.kind, v_photo.staff_member_id);
  v_service := case when p_fields ? 'service_id' then nullif(p_fields ->> 'service_id', '')::uuid else v_photo.service_id end;
  if v_photo.kind = 'portfolio' and v_service is distinct from v_photo.service_id then
    if v_service is null then
      raise exception 'portfolio_service_required';
    end if;
    if not private.staff_does_service(v_photo.staff_member_id, v_service) then
      raise exception 'portfolio_service_not_done';
    end if;
  end if;
  update public.catalog_photos
  set description = case when p_fields ? 'description'
      then private.clean_text(p_fields ->> 'description', 150, 'description') else description end,
    title = case when kind = 'portfolio' and p_fields ? 'title'
      then coalesce(private.clean_text(p_fields ->> 'title', 40, 'title'), title) else title end,
    tag = case when p_fields ? 'tag' then private.clean_text(p_fields ->> 'tag', 16, 'tag') else tag end,
    service_id = case when kind = 'portfolio' then v_service else service_id end
  where id = p_photo_id;
end;
$$;

-- The order of the gallery (FR-032) or of her portfolio: exactly its live
-- photos.
create function public.reorder_photos(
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

-- Soft delete; returns both versions for the caller to delete from the
-- Storage right after (FR-037).
create function private.delete_photo_row(p_photo_id uuid)
returns text[]
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_path text;
begin
  -- A photo the admin took down is never deleted from under her (the
  -- import skips it too).
  update public.catalog_photos set deleted_at = now()
  where id = p_photo_id and deleted_at is null and taken_down_at is null
  returning path into v_path;
  return case when v_path is null then '{}'::text[] else array[v_path, private.small_path(v_path)] end;
end;
$$;

create function public.delete_photo(p_photo_id uuid)
returns text[]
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
  select * into v_photo from public.catalog_photos p where p.id = p_photo_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_photo_actor(v_photo.establishment_id, v_photo.kind, v_photo.staff_member_id);
  if v_photo.taken_down_at is not null then
    raise exception 'taken_down';
  end if;
  return private.delete_photo_row(p_photo_id);
end;
$$;

-- The files of deleted photos that may still be in the Storage, for the
-- clean-up (the owner and the admin).
create function public.list_replaced_media(p_establishment_id uuid)
returns table (photo_id uuid, path text, bucket text)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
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
  return query
  select p.id, v.path, case when p.taken_down_at is null then 'catalog-media' else 'catalog-held' end
  from public.catalog_photos p
  cross join lateral (values (p.path), (private.small_path(p.path))) as v (path)
  where p.establishment_id = p_establishment_id and p.deleted_at is not null
  order by p.id, v.path;
end;
$$;

grant execute on function public.add_photo(uuid, jsonb) to authenticated;
grant execute on function public.update_photo(uuid, jsonb) to authenticated;
grant execute on function public.reorder_photos(uuid, public.photo_kind, uuid[], uuid) to authenticated;
grant execute on function public.delete_photo(uuid) to authenticated;
grant execute on function public.list_replaced_media(uuid) to authenticated;

-- Files in catalog-media that no photo row references, older than
-- p_older_than: a failed import, or an upload that never became a photo.
-- The admin tool's reconcile deletes them (SQL cannot delete Storage files
-- on the hosted project), run at least once a day so nothing stays more than
-- 24 hours (FR-037); an Edge Function with a schedule can take this over when
-- the Negócios app uploads (ADR-0028). Niche images are not listed.
create function public.admin_list_unregistered_media(p_older_than interval default interval '1 hour')
returns table (bucket text, name text, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_platform_admin();
  return query
  select o.bucket_id, o.name, o.created_at
  from storage.objects o
  where o.bucket_id = 'catalog-media'
    and o.name not like 'niches/%'
    and o.created_at < now() - coalesce(p_older_than, interval '1 hour')
    and not exists (
      select 1 from public.catalog_photos p
      where p.deleted_at is null and p.path = regexp_replace(o.name, '\.sm\.jpg$', '.jpg')
    )
  order by o.created_at, o.name;
end;
$$;

grant execute on function public.admin_list_unregistered_media(interval) to authenticated;

-- Files in catalog-media of salons that are closed (a closed salon never
-- opens again, spec 001): the reconcile deletes them too, so closing a draft
-- never keeps public files around (security re-check, finding A). Their rows
-- stay, as the salon's history. Not listed: catalog-held, which is private,
-- and the files of photos the admin took down, which go there.
create function public.admin_list_closed_media()
returns table (bucket text, name text, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_platform_admin();
  return query
  select o.bucket_id, o.name, o.created_at
  from public.establishments e
  join storage.objects o
    on o.bucket_id = 'catalog-media'
    and o.name collate "C" >= (e.id::text || '/') collate "C"
    and o.name collate "C" < (e.id::text || '0') collate "C"
  where e.status = 'closed'
    and not exists (
      select 1 from public.catalog_photos p
      where p.taken_down_at is not null and p.path = regexp_replace(o.name, '\.sm\.jpg$', '.jpg')
    )
  order by o.created_at, o.name;
end;
$$;

grant execute on function public.admin_list_closed_media() to authenticated;

-- What the admin tool's reconcile does with each catalog file, in both
-- buckets (contracts/import.md, "Conferência"; FR-037). One action per
-- file, read against its photo row (a path belongs to one row):
-- - delete: no row and older than p_older_than (admin_list_unregistered_media)
--   or of a closed salon (admin_list_closed_media); a deleted photo; a photo
--   of a closed salon;
-- - hold: a photo taken down whose file is still public (copy it to
--   catalog-held, then delete it from catalog-media);
-- - release: a published photo whose file is in catalog-held (copy it back,
--   then delete it from catalog-held);
-- - missing: a version of a published photo of an open salon that is in no
--   bucket (reported, never fixed).
-- A photo taken down is never deleted here: its file stays in catalog-held.
-- Niche images are left alone.
create function public.admin_plan_media_reconcile(p_older_than interval default interval '1 hour')
returns table (action text, bucket text, name text, reason text)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_platform_admin();
  return query
  select x.action, x.bucket_id, x.name, x.reason
  from (
    select o.bucket_id, o.name,
      case
        when p.id is null then
          case when e.status = 'closed' or o.created_at < now() - coalesce(p_older_than, interval '1 hour')
            then 'delete' end
        when p.taken_down_at is not null then
          case when o.bucket_id = 'catalog-media' then 'hold' end
        when p.deleted_at is not null or e.status = 'closed' then 'delete'
        when o.bucket_id = 'catalog-held' then 'release'
      end as action,
      case
        when p.id is null and e.status = 'closed' then 'closed_establishment'
        when p.id is null then 'unregistered'
        when p.taken_down_at is not null then 'taken_down'
        when p.deleted_at is not null then 'deleted_photo'
        when e.status = 'closed' then 'closed_establishment'
        else 'restored'
      end as reason
    from storage.objects o
    left join public.establishments e on e.id = private.media_establishment_id(o.name)
    left join public.catalog_photos p on p.path = regexp_replace(o.name, '\.sm\.jpg$', '.jpg')
    where o.bucket_id in ('catalog-media', 'catalog-held') and o.name not like 'niches/%'
  ) x
  where x.action is not null
  union all
  select 'missing', 'catalog-media', v.name, 'no_file'
  from public.catalog_photos p
  join public.establishments e on e.id = p.establishment_id and e.status <> 'closed'
  cross join lateral (values (p.path), (private.small_path(p.path))) as v (name)
  where p.deleted_at is null and p.taken_down_at is null
    and not exists (
      select 1 from storage.objects o
      where o.bucket_id in ('catalog-media', 'catalog-held') and o.name = v.name
    )
  order by 1, 2, 3;
end;
$$;

grant execute on function public.admin_plan_media_reconcile(interval) to authenticated;
