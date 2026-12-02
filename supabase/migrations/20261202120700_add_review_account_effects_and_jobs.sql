-- Spec 007 (favorites and reviews), migration M8: what the deletion of the
-- account does to the new data (CLAUDE.md, section 7, rule 12; FR-043,
-- FR-044), the summary and the copy of her data, the store review prompt
-- once every 3 months per account (FR-037), and the files of the reviews
-- that leave the storage: the queue the Edge Function account-cleanup
-- empties with the service role, the daily job for files without a review
-- and for photos of reviews cancelled by a no show, and the wake of the
-- function every 10 minutes (research R12, R14, R15). US-077.

-- ---------------------------------------------------------------------------
-- store_review_prompts: the last time the app called the store dialog
-- ---------------------------------------------------------------------------

create table public.store_review_prompts (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  last_prompted_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.store_review_prompts is
  'When the app last asked the store review of an account (spec 007, FR-037). Of the account; '
  'written only by claim_store_review_prompt.';

create trigger store_review_prompts_set_updated_at
  before update on public.store_review_prompts
  for each row execute function private.set_updated_at();

-- RLS on, no policy and no grant to anon or authenticated.
alter table public.store_review_prompts enable row level security;
revoke all on public.store_review_prompts from anon, authenticated;

-- true only when the review is hers, live, of 4 or 5 stars, sent at most 10
-- minutes ago, and the account was never asked or was asked more than 3
-- months ago; the turn is taken in the same step (two phones never ask
-- together; US-077, scenario 4: a call counts even if the system shows
-- nothing). Otherwise false, with no refusal.
create function private.claim_store_review_prompt_at(p_review_id uuid, p_now timestamptz)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_claimed uuid;
begin
  perform private.assert_profile_active(v_uid);
  if not exists (
    select 1 from public.reviews r
    where r.id = p_review_id and r.author_profile_id = v_uid and r.status = 'published' and r.rating >= 4
      and r.published_at <= p_now and r.published_at > p_now - interval '10 minutes'
  ) then
    return false;
  end if;
  insert into public.store_review_prompts as s (profile_id, last_prompted_at)
  values (v_uid, p_now)
  on conflict (profile_id) do update
  set last_prompted_at = excluded.last_prompted_at
  where s.last_prompted_at <= p_now - interval '3 months'
  returning s.profile_id into v_claimed;
  return v_claimed is not null;
end;
$$;

create function public.claim_store_review_prompt(p_review_id uuid)
returns boolean
language sql
security definer
set search_path = ''
as $$
  select private.claim_store_review_prompt_at(p_review_id, now());
$$;

-- ---------------------------------------------------------------------------
-- The queue of files (M3), for the Edge Function account-cleanup only
-- ---------------------------------------------------------------------------

-- Takes the jobs due, so two runs never take the same one (skip locked),
-- and pushes the next try ahead before the work starts (the wait of spec 003).
-- A hold or a release waits for every older unfinished job of the same file
-- (and a delete for an older move), so they never run out of order; the
-- deletes of one file in its two buckets go together. action is delete
-- (remove the file from bucket), hold (move it from review-media to
-- review-held) or release (move it back); target_bucket is where a move
-- puts it, null for a delete. A file that is not in bucket counts as done.
create function public.claim_review_media_purges(p_limit int default 50)
returns table (purge_id uuid, bucket text, name text, action text, target_bucket text)
language sql
security definer
set search_path = ''
as $$
  with picked as (
    select q.id
    from private.review_media_purges q
    where q.done_at is null and q.next_attempt_at <= now()
      and not exists (
        select 1 from private.review_media_purges o
        where o.name = q.name and o.done_at is null and o.seq < q.seq
          and (o.action <> 'delete' or q.action <> 'delete')
      )
    order by q.next_attempt_at, q.seq
    limit least(greatest(coalesce(p_limit, 50), 1), 200)
    for update skip locked
  ),
  claimed as (
    update private.review_media_purges q
    set attempts = q.attempts + 1,
      next_attempt_at = now() + private.cleanup_backoff(q.attempts + 1)
    from picked
    where q.id = picked.id
    returning q.id, q.bucket, q.name, q.action, q.target_bucket
  )
  select c.id, c.bucket, c.name, c.action, c.target_bucket from claimed c order by c.id;
$$;

-- Done when the file was deleted (a file that no longer exists counts as
-- deleted); otherwise only the short code is kept and the wait goes on.
create function public.finish_review_media_purge(p_purge_id uuid, p_ok boolean, p_error_code text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_ok is null or (not p_ok and (p_error_code is null or p_error_code !~ '^[a-z0-9_]{1,40}$')) then
    raise exception 'invalid_request';
  end if;
  update private.review_media_purges q
  set done_at = case when p_ok then now() else q.done_at end,
    last_error_code = case when p_ok then null else p_error_code end
  where q.id = p_purge_id and q.done_at is null;
  if not found and not exists (select 1 from private.review_media_purges q where q.id = p_purge_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
end;
$$;

-- The daily job: files uploaded more than 24 hours ago that no review uses
-- (orphan), the photos of reviews cancelled by a no show once the 7 days to
-- correct it are over (no_show_expired), and the queue done more than 30
-- days ago. Returns how many files entered the queue.
create function private.purge_review_media_orphans(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int := 0;
  v_more int;
begin
  insert into private.review_media_purges (action, bucket, name, reason)
  select 'delete', o.bucket_id, o.name, 'orphan'
  from storage.objects o
  where o.bucket_id = 'review-media'
    and o.created_at < p_now - interval '24 hours'
    and not exists (
      select 1 from public.review_photos p where p.path = regexp_replace(o.name, '\.sm\.jpg$', '.jpg')
    )
    and not exists (
      select 1 from private.review_media_purges q where q.name = o.name and q.action = 'delete' and q.done_at is null
    )
  on conflict (bucket, name, action) where done_at is null do nothing;
  get diagnostics v_count = row_count;

  perform set_config('horelia.review_purge_reason', 'no_show_expired', true);
  with gone as (
    delete from public.review_photos p
    using public.reviews r
    where r.id = p.review_id and r.status = 'cancelled_no_show' and r.status_changed_at < p_now - interval '7 days'
    returning p.id
  )
  select count(*) * 4 into v_more from gone;
  perform set_config('horelia.review_purge_reason', '', true);

  delete from private.review_media_purges q where q.done_at < p_now - interval '30 days';
  return v_count + v_more;
end;
$$;

create or replace function private.run_agenda_job(p_name text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.job_lock(p_name) then
    return 'skipped: still running';
  end if;
  case p_name
    when 'deliver-notifications' then
      perform private.reap_stuck_deliveries(now());
      perform private.deliver_due_notifications(now());
      perform private.kick_notification_dispatch();
    when 'waitlist-openings' then
      perform private.process_agenda_openings(now());
    when 'auto-close' then
      perform private.auto_close_appointments(now());
    when 'purge-deliveries' then
      -- Each purge on its own: one that fails is logged (its code only) and
      -- the others still run.
      begin
        perform private.purge_notification_deliveries(now());
      exception when others then
        raise warning 'agenda job purge-deliveries: deliveries failed with %', sqlstate;
      end;
      begin
        perform private.purge_old_notifications(now());
      exception when others then
        raise warning 'agenda job purge-deliveries: notifications failed with %', sqlstate;
      end;
      begin
        perform private.purge_stale_waitlist_entries(now());
      exception when others then
        raise warning 'agenda job purge-deliveries: waitlist failed with %', sqlstate;
      end;
    when 'reviews-purge-media' then
      -- Spec 007: files of reviews to leave the storage, and the queue done
      -- more than 30 days ago.
      perform private.purge_review_media_orphans(now());
    else
      raise exception 'unknown_job';
  end case;
  return 'done';
end;
$$;

select cron.schedule('reviews-purge-media', '41 4 * * *', $$select private.run_agenda_job('reviews-purge-media')$$);

-- Wakes the Edge Function also when a file of a review is due.
create or replace function private.kick_account_cleanup()
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_url text;
  v_secret text;
  v_request bigint;
begin
  if not exists (
    select 1
    from private.account_deletions d
    where (d.analytics_status = 'pending' or d.apple_status = 'pending')
      and d.next_attempt_at <= now()
  ) and not exists (
    -- Spec 007: a file of a review due to leave the storage.
    select 1 from private.review_media_purges q where q.done_at is null and q.next_attempt_at <= now()
  ) then
    return null;
  end if;

  select s.decrypted_secret into v_url
  from vault.decrypted_secrets s
  where s.name = 'account_cleanup_url';
  select s.decrypted_secret into v_secret
  from vault.decrypted_secrets s
  where s.name = 'account_cleanup_secret';
  if nullif(btrim(v_url), '') is null or nullif(btrim(v_secret), '') is null then
    return null;
  end if;

  select net.http_post(
    url := v_url,
    body := jsonb_build_object('limit', 10),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-horelia-cleanup-secret', v_secret
    ),
    timeout_milliseconds := 10000
  )
  into v_request;
  return v_request;
end;
$$;

-- ---------------------------------------------------------------------------
-- The deletion of the account (data-model.md, "O que a exclusão da conta
-- faz"), in the same transaction as private.erase_account of spec 003, at
-- the same moment as profiles_erase_agenda (005) and the devices (006):
-- her favorites go; her reviews stay as "Cliente da Horélia", without her
-- account and her request ids, with their rating, text and the reply of the
-- salon; their photos and declarations go, the files to the queue
-- (account_deleted); the requests of the salons stay; the prompt goes.
-- ---------------------------------------------------------------------------

create function private.erase_reviews_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.favorites f where f.profile_id = new.id;

  perform set_config('horelia.review_purge_reason', 'account_deleted', true);
  delete from public.review_photos p
  using public.reviews r
  where r.id = p.review_id and r.author_profile_id = new.id;
  perform set_config('horelia.review_purge_reason', '', true);
  delete from public.review_photo_authorizations a
  using public.reviews r
  where r.id = a.review_id and (r.author_profile_id = new.id or a.declared_by = new.id);

  update public.reviews r
  set author_name = 'Cliente da Horélia', author_profile_id = null, request_id = null
  where r.author_profile_id = new.id;

  delete from public.store_review_prompts s where s.profile_id = new.id;
  return null;
end;
$$;

create trigger profiles_erase_reviews
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.erase_reviews_of_profile();

-- The summary of the deletion (CLI-64): the version of spec 006 with her
-- live reviews and her photos.
create or replace function public.get_account_deletion_summary()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile public.profiles;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_profile from public.profiles p where p.id = v_uid;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_profile.deleted_at is not null then
    raise exception 'account_deleted';
  end if;

  return jsonb_build_object(
    'first_name', nullif(split_part(coalesce(v_profile.full_name, ''), ' ', 1), ''),
    'upcoming_appointments', private.count_upcoming_appointments(v_uid),
    'blocking_establishments', (
      select coalesce(jsonb_agg(s.name order by s.name, s.establishment_id), '[]'::jsonb)
      from private.sole_owner_establishments(v_uid) s
      where s.status in ('pending_review', 'approved', 'suspended')
    ),
    'drafts_to_close', (
      select coalesce(jsonb_agg(s.name order by s.name, s.establishment_id), '[]'::jsonb)
      from private.sole_owner_establishments(v_uid) s
      where s.status = 'draft'
    ),
    'push_devices', (select count(*)::int from public.push_devices d where d.profile_id = v_uid),
    -- Spec 007: her live reviews stay without her name; her photos go.
    'live_reviews', (select count(*)::int from public.reviews r where r.author_profile_id = v_uid and r.status = 'published'),
    'review_photos', (
      select count(*)::int from public.review_photos p join public.reviews r on r.id = p.review_id
      where r.author_profile_id = v_uid
    )
  );
end;
$$;

-- The copy of her data (FR-043): the places she keeps (place and when) and
-- her reviews (salon, date, situation, rating, highlights, text, services,
-- the reply of the salon and the list of photos with their order and date,
-- without the files).
create function private.export_review_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'favorites', coalesce((
      select jsonb_agg(jsonb_build_object('establishment', e.name, 'since', f.created_at) order by f.created_at, e.name)
      from public.favorites f
      join public.establishments e on e.id = f.establishment_id
      where f.profile_id = p_profile_id
    ), '[]'::jsonb),
    'reviews', coalesce((
      select jsonb_agg(jsonb_build_object(
        'establishment', e.name,
        'published_at', r.published_at,
        'status', r.status,
        'rating', r.rating,
        'highlights', to_jsonb(r.highlights),
        'body', r.body,
        'services', to_jsonb(r.service_names),
        'reply', (select x.body from public.review_replies x where x.review_id = r.id),
        'photos', coalesce((
          select jsonb_agg(jsonb_build_object('position', p.position, 'created_at', p.created_at) order by p.position)
          from public.review_photos p where p.review_id = r.id
        ), '[]'::jsonb)
      ) order by r.published_at, r.id)
      from public.reviews r
      join public.establishments e on e.id = r.establishment_id
      where r.author_profile_id = p_profile_id
    ), '[]'::jsonb)
  );
$$;

create or replace function private.account_data_export(p_profile_id uuid)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  v_result jsonb;
begin
  if not exists (select 1 from public.profiles p where p.id = p_profile_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select jsonb_build_object(
    'generated_at', now(),
    'profile', (
      select jsonb_build_object(
        'id', p.id,
        'full_name', p.full_name,
        'phone_e164', p.phone_e164,
        'created_at', p.created_at,
        'terms_version', p.terms_version,
        'terms_accepted_at', p.terms_accepted_at,
        'privacy_version', p.privacy_version,
        'privacy_accepted_at', p.privacy_accepted_at,
        'deleted_at', p.deleted_at
      )
      from public.profiles p
      where p.id = p_profile_id
    ),
    'account', (
      select jsonb_build_object(
        'email', u.email,
        'created_at', u.created_at,
        'last_sign_in_at', u.last_sign_in_at,
        'sign_in_methods', (
          select coalesce(jsonb_agg(distinct i.provider), '[]'::jsonb)
          from auth.identities i
          where i.user_id = u.id
        )
      )
      from auth.users u
      where u.id = p_profile_id
    ),
    'memberships', (
      select coalesce(
        jsonb_agg(
          jsonb_build_object(
            'establishment', e.name,
            'role', m.role,
            'status', m.status,
            'since', m.created_at
          )
          order by m.created_at
        ),
        '[]'::jsonb
      )
      from public.memberships m
      join public.establishments e on e.id = m.establishment_id
      where m.profile_id = p_profile_id
    ),
    'platform_roles', (
      select coalesce(
        jsonb_agg(
          jsonb_build_object('role', r.role, 'since', r.created_at, 'revoked_at', r.revoked_at)
          order by r.created_at
        ),
        '[]'::jsonb
      )
      from public.platform_roles r
      where r.profile_id = p_profile_id
    ),
    'data_copy_requests', (
      select coalesce(
        jsonb_agg(
          jsonb_build_object('status', d.status, 'requested_at', d.requested_at, 'fulfilled_at', d.fulfilled_at)
          order by d.requested_at
        ),
        '[]'::jsonb
      )
      from private.data_copy_requests d
      where d.profile_id = p_profile_id
    ),
    'agenda', private.export_agenda_data(p_profile_id)
  )
  into v_result;
  -- Spec 007: the places she keeps and her reviews.
  return v_result || private.export_review_data(p_profile_id);
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md), the same as before for each function
-- recreated
-- ---------------------------------------------------------------------------

revoke execute on function private.claim_store_review_prompt_at(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.claim_store_review_prompt(uuid) from public, anon, service_role;
revoke execute on function public.claim_review_media_purges(int) from public, anon, authenticated;
revoke execute on function public.finish_review_media_purge(uuid, boolean, text) from public, anon, authenticated;
revoke execute on function private.purge_review_media_orphans(timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.run_agenda_job(text) from public, anon, authenticated, service_role;
revoke execute on function private.kick_account_cleanup() from public, anon, authenticated, service_role;
revoke execute on function private.erase_reviews_of_profile() from public, anon, authenticated, service_role;
revoke execute on function public.get_account_deletion_summary() from public, anon, service_role;
revoke execute on function private.export_review_data(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.account_data_export(uuid) from public, anon, authenticated, service_role;

grant execute on function public.claim_store_review_prompt(uuid) to authenticated;
grant execute on function public.claim_review_media_purges(int) to service_role;
grant execute on function public.finish_review_media_purge(uuid, boolean, text) to service_role;
grant execute on function public.get_account_deletion_summary() to authenticated;
