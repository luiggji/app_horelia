-- Spec 007 (favorites and reviews), migration M3: the review of a completed
-- visit, its photos and the declaration that came with them, the rating of
-- a place recounted in the same transaction, the queue of files that must
-- leave the storage, the two buckets and what the app of the client calls
-- to review (contracts/rpc-cliente.md, "Avaliar"). No table has a policy or
-- a grant for the API roles: every read and write goes through functions,
-- so the author's account never leaves a public read by construction
-- (contracts/policies.md). US-072, US-073; FR-010 to FR-012, FR-014 to
-- FR-019, FR-021, FR-041, FR-044; research R2 to R4, R6, R11, R12, R16.

-- ---------------------------------------------------------------------------
-- reviews
-- ---------------------------------------------------------------------------

-- Highlights known, without repetition, at most five (data-model.md).
create function private.review_highlights_valid(p_highlights public.review_highlight[])
returns boolean
language sql
immutable
set search_path = ''
as $$
  select cardinality(p_highlights) <= 5
    and cardinality(p_highlights) = (select count(distinct h) from unnest(p_highlights) as h);
$$;

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  appointment_id uuid not null,
  -- Null after the deletion of the account; never in a public read (FR-039).
  author_profile_id uuid references public.profiles (id) on delete set null,
  -- Frozen when sent: "Juliana M."; "Cliente da Horélia" after the deletion.
  author_name text not null,
  rating smallint not null,
  highlights public.review_highlight[] not null default '{}',
  body text,
  service_names text[] not null,
  niche_codes text[] not null,
  status public.review_status not null default 'published',
  published_at timestamptz not null default now(),
  -- The review that took its place (answer 2). Deferred: submit_review moves
  -- the old one to replaced before the new one is written, to keep a single
  -- live review per author and salon at every moment.
  replaced_by_review_id uuid references public.reviews (id) on delete set null deferrable initially deferred,
  status_changed_at timestamptz,
  taken_down_reason text,
  taken_down_by uuid references public.profiles (id),
  -- Idempotency of the send (rule 13); null after the deletion of the account.
  request_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint reviews_appointment_key unique (appointment_id),
  constraint reviews_establishment_id_key unique (establishment_id, id),
  constraint reviews_appointment_fkey foreign key (establishment_id, appointment_id)
    references public.appointments (establishment_id, id),
  constraint reviews_author_name_length check (char_length(author_name) between 1 and 60),
  constraint reviews_rating_range check (rating between 1 and 5),
  constraint reviews_highlights_valid check (private.review_highlights_valid(highlights)),
  constraint reviews_body_length check (body is null or (char_length(body) between 1 and 500 and body = btrim(body))),
  constraint reviews_taken_down_reason_length check (char_length(taken_down_reason) between 10 and 300),
  -- A review taken down keeps the reason of the admin; it also keeps it while
  -- cancelled by a no show, so that the salon going back to "concluído"
  -- returns it taken down, never published (M4).
  constraint reviews_taken_down_pair check (
    (status <> 'taken_down' or taken_down_reason is not null)
    and (taken_down_reason is null or status in ('taken_down', 'cancelled_no_show'))
  ),
  -- Only a replaced review points to another. The pointer goes null when the
  -- author deletes the review that replaced it; the old one stays replaced.
  constraint reviews_replaced_pair check (status = 'replaced' or replaced_by_review_id is null)
);

comment on table public.reviews is
  'Reviews of completed visits (spec 007). Written only by the functions of the spec; '
  'no API role reads the table, so author_profile_id never leaves a public read (FR-039).';

-- At most one live review per account and salon (FR-011).
create unique index reviews_one_live_per_author on public.reviews (establishment_id, author_profile_id)
  where status = 'published' and author_profile_id is not null;
create unique index reviews_request_key on public.reviews (author_profile_id, request_id);
create index reviews_public_idx on public.reviews (establishment_id, published_at desc, id) where status = 'published';
create index reviews_author_idx on public.reviews (author_profile_id);
create index reviews_replaced_by_idx on public.reviews (replaced_by_review_id) where replaced_by_review_id is not null;

create trigger reviews_set_updated_at
  before update on public.reviews
  for each row execute function private.set_updated_at();

-- There is no edit (answer 2): the content and the place never change. Only
-- the deletion of the account changes the author's columns, and the status
-- moves only by the pairs of data-model.md.
create function private.reviews_guard_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.establishment_id <> old.establishment_id
    or new.appointment_id <> old.appointment_id
    or new.rating <> old.rating
    or new.highlights <> old.highlights
    or new.body is distinct from old.body
    or new.service_names <> old.service_names
    or new.niche_codes <> old.niche_codes
    or new.published_at <> old.published_at
    or new.created_at <> old.created_at then
    raise exception 'frozen_column';
  end if;
  if (new.author_name <> old.author_name
      or new.author_profile_id is distinct from old.author_profile_id
      or new.request_id is distinct from old.request_id)
    and coalesce(current_setting('horelia.erasure', true), '') <> 'on' then
    raise exception 'frozen_column';
  end if;
  if new.status is distinct from old.status
    and old.status::text || '>' || new.status::text not in (
      'published>replaced',
      'published>cancelled_no_show',
      'taken_down>cancelled_no_show',
      'cancelled_no_show>published',
      'cancelled_no_show>replaced',
      'cancelled_no_show>taken_down',
      'published>taken_down',
      'taken_down>published',
      'taken_down>replaced'
    ) then
    raise exception 'invalid_status_transition';
  end if;
  if new.status is distinct from old.status then
    new.status_changed_at := now();
  end if;
  return new;
end;
$$;

create trigger reviews_guard_change
  before update on public.reviews
  for each row execute function private.reviews_guard_change();

