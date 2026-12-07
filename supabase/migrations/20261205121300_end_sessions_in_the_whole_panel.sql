-- Spec 010, security review F94, M2 and B2: "Sair de todos os lugares"
-- holds at the next call in the rest of the panel too, not only behind the
-- door of the salon: the admin (every admin function goes through
-- is_platform_admin), the recovery codes (which also ask the second step
-- of this session, not only aal2), the computer of the salon and accepting
-- an invitation. Registering a browser for notices gets the same check with
-- its own corrections (M3, next migration). The client app stays as it is:
-- the owner accepted on 07/12/2026 that there signing out everywhere holds
-- within 1 hour (decisions.md, "Respostas do dono", item 7). B2: signing
-- out everywhere deletes her browsers, and the notices in the browser go
-- only to whoever still passes the door: the professional, or the owner and
-- the management while the second step is off or they have a live session
-- with the second step done.
-- FR-024, FR-027 to FR-029, FR-044, FR-046.

-- The admin (FR-027): a live session, and the second step with the switch
-- on. Recreated from M5.
create or replace function private.is_platform_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.platform_roles r
    where r.profile_id = (select auth.uid())
      and r.role = 'admin'
      and r.revoked_at is null
  )
  and private.session_is_live()
  and (not private.switch_on('admin_second_step') or private.second_step_ok());
$$;

-- The recovery codes (FR-024): a live session with the second step of this
-- session (the mark of the function, M1), not only aal2. Recreated from M5.
create or replace function public.create_recovery_codes()
returns text[]
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_alphabet text := 'abcdefghjkmnpqrstuvwxyz23456789';
  v_batch uuid := gen_random_uuid();
  v_codes text[] := '{}'::text[];
  v_code text;
  v_bytes bytea;
begin
  if not private.session_is_live() then
    raise exception 'session_ended';
  end if;
  if not private.second_step_ok() then
    raise exception 'second_step_required';
  end if;
  delete from private.second_factor_recovery_codes where profile_id = v_uid;
  for i in 1..10 loop
    v_bytes := extensions.gen_random_bytes(10);
    v_code := '';
    for j in 0..9 loop
      v_code := v_code || substr(v_alphabet, (get_byte(v_bytes, j) % char_length(v_alphabet)) + 1, 1);
    end loop;
    v_code := substr(v_code, 1, 5) || '-' || substr(v_code, 6, 5);
    v_codes := v_codes || v_code;
    insert into private.second_factor_recovery_codes (profile_id, code_hash, batch_id)
    values (v_uid, extensions.crypt(private.normalize_recovery_code(v_code), extensions.gen_salt('bf', 8)), v_batch);
  end loop;
  perform private.set_audit_context('self');
  perform private.write_audit(null, 'second_factor.enrolled', 'profiles', v_uid, null, jsonb_build_object('recovery_codes', 10));
  perform private.clear_audit_context();
  return v_codes;
end;
$$;

-- The computer of the salon (FR-028): only a live session. Recreated from
-- M5.
create or replace function public.mark_shared_device_session()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_claims jsonb := coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb;
  v_sid uuid := case when v_claims ->> 'session_id' ~ '^[0-9a-f-]{36}$' then (v_claims ->> 'session_id')::uuid end;
  v_expires timestamptz;
begin
  if v_sid is null then
    raise exception 'invalid_request';
  end if;
  if not private.session_is_live() then
    raise exception 'session_ended';
  end if;
  insert into private.shared_device_sessions (session_id, profile_id, started_at, expires_at)
  values (v_sid, v_uid, now(), now() + interval '8 hours')
  on conflict (session_id) do nothing;
  select d.expires_at into v_expires from private.shared_device_sessions d where d.session_id = v_sid and d.profile_id = v_uid;
  if v_expires is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return jsonb_build_object('expires_at', v_expires);
end;
$$;

-- Accepting an invitation by e-mail: only a live session. Recreated from
-- M2.
create or replace function public.accept_invitation(p_invitation_id uuid)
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
  -- Security review M2: a session ended by "Sair de todos os lugares" does
  -- not join a salon.
  if not private.session_is_live() then
    raise exception 'session_ended';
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
  -- The invitation of an owner is Horélia's, not of an owner of the salon.
  if not v_invitation.issued_by_platform and not private.invited_by_active_owner(v_invitation) then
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
  if v_invitation.role = 'owner' then
    update public.organizations o set owner_profile_id = v_uid
    from public.establishments e
    where e.id = v_invitation.establishment_id and o.id = e.organization_id and o.owner_profile_id is null;
  end if;
  perform private.clear_audit_context();
  return v_membership;
