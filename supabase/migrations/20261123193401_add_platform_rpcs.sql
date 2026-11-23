-- Spec 001 (tenancy), migration 9: the Horélia admin and support functions
-- (US-005; FR-019 to FR-021; Q1, ADR-0025). contracts/rpc.md, "Admin
-- Horélia", "Admin e suporte" and "Suporte Horélia". In the log, the admin
-- always acts as platform_admin, even in an establishment she owns.

-- ---------------------------------------------------------------------------
-- Review of establishments (admin)
-- ---------------------------------------------------------------------------

create function private.admin_change_status(
  p_establishment_id uuid,
  p_from public.establishment_status,
  p_to public.establishment_status,
  p_reason text,
  p_reason_required boolean,
  p_require_complete boolean default false
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_status public.establishment_status;
  v_missing text[];
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status
  from public.establishments e
  where e.id = p_establishment_id
  for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.is_platform_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_reason_required and nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  if v_status <> p_from then
    raise exception 'invalid_status_transition';
  end if;
  -- The owner may have edited it while in review (Q3): check again.
  if p_require_complete then
    v_missing := private.missing_requirements(p_establishment_id);
    if cardinality(v_missing) > 0 then
      raise exception 'establishment_incomplete' using detail = array_to_string(v_missing, ',');
    end if;
  end if;

  perform private.set_audit_context('platform_admin', p_reason);
  update public.establishments set status = p_to where id = p_establishment_id;
  perform private.clear_audit_context();
end;
$$;

-- pending_review → approved, only if nothing required is missing. With
-- `listed`, it appears on the next query (SC-006).
create function public.approve_establishment(p_establishment_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.admin_change_status(p_establishment_id, 'pending_review', 'approved', null, false, true);
$$;

-- pending_review → draft, with the reason the owner reads in the log.
create function public.return_establishment_to_draft(p_establishment_id uuid, p_reason text)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.admin_change_status(p_establishment_id, 'pending_review', 'draft', p_reason, true);
$$;

-- approved → suspended, with a reason. The team keeps reading it.
create function public.suspend_establishment(p_establishment_id uuid, p_reason text)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.admin_change_status(p_establishment_id, 'approved', 'suspended', p_reason, true);
$$;

-- suspended → approved.
create function public.reactivate_establishment(p_establishment_id uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.admin_change_status(p_establishment_id, 'suspended', 'approved', null, false);
$$;

-- What the admin needs to review: the owners' names and in how many other
-- establishments the same document appears (edge case of the spec).
create function public.get_establishment_review(p_establishment_id uuid)
returns table (owner_names text[], same_document_count int)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.is_platform_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  return query
  select
    (
      select array_agg(coalesce(p.full_name, '') order by p.full_name)
      from public.memberships m
      join public.profiles p on p.id = m.profile_id
      where m.establishment_id = p_establishment_id
        and m.role = 'owner'
        and m.status = 'active'
    ),
    (
      select count(*)::int
      from public.establishments_private mine
      join public.establishments_private other
        on other.document_number = mine.document_number
       and other.establishment_id <> mine.establishment_id
      where mine.establishment_id = p_establishment_id
    );
end;
$$;

-- ---------------------------------------------------------------------------
-- Logged read of the private data (Q1, ADR-0025): the admin, or support
-- with an open access to that establishment. The owner reads her own data
-- directly in the table, without a record.
-- ---------------------------------------------------------------------------

create function public.read_establishment_private(p_establishment_id uuid)
returns table (
  document_type text,
  document_number text,
  contact_email text,
  contact_phone_e164 text
)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  v_capacity text;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if private.is_platform_admin() then
    v_capacity := 'platform_admin';
  elsif private.has_support_access(p_establishment_id) then
    v_capacity := 'platform_support';
  else
    raise exception 'forbidden' using errcode = '42501';
  end if;

  perform private.set_audit_context(v_capacity);
  perform private.write_audit(
    p_establishment_id, 'establishment_private.read', 'establishments_private',
    p_establishment_id, null, null
  );
  perform private.clear_audit_context();

  return query
  select p.document_type, p.document_number, p.contact_email, p.contact_phone_e164
  from public.establishments_private p
  where p.establishment_id = p_establishment_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- Platform roles (admin). The admin is checked first, so nobody else learns
-- whether an e-mail has an account.
-- ---------------------------------------------------------------------------

-- The one account a platform role can go to: that e-mail, confirmed, and not
-- a single sign-on account. None at all: not_found. Only unconfirmed or SSO
-- accounts: account_not_eligible. More than one: account_ambiguous.
create function private.confirmed_account_id(p_email text)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ids uuid[];
begin
  select array_agg(u.id) into v_ids
  from auth.users u
  where lower(u.email) = lower(btrim(p_email))
    and u.email_confirmed_at is not null
    and not u.is_sso_user;
  if cardinality(v_ids) = 1 then
    return v_ids[1];
  end if;
  if cardinality(v_ids) > 1 then
    raise exception 'account_ambiguous';
  end if;
  if exists (select 1 from auth.users u where lower(u.email) = lower(btrim(p_email))) then
    raise exception 'account_not_eligible';
  end if;
  raise exception 'not_found' using errcode = 'P0002';
end;
$$;

create function public.grant_platform_role(p_email text, p_role public.platform_role)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_profile uuid;
  v_id uuid;
begin
  if v_uid is null or not private.is_platform_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  v_profile := private.confirmed_account_id(p_email);
  if p_role is null then
    raise exception 'invalid_role';
  end if;
  if exists (
    select 1 from public.platform_roles r
    where r.profile_id = v_profile and r.role = p_role and r.revoked_at is null
  ) then
    raise exception 'role_already_granted';
  end if;

  perform private.set_audit_context('platform_admin');
  insert into public.platform_roles (profile_id, role, granted_by)
  values (v_profile, p_role, v_uid)
  returning id into v_id;
  perform private.clear_audit_context();
  return v_id;
end;
$$;

create function public.revoke_platform_role(p_profile_id uuid, p_role public.platform_role)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
begin
  if v_uid is null or not private.is_platform_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select r.id into v_id
  from public.platform_roles r
  where r.profile_id = p_profile_id and r.role = p_role and r.revoked_at is null
  for update;
  if not found then
    raise exception 'role_not_granted';
  end if;

  perform private.set_audit_context('platform_admin');
  update public.platform_roles set revoked_at = now(), revoked_by = v_uid where id = v_id;
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- Support access (FR-021): read-only, with a reason of at least 10
-- characters, 1 to 60 minutes, one open access per establishment and at most
-- five open at a time per support person. The owner sees it in her log.
-- ---------------------------------------------------------------------------

create function public.open_support_access(
  p_establishment_id uuid,
  p_reason text,
  p_minutes int default 60
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.is_platform_support() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  if char_length(btrim(p_reason)) < 10 then
    raise exception 'reason_too_short';
  end if;
  if p_minutes is null or p_minutes not between 1 and 60 then
    raise exception 'invalid_duration';
  end if;

  -- One support person at a time: two calls cannot both pass the limits.
  perform 1 from public.profiles p where p.id = v_uid for update;
  if exists (
    select 1 from public.support_access_grants g
    where g.support_profile_id = v_uid
      and g.establishment_id = p_establishment_id
      and g.ended_at is null
      and g.expires_at > now()
  ) then
    raise exception 'support_access_already_open';
  end if;
  if (
    select count(*) from public.support_access_grants g
    where g.support_profile_id = v_uid and g.ended_at is null and g.expires_at > now()
  ) >= 5 then
    raise exception 'too_many_support_accesses';
  end if;

  perform private.set_audit_context('platform_support');
  insert into public.support_access_grants (establishment_id, support_profile_id, reason, starts_at, expires_at)
  values (p_establishment_id, v_uid, btrim(p_reason), now(), now() + make_interval(mins => p_minutes))
  returning id into v_id;
  perform private.clear_audit_context();
  return v_id;
end;
$$;

-- Ends an access before its time: whoever opened it, or the admin. An access
-- already ended or expired is left as it is.
create function public.close_support_access(p_grant_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_grant public.support_access_grants;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_grant from public.support_access_grants g where g.id = p_grant_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_grant.support_profile_id <> v_uid and not private.is_platform_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_grant.ended_at is not null or v_grant.expires_at <= now() then
    return;
  end if;

  perform private.set_audit_context(
    case when v_grant.support_profile_id = v_uid then 'platform_support' else 'platform_admin' end
  );
  update public.support_access_grants set ended_at = now() where id = p_grant_id;
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- The first admin (FR-019): run once by the owner of Horélia in the SQL
-- Editor, after creating his own account. No grant to any API role.
-- ---------------------------------------------------------------------------

create function private.bootstrap_platform_admin(p_email text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile uuid;
  v_id uuid;
begin
  if exists (select 1 from public.platform_roles r where r.role = 'admin' and r.revoked_at is null) then
    raise exception 'platform_admin_exists';
  end if;
  v_profile := private.confirmed_account_id(p_email);

  perform private.set_audit_context('system');
  insert into public.platform_roles (profile_id, role) values (v_profile, 'admin') returning id into v_id;
  perform private.clear_audit_context();
  return v_id;
end;
$$;

grant execute on function public.approve_establishment(uuid) to authenticated;
grant execute on function public.return_establishment_to_draft(uuid, text) to authenticated;
grant execute on function public.suspend_establishment(uuid, text) to authenticated;
grant execute on function public.reactivate_establishment(uuid) to authenticated;
grant execute on function public.get_establishment_review(uuid) to authenticated;
grant execute on function public.read_establishment_private(uuid) to authenticated;
grant execute on function public.grant_platform_role(text, public.platform_role) to authenticated;
grant execute on function public.revoke_platform_role(uuid, public.platform_role) to authenticated;
grant execute on function public.open_support_access(uuid, text, int) to authenticated;
grant execute on function public.close_support_access(uuid) to authenticated;
