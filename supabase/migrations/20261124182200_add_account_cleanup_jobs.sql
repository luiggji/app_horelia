-- Spec 003 (conta e acesso), migration 14: the steps of a deletion that live
-- outside Horélia (PostHog now, Apple in the Apple phase), retried until
-- they work (FR-029, FR-030; research R7; ADR-0027), and the daily purge of
-- access records (Q4, P6; research R6).
--
-- Every 10 minutes, pg_cron calls the Edge Function `account-cleanup`
-- through pg_net, only when a step is due, with the address and a shared
-- secret kept in the Vault. Without them in the Vault, nothing is called:
-- the deletion still works and only the outside steps wait.

create extension if not exists pg_net with schema extensions;

-- Supabase's event trigger (grant_pg_net_access) grants usage on the `net`
-- schema and EXECUTE on its functions to anon and authenticated, and the
-- extension grants its queue table to PUBLIC, all with supabase_admin as
-- the grantor. The role that applies migrations (postgres) can neither
-- revoke grants made by supabase_admin nor act as it, so a revoke here
-- would be a silent no-op (checked on the local stack, 24/11/2026). What
-- keeps the API roles away is that `net` is not an exposed schema of the
-- Data API: it must stay out of Project Settings, Data API, Exposed schemas
-- (supabase/README.md), and no function of ours that anon or authenticated
-- can run calls `net`.

-- The wait before the next try, by attempt: 10 min, 30 min, 2 h, 6 h, then
-- one day, with no limit (research R7).
create function private.cleanup_backoff(p_attempts int)
returns interval
language sql
immutable
set search_path = ''
as $$
  select case
    when p_attempts <= 1 then interval '10 minutes'
    when p_attempts = 2 then interval '30 minutes'
    when p_attempts = 3 then interval '2 hours'
    when p_attempts = 4 then interval '6 hours'
    else interval '24 hours'
  end;
$$;

-- For the Edge Function only (service_role). Takes up to p_limit deletions
-- with a step due, so that two runs never take the same one (skip locked),
-- and pushes the next try ahead before the work starts: a function that
-- dies halfway does not retry at once. The Apple columns stay null until the
-- Apple phase (migration 15) replaces this function.
create function public.claim_account_cleanups(p_limit int default 10)
returns table (
  deletion_id uuid,
  profile_id uuid,
  analytics_pending boolean,
  apple_pending boolean,
  apple_refresh_token_ciphertext text,
  apple_key_version smallint
)
language sql
security definer
set search_path = ''
as $$
  with picked as (
    select d.id
    from private.account_deletions d
    where (d.analytics_status = 'pending' or d.apple_status = 'pending')
      and d.next_attempt_at <= now()
    order by d.next_attempt_at, d.id
    limit least(greatest(coalesce(p_limit, 10), 1), 50)
    for update skip locked
  ),
  claimed as (
    update private.account_deletions d
    set attempts = d.attempts + 1,
      next_attempt_at = now() + private.cleanup_backoff(d.attempts + 1)
    from picked
    where d.id = picked.id
    returning d.id, d.profile_id, d.analytics_status, d.apple_status
  )
  select c.id, c.profile_id, c.analytics_status = 'pending', c.apple_status = 'pending', null::text, null::smallint
  from claimed c
  order by c.id;
$$;

