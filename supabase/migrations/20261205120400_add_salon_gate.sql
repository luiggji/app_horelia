-- Spec 010 (Horélia Negócios: first steps, team access and the panel on the
-- web), migration M5: the door of the salon (data-model.md, "A porta do
-- salão: sessão, segundo passo e versão (migration 5)"; research R3 to R5;
-- ADR-0038). Every function of the salon already goes through
-- private.require_salon_member, and every policy of a table of the salon
-- through private.establishment_ids_for or private.has_role; they now check,
-- in this order, that the session of the token is alive (not signed out
-- everywhere, not past the 8 hours of the computer of the salon), that the
-- panel is not older than the minimum build, and, for owners and managers
-- with the switch on, the second step (aal2 and a TOTP of less than 30
-- days). The functions refuse with session_ended, client_outdated and
-- second_step_required; the policies just let nothing through. The second
-- factor is the TOTP of Supabase Auth; the recovery codes, the lock of 5
-- errors for 15 minutes and the reset by Horélia are the database's, called
-- by the function second-step with the service role.
-- FR-017, FR-019, FR-023 to FR-030, SC-003, SC-005, SC-006.

-- ---------------------------------------------------------------------------
-- The tables (no access by the API; written only by the functions below)
-- ---------------------------------------------------------------------------

-- A session marked as of the computer of the salon: 8 hours (FR-028).
create table private.shared_device_sessions (
  session_id uuid primary key,
  profile_id uuid not null references public.profiles (id),
  started_at timestamptz not null default now(),
  expires_at timestamptz not null,
  ended_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint shared_device_sessions_window check (expires_at > started_at)
);
create index shared_device_sessions_profile_idx on private.shared_device_sessions (profile_id);

