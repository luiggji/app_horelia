-- Spec 001 (tenancy), migration 6: the audit log, written only by triggers
-- and immutable for the API roles (FR-022 to FR-024; research R8; ADR-0025).

create table public.audit_log (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  -- Null for platform actions (platform roles).
  establishment_id uuid references public.establishments (id),
  -- No foreign key: the record outlives the account. Null when the system acts.
  actor_id uuid,
  actor_capacity text not null,
  action text not null,
  table_name text not null,
  record_id uuid not null,
  old_data jsonb,
  new_data jsonb,
  reason text,
  constraint audit_log_actor_capacity check (
    actor_capacity in (
      'owner', 'manager', 'professional', 'platform_admin', 'platform_support', 'self', 'system'
    )
  )
);

comment on table public.audit_log is
  'Audit trail of spec 001 (ADR-0025). Written by triggers; immutable for the API roles.';

create index audit_log_establishment_created_idx on public.audit_log (establishment_id, created_at desc);
create index audit_log_record_idx on public.audit_log (table_name, record_id);

-- No API role changes the log: none has a write grant. These triggers also
-- refuse plain writes by `postgres`; the database owner can still disable
-- them, so against the owner the protection is review and access (ADR-0025).
create function private.audit_log_refuse_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  raise exception 'audit_log_immutable';
end;
$$;

create trigger audit_log_refuse_update_delete
  before update or delete on public.audit_log
  for each row execute function private.audit_log_refuse_change();

create trigger audit_log_refuse_truncate
  before truncate on public.audit_log
  for each statement execute function private.audit_log_refuse_change();

alter table public.audit_log enable row level security;

create policy audit_log_select_owner on public.audit_log
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner}')));

create policy audit_log_select_admin on public.audit_log
  for select to authenticated
  using ((select private.is_platform_admin()));

grant select on public.audit_log to authenticated;

-- ---------------------------------------------------------------------------
-- Writing the log. A function that changes something states, for the rest of
-- its transaction, in which capacity the person acts and why
-- (set_audit_context). A direct edit has no context: the capacity comes from
-- the person's membership.
-- ---------------------------------------------------------------------------

create function private.set_audit_context(p_capacity text, p_reason text default null)
returns void
language plpgsql
set search_path = ''
as $$
begin
  perform set_config('horelia.actor_capacity', coalesce(p_capacity, ''), true);
  perform set_config('horelia.audit_reason', coalesce(nullif(btrim(p_reason), ''), ''), true);
end;
$$;

create function private.clear_audit_context()
returns void
language plpgsql
set search_path = ''
as $$
begin
  perform set_config('horelia.actor_capacity', '', true);
  perform set_config('horelia.audit_reason', '', true);
end;
$$;

create function private.write_audit(
  p_establishment_id uuid,
  p_action text,
  p_table_name text,
  p_record_id uuid,
  p_old jsonb,
  p_new jsonb,
  p_reason text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := (select auth.uid());
  v_capacity text := nullif(current_setting('horelia.actor_capacity', true), '');
begin
  if v_capacity is null then
    if v_actor is null then
      v_capacity := 'system';
    else
      select m.role::text into v_capacity
      from public.memberships m
      where m.establishment_id = p_establishment_id
        and m.profile_id = v_actor
        and m.status = 'active';
      v_capacity := coalesce(v_capacity, 'self');
    end if;
  end if;

  insert into public.audit_log (
    establishment_id, actor_id, actor_capacity, action, table_name, record_id,
    old_data, new_data, reason
  )
  values (
    p_establishment_id, v_actor, v_capacity, p_action, p_table_name, p_record_id,
    p_old, p_new,
    coalesce(p_reason, nullif(current_setting('horelia.audit_reason', true), ''))
  );
end;
$$;

-- The document appears only with its type and last two characters (FR-023).
create function private.mask_establishment_private(p_row public.establishments_private)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'document_type', p_row.document_type,
    'document_number', case when p_row.document_number is null then null else '***' || right(p_row.document_number, 2) end,
    'contact_email', p_row.contact_email,
    'contact_phone_e164', p_row.contact_phone_e164
  );
$$;

-- ---------------------------------------------------------------------------
-- One audit trigger per table. Each one writes only when a column that counts
-- for the action changes, and keeps only those columns (SC-003).
-- ---------------------------------------------------------------------------

-- The public data whose changes are logged (the owner edits them at any
-- time, with no new review: spec 001, Q3). Color, tagline, logo and cover
-- are not logged.
create function private.establishment_tracked_columns(p_row public.establishments)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'name', p_row.name,
    'slug', p_row.slug,
    'kind', p_row.kind,
    'listed', p_row.listed,
    'whatsapp_e164', p_row.whatsapp_e164,
    'postal_code', p_row.postal_code,
    'street', p_row.street,
    'street_number', p_row.street_number,
    'address_complement', p_row.address_complement,
    'district', p_row.district,
    'city', p_row.city,
    'state', p_row.state,
    'latitude', p_row.latitude,
    'longitude', p_row.longitude
  );
$$;

