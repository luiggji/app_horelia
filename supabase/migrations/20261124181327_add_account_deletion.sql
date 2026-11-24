-- Spec 003 (conta e acesso), migration 12: deleting an account by
-- anonymising its profile (FR-028 to FR-034; Q2, Q4; P1, P2; research R1 to
-- R6; ADR-0027). Resolves F10 of spec 001: the profile no longer goes away
-- with the login account, so memberships, organizations, invitations,
-- platform roles and the audit log keep pointing to it, without personal
-- data. specs/003-conta-e-acesso/data-model.md, "O que a exclusão faz com
-- cada dado", is the order followed by private.erase_account.

-- ---------------------------------------------------------------------------
-- Tables (private: no API role reads them)
-- ---------------------------------------------------------------------------

-- "An account was deleted, and when", without personal data (FR-031), and
-- the queue of the steps outside Horélia (research R7). Its id is the only
-- identifier the Edge Function logs.
create table private.account_deletions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  origin text not null,
  deleted_at timestamptz not null,
  analytics_status text not null default 'pending',
  apple_status text not null default 'not_needed',
  attempts int not null default 0,
  next_attempt_at timestamptz not null default now(),
  last_error_code text,
  needs_attention boolean not null default false,
  -- Null until the daily job moves her access records (step 11).
  access_logs_moved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint account_deletions_profile_id_key unique (profile_id),
  constraint account_deletions_origin check (origin in ('app', 'admin')),
  -- Stays pending until PostHog answers: without its secrets, the step is
  -- tried again later (not_configured is not final).
  constraint account_deletions_analytics_status check (analytics_status in ('pending', 'done')),
  constraint account_deletions_apple_status check (apple_status in ('not_needed', 'pending', 'done', 'no_token')),
  constraint account_deletions_attempts check (attempts >= 0),
  constraint account_deletions_error_code check (last_error_code ~ '^[a-z0-9_]{1,64}$')
);

comment on table private.account_deletions is
  'Deleted accounts and the pending steps outside Horélia (spec 003, ADR-0027). No personal data.';

create index account_deletions_pending_idx
  on private.account_deletions (next_attempt_at)
  where analytics_status = 'pending' or apple_status = 'pending';

create trigger account_deletions_set_updated_at
  before update on private.account_deletions
  for each row execute function private.set_updated_at();

alter table private.account_deletions enable row level security;
revoke all on table private.account_deletions from anon, authenticated, service_role;

