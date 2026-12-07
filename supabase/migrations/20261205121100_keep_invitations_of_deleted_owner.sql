-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web): the owner who deletes her account while another owner is active
-- (spec.md, "Dona que exclui a conta", and the table "O que a exclusão da
-- conta faz com cada dado novo"): the invitations she made go on in the
-- name of the salon. Spec 001 cancels the invitations of an owner who
-- leaves (inviter_no_longer_owner); that rule still holds for whoever loses
-- the membership without deleting the account, as spec 010 speaks only of
-- the deletion.
--
-- No personal trace (constitution, rule 12): her invitations lose the link
-- to her profile (invited_by null: the salon invites), get_invitation and
-- the e-mail of the invitation go without her name (invited_by_name null,
-- also in what already waits in the queue), the summary of the deletion
-- says how many stay, and the copy of her data already lists them
-- (invitations_sent, with the status).

-- ---------------------------------------------------------------------------
-- An invitation of the salon: invited_by may be null once the owner who
-- made it deleted her account.
-- ---------------------------------------------------------------------------

alter table public.invitations alter column invited_by drop not null;

-- A new invitation still names who sends it (the table no longer says it):
-- recreated from spec 003, refusing a null sender on insert.
create or replace function private.invitations_refuse_deleted_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.invited_by is null then
      raise exception 'invited_by_required' using errcode = '23502';
    end if;
    perform private.assert_profile_active(new.invited_by);
  end if;
  if new.accepted_by is not null
    and (tg_op = 'INSERT' or new.accepted_by is distinct from old.accepted_by) then
    perform private.assert_profile_active(new.accepted_by);
  end if;
  return new;
end;
$$;

-- The deletion may also touch an invitation of a closed salon: the e-mail,
-- its mask, its date, the status and now who invited. Recreated from spec
-- 010 (M2).
create or replace function private.invitations_guard_open()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE'
    and coalesce(current_setting('horelia.erasure', true), '') = 'on'
    and (to_jsonb(new) - array['email', 'email_masked', 'email_erased_at', 'status', 'invited_by', 'updated_at'])
      = (to_jsonb(old) - array['email', 'email_masked', 'email_erased_at', 'status', 'invited_by', 'updated_at']) then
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

-- ---------------------------------------------------------------------------
-- The rule of spec 001, except for the deletion of the account. Recreated
-- from spec 001: the owner who is deactivated or demoted keeps cancelling
-- her pending invitations; her deletion (erase_account marks it with
-- horelia.erasure and the reason account_deleted) leaves them to the salon.
-- ---------------------------------------------------------------------------

create or replace function private.cancel_invitations_of_former_owner()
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
    -- Spec 010: the deletion of her account. The invitations stay; the
    -- trigger on her profile takes her name off them.
    if coalesce(current_setting('horelia.erasure', true), '') = 'on' and v_reason = 'account_deleted' then
      return null;
    end if;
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

-- Whether the invitation is still good for who sent it: an owner who is
-- still active, or the salon itself (the owner deleted her account) while
-- the salon has an active owner. Recreated from spec 001.
create or replace function private.invited_by_active_owner(p_invitation public.invitations)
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
      and (p_invitation.invited_by is null or m.profile_id = p_invitation.invited_by)
      and m.role = 'owner'
      and m.status = 'active'
  );
$$;

-- ---------------------------------------------------------------------------
-- The deletion (the trigger on the profile of M9): her invitations lose the
-- link to her, and the e-mails of them lose her name, the text of the list
-- too. Recreated from spec 010 (M9).
-- ---------------------------------------------------------------------------

create or replace function private.erase_access_of_profile()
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

  -- Spec 010: the invitations she made go on in the name of the salon.
  update public.notifications n
  set payload = n.payload || jsonb_build_object('invited_by_name', null),
    body = case when n.body is null then null else (
      select t.body from private.notification_text(
        n.kind, n.payload || jsonb_build_object('invited_by_name', null),
        (select e.timezone from public.establishments e where e.id = n.establishment_id)) as t
    ) end
  where n.kind = 'invitation_sent'
    and nullif(n.payload ->> 'invitation_id', '')::uuid in (
      select i.id from public.invitations i where i.invited_by = new.id
    );
  update public.invitations set invited_by = null where invited_by = new.id;
  return null;
end;
$$;

-- ---------------------------------------------------------------------------
-- get_account_deletion_summary: recreated from spec 010 (M9) with the
-- invitations she made that stay with the salon (pending and still valid,
-- in a salon not closed, where another owner stays).
-- ---------------------------------------------------------------------------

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
    'web_push_devices', (select count(*)::int from public.web_push_subscriptions w where w.profile_id = v_uid),
    -- Spec 010: the invitations she made that go on in the name of the salon.
    'kept_invitations', (
      select count(*)::int from public.invitations i
      join public.establishments e on e.id = i.establishment_id
      where i.invited_by = v_uid
        and (i.status = 'awaiting_confirmation' or (i.status = 'pending' and i.expires_at > now()))
        and e.status <> 'closed'
        and exists (
          select 1 from public.memberships m
          where m.establishment_id = i.establishment_id and m.profile_id <> v_uid
            and m.role = 'owner' and m.status = 'active'
        )
    )
  );
end;
$$;

revoke execute on function private.invitations_refuse_deleted_profile() from public, anon, authenticated, service_role;
revoke execute on function private.invitations_guard_open() from public, anon, authenticated, service_role;
revoke execute on function private.cancel_invitations_of_former_owner() from public, anon, authenticated, service_role;
revoke execute on function private.invited_by_active_owner(public.invitations) from public, anon, authenticated, service_role;
revoke execute on function private.erase_access_of_profile() from public, anon, authenticated, service_role;
revoke execute on function public.get_account_deletion_summary() from public, anon, service_role;
grant execute on function public.get_account_deletion_summary() to authenticated;
