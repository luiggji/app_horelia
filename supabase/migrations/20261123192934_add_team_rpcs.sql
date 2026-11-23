-- Spec 001 (tenancy), migration 8: the team functions (US-003; FR-013 to
-- FR-018; research R7). contracts/rpc.md, "Dona: equipe" and "Pessoa
-- convidada e equipe". Order in every function: signed in (42501), record
-- exists (P0002), role in that establishment (42501), business rule (P0001
-- with a code), change. The role is always checked in the establishment of
-- the record, never "in some establishment".

-- The owner invites by e-mail (p_email) or by a single-use link (no e-mail).
-- The link token is returned once; only its SHA-256 is stored.
create function public.create_invitation(
  p_establishment_id uuid,
  p_role public.membership_role,
  p_email text default null
)
returns table (invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_email text := nullif(lower(btrim(p_email)), '');
  v_status public.establishment_status;
  v_token text;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  -- A second owner is born from a role change, never from an invitation.
  if p_role is null or p_role = 'owner' then
    raise exception 'invalid_role';
  end if;

  if v_email is not null then
    if not private.is_valid_email(v_email) then
      raise exception 'invalid_email';
    end if;
    if exists (
      select 1
      from public.memberships m
      join auth.users u on u.id = m.profile_id
      where m.establishment_id = p_establishment_id
        and lower(u.email) = v_email
    ) then
      raise exception 'already_member';
    end if;
  else
    -- Two random UUIDs: 244 random bits, no extension needed.
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  end if;

  perform private.set_audit_context('owner');
  insert into public.invitations (establishment_id, role, email, token_hash, invited_by)
  values (
    p_establishment_id,
    p_role,
    v_email,
    case when v_token is not null then encode(sha256(convert_to(v_token, 'UTF8')), 'hex') end,
    v_uid
  )
  returning id into v_id;
  perform private.clear_audit_context();

  invitation_id := v_id;
  token := v_token;
  return next;
end;
$$;

-- Whether the person who sent the invitation is still an active owner of
-- that establishment (the trigger on memberships also cancels the rest).
create function private.invited_by_active_owner(p_invitation public.invitations)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.establishment_id = p_invitation.establishment_id
      and m.profile_id = p_invitation.invited_by
      and m.role = 'owner'
      and m.status = 'active'
  );
$$;