-- ---------------------------------------------------------------------------
-- review_photos and review_photo_authorizations
-- ---------------------------------------------------------------------------

create table public.review_photos (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  review_id uuid not null,
  position smallint not null,
  -- "<uuid v4>.jpg" at the root of review-media; the small version is the
  -- same name with .sm.jpg. No account nor salon in the name (FR-039).
  path text not null,
  width int not null,
  height int not null,
  byte_size int not null,
  taken_down_at timestamptz,
  taken_down_reason text,
  -- Where the database wants the two files: true while the photo is off the
  -- air (taken down alone, its review not published, its salon not approved),
  -- so they sit in the private review-held (security review, finding 1).
  held boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint review_photos_review_fkey foreign key (establishment_id, review_id)
    references public.reviews (establishment_id, id) on delete cascade,
  constraint review_photos_path_key unique (path),
  constraint review_photos_position_key unique (review_id, position),
  constraint review_photos_position_range check (position between 1 and 3),
  constraint review_photos_path_format check (
    path ~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$'
  ),
  constraint review_photos_width_range check (width between 1 and 2048),
  constraint review_photos_height_range check (height between 1 and 2048),
  constraint review_photos_byte_size_range check (byte_size between 1 and 5242880),
  constraint review_photos_taken_down_reason_length check (char_length(taken_down_reason) between 10 and 300),
  constraint review_photos_taken_down_pair check ((taken_down_at is null) = (taken_down_reason is null))
);

create index review_photos_establishment_idx on public.review_photos (establishment_id);

create trigger review_photos_set_updated_at
  before update on public.review_photos
  for each row execute function private.set_updated_at();

-- "Tenho autorização…": one per review with photos, never changed
-- (constitution VII; like photo_authorizations of spec 004).
create table public.review_photo_authorizations (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  review_id uuid not null,
  declared_by uuid not null references public.profiles (id),
  statement_version text not null,
  photo_count smallint not null,
  declared_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint review_photo_authorizations_review_fkey foreign key (establishment_id, review_id)
    references public.reviews (establishment_id, id) on delete cascade,
  constraint review_photo_authorizations_review_key unique (review_id),
  constraint review_photo_authorizations_statement_version_length check (char_length(statement_version) between 1 and 20),
  constraint review_photo_authorizations_photo_count_range check (photo_count between 1 and 3)
);

create index review_photo_authorizations_establishment_idx on public.review_photo_authorizations (establishment_id);
create index review_photo_authorizations_declared_by_idx on public.review_photo_authorizations (declared_by);

create function private.review_photo_authorizations_refuse_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  raise exception 'frozen_column';
end;
$$;

create trigger review_photo_authorizations_refuse_change
  before update on public.review_photo_authorizations
  for each row execute function private.review_photo_authorizations_refuse_change();

-- ---------------------------------------------------------------------------
-- establishment_ratings: the rating of a place, recounted in the same
-- transaction as each change (FR-027, FR-028). Out of establishments, which
-- the owner edits directly (research R6).
-- ---------------------------------------------------------------------------

create table public.establishment_ratings (
  establishment_id uuid primary key references public.establishments (id),
  live_count int not null default 0,
  rating_sum int not null default 0,
  -- How many of 5, 4, 3, 2 and 1 stars, in this order.
  star_counts int[] not null default '{0,0,0,0,0}',
  -- {"punctuality": 32, ...}, of the live reviews only (FR-026a).
  highlight_counts jsonb not null default '{}',
  average numeric(2, 1) generated always as (round(rating_sum::numeric / nullif(live_count, 0), 1)) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint establishment_ratings_counts check (live_count >= 0 and rating_sum >= 0 and cardinality(star_counts) = 5)
);

create trigger establishment_ratings_set_updated_at
  before update on public.establishment_ratings
  for each row execute function private.set_updated_at();