-- Date, time, IP and action of each access of a deleted account, for the 6
-- months of the Marco Civil (Q4), tied only to the anonymous profile.
create table private.deleted_account_access_logs (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  occurred_at timestamptz not null,
  ip_address inet,
  action text not null,
  purge_after timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table private.deleted_account_access_logs is
  'Access records of deleted accounts, kept 6 months (spec 003, Q4). No e-mail.';

create index deleted_account_access_logs_purge_after_idx
  on private.deleted_account_access_logs (purge_after);
create index deleted_account_access_logs_profile_id_idx
  on private.deleted_account_access_logs (profile_id);

create trigger deleted_account_access_logs_set_updated_at
  before update on private.deleted_account_access_logs
  for each row execute function private.set_updated_at();

alter table private.deleted_account_access_logs enable row level security;
revoke all on table private.deleted_account_access_logs from anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Invitations (P2, research R5)
-- ---------------------------------------------------------------------------

-- An invitation whose e-mail was erased by a deletion has neither e-mail nor
-- link. That is only allowed once it is closed.
alter table public.invitations drop constraint invitations_one_channel;
alter table public.invitations add constraint invitations_one_channel check (
  (email is null) <> (token_hash is null)
  or (email is null and token_hash is null and status in ('accepted', 'declined', 'cancelled'))
);

-- A closed establishment is read-only (spec 001), with one exception: the
-- deletion of an account erases the e-mail of her invitations and cancels
-- the pending ones there too. Only with the horelia.erasure mark of the
-- deletion's own transaction, and only in those two columns.
create function private.invitations_guard_open()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE'
    and coalesce(current_setting('horelia.erasure', true), '') = 'on'
    and (to_jsonb(new) - array['email', 'status', 'updated_at'])
      = (to_jsonb(old) - array['email', 'status', 'updated_at']) then
    return new;
  end if;
  if exists (
    select 1 from public.establishments e
    where e.id = new.establishment_id and e.status = 'closed'
  ) then
    raise exception 'establishment_closed';
  end if;
  return new;
end;
$$;

drop trigger invitations_guard_open on public.invitations;
create trigger invitations_guard_open
  before insert or update on public.invitations
  for each row execute function private.invitations_guard_open();

-- The audit log is immutable, so from now on it keeps the invitee's e-mail
-- masked (a***@example.com), as the owner already sees it elsewhere. No
-- invitation existed in the cloud before this migration (research R5).
create or replace function private.audit_invitations()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'invitation.created', 'invitations', new.id, null,
      jsonb_build_object(
        'role', new.role,
        'channel', case when new.email is null then 'link' else 'email' end,
        'email', private.mask_email(new.email),
        'status', new.status,
        'expires_at', new.expires_at
      )
    );
  elsif new.status is distinct from old.status then
    perform private.write_audit(
      new.establishment_id,
      case old.status::text || '>' || new.status::text
        when 'pending>cancelled' then 'invitation.cancelled'
        when 'awaiting_confirmation>cancelled' then 'invitation.cancelled'
        when 'pending>accepted' then 'invitation.accepted'
        when 'pending>awaiting_confirmation' then 'invitation.accepted'
        when 'awaiting_confirmation>accepted' then 'invitation.confirmed'
        when 'awaiting_confirmation>declined' then 'invitation.declined'
        else 'invitation.status_changed'
      end,
      'invitations', new.id,
      jsonb_build_object('status', old.status),
      jsonb_build_object('status', new.status, 'accepted_by', new.accepted_by)
    );
  end if;
  return null;
end;
$$;

-- Records written by the spec 001 trigger before this migration may hold
-- the invitee's full e-mail in invitation.created. From here on no record
-- can (the trigger above masks it), so they are masked once, now, and no
-- deletion needs to touch the log later. The log stays immutable for every
-- other change: the guard is off only inside this function, which no API
-- role can run and which is dropped right after it runs.
create function private.mask_invitation_emails_in_audit_log()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
begin
  alter table public.audit_log disable trigger audit_log_refuse_update_delete;
  update public.audit_log a
  set new_data = jsonb_set(a.new_data, '{email}', to_jsonb(private.mask_email(a.new_data ->> 'email')))
  where a.action = 'invitation.created'
    and a.new_data ->> 'email' like '%@%'
    and a.new_data ->> 'email' not like '%***@%';
  get diagnostics v_count = row_count;
  alter table public.audit_log enable trigger audit_log_refuse_update_delete;
  return v_count;
end;
$$;

select private.mask_invitation_emails_in_audit_log();
-- It ran once; nothing may turn the guard off again.
drop function private.mask_invitation_emails_in_audit_log();

-- ---------------------------------------------------------------------------
-- The deletion
-- ---------------------------------------------------------------------------

-- A closed establishment is read-only in every table that belongs to it
-- (spec 001). The deletion of an account may still erase personal data
-- there, in its own transaction, with the horelia.erasure mark: spec 005
-- erases the note of her appointments, also in a closed establishment
-- (spec 005, research R20). Inserts are always refused.
create or replace function private.guard_establishment_open()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and coalesce(current_setting('horelia.erasure', true), '') = 'on' then
    return new;
  end if;
  if exists (
    select 1 from public.establishments e
    where e.id = new.establishment_id and e.status = 'closed'
  ) then
    raise exception 'establishment_closed';
  end if;
  return new;
end;
$$;

