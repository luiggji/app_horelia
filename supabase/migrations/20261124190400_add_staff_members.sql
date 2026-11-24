-- Spec 004 (catalog and team), migration C5: the professionals of a salon,
-- with or without an account (PER-06), what each one does, the limit of the
-- plan, and the invitation that points at a record. FR-013 to FR-022,
-- US-022; research R9.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.staff_members (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  -- The linked account. Login = this link plus an active membership in the
  -- same salon (R9). One account per record and one record per account in
  -- each salon (FR-015).
  profile_id uuid references public.profiles (id) on delete set null,
  display_name text not null,
  role_short text,
  role_long text,
  bio text,
  -- Counts for the limit of the plan.
  active boolean not null default true,
  position int not null,
  import_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint staff_members_establishment_id_key unique (establishment_id, id),
  constraint staff_members_establishment_profile_key unique (establishment_id, profile_id),
  constraint staff_members_display_name_length check (char_length(display_name) between 2 and 40),
  constraint staff_members_role_short_length check (char_length(role_short) <= 40),
  constraint staff_members_role_long_length check (char_length(role_long) <= 80),
  constraint staff_members_bio_length check (char_length(bio) <= 300)
);

comment on table public.staff_members is
  'Professionals of an establishment, with or without an account (spec 004, US-022).';

create index staff_members_establishment_position_idx on public.staff_members (establishment_id, position);
create index staff_members_profile_id_idx on public.staff_members (profile_id);
create unique index staff_members_import_key on public.staff_members (establishment_id, import_key);

create table public.staff_services (
  establishment_id uuid not null,
  staff_member_id uuid not null,
  service_id uuid not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (staff_member_id, service_id),
  constraint staff_services_staff_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id),
  constraint staff_services_service_fkey foreign key (establishment_id, service_id)
    references public.services (establishment_id, id)
);

create index staff_services_service_id_idx on public.staff_services (service_id);
create index staff_services_establishment_id_idx on public.staff_services (establishment_id, service_id);

create trigger staff_members_guard_open
  before insert or update on public.staff_members
  for each row execute function private.guard_establishment_open();
create trigger staff_members_set_updated_at
  before update on public.staff_members
  for each row execute function private.set_updated_at();
-- The public profile of a professional carries no harmonization nor
-- injectable term (FR-001; security re-check, finding D), whoever writes it:
-- the owner, the professional herself or the import. The detail names the
-- field, as text_too_long does.
create function private.staff_members_refuse_vetoed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if private.is_vetoed_text(new.role_short) then
    raise exception 'vetoed_term' using detail = 'role_short';
  elsif private.is_vetoed_text(new.role_long) then
    raise exception 'vetoed_term' using detail = 'role_long';
  elsif private.is_vetoed_text(new.bio) then
    raise exception 'vetoed_term' using detail = 'bio';
  end if;
  return new;
end;
$$;

create trigger staff_members_refuse_vetoed
  before insert or update of role_short, role_long, bio on public.staff_members
  for each row execute function private.staff_members_refuse_vetoed();

create trigger staff_services_guard_open
  before insert or update on public.staff_services
  for each row execute function private.guard_establishment_open();
create trigger staff_services_set_updated_at
  before update on public.staff_services
  for each row execute function private.set_updated_at();

alter table public.staff_members enable row level security;
create policy staff_members_select_team on public.staff_members
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy staff_members_select_admin on public.staff_members
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy staff_members_select_support on public.staff_members
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.staff_members to authenticated;

alter table public.staff_services enable row level security;
create policy staff_services_select_team on public.staff_services
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy staff_services_select_admin on public.staff_services
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy staff_services_select_support on public.staff_services
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.staff_services to authenticated;

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

-- The active records linked to the caller's account in salons where she has
-- an active membership: "the professional with login" (policies.md). A
-- deactivated record gives no self-service right (security review, finding
-- 9b). Spec 005 reuses it.
create function private.my_staff_member_ids()
returns setof uuid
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
  where s.profile_id = (select auth.uid())
    and s.active;
$$;

grant execute on function private.my_staff_member_ids() to authenticated;

