-- Spec 001 (tenancy), migration 5: invitations to the team, by e-mail or by
-- a single-use link. FR-016; research R7. Written only by the team functions
-- of migration 8.

create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  role public.membership_role not null,
  -- Exactly one of the two: the invitee's e-mail, or the SHA-256 of the link
  -- token. The token itself is returned once and never stored.
  email text,
  token_hash text,
  status public.invitation_status not null default 'pending',
  expires_at timestamptz not null default (now() + interval '7 days'),
  invited_by uuid not null references public.profiles (id),
  accepted_by uuid references public.profiles (id),
  accepted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint invitations_role_not_owner check (role <> 'owner'),
  constraint invitations_one_channel check ((email is null) <> (token_hash is null)),
  constraint invitations_email_lower_case check (email = lower(email)),
  -- `expired` is computed by effective_status, never stored.
  constraint invitations_status_stored check (status <> 'expired'),
  constraint invitations_accepted_pair check ((accepted_by is null) = (accepted_at is null)),
  constraint invitations_token_hash_key unique (token_hash)
);

create index invitations_establishment_status_idx on public.invitations (establishment_id, status);
create index invitations_pending_email_idx on public.invitations (email) where status = 'pending';

create trigger invitations_guard_open
  before insert or update on public.invitations
  for each row execute function private.guard_establishment_open();

create trigger invitations_set_updated_at
  before update on public.invitations
  for each row execute function private.set_updated_at();

-- An invitation is only as good as its inviter: when an owner is deactivated
-- or demoted, her pending and waiting invitations are cancelled, logged with
-- the reason inviter_no_longer_owner. The team functions check it again.
create function private.cancel_invitations_of_former_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_reason text := current_setting('horelia.audit_reason', true);
begin
  if old.role = 'owner' and old.status = 'active'
    and (new.role <> 'owner' or new.status <> 'active') then
    perform set_config('horelia.audit_reason', 'inviter_no_longer_owner', true);
    update public.invitations
    set status = 'cancelled'
    where establishment_id = new.establishment_id
      and invited_by = new.profile_id
      and status in ('pending', 'awaiting_confirmation');
    perform set_config('horelia.audit_reason', coalesce(v_reason, ''), true);
  end if;
  return null;
end;
$$;

create trigger memberships_cancel_former_owner_invitations
  after update on public.memberships
  for each row execute function private.cancel_invitations_of_former_owner();

-- Computed column for the Data API (`select=*,effective_status`): a pending
-- invitation past its date reads as expired, with no scheduled job.
create function public.effective_status(p_invitation public.invitations)
returns public.invitation_status
language sql
stable
set search_path = ''
as $$
  select case
    when p_invitation.status = 'pending' and p_invitation.expires_at <= now()
      then 'expired'::public.invitation_status
    else p_invitation.status
  end;
$$;

grant execute on function public.effective_status(public.invitations) to authenticated;

alter table public.invitations enable row level security;

create policy invitations_select_owner on public.invitations
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));

-- The confirmed e-mail of the caller's account, read from auth.users. A
-- claim in the token is not enough: an unconfirmed e-mail proves nothing.
create function private.current_user_confirmed_email()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select lower(u.email)
  from auth.users u
  where u.id = (select auth.uid())
    and u.email_confirmed_at is not null;
$$;

grant execute on function private.current_user_confirmed_email() to authenticated;

-- The invitee: who accepted it, or whose account has the invited e-mail,
-- confirmed.
create policy invitations_select_invitee on public.invitations
  for select to authenticated
  using (
    accepted_by = (select auth.uid())
    or email = (select private.current_user_confirmed_email())
  );

create policy invitations_select_admin on public.invitations
  for select to authenticated
  using ((select private.is_platform_admin()));

create policy invitations_select_support on public.invitations
  for select to authenticated
  using (private.has_support_access(establishment_id));

grant select on public.invitations to authenticated;
