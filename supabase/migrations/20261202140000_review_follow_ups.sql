-- Spec 007 (favorites and reviews), follow-ups of the database after the
-- independent review of the second wave (checklists/revisao-da-segunda-leva.md)
-- and of what Horélia Negócios needs. No business rule changes; each item is
-- inside rules the owner already approved.
--
-- 1. list_salon_reviews: the request of the salon in each row carries its
--    date (report.created_at), so the panel shows "Pedido de <data>". Still
--    only the requests of the salon; the entry of the system stays out.
-- 2. A reason of the admin over 300 characters (finding 2.2) reached the
--    CHECK of the table and came back as the raw error 23514. The review
--    functions of the admin now refuse it with reason_too_long, after the
--    checks of private.moderation_reason (reason_required, reason_too_short),
--    which the catalog of spec 004 keeps as it is (no upper limit there).
-- 3. The queue of files (note 1.2): a row whose file can never be deleted
--    was claimed again every 24 hours, for good. It now ends: the code
--    invalid_item (the item does not pass the checks of the Edge Function)
--    or the 20th failure of the file itself (a storage_4xx code) marks it
--    failed (failed_at). A failure of the whole Storage (storage_auth,
--    storage_429, storage_5xx, storage_network), an attempt that never
--    reported back and any unknown code do not count: a photo of a deleted
--    account is never given up because the Storage or the function was down
--    (review of this batch, finding 3). A failed row is never claimed again,
--    does not wake the Edge Function, keeps its name taken, is never removed
--    by the 30-day clean-up (which only removes rows done), and the admin
--    lists the failed rows and puts one back in the queue
--    (admin_list_failed_review_media_purges, admin_requeue_review_media_purge,
--    audited).
-- 4. Contract gap (note 5.6): the team learns before the first reply that
--    the account of the author was deleted (author_account_deleted), so the
--    panel does not promise a notice that will not go out. The answer of
--    save_review_reply in that case is the one already approved: the reply
--    is saved, reply.public is false with not_public_reason
--    "author_account_deleted", and nobody is told.
--
-- Every function is recreated with `create or replace`, which keeps its
-- owner, signature, SECURITY DEFINER, empty search_path and grants
-- (160_review_follow_ups checks them).

-- ---------------------------------------------------------------------------
-- 1. The request of the salon with its date
-- ---------------------------------------------------------------------------

-- The request of a review the salon sees: the open one, or else the last
-- decided one. Never the entry of the system (finding 7).
create or replace function private.review_report_json(p_review_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', r.id, 'status', r.status, 'reason', r.reason, 'decision_reason', r.decision_reason, 'decided_at', r.decided_at,
    'created_at', r.created_at
  )
  from public.review_reports r
  where r.review_id = p_review_id and r.requested_by is not null
  order by r.status = 'open' desc, r.created_at desc, r.id
  limit 1;
$$;

-- ---------------------------------------------------------------------------
-- 4. The shapes of the team with author_account_deleted (as M6 left them)
-- ---------------------------------------------------------------------------

create or replace function private.review_json(p_review public.reviews, p_audience text)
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
      'taken_down_reason', case when p_review.status = 'taken_down' then p_review.taken_down_reason end,
      'replaced_by_published_at', (
        select r.published_at from public.reviews r where r.id = p_review.replaced_by_review_id
      ),
      'reply', private.review_reply_json(p_review, 'author')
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
      'reply', private.review_reply_json(p_review, 'public')
    );
  elsif p_audience in ('salon', 'professional') then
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
      'taken_down_reason', case when p_review.status = 'taken_down' then p_review.taken_down_reason end,
      'reply', private.review_reply_json(p_review, 'salon'),
      -- Note 5.6: before the first reply, whether it would be public and
      -- tell the author (the same fact as reply.not_public_reason).
      'author_account_deleted', p_review.author_profile_id is null
    ) || case when p_audience = 'salon'
      then jsonb_build_object('report', private.review_report_json(p_review.id)) else '{}'::jsonb end;
  end if;
  raise exception 'invalid_audience';
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. The reason of the admin: 10 to 300 characters
-- ---------------------------------------------------------------------------

