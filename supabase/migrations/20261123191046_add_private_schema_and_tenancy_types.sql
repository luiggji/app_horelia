-- Spec 001 (tenancy), migration 1: the `private` schema and the tenancy types
-- (specs/001-tenancy/plan.md; research R1 and R4).

-- Internal functions (policy helpers, triggers, validators, audit) live here,
-- outside the schemas the Data API exposes. Policies run with the caller's
-- role, so `authenticated` needs USAGE to reach the helpers they call; EXECUTE
-- is granted function by function. `anon` gets nothing.
create schema private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

-- Roles inside an establishment (PER-08): "gerência e recepção" is one role.
create type public.membership_role as enum ('owner', 'manager', 'professional');

create type public.membership_status as enum ('active', 'inactive');

create type public.establishment_kind as enum (
  'salon', 'studio', 'clinic', 'solo', 'home_service'
);

create type public.establishment_status as enum (
  'draft', 'pending_review', 'approved', 'suspended', 'closed'
);

-- `expired` is computed from `expires_at`, never stored (research R7).
create type public.invitation_status as enum (
  'pending', 'awaiting_confirmation', 'accepted', 'declined', 'cancelled', 'expired'
);

-- Horélia staff roles, kept apart from memberships (FR-019).
create type public.platform_role as enum ('admin', 'support');

-- Keeps `updated_at` current on every table that has it.
create function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