-- Recounts the live reviews of a salon (the volume of the beta allows it;
-- no drift of a running sum).
create function private.refresh_establishment_rating(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.establishment_ratings as r (establishment_id, live_count, rating_sum, star_counts, highlight_counts)
  select p_establishment_id,
    count(v.id)::int,
    coalesce(sum(v.rating), 0)::int,
    array[
      count(v.id) filter (where v.rating = 5), count(v.id) filter (where v.rating = 4),
      count(v.id) filter (where v.rating = 3), count(v.id) filter (where v.rating = 2),
      count(v.id) filter (where v.rating = 1)
    ]::int[],
    coalesce((
      select jsonb_object_agg(h.code, h.n)
      from (
        select x.h::text as code, count(*)::int as n
        from public.reviews y cross join unnest(y.highlights) as x (h)
        where y.establishment_id = p_establishment_id and y.status = 'published'
        group by x.h
      ) as h
    ), '{}'::jsonb)
  from public.reviews v
  where v.establishment_id = p_establishment_id and v.status = 'published'
  on conflict (establishment_id) do update
  set live_count = excluded.live_count,
    rating_sum = excluded.rating_sum,
    star_counts = excluded.star_counts,
    highlight_counts = excluded.highlight_counts;
end;
$$;

create function private.reviews_refresh_rating()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then
    return null;
  end if;
  perform private.refresh_establishment_rating(coalesce(new.establishment_id, old.establishment_id));
  return null;
end;
$$;

create trigger reviews_refresh_rating
  after insert or delete or update of status on public.reviews
  for each row execute function private.reviews_refresh_rating();

-- The history (rule 9; FR-035): the situation, the rating and the reason,
-- never the text nor the name of the author. A row written by the author
-- herself, or by the deletion of her account, keeps no actor id, and no row
-- names the visit: nothing in audit_log leads from a review back to the
-- account of its author (security review, finding 8). Anyone else (the
-- salon correcting a visit, the admin) keeps the id and the capacity.
create function private.write_review_audit(
  p_review public.reviews,
  p_action text,
  p_old jsonb,
  p_new jsonb
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_erasure boolean := coalesce(current_setting('horelia.erasure', true), '') = 'on';
begin
  if v_actor is null or v_erasure or v_actor = p_review.author_profile_id then
    insert into public.audit_log (establishment_id, actor_id, actor_capacity, action, table_name, record_id, old_data, new_data, reason)
    values (
      p_review.establishment_id, null,
      case when v_actor is null or v_erasure then 'system' else 'self' end,
      p_action, 'reviews', p_review.id, p_old, p_new, nullif(current_setting('horelia.audit_reason', true), '')
    );
  else
    perform private.write_audit(p_review.establishment_id, p_action, 'reviews', p_review.id, p_old, p_new);
  end if;
end;
$$;

create function private.reviews_audit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_review_audit(new, 'review.created', null,
      jsonb_build_object('status', new.status, 'rating', new.rating));
  elsif tg_op = 'DELETE' then
    perform private.write_review_audit(old, 'review.deleted',
      jsonb_build_object('status', old.status, 'rating', old.rating), null);
  elsif new.status is distinct from old.status then
    perform private.write_review_audit(new, 'review.status_changed',
      jsonb_build_object('status', old.status),
      jsonb_strip_nulls(jsonb_build_object(
        'status', new.status, 'taken_down_reason', new.taken_down_reason, 'replaced_by_review_id', new.replaced_by_review_id
      )));
  elsif new.author_profile_id is distinct from old.author_profile_id then
    perform private.write_review_audit(new, 'review.author_erased', null, null);
  end if;
  return null;
end;
$$;

create trigger reviews_audit
  after insert or update or delete on public.reviews
  for each row execute function private.reviews_audit();

-- ---------------------------------------------------------------------------
-- The queue of storage jobs on the files of the reviews (research R12;
-- security review, finding 1), emptied by the Edge Function account-cleanup
-- with the service role (M8). One row per file and action:
-- - delete: the file leaves `bucket` (a photo row went: the author deleted,
--   the review was replaced, the account was deleted; an orphan);
-- - hold: the file moves from review-media to review-held (its photo went off
--   the air for a reason that can be undone);
-- - release: the file moves back from review-held to review-media.
-- A file that is not where the job expects counts as done, so the job is the
-- same whether the admin tool already moved it or not. The jobs of one file
-- run in order (the claim hands over only the oldest unfinished one).
-- ---------------------------------------------------------------------------

create table private.review_media_purges (
  id uuid primary key default gen_random_uuid(),
  seq bigint generated always as identity,
  action text not null default 'delete',
  -- Where the file is expected: the bucket to delete from, or to move from.
  bucket text not null,
  -- Where a hold or a release puts it; null for a delete.
  target_bucket text,
  name text not null,
  reason text not null,
  attempts smallint not null default 0,
  next_attempt_at timestamptz not null default now(),
  done_at timestamptz,
  last_error_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint review_media_purges_action check (action in ('delete', 'hold', 'release')),
  constraint review_media_purges_bucket check (bucket in ('review-media', 'review-held')),
  constraint review_media_purges_target check (
    (action = 'delete' and target_bucket is null)
    or (action = 'hold' and bucket = 'review-media' and target_bucket = 'review-held')
    or (action = 'release' and bucket = 'review-held' and target_bucket = 'review-media')
  ),
  constraint review_media_purges_reason check (reason in (
    'deleted', 'replaced', 'account_deleted', 'orphan', 'no_show_expired', 'off_air', 'back_on_air'
  )),
  constraint review_media_purges_error_code check (last_error_code ~ '^[a-z0-9_]{1,40}$')
);

create unique index review_media_purges_pending_key on private.review_media_purges (bucket, name, action)
  where done_at is null;
create index review_media_purges_due_idx on private.review_media_purges (next_attempt_at) where done_at is null;
create index review_media_purges_name_idx on private.review_media_purges (name, seq) where done_at is null;

create trigger review_media_purges_set_updated_at
  before update on private.review_media_purges
  for each row execute function private.set_updated_at();

alter table private.review_media_purges enable row level security;

-- Enqueues one action on both versions of a photo (p_path and its .sm). A
-- hold or a release not yet claimed that the new action makes pointless is
-- closed as superseded; a pending delete wins over a hold or a release.
create function private.enqueue_review_media_job(p_path text, p_action text, p_reason text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_names text[] := array[p_path, private.small_path(p_path)];
begin
  if p_action <> 'delete' and exists (
    select 1 from private.review_media_purges q where q.name = any (v_names) and q.action = 'delete' and q.done_at is null
  ) then
    return;
  end if;
  update private.review_media_purges q
  set done_at = now(), last_error_code = 'superseded'
  where q.name = any (v_names) and q.done_at is null and q.attempts = 0
    and q.action in ('hold', 'release') and q.action <> p_action;
  insert into private.review_media_purges (action, bucket, target_bucket, name, reason)
  select p_action, b.bucket, b.target, n, p_reason
  from unnest(v_names) as n
  cross join (
    select 'review-media' as bucket, null::text as target where p_action = 'delete'
    union all select 'review-held', null where p_action = 'delete'
    union all select 'review-media', 'review-held' where p_action = 'hold'
    union all select 'review-held', 'review-media' where p_action = 'release'
  ) as b
  on conflict (bucket, name, action) where done_at is null do nothing;
end;
$$;

-- Both versions of a photo leave both buckets (a photo off the air sits in
-- review-held). The reason comes from the step that deletes the rows.
create function private.enqueue_review_media_purge(p_path text, p_reason text)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.enqueue_review_media_job(p_path, 'delete', p_reason);
$$;

-- Whether a photo is on the air: not taken down alone, its review published,
-- its salon approved (FR-014, FR-018).
create function private.review_photo_on_air(p_photo public.review_photos)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_photo.taken_down_at is null and exists (
    select 1 from public.reviews r join public.establishments e on e.id = r.establishment_id
    where r.id = p_photo.review_id and r.status = 'published' and e.status = 'approved'
  );
$$;

-- Moves the files of the photos of a review (or of one photo) to where they
-- must be now: held while off the air, released when back. Only a change of
-- state enqueues a job, so calling it again does nothing.
create function private.sync_review_photos(p_review_id uuid, p_photo_id uuid default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.review_photos;
  v_held boolean;
begin
  for v_photo in
    select * from public.review_photos p
    where (p.review_id = p_review_id or p.id = p_photo_id) for update
  loop
    v_held := not private.review_photo_on_air(v_photo);
    if v_held is distinct from v_photo.held then
      update public.review_photos set held = v_held where id = v_photo.id;
      perform private.enqueue_review_media_job(v_photo.path,
        case when v_held then 'hold' else 'release' end,
        case when v_held then 'off_air' else 'back_on_air' end);
    end if;
  end loop;
end;
$$;

create function private.review_photos_sync()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.sync_review_photos(null, new.id);
  return null;
end;
$$;

-- A photo born off the air (the salon suspended at the send) and a photo
-- taken down or restored alone by the admin.
create trigger review_photos_sync
  after insert or update of taken_down_at on public.review_photos
  for each row execute function private.review_photos_sync();

create function private.reviews_sync_photos()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.sync_review_photos(new.id);
  return null;
end;
$$;

create function private.establishments_sync_review_photos()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review uuid;
begin
  for v_review in
    select distinct p.review_id from public.review_photos p where p.establishment_id = new.id
  loop
    perform private.sync_review_photos(v_review);
  end loop;
  return null;
end;
$$;

-- The salon suspended, closed or approved again.
create trigger establishments_sync_review_photos
  after update of status on public.establishments
  for each row
  when (old.status is distinct from new.status)
  execute function private.establishments_sync_review_photos();

-- Names of photos that went (security review, finding 2): never accepted
-- again, so a name whose files are on their way out of the storage, or
-- already gone, never comes back to the air with another file or none.
create table private.review_media_retired_names (
  name text primary key,
  retired_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table private.review_media_retired_names enable row level security;

-- Whether a name (large or small version) may not be used by a new photo: a
-- photo row has it, it was retired, or a delete of its files is pending.
create function private.review_media_name_taken(p_object_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.review_photos r where r.path = v.base)
    or exists (select 1 from private.review_media_retired_names x where x.name = v.base)
    or exists (
      select 1 from private.review_media_purges q
      where q.name in (v.base, private.small_path(v.base)) and q.action = 'delete' and q.done_at is null
    )
  from (select regexp_replace(p_object_name, '\.sm\.jpg$', '.jpg') as base) as v;
$$;

create function private.review_photos_purge()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into private.review_media_retired_names (name) values (old.path) on conflict (name) do nothing;
  perform private.enqueue_review_media_purge(
    old.path, coalesce(nullif(current_setting('horelia.review_purge_reason', true), ''), 'deleted')
  );
  return null;
end;
$$;

create trigger review_photos_purge
  after delete on public.review_photos
  for each row execute function private.review_photos_purge();

-- A replaced review loses its photos (research R12): only the live one shows
-- them, and the old card says only "Substituída…".
create function private.reviews_enqueue_photo_purge()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform set_config('horelia.review_purge_reason', 'replaced', true);
  delete from public.review_photos p where p.review_id = new.id;
  perform set_config('horelia.review_purge_reason', '', true);
  return null;
end;
$$;

-- Taken down, cancelled by a no show, restored, back from "faltou": the
-- files follow (named after reviews_enqueue_photo_purge, so a replaced
-- review has no photo left to move).
create trigger reviews_sync_photos
  after update of status on public.reviews
  for each row
  when (old.status is distinct from new.status)
  execute function private.reviews_sync_photos();

create trigger reviews_enqueue_photo_purge
  after update of status on public.reviews
  for each row
  when (new.status = 'replaced' and old.status is distinct from new.status)
  execute function private.reviews_enqueue_photo_purge();

-- RLS on, no policy and no grant to anon or authenticated (FR-041).
alter table public.reviews enable row level security;
alter table public.review_photos enable row level security;
alter table public.review_photo_authorizations enable row level security;
alter table public.establishment_ratings enable row level security;
revoke all on public.reviews, public.review_photos, public.review_photo_authorizations, public.establishment_ratings
  from anon, authenticated;

-- ---------------------------------------------------------------------------
-- Buckets (data-model.md, "Buckets"): review-media is public by an address
-- nobody can guess, like catalog-media; review-held keeps what the admin
-- took down. Only the two versions the app makes, in JPEG, up to 5 MB.
-- ---------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('review-media', 'review-media', true, 5242880, array['image/jpeg']),
  ('review-held', 'review-held', false, 5242880, array['image/jpeg'])
on conflict (id) do nothing;

-- The name of a file of a review: a random uuid v4, the large version or the
-- small one, at the root.
create function private.is_review_media_name(p_object_name text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(p_object_name ~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}(\.sm)?\.jpg$', false);
$$;

-- Upload by the client (insert policy): the name, an active account with the
-- complete sign-up, a name no photo row ever used (nobody swaps a photo at
-- its address; finding 2), and a brake against abuse, not a rule of the
-- product: at most 18 files of the account without a review in 24 hours (3
-- photos, 2 versions, 3 tries). The profile is locked for share, so the
-- deletion of the account and an upload go one after the other, and the
-- per-account lock serializes the checks; both hold until the end of the
-- transaction that writes the object (security review, findings 4 and 9).
--
-- What the database cannot close (security review, findings 4 and 5): the
-- Storage API runs this check inside a savepoint it rolls back and writes
-- the object afterwards, so the locks above end with the savepoint, and
-- uploads in parallel through the API can pass the brake by the number in
-- flight (20 of 25 in the review). The bucket keeps the type (image/jpeg
-- only) and the size (5 MB); the content of the file is not read here: a
-- file declared image/jpeg is served as image/jpeg. Left to the app (it
-- encodes the JPEG itself) and, if abuse shows up, to the clean-up function
-- (check the first bytes FF D8 FF) and the CDN (X-Content-Type-Options:
-- nosniff).
create function private.can_upload_review_media(p_object_name text, p_metadata jsonb default null)
returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null or not private.is_review_media_name(p_object_name) then
    return false;
  end if;
  -- The bucket allows JPEG only; a declared type other than it is refused
  -- here too.
  if coalesce(p_metadata ->> 'mimetype', 'image/jpeg') <> 'image/jpeg' then
    return false;
  end if;
  perform 1 from public.profiles p
  where p.id = v_uid and p.deleted_at is null and p.full_name is not null and p.phone_e164 is not null
  for share;
  if not found then
    return false;
  end if;
  if private.review_media_name_taken(p_object_name) then
    return false;
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('review-media-upload:' || v_uid::text, 0));
  return (
    select count(*) from storage.objects o
    where o.bucket_id = 'review-media'
      and o.owner_id = v_uid::text
      and o.created_at > now() - interval '24 hours'
      and not exists (
        select 1 from public.review_photos r where r.path = regexp_replace(o.name, '\.sm\.jpg$', '.jpg')
      )
  ) < 18;
end;
$$;

-- No update policy: no file is ever overwritten. No policy for anon:
-- visitors open files by address and never list. The client has no select
-- nor delete: a file she forgets leaves by the daily clean-up (M8).
create policy review_media_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'review-media' and private.can_upload_review_media(name, metadata));

-- The admin puts back the two versions of a photo she restores (moved to
-- review-held by the tool while taken down), under the name the photo row
-- keeps, which the policy of the client refuses on purpose.
create policy review_media_insert_admin on storage.objects
  for insert to authenticated
  with check (bucket_id = 'review-media' and (select private.is_platform_admin()));

create policy review_media_select on storage.objects
  for select to authenticated
  using (bucket_id = 'review-media' and (select private.is_platform_admin()));

create policy review_media_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'review-media' and (select private.is_platform_admin()));

create policy review_held_select on storage.objects
  for select to authenticated
  using (bucket_id = 'review-held' and (select private.is_platform_admin()));

create policy review_held_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'review-held' and (select private.is_platform_admin()));

create policy review_held_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'review-held' and (select private.is_platform_admin()));

-- ---------------------------------------------------------------------------
-- Internal functions (data-model.md, "Funções internas novas")
-- ---------------------------------------------------------------------------

-- The end of the 30th day after the day of the visit, in the time zone of
-- the salon (FR-010; Edge Case "Fuso"): the start of the 31st local day.
create function private.review_deadline(p_appointment public.appointments)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select private.local_day_start(private.local_date(p_appointment.starts_at, e.timezone) + 31, e.timezone)
  from public.establishments e
  where e.id = p_appointment.establishment_id;
$$;

-- ok, or why this account cannot review this visit now. A suspended salon
-- is ok (the review waits out of the public reads); a closed one is not
-- (FR-014). Another account's visit answers like one that does not exist.
create function private.review_eligibility(p_appointment_id uuid, p_profile_id uuid, p_now timestamptz)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_appointment public.appointments;
begin
  select * into v_appointment from public.appointments a
  where a.id = p_appointment_id and a.client_profile_id = p_profile_id;
  if v_appointment.id is null then
    return 'not_found';
  end if;
  if exists (select 1 from public.reviews r where r.appointment_id = p_appointment_id) then
    return 'review_already_exists';
  end if;
  if v_appointment.status <> 'completed'
    or exists (select 1 from public.establishments e where e.id = v_appointment.establishment_id and e.status = 'closed') then
    return 'review_not_allowed';
  end if;
  if p_now >= private.review_deadline(v_appointment) then
    return 'review_window_closed';
  end if;
  return 'ok';
end;
$$;

-- "Juliana M.": the first name and the initial of the last surname with a
-- dot; only the first name when there is no surname (answer 4).
create function private.review_author_name(p_profile_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    case
      when cardinality(w) = 0 then null
      when cardinality(w) = 1 then left(w[1], 60)
      else left(w[1], 57) || ' ' || upper(left(w[cardinality(w)], 1)) || '.'
    end,
    'Cliente da Horélia'
  )
  from (
    select array(
      select x from regexp_split_to_table(btrim(coalesce(p.full_name, '')), '\s+') as x where x <> ''
    ) as w
    from (select 1) as one
    left join public.profiles p on p.id = p_profile_id
  ) as names;
$$;

-- "JM" for "Juliana M.", for the circle of the author.
create function private.review_initials(p_author_name text)
returns text
language sql
immutable
set search_path = ''
as $$
  select nullif(string_agg(upper(left(x, 1)), '' order by n), '')
  from regexp_split_to_table(btrim(p_author_name), '\s+') with ordinality as t (x, n)
  where n <= 2 and x <> '';
$$;

-- The photos of a review. p_live_only: only the ones not taken down, without
-- their ids (the public read).
create function private.review_photos_json(p_review_id uuid, p_live_only boolean)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(
    case when p_live_only then jsonb_build_object(
      'path', p.path, 'small_path', private.small_path(p.path), 'width', p.width, 'height', p.height
    ) else jsonb_build_object(
      'id', p.id, 'path', p.path, 'small_path', private.small_path(p.path), 'width', p.width, 'height', p.height,
      'taken_down', p.taken_down_at is not null
    ) end
    order by p.position), '[]'::jsonb)
  from public.review_photos p
  where p.review_id = p_review_id
    -- The public read never gives the address of a file that is held, or
    -- still on its way back from review-held.
    and (not p_live_only or (p.taken_down_at is null and not p.held and not exists (
      select 1 from private.review_media_purges q where q.name = p.path and q.action = 'release' and q.done_at is null
    )));