-- For the Edge Function only (service_role). Records the outcome of one
-- step. A step already final (done, no_token, not_needed) never changes, so
-- repeating a call changes nothing. A failure keeps the step pending with a
-- short code and, from the 20th attempt on, flags the row for the owner to
-- look at. `not_configured` (PostHog secrets missing) is a failure too, with
-- the code posthog_not_configured: deletions made before the secrets exist
-- are cleaned once they do.
create function public.finish_account_cleanup(
  p_deletion_id uuid,
  p_step text,
  p_outcome text,
  p_error_code text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deletion private.account_deletions;
  v_current text;
begin
  if p_step is null or p_step not in ('analytics', 'apple')
    or p_outcome is null
    or (p_step = 'analytics' and p_outcome not in ('done', 'not_configured', 'failed'))
    or (p_step = 'apple' and p_outcome not in ('done', 'no_token', 'failed'))
    or (p_outcome = 'failed' and (p_error_code is null or p_error_code !~ '^[a-z0-9_]{1,64}$')) then
    raise exception 'invalid_request';
  end if;

  select * into v_deletion from private.account_deletions d where d.id = p_deletion_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_current := case p_step when 'analytics' then v_deletion.analytics_status else v_deletion.apple_status end;
  if v_current <> 'pending' then
    return;
  end if;

  if p_outcome in ('failed', 'not_configured') then
    update private.account_deletions d
    set last_error_code = case when p_outcome = 'failed' then p_error_code else 'posthog_not_configured' end,
      needs_attention = d.needs_attention or d.attempts >= 20
    where d.id = p_deletion_id;
  elsif p_step = 'analytics' then
    update private.account_deletions d set analytics_status = p_outcome where d.id = p_deletion_id;
  else
    update private.account_deletions d set apple_status = p_outcome where d.id = p_deletion_id;
  end if;
end;
$$;

grant execute on function public.claim_account_cleanups(int) to service_role;
grant execute on function public.finish_account_cleanup(uuid, text, text, text) to service_role;

-- The job every 10 minutes: calls the function only when a step is due and
-- the Vault has its address and secret. Returns the pg_net request id, or
-- null when nothing was called.
create function private.kick_account_cleanup()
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

-- The daily job (data-model.md, "Trabalhos agendados"):
-- - the access records of each account deleted since the last run move from
--   the Auth log to private.deleted_account_access_logs (date, time, IP and
--   action, for 6 months after the deletion), and the Auth records about her
--   go (step 11 of the deletion, done here because it scans the Auth log);
-- - access records of deleted accounts past their 6 months go (Q4);
-- - the `user_deleted` record the Auth server writes when an account is
--   deleted on the panel keeps only its date, time and action (it carries
--   the e-mail);
-- - the Auth server's own records older than 6 months go, for every account
--   (P6).
create function private.purge_expired_access_logs()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_pending uuid[];
  v_pending_text text[];
begin
  -- Locked, so a deletion committed meanwhile waits for the next run.
  select array_agg(l.profile_id order by l.profile_id)
  into v_pending
  from (
    select d.profile_id
    from private.account_deletions d
    where d.access_logs_moved_at is null
    for update
  ) as l;
  if v_pending is not null then
    v_pending_text := v_pending::text[];
    insert into private.deleted_account_access_logs (profile_id, occurred_at, ip_address, action, purge_after)
    select
      d.profile_id,
      coalesce(a.created_at, d.deleted_at),
      private.try_inet(a.ip_address),
      coalesce(nullif(a.payload ->> 'action', ''), 'unknown'),
      d.deleted_at + interval '6 months'
    from auth.audit_log_entries a
    join private.account_deletions d on d.profile_id::text = a.payload ->> 'actor_id'
    where a.payload ->> 'actor_id' = any (v_pending_text);
    delete from auth.audit_log_entries a
    where a.payload ->> 'actor_id' = any (v_pending_text)
      or a.payload -> 'traits' ->> 'user_id' = any (v_pending_text);
    update private.account_deletions d
    set access_logs_moved_at = now()
    where d.profile_id = any (v_pending);
  end if;

  delete from private.deleted_account_access_logs l where l.purge_after <= now();

  update auth.audit_log_entries a
  set payload = json_build_object('action', a.payload ->> 'action', 'log_type', a.payload ->> 'log_type')
  where a.payload ->> 'action' = 'user_deleted'
    and (a.payload -> 'traits' is not null or a.payload -> 'actor_username' is not null);

  delete from auth.audit_log_entries a where a.created_at < now() - interval '6 months';
end;
$$;

select cron.schedule('account-cleanup', '*/10 * * * *', 'select private.kick_account_cleanup()');
select cron.schedule('purge-access-logs', '17 3 * * *', 'select private.purge_expired_access_logs()');