-- "Sair de todos os lugares" (FR-029): every session born before this
-- instant is over at once, whatever Auth does next (owner, 07/12/2026: it
-- holds at once in the panel).
create table private.account_sign_outs (
  profile_id uuid primary key references public.profiles (id),
  signed_out_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- The recovery codes of the second factor (FR-024): only the hash, never
-- read back by any function.
create table private.second_factor_recovery_codes (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  code_hash text not null,
  batch_id uuid not null,
  used_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index second_factor_recovery_codes_profile_idx on private.second_factor_recovery_codes (profile_id);

-- Five errors in a row lock for 15 minutes (FR-025, research R4).
create table private.second_factor_attempts (
  profile_id uuid primary key references public.profiles (id),
  failures int not null default 0,
  window_started_at timestamptz not null default now(),
  locked_until timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint second_factor_attempts_failures check (failures between 0 and 5)
);

-- The reset of the second factor asked by Horélia (FR-026): the function
-- second-step reads it, deletes the factors in Auth and closes it.
create table private.second_factor_reset_requests (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id),
  reason text not null,
  requested_by uuid not null references public.profiles (id),
  done_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint second_factor_reset_requests_reason check (char_length(reason) between 1 and 300)
);
create index second_factor_reset_requests_profile_idx on private.second_factor_reset_requests (profile_id);

-- The oldest build of the panel the server still serves (R10), changed only
-- by a migration.
create table private.app_compatibility (
  app text primary key,
  min_build int not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint app_compatibility_app check (app in ('negocios')),
  constraint app_compatibility_min_build check (min_build >= 0)
);
insert into private.app_compatibility (app, min_build) values ('negocios', 0);

-- The switches of the second step, born off; the owner turns them on in the
-- SQL Editor at publication (plan.md, "Chaves que esperam o dono").
create table private.security_switches (
  key text primary key,
  enabled boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint security_switches_key check (key in ('salon_second_step', 'admin_second_step'))
);
insert into private.security_switches (key, enabled) values ('salon_second_step', false), ('admin_second_step', false);

do $$
declare
  v_table text;
begin
  foreach v_table in array array['shared_device_sessions', 'account_sign_outs', 'second_factor_recovery_codes',
    'second_factor_attempts', 'second_factor_reset_requests', 'app_compatibility', 'security_switches']
  loop
    execute format('alter table private.%I enable row level security', v_table);
    execute format('revoke all on private.%I from public, anon, authenticated, service_role', v_table);
    execute format(
      'create trigger %I before update on private.%I for each row execute function private.set_updated_at()',
      v_table || '_set_updated_at', v_table
    );
  end loop;
end;
$$;

-- ---------------------------------------------------------------------------
-- The notice of the reset (FR-026) is the person's, with no salon: the
-- audience invitee with her account, and no establishment.
-- ---------------------------------------------------------------------------

alter table public.notifications alter column establishment_id drop not null;
alter table public.notifications add constraint notifications_establishment_or_person
  check (establishment_id is not null or kind = 'second_factor_reset');
alter table public.notifications drop constraint notifications_recipient;
alter table public.notifications add constraint notifications_recipient check (
  (audience = 'client') = (recipient_profile_id is not null)
  or (audience = 'invitee' and kind = 'second_factor_reset' and recipient_profile_id is not null)
);
alter table public.notification_deliveries alter column establishment_id drop not null;

-- ---------------------------------------------------------------------------
-- The three checks (research R3 to R5)
-- ---------------------------------------------------------------------------

-- The session of the token is alive: it is still in auth.sessions (signing
-- out deletes it), it was born after the last "Sair de todos os lugares",
-- and, when it is of the computer of the salon, its 8 hours have not passed.
-- A token with no session (the service role) has nothing to check.
create function private.session_is_live()
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_claims jsonb := coalesce(nullif(current_setting('request.jwt.claims', true), ''), '{}')::jsonb;
  v_uid uuid := (select auth.uid());
  v_sid uuid := case when v_claims ->> 'session_id' ~ '^[0-9a-f-]{36}$' then (v_claims ->> 'session_id')::uuid end;
  v_born timestamptz;
  v_out timestamptz;
begin
  if v_uid is null then
    return true;
  end if;
  select o.signed_out_at into v_out from private.account_sign_outs o where o.profile_id = v_uid;
  if v_sid is null then
    -- Only tokens written by hand (tests) have no session: the time of the
    -- token stands for its birth.
    v_born := case when v_claims ->> 'iat' ~ '^[0-9]+$' then to_timestamp((v_claims ->> 'iat')::bigint) end;
    return v_out is null or (v_born is not null and v_born > v_out);
  end if;
  select s.created_at into v_born from auth.sessions s where s.id = v_sid and s.user_id = v_uid;
  if not found then
    return false;
  end if;
  if v_out is not null and coalesce(v_born, '-infinity') <= v_out then
    return false;
  end if;
  return not exists (
    select 1 from private.shared_device_sessions d
    where d.session_id = v_sid and (d.ended_at is not null or d.expires_at <= now())
  );
end;
$$;

-- The second step (FR-023, FR-025): aal2 and a TOTP of less than 30 days in
-- the amr of the token (each verify renews it, research R3).
create function private.second_step_ok()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select auth.jwt()) ->> 'aal', '') = 'aal2'
    and exists (
      select 1
      from jsonb_array_elements(case when jsonb_typeof((select auth.jwt()) -> 'amr') = 'array'
        then (select auth.jwt()) -> 'amr' else '[]'::jsonb end) a
      where a ->> 'method' = 'totp'
        and a ->> 'timestamp' ~ '^[0-9]+$'
        and to_timestamp((a ->> 'timestamp')::bigint) > now() - interval '30 days'
    );
$$;

-- The build of the panel (R10): the header x-horelia-build, sent only by
-- the panel; without it (the client app, the tool) the call is fine.
create function private.client_build()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select nullif(btrim(coalesce(nullif(current_setting('request.headers', true), ''), '{}')::jsonb ->> 'x-horelia-build'), '');
$$;

create function private.client_build_ok()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when private.client_build() is null then true
    when private.client_build() !~ '^[0-9]{1,9}$' then false
    else private.client_build()::int >= coalesce((
      select c.min_build from private.app_compatibility c where c.app = 'negocios'
    ), 0)
  end;
$$;

create function private.switch_on(p_key text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select s.enabled from private.security_switches s where s.key = p_key), false);
$$;

