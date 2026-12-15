-- Pre-beta security audit (F105), note A3, in two parts.
--
-- 1. Only Horélia opens a salon in the closed beta (spec 010, FR-001): by the
--    draft of the admin (admin_create_establishment_draft) and the invitation
--    of the owner. create_establishment (spec 001) was still open to any
--    signed-in account; EXECUTE leaves authenticated. The function stays,
--    without callers: nothing in apps/, packages/, tools/, supabase/functions
--    or seed.sql calls it (checked on 15/12/2026); only pgTAP did, and now
--    builds its salons as postgres (tests.create_establishment).
--
-- 2. Sending invitations by e-mail has a pace and a ceiling, counted from the
--    invitations already recorded (each send, first or again, is one row):
--    - one send to the same e-mail in the same salon every 2 minutes, for
--      everyone, the admin included: invitation_sent_recently;
--    - at most 20 sends by the salon in 24 hours: invitation_daily_limit.
--      The sends of the admin (issued_by_platform) neither count nor are
--      held by it.
--    Default of the orchestrator, which the owner of the product may change:
--    the two numbers live only in private.check_invitation_send_limits.
--    Invitations by link send no e-mail and are not counted.
--    create_invitation, resend_invitation and private.invite_owner (behind
--    admin_invite_owner and admin_create_establishment_draft) are recreated
--    from their newest definitions (20261205120400 and 20261205120100) with
--    the check, and lock the row of the salon first, so two sends at the same
--    time are counted one after the other. Nothing new goes to audit_log.
-- Refs: 010 FR-001, FR-004; audit F105 A3.

-- ---------------------------------------------------------------------------
-- 1. Opening a salon
-- ---------------------------------------------------------------------------

revoke execute on function public.create_establishment(text, public.establishment_kind)
  from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 2. The pace and the ceiling of the sends
-- ---------------------------------------------------------------------------

-- Both counts read the sends of one salon by time.
create index invitations_establishment_created_idx
  on public.invitations (establishment_id, created_at);

-- Called by the functions that send, with the row of the salon already
-- locked and v_email already normalized (lower, trimmed).
create function private.check_invitation_send_limits(
  p_establishment_id uuid,
  p_email text,
  p_by_platform boolean
)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if exists (
    select 1 from public.invitations i
    where i.establishment_id = p_establishment_id
      and i.email = p_email
      and i.created_at > now() - interval '2 minutes'
  ) then
    raise exception 'invitation_sent_recently';
  end if;
  if not p_by_platform and (
    select count(*) from public.invitations i
    where i.establishment_id = p_establishment_id
      and i.token_hash is null
      and not i.issued_by_platform
      and i.created_at > now() - interval '24 hours'
  ) >= 20 then
    raise exception 'invitation_daily_limit';
  end if;
end;
$$;

revoke execute on function private.check_invitation_send_limits(uuid, text, boolean)
  from public, anon, authenticated, service_role;