create function private.staff_does_service(p_staff_member_id uuid, p_service_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.staff_services ss
    where ss.staff_member_id = p_staff_member_id and ss.service_id = p_service_id
  );
$$;

-- ---------------------------------------------------------------------------
-- Triggers
-- ---------------------------------------------------------------------------

-- The limit of active professionals of the plan (FR-018). Locks the salon
-- row before counting, so two activations at the same time cannot both pass
-- the last place. Nothing runs when the plan changes: nobody is deactivated.
create function private.enforce_staff_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_plan public.plans;
begin
  if not new.active or (tg_op = 'UPDATE' and old.active) then
    return new;
  end if;
  perform 1 from public.establishments e where e.id = new.establishment_id for update;
  v_plan := private.establishment_plan(new.establishment_id);
  if v_plan.max_active_staff is not null and (
    select count(*) from public.staff_members s
    where s.establishment_id = new.establishment_id and s.active and s.id <> new.id
  ) >= v_plan.max_active_staff then
    raise exception 'staff_limit_reached' using detail = coalesce(private.next_plan_code(v_plan), '');
  end if;
  return new;
end;
$$;

create trigger staff_members_enforce_limit
  before insert or update of active on public.staff_members
  for each row execute function private.enforce_staff_limit();

-- History of the team (FR-056): the link with the account and the active
-- flag, the creation as active included.
create function private.audit_staff_members()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.active then
      perform private.write_audit(
        new.establishment_id, 'staff_member.activated', 'staff_members', new.id, null,
        jsonb_build_object('display_name', new.display_name, 'active', true)
      );
    end if;
    if new.profile_id is not null then
      perform private.write_audit(
        new.establishment_id, 'staff_member.linked', 'staff_members', new.id, null,
        jsonb_build_object('profile_id', new.profile_id)
      );
    end if;
    return null;
  end if;

  if new.profile_id is distinct from old.profile_id then
    if old.profile_id is not null then
      perform private.write_audit(
        new.establishment_id, 'staff_member.unlinked', 'staff_members', new.id,
        jsonb_build_object('profile_id', old.profile_id),
        jsonb_build_object('profile_id', null)
      );
    end if;
    if new.profile_id is not null then
      perform private.write_audit(
        new.establishment_id, 'staff_member.linked', 'staff_members', new.id,
        jsonb_build_object('profile_id', null),
        jsonb_build_object('profile_id', new.profile_id)
      );
    end if;
  end if;
  if new.active is distinct from old.active then
    perform private.write_audit(
      new.establishment_id,
      case when new.active then 'staff_member.activated' else 'staff_member.deactivated' end,
      'staff_members', new.id,
      jsonb_build_object('active', old.active),
      jsonb_build_object('active', new.active)
    );
  end if;
  return null;
end;
$$;

create trigger staff_members_audit
  after insert or update on public.staff_members
  for each row execute function private.audit_staff_members();

-- A deleted service leaves "who does what"; a paused one stays.
create function private.detach_deleted_service()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'deleted' and old.status <> 'deleted' then
    delete from public.staff_services where service_id = new.id;
  end if;
  return null;
end;
$$;

create trigger services_detach_deleted
  after update of status on public.services
  for each row execute function private.detach_deleted_service();

-- ---------------------------------------------------------------------------
-- The invitation points at a record (FR-016, Q5a)
-- ---------------------------------------------------------------------------

alter table public.invitations
  add column staff_member_id uuid,
  add constraint invitations_staff_member_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id);

create index invitations_staff_member_id_idx on public.invitations (staff_member_id);

-- When the invitation becomes accepted (by e-mail, or confirmed by the owner
-- after a link), the record is linked to who accepted. A record or an
-- account already linked refuse the whole acceptance.
create function private.link_staff_member_on_accept()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members;
begin
  if new.status <> 'accepted' or old.status = 'accepted' or new.staff_member_id is null then
    return null;
  end if;
  select * into v_staff from public.staff_members s where s.id = new.staff_member_id for update;
  if v_staff.profile_id = new.accepted_by then
    return null;
  end if;
  if v_staff.profile_id is not null then
    raise exception 'staff_member_already_linked';
  end if;
  if exists (
    select 1 from public.staff_members s
    where s.establishment_id = new.establishment_id and s.profile_id = new.accepted_by
  ) then
    raise exception 'account_already_linked';
  end if;
  update public.staff_members set profile_id = new.accepted_by where id = new.staff_member_id;
  return null;