-- How many upcoming appointments the deletion cancels, for the summary
-- (FR-034). Zero until spec 005, whose migration replaces this function
-- (spec 005, research R20).
create function private.count_upcoming_appointments(p_profile_id uuid)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select 0;
$$;

-- An IP as the Auth server logs it (text, sometimes empty), or null.
create function private.try_inet(p_value text)
returns inet
language plpgsql
immutable
set search_path = ''
as $$
begin
  return nullif(btrim(p_value), '')::inet;
exception
  when others then
    return null;
end;
$$;

-- The establishments, not closed, where the person is the only active owner.
-- In review, approved or suspended, they refuse the deletion (sole_owner);
-- in draft, the deletion closes them (P1).
create function private.sole_owner_establishments(p_profile_id uuid)
returns table (establishment_id uuid, name text, status public.establishment_status)
language sql
stable
set search_path = ''
as $$
  select e.id, e.name, e.status
  from public.memberships m
  join public.establishments e on e.id = m.establishment_id
  where m.profile_id = p_profile_id
    and m.role = 'owner'
    and m.status = 'active'
    and e.status <> 'closed'
    and not exists (
      select 1
      from public.memberships o
      join public.profiles op on op.id = o.profile_id
      where o.establishment_id = m.establishment_id
        and o.id <> m.id
        and o.role = 'owner'
        and o.status = 'active'
        and op.deleted_at is null
    )
  order by e.name, e.id;
$$;

-- ---------------------------------------------------------------------------
-- A deleted profile never gets an access back
-- ---------------------------------------------------------------------------

