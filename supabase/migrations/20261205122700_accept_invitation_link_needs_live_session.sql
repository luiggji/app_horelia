-- Pre-beta security audit (F105): accepting an invitation by link asks a
-- live session, like accepting one by e-mail since the security review F94
-- (20261205121300, M2). Recreated from spec 001 (20261123192934), the only
-- definition; the rest is as it was.
-- Refs: 010 FR-044; audit F105.

create or replace function public.accept_invitation_link(p_token text)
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
  -- A deleted account first, as before (spec 003: account_deleted); then a
  -- session ended by "Sair de todos os lugares" does not join a salon, as
  -- accept_invitation (20261205121300).
  perform private.assert_profile_active(v_uid);
  if not private.session_is_live() then
    raise exception 'session_ended';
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

revoke execute on function public.accept_invitation_link(text) from public, anon, service_role;
grant execute on function public.accept_invitation_link(text) to authenticated;