-- pending → cancelled, by the owner.
create function public.cancel_invitation(p_invitation_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_invitation public.invitations;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_invitation from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(v_invitation.establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_invitation.status <> 'pending' then
    raise exception 'invitation_not_pending';
  end if;

  perform private.set_audit_context('owner');
  update public.invitations set status = 'cancelled' where id = p_invitation_id;
  perform private.clear_audit_context();
end;
$$;

-- E-mail invitation: only the person signed in with that e-mail, confirmed,
-- accepts; the membership is active at once (SC-004).
create function public.accept_invitation(p_invitation_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_invitation public.invitations;
  v_email text;
  v_membership uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_invitation from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select lower(u.email) into v_email
  from auth.users u
  where u.id = v_uid and u.email_confirmed_at is not null;
  if v_invitation.email is null or v_email is null or v_email <> v_invitation.email then
    raise exception 'invitation_email_mismatch';
  end if;
  if v_invitation.status <> 'pending' then
    raise exception 'invitation_not_pending';
  end if;
  if v_invitation.expires_at <= now() then
    raise exception 'invitation_expired';
  end if;
  if not private.invited_by_active_owner(v_invitation) then
    raise exception 'invitation_revoked';
  end if;
  if exists (
    select 1 from public.memberships m
    where m.establishment_id = v_invitation.establishment_id and m.profile_id = v_uid
  ) then
    raise exception 'already_member';
  end if;

  perform private.set_audit_context('self');
  update public.invitations
  set status = 'accepted', accepted_by = v_uid, accepted_at = now()
  where id = p_invitation_id and status = 'pending' and expires_at > now();
  if not found then
    raise exception 'invitation_not_pending';
  end if;
  insert into public.memberships (establishment_id, profile_id, role)
  values (v_invitation.establishment_id, v_uid, v_invitation.role)
  returning id into v_membership;
  perform private.clear_audit_context();
  return v_membership;
end;
$$;

-- Link invitation: the first person who accepts consumes the link and waits
-- for the owner; no access yet. The conditional update makes it single-use.
create function public.accept_invitation_link(p_token text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_invitation public.invitations;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_invitation
  from public.invitations i
  where i.token_hash = encode(sha256(convert_to(coalesce(p_token, ''), 'UTF8')), 'hex')
  for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_invitation.status <> 'pending' then
    raise exception 'invitation_not_pending';
  end if;
  if v_invitation.expires_at <= now() then
    raise exception 'invitation_expired';
  end if;
  if not private.invited_by_active_owner(v_invitation) then
    raise exception 'invitation_revoked';
  end if;
  if exists (
    select 1 from public.memberships m
    where m.establishment_id = v_invitation.establishment_id and m.profile_id = v_uid
  ) then
    raise exception 'already_member';
  end if;

  perform private.set_audit_context('self');
  update public.invitations
  set status = 'awaiting_confirmation', accepted_by = v_uid, accepted_at = now()
  where id = v_invitation.id and status = 'pending' and expires_at > now();
  if not found then
    raise exception 'invitation_not_pending';
  end if;
  perform private.clear_audit_context();
  return v_invitation.id;
end;
$$;

-- awaiting_confirmation → accepted, by the owner: the membership is born.
create function public.confirm_invitation(p_invitation_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_invitation public.invitations;
  v_membership uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_invitation from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(v_invitation.establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_invitation.status <> 'awaiting_confirmation' then
    raise exception 'invitation_not_pending';
  end if;
  if not private.invited_by_active_owner(v_invitation) then
    raise exception 'invitation_revoked';
  end if;
  if exists (
    select 1 from public.memberships m
    where m.establishment_id = v_invitation.establishment_id
      and m.profile_id = v_invitation.accepted_by
  ) then
    raise exception 'already_member';
  end if;

  perform private.set_audit_context('owner');
  update public.invitations set status = 'accepted' where id = p_invitation_id;
  insert into public.memberships (establishment_id, profile_id, role)
  values (v_invitation.establishment_id, v_invitation.accepted_by, v_invitation.role)
  returning id into v_membership;
  perform private.clear_audit_context();
  return v_membership;
end;
$$;

-- An e-mail shown only by its first letter and its domain: a***@example.com.
create function private.mask_email(p_email text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case
    when p_email is null or position('@' in p_email) = 0 then null
    else left(split_part(p_email, '@', 1), 1) || '***@' || split_part(p_email, '@', 2)
  end;
$$;

-- Who accepted each link invitation still waiting for the owner, so that
-- confirming is an informed choice (FR-016): name and masked e-mail.
create function public.list_awaiting_confirmations(p_establishment_id uuid)
returns table (
  invitation_id uuid,
  role public.membership_role,
  accepted_at timestamptz,
  acceptor_name text,
  acceptor_email_masked text
)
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
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  return query
  select i.id, i.role, i.accepted_at, p.full_name, private.mask_email(u.email)
  from public.invitations i
  join public.profiles p on p.id = i.accepted_by
  left join auth.users u on u.id = i.accepted_by
  where i.establishment_id = p_establishment_id
    and i.status = 'awaiting_confirmation'
  order by i.accepted_at, i.id;
end;
$$;

-- awaiting_confirmation → declined, by the owner: no access.
create function public.decline_invitation(p_invitation_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_invitation public.invitations;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_invitation from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(v_invitation.establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_invitation.status <> 'awaiting_confirmation' then
    raise exception 'invitation_not_pending';
  end if;

  perform private.set_audit_context('owner');
  update public.invitations set status = 'declined' where id = p_invitation_id;
  perform private.clear_audit_context();
end;
$$;

-- Loads a membership for a change by the owner of its establishment.
create function private.membership_for_owner(p_membership_id uuid)
returns public.memberships
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_membership public.memberships;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_membership from public.memberships m where m.id = p_membership_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not private.has_role(v_membership.establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return v_membership;
end;
$$;

-- The owner changes a role; this is how a second owner is born. The trigger
-- on memberships refuses leaving no active owner (last_owner).
create function public.change_membership_role(p_membership_id uuid, p_role public.membership_role)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_membership public.memberships := private.membership_for_owner(p_membership_id);
begin
  if p_role is null then
    raise exception 'invalid_role';
  end if;
  if v_membership.role = p_role then
    return;
  end if;

  perform private.set_audit_context('owner');
  update public.memberships set role = p_role where id = p_membership_id;
  perform private.clear_audit_context();
end;
$$;

-- active → inactive. Access ends on the next query (FR-018).
create function public.deactivate_membership(p_membership_id uuid, p_reason text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_membership public.memberships := private.membership_for_owner(p_membership_id);
begin
  if v_membership.status <> 'active' then
    raise exception 'invalid_membership_state';
  end if;

  perform private.set_audit_context('owner', p_reason);
  update public.memberships set status = 'inactive' where id = p_membership_id;
  perform private.clear_audit_context();
end;
$$;

-- inactive → active, with the same role (FR-018).
create function public.reactivate_membership(p_membership_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_membership public.memberships := private.membership_for_owner(p_membership_id);
begin
  if v_membership.status <> 'inactive' then
    raise exception 'invalid_membership_state';
  end if;

  perform private.set_audit_context('owner');
  update public.memberships set status = 'active' where id = p_membership_id;
  perform private.clear_audit_context();
end;
$$;

-- Anyone leaves an establishment on her own, but the last owner (Q4).
create function public.leave_establishment(p_establishment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_membership uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select m.id into v_membership
  from public.memberships m
  where m.establishment_id = p_establishment_id
    and m.profile_id = v_uid
    and m.status = 'active'
  for update;
  if not found then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  perform private.set_audit_context('self');
  update public.memberships set status = 'inactive' where id = v_membership;
  perform private.clear_audit_context();
end;
$$;

grant execute on function public.create_invitation(uuid, public.membership_role, text) to authenticated;
grant execute on function public.cancel_invitation(uuid) to authenticated;
grant execute on function public.accept_invitation(uuid) to authenticated;
grant execute on function public.accept_invitation_link(text) to authenticated;
grant execute on function public.confirm_invitation(uuid) to authenticated;
grant execute on function public.decline_invitation(uuid) to authenticated;
grant execute on function public.list_awaiting_confirmations(uuid) to authenticated;
grant execute on function public.change_membership_role(uuid, public.membership_role) to authenticated;
grant execute on function public.deactivate_membership(uuid, text) to authenticated;
grant execute on function public.reactivate_membership(uuid) to authenticated;
grant execute on function public.leave_establishment(uuid) to authenticated;