end;
$$;

create trigger invitations_link_staff_member
  after update of status on public.invitations
  for each row execute function private.link_staff_member_on_accept();

-- create_invitation gains the record (contracts/rpc.md). No app calls the
-- three-parameter version yet, so it goes away in this migration.
drop function public.create_invitation(uuid, public.membership_role, text);

create function public.create_invitation(
  p_establishment_id uuid,
  p_role public.membership_role,
  p_email text default null,
  p_staff_member_id uuid default null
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
  perform private.clear_audit_context();

  invitation_id := v_id;
  token := v_token;
  return next;
end;
$$;

grant execute on function public.create_invitation(uuid, public.membership_role, text, uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- The rules of a record (FR-057). The document: id or key, display_name,
-- role_short, role_long, bio, position, active (import only).
-- ---------------------------------------------------------------------------

create function private.apply_staff_member(p_establishment_id uuid, p_staff jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_key text := nullif(btrim(p_staff ->> 'key'), '');
  v_id uuid := nullif(p_staff ->> 'id', '')::uuid;
  v_existing public.staff_members;
  v_name text := btrim(p_staff ->> 'display_name');
  v_role_short text := private.clean_text(p_staff ->> 'role_short', 40, 'role_short');
  v_role_long text := private.clean_text(p_staff ->> 'role_long', 80, 'role_long');
  v_bio text := private.clean_text(p_staff ->> 'bio', 300, 'bio');
  v_position int := (p_staff ->> 'position')::int;
begin
  if v_id is null and v_key is not null then
    select s.id into v_id from public.staff_members s
    where s.establishment_id = p_establishment_id and s.import_key = v_key;
  end if;
  v_id := coalesce(v_id, gen_random_uuid());
  select * into v_existing from public.staff_members s where s.id = v_id;
  if v_existing.id is not null and v_existing.establishment_id <> p_establishment_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_name is null or char_length(v_name) not between 2 and 40 then
    raise exception 'invalid_display_name';
  end if;

  if v_existing.id is null then
    insert into public.staff_members (
      id, establishment_id, display_name, role_short, role_long, bio, active, position, import_key
    )
    values (
      v_id, p_establishment_id, v_name, v_role_short, v_role_long, v_bio,
      coalesce((p_staff ->> 'active')::boolean, true),
      coalesce(v_position, (
        select coalesce(max(s.position), 0) + 1 from public.staff_members s
        where s.establishment_id = p_establishment_id
      )),
      v_key
    );
  else
    update public.staff_members
    set display_name = v_name,
      role_short = v_role_short,
      role_long = v_role_long,
      bio = v_bio,
      position = coalesce(v_position, position),
      active = coalesce((p_staff ->> 'active')::boolean, active),
      import_key = coalesce(v_key, import_key)
    where id = v_id;
  end if;
  return v_id;
end;
$$;

-- What a professional does: only live services of the same salon.
create function private.apply_staff_services(p_staff_member_id uuid, p_service_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_establishment uuid;
begin
  select s.establishment_id into v_establishment from public.staff_members s where s.id = p_staff_member_id;
  if exists (
    select 1 from unnest(coalesce(p_service_ids, '{}'::uuid[])) as x
    where not exists (
      select 1 from public.services sv
      where sv.id = x and sv.establishment_id = v_establishment and sv.deleted_at is null
    )
  ) then
    raise exception 'staff_service_mismatch';
  end if;
  delete from public.staff_services
  where staff_member_id = p_staff_member_id
    and not (service_id = any (coalesce(p_service_ids, '{}'::uuid[])));
  insert into public.staff_services (establishment_id, staff_member_id, service_id)
  select distinct v_establishment, p_staff_member_id, x
  from unnest(coalesce(p_service_ids, '{}'::uuid[])) as x
  on conflict do nothing;
end;
$$;

-- The record a function acts on, locked, after the checks: signed in,
-- exists, owner of its salon (or, with p_allow_self, the professional
-- herself with login), salon not closed.
create function private.acting_staff(p_staff_member_id uuid, p_allow_self boolean default false)
returns public.staff_members
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members;
  v_status public.establishment_status;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into v_staff from public.staff_members s where s.id = p_staff_member_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not (
    private.has_role(v_staff.establishment_id, '{owner}')
    or (p_allow_self and v_staff.id in (select private.my_staff_member_ids()))
  ) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select e.status into v_status from public.establishments e where e.id = v_staff.establishment_id;
  if v_status = 'closed' then
    raise exception 'establishment_closed';
  end if;
  return v_staff;
end;
$$;

-- ---------------------------------------------------------------------------
-- Owner functions (contracts/rpc.md, "Equipe")
-- ---------------------------------------------------------------------------

create function public.save_staff_member(p_establishment_id uuid, p_staff jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  perform private.require_owner(p_establishment_id);
  perform private.set_audit_context('owner');
  v_id := private.apply_staff_member(p_establishment_id, p_staff - 'active' - 'key');
  perform private.clear_audit_context();
  return v_id;
end;
$$;

-- The owner, or the professional herself with login (Q5c): only the
-- specialties and the presentation, with no approval. The last save wins.
create function public.update_staff_profile(p_staff_member_id uuid, p_profile jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_staff(p_staff_member_id, true);
begin
  update public.staff_members
  set role_short = case when p_profile ? 'role_short'
      then private.clean_text(p_profile ->> 'role_short', 40, 'role_short') else role_short end,
    role_long = case when p_profile ? 'role_long'
      then private.clean_text(p_profile ->> 'role_long', 80, 'role_long') else role_long end,
    bio = case when p_profile ? 'bio'
      then private.clean_text(p_profile ->> 'bio', 300, 'bio') else bio end
  where id = v_staff.id;
end;
$$;

create function public.set_staff_member_active(p_staff_member_id uuid, p_active boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_staff(p_staff_member_id);
begin
  perform private.set_audit_context('owner');
  update public.staff_members set active = coalesce(p_active, active) where id = v_staff.id;
  perform private.clear_audit_context();
end;
$$;

create function public.set_staff_services(p_staff_member_id uuid, p_service_ids uuid[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_staff(p_staff_member_id);
begin
  perform private.apply_staff_services(v_staff.id, p_service_ids);
end;
$$;

-- Links the record to the account of an active membership of the same salon:
-- the owner herself (PER-04), a manager who attends (Q5e) or a professional
-- who joined by an invitation without a record (CHK007).
create function public.link_staff_member(p_staff_member_id uuid, p_membership_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_staff(p_staff_member_id);
  v_membership public.memberships;
begin
  select * into v_membership from public.memberships m where m.id = p_membership_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_membership.establishment_id <> v_staff.establishment_id then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if v_membership.status <> 'active' then
    raise exception 'membership_not_active';
  end if;
  if v_staff.profile_id = v_membership.profile_id then
    return;
  end if;
  if v_staff.profile_id is not null then
    raise exception 'staff_member_already_linked';
  end if;
  if exists (
    select 1 from public.staff_members s
    where s.establishment_id = v_staff.establishment_id and s.profile_id = v_membership.profile_id
  ) then
    raise exception 'account_already_linked';
  end if;
  perform private.set_audit_context('owner');
  update public.staff_members set profile_id = v_membership.profile_id where id = v_staff.id;
  perform private.clear_audit_context();
end;
$$;

create function public.unlink_staff_member(p_staff_member_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_staff(p_staff_member_id);
begin
  perform private.set_audit_context('owner');
  update public.staff_members set profile_id = null where id = v_staff.id and profile_id is not null;
  perform private.clear_audit_context();
end;
$$;

grant execute on function public.save_staff_member(uuid, jsonb) to authenticated;
grant execute on function public.update_staff_profile(uuid, jsonb) to authenticated;
grant execute on function public.set_staff_member_active(uuid, boolean) to authenticated;
grant execute on function public.set_staff_services(uuid, uuid[]) to authenticated;
grant execute on function public.link_staff_member(uuid, uuid) to authenticated;
grant execute on function public.unlink_staff_member(uuid) to authenticated;
