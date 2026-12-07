-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M9: what the deletion of an account does to the data of
-- spec 010, and what the copy of her data shows (data-model.md, "Exclusão
-- da conta e cópia dos dados (migration 9)"; constitution, rule 12). Her
-- recovery codes, her count of errors, her browsers, the sessions of the
-- computer of the salon, her "sign out everywhere", her skips and the
-- requests to reset her factor go; the acceptances of the terms of the
-- establishment stay, pointing to the anonymized profile (the proof); the
-- invitations with her e-mail lose it (spec 003) and keep the mask; the TOTP
-- factors leave Auth by the step second_factor of account-cleanup.
-- FR-050, FR-061.

-- ---------------------------------------------------------------------------
-- The deletion (the pattern of specs 006 to 009: a trigger on the profile)
-- ---------------------------------------------------------------------------

create function private.erase_access_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from private.second_factor_recovery_codes where profile_id = new.id;
  delete from private.second_factor_attempts where profile_id = new.id;
  delete from private.second_factor_reset_requests where profile_id = new.id;
  delete from private.shared_device_sessions where profile_id = new.id;
  delete from private.account_sign_outs where profile_id = new.id;
  delete from public.web_push_subscriptions where profile_id = new.id;
  delete from public.onboarding_skips where profile_id = new.id;
  return null;
end;
$$;

create trigger profiles_erase_access
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.erase_access_of_profile();

-- ---------------------------------------------------------------------------
-- The TOTP factors leave Auth (account-cleanup, step second_factor; F86):
-- pending when she had one at the deletion.
-- ---------------------------------------------------------------------------

alter table private.account_deletions add column second_factor_status text not null default 'not_needed';
alter table private.account_deletions add constraint account_deletions_second_factor_status
  check (second_factor_status in ('not_needed', 'pending', 'done'));

create function private.mark_second_factor_cleanup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (select 1 from auth.mfa_factors f where f.user_id = new.profile_id) then
    new.second_factor_status := 'pending';
  end if;
  return new;
end;
$$;

create trigger account_deletions_mark_second_factor
  before insert on private.account_deletions
  for each row execute function private.mark_second_factor_cleanup();

drop index private.account_deletions_pending_idx;
create index account_deletions_pending_idx on private.account_deletions (next_attempt_at)
  where analytics_status = 'pending' or apple_status = 'pending' or second_factor_status = 'pending';

-- claim_account_cleanups: recreated from spec 003 with second_factor_pending
-- (a new column of the answer, so the function is dropped and created).
drop function public.claim_account_cleanups(int);

create function public.claim_account_cleanups(p_limit int default 10)
returns table (
  deletion_id uuid,
  profile_id uuid,
  analytics_pending boolean,
  apple_pending boolean,
  apple_refresh_token_ciphertext text,
  apple_key_version smallint,
  second_factor_pending boolean
)
language sql
security definer
set search_path = ''
as $$
  with picked as (
    select d.id
    from private.account_deletions d
    where (d.analytics_status = 'pending' or d.apple_status = 'pending' or d.second_factor_status = 'pending')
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
    returning d.id, d.profile_id, d.analytics_status, d.apple_status, d.second_factor_status
  )
  select c.id, c.profile_id, c.analytics_status = 'pending', c.apple_status = 'pending', null::text, null::smallint,
    c.second_factor_status = 'pending'
  from claimed c
  order by c.id;
$$;

-- finish_account_cleanup: recreated from spec 003 with the step
-- second_factor (done, not_configured or failed).
create or replace function public.finish_account_cleanup(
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
  if p_step is null or p_step not in ('analytics', 'apple', 'second_factor')
    or p_outcome is null
    or (p_step = 'analytics' and p_outcome not in ('done', 'not_configured', 'failed'))
    or (p_step = 'apple' and p_outcome not in ('done', 'no_token', 'failed'))
    or (p_step = 'second_factor' and p_outcome not in ('done', 'not_configured', 'failed'))
    or (p_outcome = 'failed' and (p_error_code is null or p_error_code !~ '^[a-z0-9_]{1,64}$')) then
    raise exception 'invalid_request';
  end if;

  select * into v_deletion from private.account_deletions d where d.id = p_deletion_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_current := case p_step
    when 'analytics' then v_deletion.analytics_status
    when 'apple' then v_deletion.apple_status
    else v_deletion.second_factor_status end;
  if v_current <> 'pending' then
    return;
  end if;

  if p_outcome in ('failed', 'not_configured') then
    update private.account_deletions d
    set last_error_code = case
        when p_outcome = 'failed' then p_error_code
        when p_step = 'second_factor' then 'auth_not_configured'
        else 'posthog_not_configured' end,
      needs_attention = d.needs_attention or d.attempts >= 20
    where d.id = p_deletion_id;
  elsif p_step = 'analytics' then
    update private.account_deletions d set analytics_status = p_outcome where d.id = p_deletion_id;
  elsif p_step = 'apple' then
    update private.account_deletions d set apple_status = p_outcome where d.id = p_deletion_id;
  else
    update private.account_deletions d set second_factor_status = 'done' where d.id = p_deletion_id;
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- The copy of her data (rule 12): the invitations she sent and received
-- (e-mail masked), her acceptances of the terms of the establishment, her
-- browsers (label and dates) and whether she has a second factor; no secret.
-- ---------------------------------------------------------------------------

create function private.export_access_data(p_profile_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'invitations_sent', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'role', i.role, 'email', i.email_masked, 'status', i.status, 'created_at', i.created_at
      ) order by i.created_at, i.id), '[]'::jsonb)
      from public.invitations i join public.establishments e on e.id = i.establishment_id
      where i.invited_by = p_profile_id
    ),
    'invitations_received', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'role', i.role, 'email', i.email_masked, 'status', i.status, 'created_at', i.created_at
      ) order by i.created_at, i.id), '[]'::jsonb)
      from public.invitations i join public.establishments e on e.id = i.establishment_id
      where i.accepted_by = p_profile_id
        or (i.email is not null and i.email = (select lower(u.email) from auth.users u where u.id = p_profile_id))
    ),
    'establishment_terms', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'establishment', e.name, 'document', a.document_kind, 'version', a.document_version, 'accepted_at', a.accepted_at
      ) order by a.accepted_at, a.id), '[]'::jsonb)
      from public.establishment_terms_acceptances a join public.establishments e on e.id = a.establishment_id
      where a.profile_id = p_profile_id
    ),
    'web_push_devices', (
      select coalesce(jsonb_agg(jsonb_build_object(
        'label', w.device_label, 'created_at', w.created_at, 'last_success_at', w.last_success_at
      ) order by w.created_at, w.id), '[]'::jsonb)
      from public.web_push_subscriptions w
      where w.profile_id = p_profile_id
    ),
    'second_factor', exists (
      select 1 from auth.mfa_factors f where f.user_id = p_profile_id and f.factor_type = 'totp' and f.status = 'verified'
    )
  );