end;
$$;

-- "Sair de todos os lugares" (FR-029): her browsers stop receiving the
-- notices of the panel (B2). Recreated from 20261205121200.
create or replace function public.sign_out_everywhere()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  insert into private.account_sign_outs (profile_id, signed_out_at)
  values (v_uid, clock_timestamp())
  on conflict (profile_id) do update set signed_out_at = excluded.signed_out_at;
  update private.shared_device_sessions set ended_at = now() where profile_id = v_uid and ended_at is null;
  delete from private.second_step_sessions where profile_id = v_uid;
  delete from public.web_push_subscriptions where profile_id = v_uid;
  perform private.set_audit_context('self');
  perform private.write_audit(null, 'session.signed_out_everywhere', 'profiles', v_uid, null, null);
  perform private.clear_audit_context();
end;
$$;

-- Who of the team still passes the door, with no token at hand (the
-- notices in the browser are sent by the service role): the professional;
-- the owner and the management while the second step of the salon is off,
-- or with a session alive in Auth, born after her last "Sair de todos os
-- lugares", that did the second step through the function (M1).
create function private.passes_door_offline(p_profile_id uuid, p_role public.membership_role)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select p_role = 'professional'
    or not private.switch_on('salon_second_step')
    or exists (
      select 1
      from private.second_step_sessions m
      join auth.sessions s on s.id = m.session_id and s.user_id = m.profile_id
      left join private.account_sign_outs o on o.profile_id = m.profile_id
      where m.profile_id = p_profile_id
        and (o.signed_out_at is null or s.created_at > o.signed_out_at)
        and not exists (
          select 1 from private.shared_device_sessions d
          where d.session_id = m.session_id and (d.ended_at is not null or d.expires_at <= now())
        )
    );
$$;

-- The notices in the browser (FR-044, FR-046): only who passes the door.
-- Recreated from M8.
create or replace function private.web_push_targets(p_notification_id uuid)
returns setof jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object('subscription_id', w.id, 'endpoint', w.endpoint, 'p256dh', w.p256dh, 'auth', w.auth_secret)
  from public.notifications n
  join public.appointments a on a.id = n.appointment_id
  join public.establishments e on e.id = n.establishment_id and e.status <> 'closed'
  join public.memberships m on m.establishment_id = n.establishment_id and m.status = 'active'
  join public.profiles p on p.id = m.profile_id and p.deleted_at is null
  join public.web_push_subscriptions w on w.profile_id = m.profile_id
  where n.id = p_notification_id
    and n.audience = 'establishment'
    and n.kind in ('establishment_new_appointment', 'establishment_appointment_cancelled')
    -- Never who did it (the client herself, or whoever of the salon booked
    -- or cancelled, spec 008).
    and m.profile_id is distinct from case
      when n.kind = 'establishment_appointment_cancelled' then coalesce(a.cancelled_by, a.client_profile_id)
      else coalesce(a.booked_by, a.client_profile_id)
    end
    and (
      m.role in ('owner', 'manager')
      or exists (
        select 1 from public.appointment_items i
        join public.staff_members s on s.id = i.staff_member_id
        where i.appointment_id = a.id and s.profile_id = m.profile_id and s.active
      )
    )
    -- Security review B2: whoever still passes the door ("Sair de todos os
    -- lugares" already deleted her browsers).
    and private.passes_door_offline(m.profile_id, m.role)
  order by w.created_at, w.id;
$$;

revoke execute on function private.is_platform_admin() from public, anon;
grant execute on function private.is_platform_admin() to authenticated;
revoke execute on function public.create_recovery_codes() from public, anon, service_role;
grant execute on function public.create_recovery_codes() to authenticated;
revoke execute on function public.mark_shared_device_session() from public, anon, service_role;
grant execute on function public.mark_shared_device_session() to authenticated;
revoke execute on function public.accept_invitation(uuid) from public, anon, service_role;
grant execute on function public.accept_invitation(uuid) to authenticated;
revoke execute on function public.sign_out_everywhere() from public, anon, service_role;
grant execute on function public.sign_out_everywhere() to authenticated;
revoke execute on function private.passes_door_offline(uuid, public.membership_role) from public, anon, authenticated, service_role;
revoke execute on function private.web_push_targets(uuid) from public, anon, authenticated, service_role;
