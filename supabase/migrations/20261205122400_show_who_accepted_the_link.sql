-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), US-103 scenario 5 and FR-060: before confirming an invitation
-- accepted by the link, the owner sees the name and the e-mail of the account
-- that accepted it, next to the record that will be linked, and refuses it
-- if it is not the person she expected.
-- - private.invitation_acceptor gives, for an invitation accepted by the
--   link and waiting for the owner (awaiting_confirmation), the name of the
--   profile and the e-mail of the account that accepted it
--   (acceptor_name, acceptor_email, the names of list_awaiting_confirmations;
--   the e-mail goes whole, since the owner has to recognise the person). In
--   any other state it gives an empty object, so nothing more shows.
-- - list_team_access is recreated from its newest version (salon gate,
--   20261205120400) and adds those two fields inside `invitation`. It stays
--   for the owner only, through the door of the salon. It reads and writes
--   nothing in audit_log.
-- 010 US-103, FR-060, FR-062; T091.

create function private.invitation_acceptor(p_invitation_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select jsonb_build_object(
      'acceptor_name', (select p.full_name from public.profiles p where p.id = i.accepted_by),
      'acceptor_email', (select u.email::text from auth.users u where u.id = i.accepted_by)
    )
    from public.invitations i
    where i.id = p_invitation_id
      and i.status = 'awaiting_confirmation'
      and i.accepted_by is not null
  ), '{}'::jsonb);
$$;

revoke execute on function private.invitation_acceptor(uuid) from public, anon, authenticated, service_role;

-- The access of the team, with who accepted by the link (US-103 scenario 5).
create or replace function public.list_team_access(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.salon_door(p_establishment_id);
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;

  return coalesce((
    select jsonb_agg(x.row order by x.sort_name, x.sort_id)
    from (
      -- Each record of a professional, with its account and its newest
      -- open invitation.
      select
        lower(s.display_name) as sort_name, s.id::text as sort_id,
        jsonb_build_object(
          'staff_member_id', s.id,
          'display_name', s.display_name,
          'membership_id', m.id,
          'role', coalesce(m.role, inv.role),
          'access', case
            when m.status = 'active' then 'active'
            when m.status = 'inactive' then 'inactive'
            when inv.status = 'awaiting_confirmation' then 'awaiting'
            when inv.status = 'pending' then 'invited'
            else 'none' end,
          'invitation', case when m.id is null and inv.id is not null then jsonb_build_object(
            'id', inv.id,
            'expires_at', inv.expires_at,
            'email_masked', inv.email_masked,
            'email_failed', inv.email is not null and private.invitation_email_failed(inv.id)
          ) || private.invitation_acceptor(inv.id) end
        ) as row
      from public.staff_members s
      left join public.memberships m
        on m.establishment_id = s.establishment_id and s.profile_id is not null and m.profile_id = s.profile_id
      left join lateral (
        select i.* from public.invitations i
        where i.staff_member_id = s.id and i.status in ('pending', 'awaiting_confirmation')
        order by i.created_at desc, i.id desc limit 1
      ) inv on true
      where s.establishment_id = p_establishment_id
      union all
      -- Each person of the team with no record.
      select
        lower(coalesce(p.full_name, '')), m.id::text,
        jsonb_build_object(
          'staff_member_id', null,
          'display_name', p.full_name,
          'membership_id', m.id,
          'role', m.role,
          'access', case when m.status = 'active' then 'active' else 'inactive' end,
          'invitation', null
        )
      from public.memberships m
      join public.profiles p on p.id = m.profile_id
      where m.establishment_id = p_establishment_id
        and not exists (
          select 1 from public.staff_members s
          where s.establishment_id = m.establishment_id and s.profile_id = m.profile_id
        )
      union all
      -- Each open invitation for no record (a manager).
      select
        '~' || coalesce(i.email_masked, ''), i.id::text,
        jsonb_build_object(
          'staff_member_id', null,
          'display_name', null,
          'membership_id', null,
          'role', i.role,
          'access', case when i.status = 'awaiting_confirmation' then 'awaiting' else 'invited' end,
          'invitation', jsonb_build_object(
            'id', i.id,
            'expires_at', i.expires_at,
            'email_masked', i.email_masked,
            'email_failed', i.email is not null and private.invitation_email_failed(i.id)
          ) || private.invitation_acceptor(i.id)
        )
      from public.invitations i
      where i.establishment_id = p_establishment_id and i.staff_member_id is null
        and i.status in ('pending', 'awaiting_confirmation')
    ) x
  ), '[]'::jsonb);
end;
$$;

revoke execute on function public.list_team_access(uuid) from public, anon, service_role;
grant execute on function public.list_team_access(uuid) to authenticated;