-- private.moderation_reason (spec 004: required, at least 10 characters),
-- then at most 300, the limit of the columns of the reviews and of the
-- requests (contracts/rpc-salao-e-admin.md). char_length counts characters,
-- as the CHECKs do.
create function private.review_moderation_reason(p_reason text)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_reason text := private.moderation_reason(p_reason);
begin
  if char_length(v_reason) > 300 then
    raise exception 'reason_too_long';
  end if;
  return v_reason;
end;
$$;

create or replace function public.admin_take_down_review(p_review_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review public.reviews;
  v_reason text;
begin
  perform private.require_platform_admin();
  v_reason := private.review_moderation_reason(p_reason);
  select * into v_review from public.reviews r where r.id = p_review_id for update;
  if v_review.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_review.status <> 'published' then
    raise exception 'review_not_published';
  end if;
  perform private.set_audit_context('platform_admin', v_reason);
  update public.reviews r
  set status = 'taken_down', taken_down_reason = v_reason, taken_down_by = (select auth.uid())
  where r.id = v_review.id
  returning * into v_review;
  perform private.uphold_open_report(v_review.id, v_reason);
  return private.review_json(v_review, 'salon');
end;
$$;

create or replace function public.admin_take_down_review_photo(p_photo_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_photo public.review_photos;
  v_reason text;
begin
  perform private.require_platform_admin();
  v_reason := private.review_moderation_reason(p_reason);
  select * into v_photo from public.review_photos p where p.id = p_photo_id for update;
  if v_photo.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_photo.taken_down_at is null then
    update public.review_photos p set taken_down_at = now(), taken_down_reason = v_reason where p.id = v_photo.id;
    perform private.set_audit_context('platform_admin', v_reason);
    perform private.write_audit(v_photo.establishment_id, 'review_photo.taken_down', 'review_photos', v_photo.id, null,
      jsonb_build_object('review_id', v_photo.review_id), v_reason);
  end if;
  perform private.uphold_open_report(v_photo.review_id, v_reason);
  return jsonb_build_object('id', v_photo.id, 'path', v_photo.path, 'small_path', private.small_path(v_photo.path),
    'taken_down', true);
end;
$$;

-- The request is refused: the review stays live (US-076, scenario 4).
create or replace function public.admin_dismiss_review_report(p_report_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_report public.review_reports;
  v_reason text;
begin
  perform private.require_platform_admin();
  v_reason := private.review_moderation_reason(p_reason);
  select * into v_report from public.review_reports r where r.id = p_report_id for update;
  if v_report.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_report.status <> 'open' then
    raise exception 'report_not_open';
  end if;
  perform private.set_audit_context('platform_admin', v_reason);
  update public.review_reports r
  set status = 'dismissed', decided_by = (select auth.uid()), decided_at = now(), decision_reason = v_reason
  where r.id = v_report.id
  returning * into v_report;
  return jsonb_build_object('report', jsonb_build_object(
    'id', v_report.id, 'status', v_report.status, 'reason', v_report.reason,
    'decision_reason', v_report.decision_reason, 'decided_at', v_report.decided_at
  ));
end;
$$;

-- ---------------------------------------------------------------------------
-- 3. The queue of files ends: done, or failed
-- ---------------------------------------------------------------------------

alter table private.review_media_purges add column failed_at timestamptz;
alter table private.review_media_purges add column file_failures smallint not null default 0;
alter table private.review_media_purges
  add constraint review_media_purges_one_end check (done_at is null or failed_at is null);

comment on column private.review_media_purges.failed_at is
  'When the file was given up: the Edge Function reported invalid_item, or the file itself failed 20 times '
  '(storage_4xx). Never claimed again; the admin lists it and puts it back (spec 007, review of the second wave, '
  'note 1.2, and of the batch of follow-ups, finding 3).';
comment on column private.review_media_purges.file_failures is
  'Failures of the file itself (invalid_item, storage_4xx). Failures of the whole Storage and attempts that never '
  'reported back do not count.';

drop index private.review_media_purges_due_idx;
create index review_media_purges_due_idx on private.review_media_purges (next_attempt_at)
  where done_at is null and failed_at is null;

-- Failures of the file itself before it is given up: with
-- private.cleanup_backoff (10 min, 30 min, 2 h, 6 h, then 24 h), the 20th
-- falls about 16 days after the first.
create function private.review_media_purge_max_file_failures()
returns int
language sql
immutable
set search_path = ''
as $$
  select 20;
$$;

-- Whether a code of the Edge Function account-cleanup is a failure of the
-- file itself: invalid_item (the item does not pass its checks) or
-- storage_<4xx> (Storage refused this file). 401, 403, 404 and 429 never
-- count, whatever their spelling: the function maps them, also inside a
-- 400, to storage_auth, deleted and storage_429. Everything else is a failure of the whole Storage
-- (storage_auth, storage_429, storage_5xx, storage_network) or unknown, and
-- never brings a file closer to being given up.
create function private.review_media_purge_file_failure(p_error_code text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(p_error_code = 'invalid_item' or (p_error_code ~ '^storage_4[0-9]{2}$'
    and p_error_code not in ('storage_401', 'storage_403', 'storage_404', 'storage_429')), false);
$$;

-- Takes the files due, so two runs never take the same one (skip locked),
-- and pushes the next try ahead before the work starts (the wait of spec
-- 003). One row per object of review-media (the small version is its own
-- row). A failed row is never handed out.
create or replace function public.claim_review_media_purges(p_limit int default 50)
returns table (purge_id uuid, bucket text, name text)
language sql
security definer
set search_path = ''
as $$
  with picked as (
    select q.id
    from private.review_media_purges q
    where q.done_at is null and q.failed_at is null and q.next_attempt_at <= now()
    order by q.next_attempt_at, q.id
    limit least(greatest(coalesce(p_limit, 50), 1), 200)
    for update skip locked
  ),
  claimed as (
    update private.review_media_purges q
    set attempts = q.attempts + 1,
      next_attempt_at = now() + private.cleanup_backoff(q.attempts + 1)
    from picked
    where q.id = picked.id
    returning q.id, q.bucket, q.name
  )
  select c.id, c.bucket, c.name from claimed c order by c.id;
$$;

-- Done when the file was deleted (a file that no longer exists counts as
-- deleted, also after the row was given up). Otherwise the short code is
-- kept and the wait goes on; a failure of the file itself counts, and
-- invalid_item or the 20th such failure marks the row failed. Finishing a
-- row already done changes nothing; a failed row stays failed.
create or replace function public.finish_review_media_purge(p_purge_id uuid, p_ok boolean, p_error_code text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_file boolean := not coalesce(p_ok, true) and private.review_media_purge_file_failure(p_error_code);
begin
  if p_ok is null or (not p_ok and (p_error_code is null or p_error_code !~ '^[a-z0-9_]{1,40}$')) then
    raise exception 'invalid_request';
  end if;
  update private.review_media_purges q
  set done_at = case when p_ok then now() end,
    file_failures = case when v_file and q.failed_at is null then least(q.file_failures + 1, 32767) else q.file_failures end,
    failed_at = case
      when p_ok then null
      when q.failed_at is not null then q.failed_at
      when p_error_code = 'invalid_item'
        or (v_file and q.file_failures + 1 >= private.review_media_purge_max_file_failures()) then now()
    end,
    last_error_code = case when p_ok then null else p_error_code end
  where q.id = p_purge_id and q.done_at is null;
  if not found and not exists (select 1 from private.review_media_purges q where q.id = p_purge_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
end;
$$;

-- For the admin of Horélia (the catalog tool): the failed rows, the oldest
-- first. The names are the random names of the bucket, never a person.
create function public.admin_list_failed_review_media_purges()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_platform_admin();
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', q.id, 'bucket', q.bucket, 'name', q.name, 'reason', q.reason, 'attempts', q.attempts,
      'file_failures', q.file_failures, 'last_error_code', q.last_error_code, 'failed_at', q.failed_at,
      'created_at', q.created_at
    ) order by q.failed_at, q.id)
    from private.review_media_purges q
    where q.failed_at is not null
  ), '[]'::jsonb);
end;
$$;

-- Puts a failed row back in the queue, due now, with its failures cleared
-- (the attempts stay, for the wait). The reason follows the rule of the
-- other decisions of the admin (10 to 300 characters) and goes to the
-- history with the code it had. A row that is not failed is refused.
create function public.admin_requeue_review_media_purge(p_purge_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_reason text;
  v_row private.review_media_purges;
begin
  perform private.require_platform_admin();
  v_reason := private.review_moderation_reason(p_reason);
  select * into v_row from private.review_media_purges q where q.id = p_purge_id for update;
  if v_row.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_row.failed_at is null then
    raise exception 'purge_not_failed';
  end if;
  update private.review_media_purges q
  set failed_at = null, file_failures = 0, next_attempt_at = now()
  where q.id = v_row.id;
  perform private.set_audit_context('platform_admin', v_reason);
  perform private.write_audit(null, 'review_media_purge.requeued', 'review_media_purges', v_row.id,
    jsonb_build_object('failed_at', v_row.failed_at, 'file_failures', v_row.file_failures, 'last_error_code', v_row.last_error_code),
    jsonb_build_object('failed_at', null, 'file_failures', 0), v_reason);
  perform private.clear_audit_context();
  return jsonb_build_object('id', v_row.id, 'name', v_row.name, 'failed', false, 'next_attempt_at', now());
end;
$$;

-- Wakes the Edge Function when a deletion of an account or a file of a
-- review is due; a failed file no longer wakes it.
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
    select 1 from private.review_media_purges q
    where q.done_at is null and q.failed_at is null and q.next_attempt_at <= now()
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
-- Grants (contracts/policies.md): the new helpers only for `postgres`; the
-- functions recreated keep theirs (said again, as in M6 and M8).
-- ---------------------------------------------------------------------------

revoke execute on function private.review_report_json(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.review_json(public.reviews, text) from public, anon, authenticated, service_role;
revoke execute on function private.review_moderation_reason(text) from public, anon, authenticated, service_role;
revoke execute on function private.review_media_purge_max_file_failures() from public, anon, authenticated, service_role;
revoke execute on function private.review_media_purge_file_failure(text) from public, anon, authenticated, service_role;
revoke execute on function public.admin_list_failed_review_media_purges() from public, anon, service_role;
revoke execute on function public.admin_requeue_review_media_purge(uuid, text) from public, anon, service_role;
revoke execute on function private.kick_account_cleanup() from public, anon, authenticated, service_role;
revoke execute on function public.admin_take_down_review(uuid, text) from public, anon, service_role;
revoke execute on function public.admin_take_down_review_photo(uuid, text) from public, anon, service_role;
revoke execute on function public.admin_dismiss_review_report(uuid, text) from public, anon, service_role;
revoke execute on function public.claim_review_media_purges(int) from public, anon, authenticated;
revoke execute on function public.finish_review_media_purge(uuid, boolean, text) from public, anon, authenticated;

grant execute on function public.admin_take_down_review(uuid, text) to authenticated;
grant execute on function public.admin_take_down_review_photo(uuid, text) to authenticated;
grant execute on function public.admin_dismiss_review_report(uuid, text) to authenticated;
grant execute on function public.admin_list_failed_review_media_purges() to authenticated;
grant execute on function public.admin_requeue_review_media_purge(uuid, text) to authenticated;
grant execute on function public.claim_review_media_purges(int) to service_role;
grant execute on function public.finish_review_media_purge(uuid, boolean, text) to service_role;