-- Refuses a write that would give a deleted profile something (account_deleted):
-- a membership created, reactivated or promoted, an organization, an
-- establishment, an invitation accepted. Only the deletion's own transaction
-- (horelia.erasure) writes about a deleted profile. The profile row is
-- locked in share mode: a deletion running at the same time holds it for
-- update, so the write waits for it and then sees deleted_at.
create function private.assert_profile_active(p_profile_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_deleted_at timestamptz;
begin
  if p_profile_id is null or coalesce(current_setting('horelia.erasure', true), '') = 'on' then
    return;
  end if;
  select p.deleted_at into v_deleted_at
  from public.profiles p
  where p.id = p_profile_id
  for share;
  if v_deleted_at is not null then
    raise exception 'account_deleted';
  end if;
end;
$$;

-- Only the writes that give access are refused: a new membership, one that
-- becomes active again, and a role change. Deactivating and plain updates
-- (a backfill of a later spec, say) pass. The trigger name sorts before
-- memberships_keep_owner, so this one locks the profile before that one
-- locks the establishment: the same order as the deletion, no deadlock.
create function private.memberships_guard_deleted_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT'
    or (new.status = 'active' and old.status is distinct from 'active')
    or new.role is distinct from old.role then
    perform private.assert_profile_active(new.profile_id);
  end if;
  return new;
end;
$$;

create trigger memberships_guard_deleted_profile
  before insert or update on public.memberships
  for each row execute function private.memberships_guard_deleted_profile();

-- The same for what spec 001 lets an account create by itself, so its
-- functions refuse a deleted account even without the API pre-request
-- (migration 13): an organization, an establishment (through the owner of
-- its organization) and the acceptance of an invitation.
create function private.organizations_refuse_deleted_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' or new.owner_profile_id is distinct from old.owner_profile_id then
    perform private.assert_profile_active(new.owner_profile_id);
  end if;
  return new;
end;
$$;

create trigger organizations_refuse_deleted_profile
  before insert or update on public.organizations
  for each row execute function private.organizations_refuse_deleted_profile();

create function private.establishments_refuse_deleted_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.assert_profile_active(
    (select o.owner_profile_id from public.organizations o where o.id = new.organization_id)
  );
  return new;
end;
$$;

create trigger establishments_refuse_deleted_owner
  before insert on public.establishments
  for each row execute function private.establishments_refuse_deleted_owner();

create function private.invitations_refuse_deleted_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.assert_profile_active(new.invited_by);
  end if;
  if new.accepted_by is not null
    and (tg_op = 'INSERT' or new.accepted_by is distinct from old.accepted_by) then
    perform private.assert_profile_active(new.accepted_by);
  end if;
  return new;
end;
$$;

create trigger invitations_refuse_deleted_profile
  before insert or update on public.invitations
  for each row execute function private.invitations_refuse_deleted_profile();

-- Always one active owner (spec 001, FR-017), and an owner whose account was
-- deleted does not count: otherwise a membership revived for a deleted
-- profile could keep an establishment "owned".
create or replace function private.memberships_keep_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.establishment_id is distinct from old.establishment_id
    or new.profile_id is distinct from old.profile_id then
    raise exception 'invalid_membership_state';
  end if;

  if old.role = 'owner' and old.status = 'active'
    and (new.role <> 'owner' or new.status <> 'active') then
    perform 1 from public.establishments e where e.id = old.establishment_id for update;
    if not exists (
      select 1
      from public.memberships m
      join public.profiles p on p.id = m.profile_id
      where m.establishment_id = old.establishment_id
        and m.id <> old.id
        and m.role = 'owner'
        and m.status = 'active'
        and p.deleted_at is null
    ) then
      raise exception 'last_owner';
    end if;
  end if;
  return new;
end;
$$;

-- Whether the caller's token comes from a code by e-mail checked at most
-- 10 minutes ago (research R2). The Auth server writes each sign-in method
-- and its time in the `amr` claim; the method name for the e-mail code is
-- one of these three.
create function private.has_recent_email_code(p_max_age interval default interval '10 minutes')
returns boolean
language sql
stable
set search_path = ''
as $$
  select exists (
    select 1
    from jsonb_array_elements(
      case
        when jsonb_typeof((select auth.jwt()) -> 'amr') = 'array' then (select auth.jwt()) -> 'amr'
        else '[]'::jsonb
      end
    ) as a(entry)
    where jsonb_typeof(a.entry) = 'object'
      and a.entry ->> 'method' in ('otp', 'magiclink', 'email/signup')
      and jsonb_typeof(a.entry -> 'timestamp') = 'number'
      and (a.entry ->> 'timestamp') ~ '^[0-9]{1,12}$'
      -- Recent, and not from the future beyond a minute of clock skew.
      and to_timestamp((a.entry ->> 'timestamp')::bigint)
        between now() - p_max_age and now() + interval '1 minute'
  );
$$;

-- The whole deletion, in one transaction (FR-029), in the order of
-- data-model.md. Called by the trigger on auth.users, so every path (the
-- app, the Supabase panel, the admin API) follows the same rules (FR-035).
-- p_origin is `app` (delete_my_account) or `admin` (anything else).
-- p_email is the account's e-mail as it was before the change: a soft delete
-- by the Auth server has already replaced it when the trigger runs.
create function private.erase_account(p_profile_id uuid, p_origin text, p_email text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile public.profiles;
  v_email text;
  v_has_apple boolean;
  v_capacity text := case when p_origin = 'app' then 'self' else 'system' end;
  v_now timestamptz := now();
  v_blocking uuid[];
  v_drafts uuid[];
begin
  if p_origin is null or p_origin not in ('app', 'admin') then
    raise exception 'invalid_origin';
  end if;

  -- 0. One deletion at a time per profile; a second one changes nothing.
  select * into v_profile from public.profiles p where p.id = p_profile_id for update;
  if not found or v_profile.deleted_at is not null then
    return;
  end if;
  v_email := lower(nullif(btrim(p_email), ''));
  if v_email is null then
    select lower(u.email) into v_email from auth.users u where u.id = p_profile_id;
  end if;
  v_has_apple := exists (
    select 1 from auth.identities i where i.user_id = p_profile_id and i.provider = 'apple'
  );

  -- 1. The establishments she owns are locked before counting owners, so two
  -- owners deleting at the same time cannot leave one without an owner.
  perform 1
  from public.establishments e
  where e.status <> 'closed'
    and e.id in (
      select m.establishment_id
      from public.memberships m
      where m.profile_id = p_profile_id and m.role = 'owner' and m.status = 'active'
    )
  order by e.id
  for update;

  select array_agg(s.establishment_id order by s.establishment_id)
  into v_blocking
  from private.sole_owner_establishments(p_profile_id) s
  where s.status in ('pending_review', 'approved', 'suspended');
  if v_blocking is not null then
    raise exception 'sole_owner' using detail = array_to_string(v_blocking, ',');
  end if;

  -- From here to the end, the writes are the deletion's own: the guards of
  -- closed establishments and of deleted profiles let them through.
  perform set_config('horelia.erasure', 'on', true);

  -- 2. Drafts where she is the only owner are closed (P1).
  select array_agg(s.establishment_id)
  into v_drafts
  from private.sole_owner_establishments(p_profile_id) s
  where s.status = 'draft';
  if v_drafts is not null then
    perform private.set_audit_context(v_capacity, 'owner_account_deleted');
    update public.establishments e set status = 'closed' where e.id = any (v_drafts);
  end if;

  -- 3. Active memberships in establishments not closed are deactivated; the
  -- trigger of spec 001 cancels the invitations she sent as owner
  -- (inviter_no_longer_owner). 4. Memberships in closed establishments stay.
  perform private.set_audit_context(v_capacity, 'account_deleted');
  update public.memberships m
  set status = 'inactive'
  where m.profile_id = p_profile_id
    and m.status = 'active'
    and exists (
      select 1 from public.establishments e
      where e.id = m.establishment_id and e.status <> 'closed'
    );

  -- 6 and 7. Invitations (P2), also in closed establishments: link
  -- invitations she accepted that still wait for the owner are cancelled, so
  -- no membership is born for the anonymous profile; every invitation with
  -- her e-mail, or accepted by her, loses the e-mail; pending ones are
  -- cancelled.
  update public.invitations i
  set status = 'cancelled'
  where i.accepted_by = p_profile_id and i.status = 'awaiting_confirmation';
  if v_email is not null then
    update public.invitations i
    set email = null,
      status = case when i.status = 'pending' then 'cancelled'::public.invitation_status else i.status end
    where i.email = v_email;
  end if;
  update public.invitations i
  set email = null
  where i.accepted_by = p_profile_id and i.email is not null;

  -- 8. Support accesses she opened are ended.
  update public.support_access_grants g
  set ended_at = greatest(v_now, g.starts_at)
  where g.support_profile_id = p_profile_id
    and g.ended_at is null
    and g.expires_at > v_now;

  -- 9. Platform roles are revoked.
  update public.platform_roles r
  set revoked_at = v_now, revoked_by = (select auth.uid())
  where r.profile_id = p_profile_id and r.revoked_at is null;

  -- 10. An open request for a copy has nowhere to go any more.
  update private.data_copy_requests d
  set status = 'cancelled'
  where d.profile_id = p_profile_id and d.status = 'pending';

  -- 11. Access records: date, time, IP and action stay 6 months (Q4) and the
  -- Auth server's own records, which carry the e-mail, go. Finding them
  -- means scanning the Auth log, which has no index for it, so the daily job
  -- does it (private.purge_expired_access_logs, migration 14), for every
  -- deletion with access_logs_moved_at still null, within 24 hours. The
  -- deletion itself stays fast for the app.

  -- 12. The profile keeps only its id and dates.
  update public.profiles p
  set full_name = null,
    phone_e164 = null,
    terms_version = null,
    terms_accepted_at = null,
    privacy_version = null,
    privacy_accepted_at = null,
    deleted_at = v_now
  where p.id = p_profile_id;

  -- 13. The record of the deletion, with the steps outside Horélia pending.
  insert into private.account_deletions (profile_id, origin, deleted_at, analytics_status, apple_status)
  values (
    p_profile_id, p_origin, v_now, 'pending',
    case when v_has_apple then 'pending' else 'not_needed' end
  )
  on conflict (profile_id) do nothing;

  perform set_config('horelia.erasure', '', true);
  perform private.clear_audit_context();
  -- 14. The login account, its identities, sessions, refresh tokens and
  -- pending codes go with the row of auth.users, by the Auth cascade.
end;
$$;

-- Before the row of auth.users goes, whoever deletes it. Without the mark
-- of delete_my_account, the deletion came from the panel or the admin API.
create function private.handle_deleted_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.erase_account(
    old.id,
    coalesce(nullif(current_setting('horelia.deletion_origin', true), ''), 'admin'),
    old.email
  );
  perform set_config('horelia.deletion_origin', '', true);
  return old;
end;
$$;

-- The Auth server can also delete softly (admin API with should_soft_delete):
-- it keeps the row, scrambles the e-mail and the phone and fills deleted_at.
-- The same deletion runs then, with the e-mail from before the change, and
-- the same refusal of the only active owner (sole_owner) stops it.
create function private.handle_soft_deleted_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.erase_account(new.id, 'admin', old.email);
  return null;
end;
$$;

-- The foreign key and the trigger change together (research R1): there is
-- never a moment when deleting an account on the panel leaves the profile
-- with a name and a phone, or deletes it.
alter table public.profiles drop constraint profiles_id_fkey;

create trigger on_auth_user_deleted
  before delete on auth.users
  for each row execute function private.handle_deleted_user();

create trigger on_auth_user_soft_deleted
  after update of deleted_at on auth.users
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.handle_soft_deleted_user();

-- A new login never takes over a deleted profile: the Auth server gives a
-- new account a new id, but the admin API accepts an id, and the spec 001
-- trigger would silently keep the anonymous profile (on conflict do nothing).
-- Otherwise as in spec 001: copies the name Google or Apple sent when it
-- fits the rule.
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := nullif(
    btrim(coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', '')),
    ''
  );
begin
  if exists (
    select 1 from public.profiles p where p.id = new.id and p.deleted_at is not null
  ) then
    raise exception 'account_deleted';
  end if;
  if v_name is not null and char_length(v_name) not between 2 and 120 then
    v_name := null;
  end if;
  insert into public.profiles (id, full_name)
  values (new.id, v_name)
  on conflict (id) do nothing;
  return new;
end;
$$;

comment on table public.profiles is
  'Global account of a person (spec 001). Created by a trigger on auth.users; '
  'anonymised, never deleted, when the account is deleted (spec 003).';

-- ---------------------------------------------------------------------------
-- Functions for the app
-- ---------------------------------------------------------------------------

-- What deleting undoes, for the Excluir conta screen (FR-034). The blocking
-- establishments are the same ones the deletion refuses, so the screen warns
-- before a code is spent (research R3).
create function public.get_account_deletion_summary()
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
    )
  );
end;
$$;

-- Deletes the caller's account (FR-028), only with a code by e-mail checked
-- in the last 10 minutes (reauthentication_required). Deleting the row of
-- auth.users fires the trigger above; everything happens or nothing does.
create function public.delete_my_account()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_deleted_at timestamptz;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select p.deleted_at into v_deleted_at from public.profiles p where p.id = v_uid;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_deleted_at is not null then
    raise exception 'account_deleted';
  end if;
  if not private.has_recent_email_code() then
    raise exception 'reauthentication_required';
  end if;

  perform set_config('horelia.deletion_origin', 'app', true);
  delete from auth.users u where u.id = v_uid;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select p.deleted_at into v_deleted_at from public.profiles p where p.id = v_uid;
  return jsonb_build_object('deleted_at', v_deleted_at);
end;
$$;

grant execute on function public.get_account_deletion_summary() to authenticated;
grant execute on function public.delete_my_account() to authenticated;