create function private.audit_establishments()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old jsonb;
  v_new jsonb;
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.id, 'establishment.created', 'establishments', new.id, null,
      jsonb_build_object('name', new.name, 'slug', new.slug, 'kind', new.kind, 'status', new.status)
    );
    return null;
  end if;

  if new.status is distinct from old.status then
    perform private.write_audit(
      new.id, 'establishment.status_changed', 'establishments', new.id,
      jsonb_build_object('status', old.status),
      jsonb_build_object('status', new.status)
    );
  end if;

  -- Only the tracked columns that changed, before and after.
  select jsonb_object_agg(k.key, o.value), jsonb_object_agg(k.key, n.value)
  into v_old, v_new
  from jsonb_each(private.establishment_tracked_columns(new)) as k
  join jsonb_each(private.establishment_tracked_columns(new)) as n on n.key = k.key
  join jsonb_each(private.establishment_tracked_columns(old)) as o on o.key = k.key
  where o.value is distinct from n.value;
  if v_new is not null then
    perform private.write_audit(
      new.id, 'establishment.updated', 'establishments', new.id, v_old, v_new
    );
  end if;
  return null;
end;
$$;

create trigger establishments_audit
  after insert or update on public.establishments
  for each row execute function private.audit_establishments();

create function private.audit_establishments_private()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (new.document_type, new.document_number, new.contact_email, new.contact_phone_e164)
    is distinct from (old.document_type, old.document_number, old.contact_email, old.contact_phone_e164) then
    perform private.write_audit(
      new.establishment_id, 'establishment_private.updated', 'establishments_private',
      new.establishment_id,
      private.mask_establishment_private(old),
      private.mask_establishment_private(new)
    );
  end if;
  return null;
end;
$$;

-- The empty row born with the establishment is part of establishment.created.
create trigger establishments_private_audit
  after update on public.establishments_private
  for each row execute function private.audit_establishments_private();

create function private.audit_memberships()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'membership.created', 'memberships', new.id, null,
      jsonb_build_object('profile_id', new.profile_id, 'role', new.role, 'status', new.status)
    );
    return null;
  end if;

  if new.role is distinct from old.role then
    perform private.write_audit(
      new.establishment_id, 'membership.role_changed', 'memberships', new.id,
      jsonb_build_object('role', old.role),
      jsonb_build_object('role', new.role)
    );
  end if;
  if new.status is distinct from old.status then
    perform private.write_audit(
      new.establishment_id,
      case when new.status = 'inactive' then 'membership.deactivated' else 'membership.reactivated' end,
      'memberships', new.id,
      jsonb_build_object('status', old.status),
      jsonb_build_object('status', new.status)
    );
  end if;
  return null;
end;
$$;

create trigger memberships_audit
  after insert or update on public.memberships
  for each row execute function private.audit_memberships();

create function private.audit_invitations()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'invitation.created', 'invitations', new.id, null,
      jsonb_build_object(
        'role', new.role,
        'channel', case when new.email is null then 'link' else 'email' end,
        'email', new.email,
        'status', new.status,
        'expires_at', new.expires_at
      )
    );
  elsif new.status is distinct from old.status then
    perform private.write_audit(
      new.establishment_id,
      case old.status::text || '>' || new.status::text
        when 'pending>cancelled' then 'invitation.cancelled'
        when 'awaiting_confirmation>cancelled' then 'invitation.cancelled'
        when 'pending>accepted' then 'invitation.accepted'
        when 'pending>awaiting_confirmation' then 'invitation.accepted'
        when 'awaiting_confirmation>accepted' then 'invitation.confirmed'
        when 'awaiting_confirmation>declined' then 'invitation.declined'
        else 'invitation.status_changed'
      end,
      'invitations', new.id,
      jsonb_build_object('status', old.status),
      jsonb_build_object('status', new.status, 'accepted_by', new.accepted_by)
    );
  end if;
  return null;
end;
$$;

create trigger invitations_audit
  after insert or update on public.invitations
  for each row execute function private.audit_invitations();

create function private.audit_platform_roles()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      null, 'platform_role.granted', 'platform_roles', new.id, null,
      jsonb_build_object('profile_id', new.profile_id, 'role', new.role)
    );
  elsif old.revoked_at is null and new.revoked_at is not null then
    perform private.write_audit(
      null, 'platform_role.revoked', 'platform_roles', new.id,
      jsonb_build_object('profile_id', old.profile_id, 'role', old.role, 'revoked_at', null),
      jsonb_build_object('profile_id', new.profile_id, 'role', new.role, 'revoked_at', new.revoked_at)
    );
  end if;
  return null;
end;
$$;

create trigger platform_roles_audit
  after insert or update on public.platform_roles
  for each row execute function private.audit_platform_roles();

create function private.audit_support_access_grants()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'support_access.opened', 'support_access_grants', new.id, null,
      jsonb_build_object(
        'support_profile_id', new.support_profile_id,
        'starts_at', new.starts_at,
        'expires_at', new.expires_at
      ),
      new.reason
    );
  elsif old.ended_at is null and new.ended_at is not null then
    perform private.write_audit(
      new.establishment_id, 'support_access.closed', 'support_access_grants', new.id,
      jsonb_build_object('ended_at', null),
      jsonb_build_object('ended_at', new.ended_at)
    );
  end if;
  return null;
end;
$$;

create trigger support_access_grants_audit
  after insert or update on public.support_access_grants
  for each row execute function private.audit_support_access_grants();