$$;

-- kick_account_cleanup: recreated from spec 007 with the step second_factor.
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
    where (d.analytics_status = 'pending' or d.apple_status = 'pending' or d.second_factor_status = 'pending')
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
-- get_account_deletion_summary: recreated from spec 009 with the second
-- factor and the browsers (spec 010).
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
    ),
    -- Spec 009: the salons where her professional profile stays after the
    -- deletion, which the owner may erase (FR-044).
    'staff_profiles', (
      select coalesce(jsonb_agg(e.name order by e.name, e.id), '[]'::jsonb)
      from public.staff_members s
      join public.establishments e on e.id = s.establishment_id
      where s.profile_id = v_uid and e.status <> 'closed'
    ),
    -- Spec 010: her second factor and the browsers with notices of the panel
    -- go with the account.
    'second_factor', exists (
      select 1 from auth.mfa_factors f where f.user_id = v_uid and f.factor_type = 'totp' and f.status = 'verified'
    ) or exists (select 1 from private.second_factor_recovery_codes c where c.profile_id = v_uid),
    'web_push_devices', (select count(*)::int from public.web_push_subscriptions w where w.profile_id = v_uid)
  );
end;
$$;

-- account_data_export: recreated from spec 008 with the access to the panel.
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
  -- Spec 007: the places she keeps and her reviews. Spec 009: her
  -- professional profiles. Spec 008: her records in the salons.
  return v_result || private.export_review_data(p_profile_id)
    || jsonb_build_object('staff_profiles', private.export_staff_data(p_profile_id))
    || jsonb_build_object('salon_records', private.export_salon_records(p_profile_id))
    -- Spec 010: the access to the panel.
    || jsonb_build_object('negocios_access', private.export_access_data(p_profile_id));
end;
$$;

revoke execute on function private.erase_access_of_profile() from public, anon, authenticated, service_role;
revoke execute on function private.mark_second_factor_cleanup() from public, anon, authenticated, service_role;
revoke execute on function private.export_access_data(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.account_data_export(uuid) from public, anon, authenticated, service_role;
revoke execute on function public.get_account_deletion_summary() from public, anon, service_role;
revoke execute on function public.claim_account_cleanups(int) from public, anon, authenticated;
revoke execute on function public.finish_account_cleanup(uuid, text, text, text) from public, anon, authenticated;

grant execute on function public.get_account_deletion_summary() to authenticated;
grant execute on function public.claim_account_cleanups(int) to service_role;
grant execute on function public.finish_account_cleanup(uuid, text, text, text) to service_role;
revoke execute on function private.kick_account_cleanup() from public, anon, authenticated, service_role;
