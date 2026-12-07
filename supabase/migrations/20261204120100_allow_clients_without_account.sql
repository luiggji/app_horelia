-- Spec 008 (Horélia Negócios: booking for the client and the client
-- record), migration M2: the record of a client without an account
-- (research R1) and the source, the booker, the fit-in mark and the
-- internal note of an appointment (R2). data-model.md, "clients (M2)" and
-- "appointments (M2)". FR-003, FR-006, FR-010, FR-035; US-081.
--
-- Nothing here is written by the API: the functions come in M4 to M9. The
-- reads of the salon that join the account are made safe for a record
-- without one in M3 (until then the seed and the functions never write
-- one).

-- ---------------------------------------------------------------------------
-- The phone of a record without an account (research R18): a Brazilian
-- mobile as private.is_valid_br_phone(p, true), or another country in E.164
-- (never +55 under that form).
-- ---------------------------------------------------------------------------

create function private.is_valid_client_phone(p_value text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_value is not null
    and (
      private.is_valid_br_phone(p_value, true)
      or (p_value ~ '^\+[1-9][0-9]{7,14}$' and p_value !~ '^\+55')
    );
$$;

-- ---------------------------------------------------------------------------
-- clients: the account becomes optional
-- ---------------------------------------------------------------------------

alter table public.clients
  alter column profile_id drop not null,
  add column full_name text,
  add column phone_e164 text,
  add column created_by uuid,
  add column erased_at timestamptz,
  add column erased_by uuid,
  add column merged_into_client_id uuid,
  add constraint clients_merged_into_fkey foreign key (establishment_id, merged_into_client_id)
    references public.clients (establishment_id, id),
  -- With an account: no name, no phone, never erased nor merged (both come
  -- from the account, as in spec 005). Without an account and alive: name
  -- and phone. Without an account, erased or merged: neither.
  add constraint clients_kind check (
    case
      when profile_id is not null then
        full_name is null and phone_e164 is null and erased_at is null and merged_into_client_id is null
      when erased_at is null and merged_into_client_id is null then
        full_name is not null and phone_e164 is not null
      else
        full_name is null and phone_e164 is null
    end
  ),
  add constraint clients_not_merged_and_erased check (erased_at is null or merged_into_client_id is null),
  add constraint clients_full_name_shape check (
    full_name is null or (char_length(full_name) between 1 and 80 and full_name = btrim(full_name))
  ),
  add constraint clients_phone_shape check (phone_e164 is null or private.is_valid_client_phone(phone_e164)),
  add constraint clients_erased_by_shape check (erased_by is null or erased_at is not null),
  add constraint clients_not_merged_into_itself check (merged_into_client_id is distinct from id);

comment on table public.clients is
  'Client record in an establishment (specs 005 and 008): with an account (born with the first booking by the app) '
  'or without one (created by the salon, with its own name and phone). Written only by functions.';
comment on column public.clients.created_by is 'The account that created the record in Negócios; null when born from the app.';

-- One record without an account per phone in a salon (choice 2); the same
-- phone in another salon is another record.
create unique index clients_unlinked_phone_key on public.clients (establishment_id, phone_e164)
  where profile_id is null and phone_e164 is not null;
create index clients_establishment_created_idx on public.clients (establishment_id, created_at);

-- Only the functions change a record; what defines it never changes: the
-- salon, the account (the merge moves the appointments, it never links a
-- record), the creation, and an erasure or a merge once done. The pointers
-- to people (created_by, erased_by) only go to null, with the deletion of
-- that account (M9, under horelia.erasure).
create function private.clients_guard_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_erasure boolean := coalesce(current_setting('horelia.erasure', true), '') = 'on';
begin
  if new.establishment_id is distinct from old.establishment_id
    or new.profile_id is distinct from old.profile_id
    or new.first_booked_at is distinct from old.first_booked_at
    or new.created_at is distinct from old.created_at
    or (old.erased_at is not null and new.erased_at is distinct from old.erased_at)
    or (old.merged_into_client_id is not null and new.merged_into_client_id is distinct from old.merged_into_client_id)
    or (new.created_by is distinct from old.created_by and not (v_erasure and new.created_by is null))
    or (new.erased_by is distinct from old.erased_by
        and not (v_erasure and new.erased_by is null)
        and not (old.erased_at is null and new.erased_at is not null)) then
    raise exception 'frozen_column';
  end if;
  return new;
end;
$$;

create trigger clients_guard_change
  before update on public.clients
  for each row execute function private.clients_guard_change();

-- History (FR-031, SC-007): creating a record without an account,
-- correcting it, merging and erasing it. Only the names of the fields that
-- changed, never the name nor the phone (the history is never erased, and
-- the phone must be erasable, US-087).
create function private.audit_clients()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_fields text[];
begin
  if tg_op = 'INSERT' then
    if new.profile_id is null then
      perform private.write_audit(
        new.establishment_id, 'client.created', 'clients', new.id, null,
        jsonb_build_object('fields', jsonb_build_array('full_name', 'phone_e164'))
      );
    end if;
    return null;
  end if;

  if old.merged_into_client_id is null and new.merged_into_client_id is not null then
    perform private.write_audit(
      new.establishment_id, 'client.merged', 'clients', new.id, null,
      jsonb_build_object('merged_into_client_id', new.merged_into_client_id)
    );
  elsif old.erased_at is null and new.erased_at is not null then
    perform private.write_audit(new.establishment_id, 'client.erased', 'clients', new.id, null, '{}'::jsonb);
  else
    v_fields := array_remove(array[
      case when new.full_name is distinct from old.full_name then 'full_name' end,
      case when new.phone_e164 is distinct from old.phone_e164 then 'phone_e164' end
    ], null);
    if cardinality(v_fields) > 0 then
      perform private.write_audit(
        new.establishment_id, 'client.updated', 'clients', new.id, null,
        jsonb_build_object('fields', to_jsonb(v_fields))
      );
    end if;
  end if;
  return null;
end;
$$;

create trigger clients_audit
  after insert or update on public.clients
  for each row execute function private.audit_clients();

-- ---------------------------------------------------------------------------
-- appointments: source, booker, fit-in and internal note
-- ---------------------------------------------------------------------------

alter table public.appointments
  alter column client_profile_id drop not null,
  -- The account of who booked in Negócios. No foreign key, as
  -- audit_log.actor_id; goes to null with the deletion of that account (M9).
  add column booked_by uuid,
  -- Booked or rescheduled out of the public rules (research R6).
  add column fit_in boolean not null default false,
  -- The internal note of the team: never in a notice, a signal, a log, the
  -- history or the copy of the data of the client.
  add column staff_note text,
  -- An appointment of the app has the account and no booker. One of the
  -- salon is born with its booker (appointments_match_client), which goes to
  -- null only with the deletion of that account.
  add constraint appointments_source_shape check (
    source <> 'app' or (client_profile_id is not null and booked_by is null)
  ),
  add constraint appointments_staff_note_length check (char_length(staff_note) between 1 and 300);

comment on column public.appointments.booked_by is 'Account that booked in Negócios (spec 008); null for the app and after that account is deleted.';
comment on column public.appointments.staff_note is 'Internal note of the team (spec 008): read only through the functions of the salon.';

-- The same request of the same person in the salon answers the same
-- appointment (FR-005). The key of the app (client_profile_id, request_id)
-- stays for the client.
create unique index appointments_salon_request_key on public.appointments (establishment_id, booked_by, request_id)
  where source = 'establishment';
-- The record and the list of the clients: the appointments of a record,
-- newest first.
create index appointments_client_starts_idx on public.appointments (establishment_id, client_id, starts_at desc);

-- GRANT by columns (contracts/policies.md): the policy
-- appointments_select_own of spec 005 lets the client read her rows through
-- the Data API, so the internal note, the booker and the fit-in mark are left
-- out of the select of the API roles. No app reads the table directly (only
-- functions); a column added later to appointments is out of the API until a
-- migration grants it.
revoke select on public.appointments from authenticated;
grant select (
  id, establishment_id, client_id, client_profile_id, status, source, starts_at, ends_at, total_cents, note,
  cancel_notice_hours, late_tolerance_minutes, reminder_lead, attendance_confirmed_at, late_reschedule_used,
  rescheduled_late_at, cancelled_late, cancellation_reason, cancelled_at, cancelled_by, closed_at, closed_by,
  closed_automatically, request_id, waitlist_entry_id, created_at, updated_at
) on public.appointments to authenticated;

-- The record of an appointment is of its salon, alive when the appointment
-- is born (never erased nor merged), and the account copied on the
-- appointment is always the account of the record (research R1). An
-- appointment of the salon is born with its booker.
create function private.appointments_match_client()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_client public.clients;
begin
  select * into v_client from public.clients c
  where c.id = new.client_id and c.establishment_id = new.establishment_id;
  if v_client.id is null then
    raise exception 'client_unavailable';
  end if;
  if tg_op = 'INSERT' and (v_client.erased_at is not null or v_client.merged_into_client_id is not null) then
    raise exception 'client_unavailable';
  end if;
  if tg_op = 'INSERT' and new.source = 'establishment' and new.booked_by is null then
    raise exception 'invalid_request';
  end if;
  if new.client_profile_id is distinct from v_client.profile_id then
    raise exception 'client_account_mismatch';
  end if;
  return new;
end;
$$;

create trigger appointments_match_client
  before insert or update of client_id, client_profile_id on public.appointments
  for each row execute function private.appointments_match_client();

-- The status machine of spec 005, with `is distinct from` on every frozen
-- column (`<>` let a null column through). The record and the account move
-- only in the merge (horelia.client_merge = 'on'), the notice period and the
-- fit-in mark only in the rescheduling by the salon (horelia.salon_action =
-- 'reschedule', answer P2A), the booker only to null with the deletion of
-- that account, and the internal note only to null (erasures). The source and
-- the request never change.
create or replace function private.appointments_guard_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_merge boolean := coalesce(current_setting('horelia.client_merge', true), '') = 'on';
  v_reschedule boolean := coalesce(current_setting('horelia.salon_action', true), '') = 'reschedule';
  v_erasure boolean := coalesce(current_setting('horelia.erasure', true), '') = 'on';
begin
  if new.establishment_id is distinct from old.establishment_id
    or new.source is distinct from old.source
    or new.request_id is distinct from old.request_id
    or new.late_tolerance_minutes is distinct from old.late_tolerance_minutes
    or new.total_cents is distinct from old.total_cents
    or new.created_at is distinct from old.created_at
    or ((new.client_id is distinct from old.client_id or new.client_profile_id is distinct from old.client_profile_id)
        and not v_merge)
    or ((new.cancel_notice_hours is distinct from old.cancel_notice_hours or new.fit_in is distinct from old.fit_in)
        and not v_reschedule)
    or (new.booked_by is distinct from old.booked_by and not (v_erasure and new.booked_by is null))
    or (new.staff_note is distinct from old.staff_note and new.staff_note is not null) then
    raise exception 'frozen_column';
  end if;

  if new.status is distinct from old.status
    and old.status::text || '>' || new.status::text not in (
      'confirmed>attendance_confirmed',
      'attendance_confirmed>confirmed',
      'confirmed>cancelled_by_client',
      'attendance_confirmed>cancelled_by_client',
      'confirmed>cancelled_by_establishment',
      'attendance_confirmed>cancelled_by_establishment',
      'confirmed>completed',
      'attendance_confirmed>completed',
      'confirmed>no_show',
      'attendance_confirmed>no_show',
      'completed>no_show',
      'no_show>completed'
    ) then
    raise exception 'invalid_status_transition';
  end if;

  -- A new time only while it is still to come (reschedule).
  if (new.starts_at is distinct from old.starts_at or new.ends_at is distinct from old.ends_at)
    and old.status not in ('confirmed', 'attendance_confirmed') then
    raise exception 'invalid_status_transition';
  end if;
  return new;
end;
$$;

-- The services stay frozen; their times move together when the appointment
-- is rescheduled, and the professional of each (and whether the system
-- chose her) only in the rescheduling by the salon.
create or replace function private.appointment_items_guard_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if coalesce(current_setting('horelia.salon_action', true), '') = 'reschedule' then
    if (to_jsonb(new) - '{starts_at,ends_at,updated_at,staff_member_id,assigned_by_system}'::text[])
      <> (to_jsonb(old) - '{starts_at,ends_at,updated_at,staff_member_id,assigned_by_system}'::text[]) then
      raise exception 'frozen_column';
    end if;
  elsif (to_jsonb(new) - '{starts_at,ends_at,updated_at}'::text[])
    <> (to_jsonb(old) - '{starts_at,ends_at,updated_at}'::text[]) then
    raise exception 'frozen_column';
  end if;
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- Grants: the helpers are internal (no API role executes them).
-- ---------------------------------------------------------------------------

revoke execute on function private.is_valid_client_phone(text) from public, anon, authenticated, service_role;
revoke execute on function private.clients_guard_change() from public, anon, authenticated, service_role;
revoke execute on function private.audit_clients() from public, anon, authenticated, service_role;
revoke execute on function private.appointments_match_client() from public, anon, authenticated, service_role;