-- What a role needs to pass the door, as a boolean, for the policies.
create function private.gate_ok(p_role public.membership_role)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select private.session_is_live()
    and private.client_build_ok()
    and (p_role = 'professional' or not private.switch_on('salon_second_step') or private.second_step_ok());
$$;

-- The door, for the functions: the active role of the caller in the salon
-- (null when she is not of its team), or the refusal, in this order.
create function private.salon_gate(p_establishment_id uuid)
returns public.membership_role
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_role public.membership_role;
begin
  select m.role into v_role
  from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = v_uid and m.status = 'active';
  if v_role is null then
    return null;
  end if;
  if not private.session_is_live() then
    raise exception 'session_ended';
  end if;
  if not private.client_build_ok() then
    raise exception 'client_outdated';
  end if;
  if v_role in ('owner', 'manager') and private.switch_on('salon_second_step') and not private.second_step_ok() then
    raise exception 'second_step_required';
  end if;
  return v_role;
end;
$$;

-- The door for the functions that answer "not found" to whoever is not of
-- the team (FR-017): her role, or the refusal of the door.
create function private.salon_door(p_establishment_id uuid)
returns public.membership_role
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role public.membership_role;
begin
  perform private.require_signed_in();
  if not exists (select 1 from public.establishments e where e.id = p_establishment_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  v_role := private.salon_gate(p_establishment_id);
  if v_role is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return v_role;
end;
$$;

-- ---------------------------------------------------------------------------
-- The door in the functions and policies of the salon (FR-017, FR-023).
-- Recreated from spec 005 (require_salon_member) and spec 001 (the rest).
-- ---------------------------------------------------------------------------

create or replace function private.require_salon_member(
  p_establishment_id uuid,
  p_roles public.membership_role[],
  out role public.membership_role,
  out staff_member_id uuid
)
returns record
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  role := private.salon_gate(p_establishment_id);
  if role is null or not (role = any (p_roles)) then
    role := null;
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select s.id into staff_member_id
  from public.staff_members s
  where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.active;
end;
$$;

create or replace function private.establishment_ids_for(p_roles public.membership_role[])
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select m.establishment_id
  from public.memberships m
  where m.profile_id = (select auth.uid())
    and m.status = 'active'
    and m.role = any (p_roles)
    and private.gate_ok(m.role);
$$;

create or replace function private.has_role(p_establishment_id uuid, p_roles public.membership_role[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.memberships m
    where m.establishment_id = p_establishment_id
      and m.profile_id = (select auth.uid())
      and m.status = 'active'
      and m.role = any (p_roles)
      and private.gate_ok(m.role)
  );
$$;

-- The admin (FR-027): with the switch on, only with the second step.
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
  and (not private.switch_on('admin_second_step') or private.second_step_ok());
$$;

-- The team functions of spec 001 go through the door (T030).
create or replace function private.membership_for_owner(p_membership_id uuid)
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
  perform private.salon_gate(v_membership.establishment_id);
  if not private.has_role(v_membership.establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return v_membership;
end;
$$;

create or replace function public.leave_establishment(p_establishment_id uuid)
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
  perform private.salon_gate(p_establishment_id);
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

-- The other doors that read the membership by themselves (specs 004, 007,
-- 008 and 009) go through the same checks.

-- The reader of the screens of spec 009 (recreated from spec 009).
create or replace function private.salon_viewer(p_establishment_id uuid, OUT role text, OUT staff_member_id uuid, OUT status public.establishment_status, OUT timezone text, OUT can_edit boolean, OUT can_manage_time_off boolean)
returns record
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  select e.status, e.timezone into status, timezone from public.establishments e where e.id = p_establishment_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select m.role::text into role
  from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = v_uid and m.status = 'active';
  if role is not null then
    -- Spec 010: the door of the salon.
    perform private.salon_gate(p_establishment_id);
    select s.id into staff_member_id
    from public.staff_members s
    where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.active;
  elsif private.has_support_access(p_establishment_id) then
    role := 'support';
  elsif private.is_platform_admin() then
    role := 'admin';
  else
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  can_edit := role = 'owner' and status <> 'closed';
  can_manage_time_off := status <> 'closed' and (
    role in ('owner', 'manager') or (role = 'professional' and staff_member_id is not null)
  );
end;
$$;

-- The record of a client of spec 008 (recreated from spec 008).
create or replace function private.client_record_access(p_client_id uuid, OUT establishment_id uuid, OUT role text, OUT staff_member_id uuid)
returns record
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_client public.clients;
begin
  select * into v_client from public.clients c where c.id = p_client_id;
  if v_client.id is not null then
    select m.role::text into role from public.memberships m
    where m.establishment_id = v_client.establishment_id and m.profile_id = v_uid and m.status = 'active';
  end if;
  if role is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- Spec 010: the door of the salon.
  perform private.salon_gate(v_client.establishment_id);
  establishment_id := v_client.establishment_id;
  select s.id into staff_member_id from public.staff_members s
  where s.establishment_id = v_client.establishment_id and s.profile_id = v_uid and s.active;
  if role = 'professional' and (staff_member_id is null or not exists (
    select 1 from public.appointments a
    join public.appointment_items i on i.appointment_id = a.id
    where a.establishment_id = v_client.establishment_id
      and a.client_id = coalesce(v_client.merged_into_client_id, v_client.id)
      and i.staff_member_id = client_record_access.staff_member_id
      and a.status not in ('cancelled_by_client', 'cancelled_by_establishment')
  )) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
end;
$$;

-- The reviews of the salon of spec 007 (recreated from spec 007).
create or replace function private.require_review_member(p_review_id uuid, p_roles public.membership_role[])
returns public.membership_role
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_establishment uuid;
  v_role public.membership_role;
begin
  -- Who calls first, the lock after (security review, note 10): nobody
  -- outside the salon locks one of its reviews.
  select r.establishment_id into v_establishment from public.reviews r where r.id = p_review_id;
  if v_establishment is not null then
    select m.role into v_role from public.memberships m
    where m.establishment_id = v_establishment and m.profile_id = v_uid and m.status = 'active';
  end if;
  if v_role is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  -- Spec 010: the door of the salon.
  perform private.salon_gate(v_establishment);
  if not v_role = any (p_roles) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  perform 1 from public.reviews r where r.id = p_review_id for update;
  return v_role;
end;
$$;

-- The records of the caller for the policies of spec 004 and 005 (recreated
-- from spec 004): nothing through a closed door.
create or replace function private.my_staff_member_ids()
returns SETOF uuid
language sql
stable
security definer
set search_path = ''
as $$
  select s.id
  from public.staff_members s
  join public.memberships m
    on m.establishment_id = s.establishment_id
   and m.profile_id = s.profile_id
   and m.status = 'active'
   and private.gate_ok(m.role)
  where s.profile_id = (select auth.uid())
    and s.active;
$$;

-- The functions of M2 to M4 that checked the membership by themselves go
-- through the door too, so a blocked owner hears why.

-- M3: the registration through the door.
create or replace function private.registration_role(p_establishment_id uuid)
returns public.membership_role
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_role public.membership_role;
begin
  v_role := private.salon_door(p_establishment_id);
  return v_role;
end;
$$;

-- M2: the access of the team through the door.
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
          ) end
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
          )
        )
      from public.invitations i
      where i.establishment_id = p_establishment_id and i.staff_member_id is null
        and i.status in ('pending', 'awaiting_confirmation')
    ) x
  ), '[]'::jsonb);