$$;

-- A review for each audience: 'author' (the client who wrote it), 'public'
-- (anyone) and 'salon' (the team). 'public' and 'salon' never carry
-- author_profile_id; 'public' carries neither the visit nor the photos taken
-- down. The reply of the salon and the request for analysis come with M6.
create function private.review_json(p_review public.reviews, p_audience text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_review.id is null then
    return null;
  end if;
  if p_audience = 'author' then
    return jsonb_build_object(
      'id', p_review.id,
      'appointment_id', p_review.appointment_id,
      'status', p_review.status,
      'rating', p_review.rating,
      'highlights', to_jsonb(p_review.highlights),
      'body', p_review.body,
      'author_name', p_review.author_name,
      'service_names', to_jsonb(p_review.service_names),
      'photos', private.review_photos_json(p_review.id, false),
      'published_at', p_review.published_at,
      'replaced_review_id', (
        select r.id from public.reviews r where r.replaced_by_review_id = p_review.id
        order by r.published_at desc, r.id limit 1
      ),
      'taken_down_reason', p_review.taken_down_reason,
      'replaced_by_published_at', (
        select r.published_at from public.reviews r where r.id = p_review.replaced_by_review_id
      ),
      'reply', null
    );
  elsif p_audience = 'public' then
    return jsonb_build_object(
      'id', p_review.id,
      'author_name', p_review.author_name,
      'initials', private.review_initials(p_review.author_name),
      'published_at', p_review.published_at,
      'service_names', to_jsonb(p_review.service_names),
      'rating', p_review.rating,
      'highlights', to_jsonb(p_review.highlights),
      'body', p_review.body,
      'photos', private.review_photos_json(p_review.id, true),
      'reply', null
    );
  elsif p_audience = 'salon' then
    return jsonb_build_object(
      'id', p_review.id,
      'author_name', p_review.author_name,
      'initials', private.review_initials(p_review.author_name),
      'published_at', p_review.published_at,
      'service_names', to_jsonb(p_review.service_names),
      'rating', p_review.rating,
      'highlights', to_jsonb(p_review.highlights),
      'body', p_review.body,
      'photos', private.review_photos_json(p_review.id, false),
      'status', p_review.status,
      'taken_down_reason', p_review.taken_down_reason,
      'reply', null
    );
  end if;
  raise exception 'invalid_audience';
end;
$$;

-- ---------------------------------------------------------------------------
-- For the app of the client (authenticated). Every rule with a clock is in a
-- private function with p_now; the public one passes now().
-- ---------------------------------------------------------------------------

-- What CLI-44 needs to open by itself from a link (rule 15). Never refuses by
-- state: answers the state, and the screen shows the right case.
create function private.get_review_context_at(p_appointment_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_appointment public.appointments;
  v_establishment public.establishments;
  v_review public.reviews;
  v_state text;
begin
  perform private.assert_profile_active(v_uid);
  select * into v_appointment from public.appointments a
  where a.id = p_appointment_id and a.client_profile_id = v_uid;
  if v_appointment.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select * into v_establishment from public.establishments e where e.id = v_appointment.establishment_id;
  select * into v_review from public.reviews r where r.appointment_id = v_appointment.id;

  v_state := case
    when v_review.id is not null then 'reviewed'
    when v_appointment.status in ('confirmed', 'attendance_confirmed') and v_establishment.status <> 'closed' then 'not_yet'
    when v_appointment.status <> 'completed' or v_establishment.status = 'closed' then 'not_allowed'
    when p_now >= private.review_deadline(v_appointment) then 'window_closed'
    else 'can_review'
  end;

  return jsonb_build_object(
    'appointment_id', v_appointment.id,
    'state', v_state,
    'deadline', private.review_deadline(v_appointment),
    'place', jsonb_build_object(
      'id', v_establishment.id,
      'slug', v_establishment.slug,
      'name', v_establishment.name,
      'logo', private.photo_json(private.live_photo(v_establishment.id, 'logo')),
      'initials', coalesce(v_establishment.initials, private.suggest_initials(v_establishment.name)),
      'accent_color', v_establishment.accent_color,
      'timezone', v_establishment.timezone
    ),
    'services', coalesce((
      select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = v_appointment.id
    ), '[]'::jsonb),
    'review', private.review_json(v_review, 'author')
  );
end;
$$;

create function public.get_review_context(p_appointment_id uuid)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.get_review_context_at(p_appointment_id, now());
$$;

-- Publishes at once (answer 3). The steps of contracts/rpc-cliente.md, in
-- order. The row of the visit is locked, the same lock as the correction of
-- the salon (close_appointment_at), so a correction to "faltou" and a send
-- never cross (research R16).
create function private.submit_review_at(
  p_appointment_id uuid,
  p_rating int,
  p_highlights text[],
  p_body text,
  p_photos jsonb,
  p_photos_authorized boolean,
  p_request_id uuid,
  p_now timestamptz
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_appointment public.appointments;
  v_existing public.reviews;
  v_review public.reviews;
  v_reason text;
  v_body text := nullif(btrim(p_body), '');
  v_highlights public.review_highlight[];
  v_photos jsonb := coalesce(p_photos, '[]'::jsonb);
  v_photo jsonb;
  v_path text;
  v_object storage.objects;
  v_small storage.objects;
  v_id uuid := gen_random_uuid();
  v_position int := 0;
begin
  -- 1. An active account with the complete sign-up.
  perform private.require_complete_profile(v_uid);

  -- 2. The same request again (double tap, retry after a network failure).
  if p_request_id is not null then
    select * into v_existing from public.reviews r
    where r.author_profile_id = v_uid and r.request_id = p_request_id;
    if v_existing.id is not null then
      return private.review_json(v_existing, 'author')
        || jsonb_build_object('store_prompt_eligible', v_existing.status = 'published' and v_existing.rating >= 4);
    end if;
  end if;

  -- 3. Who may review, with the visit locked.
  select * into v_appointment from public.appointments a
  where a.id = p_appointment_id and a.client_profile_id = v_uid
  for update;
  v_reason := private.review_eligibility(p_appointment_id, v_uid, p_now);
  if v_reason = 'not_found' then
    raise exception 'not_found' using errcode = 'P0002';
  elsif v_reason <> 'ok' then
    raise exception '%', v_reason;
  end if;

  -- 4. The content.
  if p_rating is null or p_rating not between 1 and 5
    or char_length(v_body) > 500
    or cardinality(coalesce(p_highlights, '{}')) > 5
    or exists (select 1 from unnest(coalesce(p_highlights, '{}')) as h
               where h is null or h not in (select unnest(enum_range(null::public.review_highlight))::text))
    or cardinality(coalesce(p_highlights, '{}')) <> (select count(distinct h) from unnest(coalesce(p_highlights, '{}')) as h) then
    raise exception 'invalid_request';
  end if;
  v_highlights := coalesce(p_highlights, '{}')::public.review_highlight[];
  if jsonb_typeof(v_photos) <> 'array' then
    raise exception 'invalid_request';
  end if;

  -- 5. The photos: at most three, each one uploaded by her, with its small
  -- version, never used, JPEG up to 5 MB, 1 to 2,048 px.
  if jsonb_array_length(v_photos) > 3
    or (select count(distinct x ->> 'path') from jsonb_array_elements(v_photos) as x) <> jsonb_array_length(v_photos) then
    raise exception 'review_photo_invalid';
  end if;
  for v_photo in select x from jsonb_array_elements(v_photos) as x loop
    v_path := v_photo ->> 'path';
    if jsonb_typeof(v_photo) <> 'object' or v_path is null
      or v_path !~ '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\.jpg$'
      or coalesce(v_photo ->> 'width', '') !~ '^[0-9]{1,4}$' or coalesce(v_photo ->> 'height', '') !~ '^[0-9]{1,4}$'
      or (v_photo ->> 'width')::int not between 1 and 2048 or (v_photo ->> 'height')::int not between 1 and 2048 then
      raise exception 'review_photo_invalid';
    end if;
    select * into v_object from storage.objects o
    where o.bucket_id = 'review-media' and o.name = v_path and o.owner_id = v_uid::text;
    select * into v_small from storage.objects o
    where o.bucket_id = 'review-media' and o.name = private.small_path(v_path) and o.owner_id = v_uid::text;
    -- A name used before, or whose files are on their way out (finding 2).
    if private.review_media_name_taken(v_path) then
      raise exception 'review_photo_name_used';
    end if;
    if v_object.id is null or v_small.id is null
      or coalesce(v_object.metadata ->> 'mimetype', '') <> 'image/jpeg'
      or coalesce(v_small.metadata ->> 'mimetype', '') <> 'image/jpeg'
      or coalesce(v_object.metadata ->> 'size', '') !~ '^[0-9]{1,9}$'
      or (v_object.metadata ->> 'size')::bigint not between 1 and 5242880
      or coalesce(v_small.metadata ->> 'size', '') !~ '^[0-9]{1,9}$'
      or (v_small.metadata ->> 'size')::bigint not between 1 and 5242880 then
      raise exception 'review_photo_invalid';
    end if;
  end loop;

  -- 6. The declaration "Tenho autorização…" with any photo (FR-017).
  if jsonb_array_length(v_photos) > 0 and not coalesce(p_photos_authorized, false) then
    raise exception 'photo_authorization_required';
  end if;

  -- 8. Her other live review in this salon is replaced by this one (answer
  -- 2), before the new one, so there is one live review at every moment.
  update public.reviews r
  set status = 'replaced', replaced_by_review_id = v_id
  where r.establishment_id = v_appointment.establishment_id and r.author_profile_id = v_uid and r.status = 'published';

  -- 7. The review, with the name frozen and the services of the visit.
  insert into public.reviews (
    id, establishment_id, appointment_id, author_profile_id, author_name, rating, highlights, body,
    service_names, niche_codes, published_at, request_id
  )
  values (
    v_id, v_appointment.establishment_id, v_appointment.id, v_uid, private.review_author_name(v_uid),
    p_rating, v_highlights, v_body,
    coalesce((select array_agg(i.service_name order by i.position) from public.appointment_items i
              where i.appointment_id = v_appointment.id), '{}'),
    coalesce((select array_agg(x.code order by x.first_position) from (
                select n.code, min(i.position) as first_position
                from public.appointment_items i
                join public.services s on s.id = i.service_id
                join public.niches n on n.id = s.niche_id
                where i.appointment_id = v_appointment.id
                group by n.code
              ) as x), '{}'),
    p_now, p_request_id
  )
  returning * into v_review;

  -- 9. The photos and the declaration.
  for v_photo in select x from jsonb_array_elements(v_photos) with ordinality as t (x, n) order by n loop
    v_position := v_position + 1;
    insert into public.review_photos (establishment_id, review_id, position, path, width, height, byte_size)
    select v_review.establishment_id, v_review.id, v_position, v_photo ->> 'path',
      (v_photo ->> 'width')::int, (v_photo ->> 'height')::int, (o.metadata ->> 'size')::int
    from storage.objects o
    where o.bucket_id = 'review-media' and o.name = v_photo ->> 'path';
  end loop;
  if v_position > 0 then
    insert into public.review_photo_authorizations (establishment_id, review_id, declared_by, statement_version, photo_count, declared_at)
    values (v_review.establishment_id, v_review.id, v_uid, 'review-photos-1', v_position, p_now);
  end if;

  -- 10. The "Como foi?" of this visit not delivered yet is cancelled.
  update public.notifications n
  set status = 'cancelled'
  where n.appointment_id = v_appointment.id and n.kind = 'review_invitation' and n.status = 'scheduled';

  -- 11. The rating of the salon is recounted by the trigger, in this
  -- transaction.
  return private.review_json(v_review, 'author')
    || jsonb_build_object('store_prompt_eligible', v_review.rating >= 4);
end;
$$;

create function public.submit_review(
  p_appointment_id uuid,
  p_rating int,
  p_highlights text[] default '{}',
  p_body text default null,
  p_photos jsonb default '[]',
  p_photos_authorized boolean default false,
  p_request_id uuid default null
)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.submit_review_at(
    p_appointment_id, p_rating, p_highlights, p_body, p_photos, p_photos_authorized, p_request_id, now()
  );
$$;

-- Deletes her review in any situation (FR-021): the row, its photos, the
-- declaration and the reply of the salon in cascade; the files go to the
-- queue; the rating is recounted. The visit can be reviewed again while the
-- 30 days last.
create function private.delete_my_review_at(p_review_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_review public.reviews;
begin
  perform private.assert_profile_active(v_uid);
  select * into v_review from public.reviews r
  where r.id = p_review_id and r.author_profile_id = v_uid;
  if v_review.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- The same lock as the send and the correction of the salon.
  perform 1 from public.appointments a where a.id = v_review.appointment_id for update;
  perform private.set_audit_context('self');
  delete from public.reviews r where r.id = v_review.id;
  return jsonb_build_object(
    'appointment_id', v_review.appointment_id,
    'can_review', private.review_eligibility(v_review.appointment_id, v_uid, p_now) = 'ok'
  );
end;
$$;

create function public.delete_my_review(p_review_id uuid)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select private.delete_my_review_at(p_review_id, now());
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.review_highlights_valid(public.review_highlight[]) from public, anon, authenticated, service_role;
revoke execute on function private.reviews_guard_change() from public, anon, authenticated, service_role;
revoke execute on function private.review_photo_authorizations_refuse_change() from public, anon, authenticated, service_role;
revoke execute on function private.refresh_establishment_rating(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.reviews_refresh_rating() from public, anon, authenticated, service_role;
revoke execute on function private.reviews_audit() from public, anon, authenticated, service_role;
revoke execute on function private.write_review_audit(public.reviews, text, jsonb, jsonb) from public, anon, authenticated, service_role;
revoke execute on function private.enqueue_review_media_purge(text, text) from public, anon, authenticated, service_role;
revoke execute on function private.enqueue_review_media_job(text, text, text) from public, anon, authenticated, service_role;
revoke execute on function private.review_media_name_taken(text) from public, anon, authenticated, service_role;
revoke execute on function private.review_photo_on_air(public.review_photos) from public, anon, authenticated, service_role;
revoke execute on function private.sync_review_photos(uuid, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.review_photos_sync() from public, anon, authenticated, service_role;
revoke execute on function private.reviews_sync_photos() from public, anon, authenticated, service_role;
revoke execute on function private.establishments_sync_review_photos() from public, anon, authenticated, service_role;
revoke execute on function private.review_photos_purge() from public, anon, authenticated, service_role;
revoke execute on function private.reviews_enqueue_photo_purge() from public, anon, authenticated, service_role;
revoke execute on function private.is_review_media_name(text) from public, anon, authenticated, service_role;
revoke execute on function private.can_upload_review_media(text, jsonb) from public, anon, service_role;
revoke execute on function private.review_deadline(public.appointments) from public, anon, authenticated, service_role;
revoke execute on function private.review_eligibility(uuid, uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.review_author_name(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.review_initials(text) from public, anon, authenticated, service_role;
revoke execute on function private.review_photos_json(uuid, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.review_json(public.reviews, text) from public, anon, authenticated, service_role;
revoke execute on function private.get_review_context_at(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.submit_review_at(uuid, int, text[], text, jsonb, boolean, uuid, timestamptz)
  from public, anon, authenticated, service_role;
revoke execute on function private.delete_my_review_at(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.get_review_context(uuid) from public, anon, service_role;
revoke execute on function public.submit_review(uuid, int, text[], text, jsonb, boolean, uuid) from public, anon, service_role;
revoke execute on function public.delete_my_review(uuid) from public, anon, service_role;

-- The policy of the bucket runs as the person uploading.
grant execute on function private.can_upload_review_media(text, jsonb) to authenticated;
grant execute on function public.get_review_context(uuid) to authenticated;
grant execute on function public.submit_review(uuid, int, text[], text, jsonb, boolean, uuid) to authenticated;
grant execute on function public.delete_my_review(uuid) to authenticated;