-- The owner of the salon, recreated from 20261205120100.
create or replace function private.invite_owner(p_establishment_id uuid, p_email text, p_actor uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_email text := nullif(lower(btrim(p_email)), '');
  v_status public.establishment_status;
  v_id uuid;
begin
  select e.status into v_status from public.establishments e where e.id = p_establishment_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  if v_email is null or not private.is_valid_email(v_email) then
    raise exception 'invalid_email';
  end if;
  -- A second owner is born from a change of role (spec 001).
  if exists (
    select 1 from public.memberships m
    where m.establishment_id = p_establishment_id and m.role = 'owner' and m.status = 'active'
  ) then
    raise exception 'invalid_role';
  end if;
  if exists (
    select 1 from public.invitations i
    where i.establishment_id = p_establishment_id and i.email = v_email
      and i.status = 'pending' and i.expires_at > now()
  ) then
    raise exception 'already_invited';
  end if;
  perform private.check_invitation_send_limits(p_establishment_id, v_email, true);

  insert into public.invitations (establishment_id, role, email, invited_by, issued_by_platform)
  values (p_establishment_id, 'owner', v_email, p_actor, true)
  returning id into v_id;
  update public.invitations set status = 'cancelled', replaced_by = v_id
  where establishment_id = p_establishment_id and role = 'owner' and status = 'pending' and id <> v_id;
  perform private.enqueue_invitation_email(v_id);
  return v_id;
end;
$$;


-- Recreated from 20261205120400 (M2).
create or replace function public.create_invitation(p_establishment_id uuid, p_role public.membership_role, p_email text DEFAULT NULL::text, p_staff_member_id uuid DEFAULT NULL::uuid)
returns TABLE(invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_email text := nullif(lower(btrim(p_email)), '');
  v_status public.establishment_status;
  v_staff public.staff_members;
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
  perform private.salon_gate(p_establishment_id);
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  -- Locked, so two sends at the same time are counted one after the other.
  perform 1 from public.establishments e where e.id = p_establishment_id for update;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  -- Spec 010 (FR-047): the team of a suspended salon keeps coming in, but
  -- nobody new is invited.
  if v_status = 'suspended' then
    raise exception 'establishment_suspended';
  end if;
  -- A second owner is born from a role change, never from an invitation.
  if p_role is null or p_role = 'owner' then
    raise exception 'invalid_role';
  end if;

  -- A professional is invited for her record; a manager may be (Q5e).
  if p_staff_member_id is null and p_role = 'professional' then
    raise exception 'staff_member_required';
  end if;
  if p_staff_member_id is not null then
    select * into v_staff from public.staff_members s where s.id = p_staff_member_id;
    if not found then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    if v_staff.establishment_id <> p_establishment_id then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    if v_staff.profile_id is not null then
      raise exception 'staff_member_already_linked';
    end if;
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
    -- Spec 010: one pending invitation per e-mail in a salon; "send again"
    -- is resend_invitation.
    if exists (
      select 1 from public.invitations i
      where i.establishment_id = p_establishment_id and i.email = v_email
        and i.status = 'pending' and i.expires_at > now()
    ) then
      raise exception 'already_invited';
    end if;
    perform private.check_invitation_send_limits(p_establishment_id, v_email, false);
  else
    -- Two random UUIDs: 244 random bits, no extension needed.
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  end if;

  perform private.set_audit_context('owner');
  insert into public.invitations (establishment_id, role, email, token_hash, invited_by, staff_member_id)
  values (
    p_establishment_id,
    p_role,
    v_email,
    case when v_token is not null then encode(sha256(convert_to(v_token, 'UTF8')), 'hex') end,
    v_uid,
    p_staff_member_id
  )
  returning id into v_id;
  perform private.enqueue_invitation_email(v_id);
  perform private.clear_audit_context();

  invitation_id := v_id;
  token := v_token;
  return next;
end;
$$;


-- Recreated from 20261205120400 (M2).
create or replace function public.resend_invitation(p_invitation_id uuid)
returns TABLE(invitation_id uuid, token text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_old public.invitations;
  v_status public.establishment_status;
  v_token text;
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_old from public.invitations i where i.id = p_invitation_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_old.issued_by_platform then
    -- The admin first: nobody else learns whether the id exists.
    if not private.is_platform_admin() then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    perform private.require_platform_admin();
  elsif private.salon_gate(v_old.establishment_id) is null or not private.has_role(v_old.establishment_id, '{owner}') then
    if v_old.establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')) then
      raise exception 'forbidden' using errcode = '42501';
    end if;
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  select e.status into v_status from public.establishments e where e.id = v_old.establishment_id for update;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  if v_status = 'suspended' then
    raise exception 'establishment_suspended';
  end if;
  -- Accepted, waiting for the owner, declined, already replaced or erased:
  -- nothing to send again.
  if v_old.status not in ('pending', 'cancelled') or v_old.replaced_by is not null
    or (v_old.email is null and v_old.token_hash is null) then
    raise exception 'invitation_not_pending';
  end if;
  if v_old.staff_member_id is not null and exists (
    select 1 from public.staff_members s where s.id = v_old.staff_member_id and s.profile_id is not null
  ) then
    raise exception 'staff_member_already_linked';
  end if;
  if v_old.email is not null and exists (
    select 1
    from public.memberships m
    join auth.users u on u.id = m.profile_id
    where m.establishment_id = v_old.establishment_id and lower(u.email) = v_old.email
  ) then
    raise exception 'already_member';
  end if;
  if v_old.email is not null then
    perform private.check_invitation_send_limits(v_old.establishment_id, v_old.email, v_old.issued_by_platform);
  end if;
  if v_old.email is null then
    v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  end if;

  perform private.set_audit_context(case when v_old.issued_by_platform then 'platform_admin' else 'owner' end);
  insert into public.invitations (
    establishment_id, role, email, token_hash, invited_by, staff_member_id, issued_by_platform
  )
  values (
    v_old.establishment_id, v_old.role, v_old.email,
    case when v_token is not null then encode(sha256(convert_to(v_token, 'UTF8')), 'hex') end,
    v_uid, v_old.staff_member_id, v_old.issued_by_platform
  )
  returning id into v_id;
  update public.invitations
  set status = 'cancelled', replaced_by = v_id
  where id = v_old.id;
  perform private.write_audit(
    v_old.establishment_id, 'invitation.resent', 'invitations', v_id,
    jsonb_build_object('invitation_id', v_old.id),
    jsonb_build_object('invitation_id', v_id, 'role', v_old.role, 'email', v_old.email_masked)
  );
  perform private.enqueue_invitation_email(v_id);
  perform private.clear_audit_context();

  invitation_id := v_id;
  token := v_token;
  return next;
end;
$$;

revoke execute on function private.invite_owner(uuid, text, uuid) from public, anon, authenticated, service_role;
revoke execute on function public.create_invitation(uuid, public.membership_role, text, uuid) from public, anon, service_role;
revoke execute on function public.resend_invitation(uuid) from public, anon, service_role;
grant execute on function public.create_invitation(uuid, public.membership_role, text, uuid) to authenticated;
grant execute on function public.resend_invitation(uuid) to authenticated;