end;
$$;

-- M4: the skips through the door.
create or replace function public.skip_onboarding_item(p_establishment_id uuid, p_item text, p_skip boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
begin
  perform private.salon_door(p_establishment_id);
  if not private.has_role(p_establishment_id, '{owner}') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_item is null or p_item not in ('invite_team', 'web_notifications', 'install', 'agenda_rules') or p_skip is null then
    raise exception 'invalid_request';
  end if;
  if p_skip then
    insert into public.onboarding_skips (establishment_id, profile_id, item)
    values (p_establishment_id, v_uid, p_item)
    on conflict (establishment_id, profile_id, item) do nothing;
  else
    delete from public.onboarding_skips
    where establishment_id = p_establishment_id and profile_id = v_uid and item = p_item;
  end if;
  return public.get_onboarding_state(p_establishment_id);
end;
$$;

-- M4: the first steps through the door.
create or replace function public.get_onboarding_state(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_salon public.establishments;
  v_missing text[];
  v_required jsonb;
begin
  perform private.salon_door(p_establishment_id);
  select * into v_salon from public.establishments e where e.id = p_establishment_id;
  if not private.has_role(p_establishment_id, '{owner}') then
    return jsonb_build_object('status', v_salon.status);
  end if;

  v_missing := private.missing_requirements(p_establishment_id);
  select jsonb_object_agg(g.grp, g.items) into v_required
  from (
    select x.grp, jsonb_agg(jsonb_build_object('key', x.key, 'done', not (x.key = any (v_missing))) order by x.ord) as items
    from (values
      ('registration', 'name', 1), ('registration', 'document', 2), ('registration', 'address', 3),
      ('registration', 'location', 4), ('registration', 'whatsapp', 5), ('registration', 'contact_email', 6),
      ('registration', 'timezone', 7), ('catalog', 'service', 8), ('hours', 'business_hours', 9),
      ('identity', 'cover', 10), ('identity', 'accent_color', 11)
    ) as x (grp, key, ord)
    group by x.grp
  ) g;

  return jsonb_build_object(
    'status', v_salon.status,
    'required', v_required,
    'required_total', 11,
    'required_done', 11 - cardinality(v_missing),
    'missing', to_jsonb(v_missing),
    'recommended', (
      select jsonb_agg(jsonb_build_object(
        'item', r.item,
        'done', private.onboarding_recommended_done(p_establishment_id, v_uid, r.item),
        'skipped', exists (
          select 1 from public.onboarding_skips s
          where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.item = r.item
        )
      ) order by r.ord)
      from (values ('invite_team', 1), ('web_notifications', 2), ('install', 3), ('agenda_rules', 4)) as r (item, ord)
    ),
    'return_reason', private.onboarding_return_reason(p_establishment_id),
    'submitted_at', private.onboarding_status_at(p_establishment_id, 'pending_review'),
    'approved_at', private.onboarding_status_at(p_establishment_id, 'approved'),
    'listed', v_salon.listed
  );
end;
$$;

-- M2: inviting through the door.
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

-- M2: sending again through the door.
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

-- ---------------------------------------------------------------------------
-- What the panel asks every 5 minutes and on coming back to the tab
-- (contracts/rpc.md): never refused by these states, so the screen can show
-- the way out; whoever was never of the team: not found. The terms come in
-- M6.
-- ---------------------------------------------------------------------------

create function private.second_step_state(p_role public.membership_role)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when p_role = 'professional' or not private.switch_on('salon_second_step') or private.second_step_ok() then 'ok'
    when exists (
      select 1 from auth.mfa_factors f
      where f.user_id = (select auth.uid()) and f.factor_type = 'totp' and f.status = 'verified'
    ) then 'verify'
    else 'enroll'
  end;
$$;

create function public.get_my_access(p_establishment_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_membership public.memberships;
  v_salon public.establishments;
begin
  select * into v_membership from public.memberships m
  where m.establishment_id = p_establishment_id and m.profile_id = v_uid;
  if v_membership.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  select * into v_salon from public.establishments e where e.id = p_establishment_id;
  return jsonb_build_object(
    'role', v_membership.role,
    'active', v_membership.status = 'active',
    'staff_member_id', (
      select s.id from public.staff_members s
      where s.establishment_id = p_establishment_id and s.profile_id = v_uid and s.active
    ),
    'second_step', private.second_step_state(v_membership.role),
    'session', case when private.session_is_live() then 'ok' else 'ended' end,
    'client', case when private.client_build_ok() then 'ok' else 'outdated' end,
    'min_build', (select c.min_build from private.app_compatibility c where c.app = 'negocios'),
    'terms', 'ok',
    'terms_version', null,
    'privacy_version', null,
    'change_summary', null,
    'establishment_status', v_salon.status,
    'suspension_reason', case when v_membership.role = 'owner' and v_salon.status = 'suspended' then (
      select a.reason from public.audit_log a
      where a.establishment_id = p_establishment_id and a.action = 'establishment.status_changed'
        and a.new_data ->> 'status' = 'suspended'
      order by a.created_at desc, a.id desc limit 1
    ) end
  );
end;
$$;

-- list_my_establishments: recreated from spec 005 with the second step each
-- salon needs and the invitation of an owner among the invitations.
create or replace function public.list_my_establishments()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_email text := private.current_user_confirmed_email();
begin
  return jsonb_build_object(
    'establishments', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', e.id,
        'name', e.name,
        'status', e.status,
        'accent_color', e.accent_color,
        'logo_path', e.logo_path,
        'city', e.city,
        'role', m.role,
        'read_only', e.status = 'closed',
        'staff_member_id', (
          select s.id from public.staff_members s
          where s.establishment_id = e.id and s.profile_id = v_uid and s.active
        ),
        'second_step_needed', private.second_step_state(m.role) <> 'ok'
      ) order by e.status = 'closed', e.name)
      from public.memberships m
      join public.establishments e on e.id = m.establishment_id
      where m.profile_id = v_uid and m.status = 'active'
    ), '[]'::jsonb),
    'invitations', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', i.id,
        'establishment_name', e.name,
        'role', i.role,
        'expires_at', i.expires_at,
        'issued_by_platform', i.issued_by_platform
      ) order by i.created_at)
      from public.invitations i
      join public.establishments e on e.id = i.establishment_id
      where v_email is not null and i.email = v_email
        and public.effective_status(i) = 'pending'
        and e.status <> 'closed'
    ), '[]'::jsonb)
  );
end;
$$;

-- The computer of the salon (FR-028): this session ends in 8 hours.
create function public.mark_shared_device_session()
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

-- "Sair de todos os lugares" (FR-029): every session of the account is over
-- for the database at once; the panel then calls the global sign out of Auth.
create function public.sign_out_everywhere()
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
  perform private.set_audit_context('self');
  perform private.write_audit(null, 'session.signed_out_everywhere', 'profiles', v_uid, null, null);
  perform private.clear_audit_context();
end;
$$;

-- ---------------------------------------------------------------------------
-- The recovery codes (FR-024, research R3): 10 codes shown once, kept only
-- as bcrypt hashes; a new batch deletes the old one.
-- ---------------------------------------------------------------------------

create function private.normalize_recovery_code(p_code text)
returns text
language sql
immutable
set search_path = ''
as $$
  select lower(regexp_replace(coalesce(p_code, ''), '[\s-]', '', 'g'));
$$;

create function public.create_recovery_codes()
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
  if coalesce((select auth.jwt()) ->> 'aal', '') <> 'aal2' then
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

-- A recovery code that matches is spent at once (second-step /recover).
create function private.use_recovery_code(p_profile_id uuid, p_code text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_code text := private.normalize_recovery_code(p_code);
  v_id uuid;
begin
  if p_profile_id is null or char_length(v_code) < 6 then
    return false;
  end if;
  select c.id into v_id
  from private.second_factor_recovery_codes c
  where c.profile_id = p_profile_id and c.used_at is null
    and c.code_hash = extensions.crypt(v_code, c.code_hash)
  limit 1
  for update;
  if v_id is null then
    return false;
  end if;
  update private.second_factor_recovery_codes set used_at = now() where id = v_id;
  perform private.write_audit(null, 'second_factor.recovery_used', 'profiles', p_profile_id, null, null);
  return true;
end;
$$;

-- The lock (FR-025): five errors in a row lock for 15 minutes; a success
-- clears the count. Answers the end of the lock now in force, or null.
create function private.second_step_locked_until(p_profile_id uuid)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select a.locked_until from private.second_factor_attempts a
  where a.profile_id = p_profile_id and a.locked_until > now();
$$;

create function private.record_second_step_attempt(p_profile_id uuid, p_ok boolean)
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row private.second_factor_attempts;
begin
  if p_profile_id is null or p_ok is null then
    raise exception 'invalid_request';
  end if;
  if p_ok then
    delete from private.second_factor_attempts where profile_id = p_profile_id;
    return null;
  end if;
  insert into private.second_factor_attempts (profile_id, failures, window_started_at)
  values (p_profile_id, 0, now())
  on conflict (profile_id) do nothing;
  select * into v_row from private.second_factor_attempts a where a.profile_id = p_profile_id for update;
  -- A lock that passed starts a new count.
  if v_row.locked_until is not null and v_row.locked_until <= now() then
    v_row.failures := 0;
    v_row.locked_until := null;
    v_row.window_started_at := now();
  end if;
  if v_row.locked_until is not null then
    return v_row.locked_until;
  end if;
  v_row.failures := v_row.failures + 1;
  if v_row.failures >= 5 then
    v_row.locked_until := now() + interval '15 minutes';
  end if;
  update private.second_factor_attempts
  set failures = v_row.failures, window_started_at = v_row.window_started_at, locked_until = v_row.locked_until
  where profile_id = p_profile_id;
  return v_row.locked_until;
end;
$$;

-- The factor of a person is gone (a recovery code, or Horélia): her codes
-- and her count go too; the history keeps who and why, and the person is
-- told by e-mail when it was Horélia (FR-026).
create function private.reset_second_factor(p_profile_id uuid, p_reason text, p_actor uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_request uuid;
begin
  if p_profile_id is null then
    raise exception 'invalid_request';
  end if;
  delete from private.second_factor_recovery_codes where profile_id = p_profile_id;
  delete from private.second_factor_attempts where profile_id = p_profile_id;
  select r.id into v_request from private.second_factor_reset_requests r
  where r.profile_id = p_profile_id and r.done_at is null
  order by r.created_at desc limit 1
  for update;
  insert into public.audit_log (establishment_id, actor_id, actor_capacity, action, table_name, record_id, old_data, new_data, reason)
  values (
    null, p_actor,
    case when v_request is not null and p_actor is distinct from p_profile_id then 'platform_admin' else 'self' end,
    'second_factor.reset', 'profiles', p_profile_id, null, null,
    left(nullif(btrim(coalesce(p_reason, '')), ''), 300)
  );
  if v_request is not null and p_actor is distinct from p_profile_id then
    update private.second_factor_reset_requests set done_at = now()
    where profile_id = p_profile_id and done_at is null;
    insert into public.notifications (establishment_id, audience, recipient_profile_id, kind, deliver_at, payload, dedupe_key)
    values (null, 'invitee', p_profile_id, 'second_factor_reset', now(), '{}'::jsonb, 'second_factor_reset:' || v_request);
  end if;
end;
$$;

-- Horélia zeroes the factor of a person checked out of the app (FR-026):
-- the request, for the function second-step to finish.
create function public.admin_reset_second_factor(p_email text, p_reason text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_profile uuid;
  v_id uuid;
begin
  perform private.require_platform_admin();
  if nullif(btrim(p_reason), '') is null then
    raise exception 'reason_required';
  end if;
  begin
    v_profile := private.confirmed_account_id(p_email);
  exception when others then
    raise exception 'not_found' using errcode = 'P0002';
  end;
  insert into private.second_factor_reset_requests (profile_id, reason, requested_by)
  values (v_profile, left(btrim(p_reason), 300), (select auth.uid()))
  returning id into v_id;
  return v_id;
end;
$$;

create function public.get_second_factor_reset_request(p_request_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_row private.second_factor_reset_requests;
begin
  perform private.require_platform_admin();
  select * into v_row from private.second_factor_reset_requests r where r.id = p_request_id;
  if v_row.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  return jsonb_build_object(
    'state', case when v_row.done_at is null then 'pending' else 'done' end,
    'profile_id', v_row.profile_id,
    'reason', v_row.reason
  );
end;
$$;

-- The function second-step calls these with the service role (contracts of
-- the function, F86): thin wrappers of the private functions.
create function public.second_step_locked_until(p_profile_id uuid)
returns timestamptz
language sql
stable
security definer
set search_path = ''
as $$
  select private.second_step_locked_until(p_profile_id);
$$;

create function public.record_second_step_attempt(p_profile_id uuid, p_ok boolean)
returns timestamptz
language sql
security definer
set search_path = ''
as $$
  select private.record_second_step_attempt(p_profile_id, p_ok);
$$;

create function public.use_recovery_code(p_profile_id uuid, p_code text)
returns boolean
language sql
security definer
set search_path = ''
as $$
  select private.use_recovery_code(p_profile_id, p_code);
$$;

create function public.reset_second_factor(p_profile_id uuid, p_reason text, p_actor uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.reset_second_factor(p_profile_id, p_reason, p_actor);
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/rpc.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.session_is_live() from public, anon, authenticated, service_role;
revoke execute on function private.second_step_ok() from public, anon, authenticated, service_role;
revoke execute on function private.client_build() from public, anon, authenticated, service_role;
revoke execute on function private.client_build_ok() from public, anon, authenticated, service_role;
revoke execute on function private.switch_on(text) from public, anon, authenticated, service_role;
revoke execute on function private.gate_ok(public.membership_role) from public, anon, authenticated, service_role;
revoke execute on function private.salon_gate(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.salon_door(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.second_step_state(public.membership_role) from public, anon, authenticated, service_role;
revoke execute on function private.normalize_recovery_code(text) from public, anon, authenticated, service_role;
revoke execute on function private.use_recovery_code(uuid, text) from public, anon, authenticated, service_role;
revoke execute on function private.second_step_locked_until(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.record_second_step_attempt(uuid, boolean) from public, anon, authenticated, service_role;
revoke execute on function private.reset_second_factor(uuid, text, uuid) from public, anon, authenticated, service_role;
revoke execute on function private.require_salon_member(uuid, public.membership_role[]) from public, anon, authenticated, service_role;
revoke execute on function private.membership_for_owner(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.salon_viewer(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.client_record_access(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.require_review_member(uuid, public.membership_role[]) from public, anon, authenticated, service_role;
revoke execute on function private.my_staff_member_ids() from public, anon, service_role;
grant execute on function private.my_staff_member_ids() to authenticated;

revoke execute on function public.get_my_access(uuid) from public, anon, service_role;
revoke execute on function public.list_my_establishments() from public, anon, service_role;
revoke execute on function public.mark_shared_device_session() from public, anon, service_role;
revoke execute on function public.sign_out_everywhere() from public, anon, service_role;
revoke execute on function public.create_recovery_codes() from public, anon, service_role;
revoke execute on function public.admin_reset_second_factor(text, text) from public, anon, service_role;
revoke execute on function public.get_second_factor_reset_request(uuid) from public, anon, service_role;
revoke execute on function public.leave_establishment(uuid) from public, anon, service_role;
revoke execute on function public.second_step_locked_until(uuid) from public, anon, authenticated;
revoke execute on function public.record_second_step_attempt(uuid, boolean) from public, anon, authenticated;
revoke execute on function public.use_recovery_code(uuid, text) from public, anon, authenticated;
revoke execute on function public.reset_second_factor(uuid, text, uuid) from public, anon, authenticated;

grant execute on function public.get_my_access(uuid) to authenticated;
grant execute on function public.list_my_establishments() to authenticated;
grant execute on function public.mark_shared_device_session() to authenticated;
grant execute on function public.sign_out_everywhere() to authenticated;
grant execute on function public.create_recovery_codes() to authenticated;
grant execute on function public.admin_reset_second_factor(text, text) to authenticated;
grant execute on function public.get_second_factor_reset_request(uuid) to authenticated;
grant execute on function public.leave_establishment(uuid) to authenticated;
grant execute on function public.second_step_locked_until(uuid) to service_role;
grant execute on function public.record_second_step_attempt(uuid, boolean) to service_role;
grant execute on function public.use_recovery_code(uuid, text) to service_role;
grant execute on function public.reset_second_factor(uuid, text, uuid) to service_role;
