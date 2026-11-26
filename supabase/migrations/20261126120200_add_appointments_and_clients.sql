-- Spec 005 (agenda and booking), migration M3: the client record in a salon
-- (Q7), the appointment with the rules of the moment, its services frozen,
-- the status machine and the history. Nothing here is written by the API:
-- the booking functions come in M6 and M7. FR-016, FR-020, FR-052, FR-053,
-- FR-056, FR-057, FR-061; research R3, R10, R12.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

-- The client record in a salon (Q7): born with the first booking, never
-- linked by the phone number (spec 003, FR-020). No name nor phone: the
-- reads of the salon join the account (research R10).
create table public.clients (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  profile_id uuid not null references public.profiles (id),
  first_booked_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint clients_establishment_profile_key unique (establishment_id, profile_id),
  constraint clients_establishment_id_key unique (establishment_id, id)
);

comment on table public.clients is
  'Client record in an establishment (spec 005, Q7). Created by book_appointment only.';

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  client_id uuid not null,
  client_profile_id uuid not null references public.profiles (id),
  status public.appointment_status not null default 'confirmed',
  source public.appointment_source not null default 'app',
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  total_cents bigint not null default 0,
  -- The note of the client: may hold health data; never in a log, a notice
  -- or a signal, and erased with the account.
  note text,
  cancel_notice_hours int not null,
  late_tolerance_minutes int not null,
  reminder_lead public.reminder_lead not null default 'hours_24',
  attendance_confirmed_at timestamptz,
  late_reschedule_used boolean not null default false,
  rescheduled_late_at timestamptz,
  cancelled_late boolean not null default false,
  cancellation_reason public.cancel_reason,
  cancelled_at timestamptz,
  cancelled_by uuid,
  closed_at timestamptz,
  closed_by uuid,
  closed_automatically boolean not null default false,
  request_id uuid not null,
  -- Foreign key added by M4.
  waitlist_entry_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint appointments_establishment_id_key unique (establishment_id, id),
  constraint appointments_client_fkey foreign key (establishment_id, client_id)
    references public.clients (establishment_id, id),
  constraint appointments_request_key unique (client_profile_id, request_id),
  constraint appointments_period check (starts_at < ends_at),
  constraint appointments_total_cents check (total_cents >= 0),
  constraint appointments_note_length check (char_length(note) <= 300),
  constraint appointments_cancel_notice_range check (cancel_notice_hours between 0 and 168),
  constraint appointments_late_tolerance_range check (late_tolerance_minutes between 0 and 120)
);

comment on table public.appointments is
  'Appointments (spec 005). Written only by the booking functions; never deleted (legal keeping of the services done).';

create index appointments_establishment_starts_idx on public.appointments (establishment_id, starts_at);
create index appointments_client_profile_starts_idx on public.appointments (client_profile_id, starts_at);
create index appointments_open_ends_idx on public.appointments (status, ends_at)
  where status in ('confirmed', 'attendance_confirmed');

create table public.appointment_items (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  appointment_id uuid not null,
  position smallint not null,
  service_id uuid not null,
  variant_id uuid references public.service_variants (id),
  addon_ids uuid[] not null default '{}',
  service_name text not null,
  variant_name text,
  addon_names text[] not null default '{}',
  price_mode text not null,
  price_cents bigint,
  duration_minutes int not null,
  buffer_after_minutes int not null default 0,
  staff_member_id uuid not null,
  assigned_by_system boolean not null default false,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint appointment_items_appointment_fkey foreign key (establishment_id, appointment_id)
    references public.appointments (establishment_id, id),
  constraint appointment_items_service_fkey foreign key (establishment_id, service_id)
    references public.services (establishment_id, id),
  constraint appointment_items_staff_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id),
  constraint appointment_items_position_key unique (appointment_id, position),
  constraint appointment_items_position_range check (position between 1 and 5),
  constraint appointment_items_price_mode check (price_mode in ('fixed', 'from', 'on_evaluation')),
  constraint appointment_items_price_on_evaluation check (price_mode <> 'on_evaluation' or price_cents is null),
  constraint appointment_items_price_range check (price_cents >= 0),
  constraint appointment_items_duration_range check (duration_minutes between 1 and 1440),
  constraint appointment_items_buffer_range check (buffer_after_minutes between 0 and 120),
  constraint appointment_items_period check (starts_at < ends_at)
);

create index appointment_items_staff_starts_idx on public.appointment_items (staff_member_id, starts_at);

-- The blocks point at the appointment and the service they come from.
alter table public.agenda_blocks
  add constraint agenda_blocks_appointment_fkey foreign key (appointment_id) references public.appointments (id),
  add constraint agenda_blocks_appointment_item_fkey foreign key (appointment_item_id) references public.appointment_items (id);

-- ---------------------------------------------------------------------------
-- Guards
-- ---------------------------------------------------------------------------

create trigger clients_guard_open
  before insert or update on public.clients
  for each row execute function private.guard_establishment_open();
create trigger clients_set_updated_at
  before update on public.clients
  for each row execute function private.set_updated_at();
create trigger appointments_guard_open
  before insert or update on public.appointments
  for each row execute function private.guard_establishment_open();
create trigger appointments_set_updated_at
  before update on public.appointments
  for each row execute function private.set_updated_at();
create trigger appointment_items_guard_open
  before insert or update on public.appointment_items
  for each row execute function private.guard_establishment_open();
create trigger appointment_items_set_updated_at
  before update on public.appointment_items
  for each row execute function private.set_updated_at();

-- The status machine (FR-052, data-model.md): only the pairs of the table;
-- the time and the role are checked by the functions. The frozen columns
-- never change.
create function private.appointments_guard_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.establishment_id <> old.establishment_id
    or new.client_id <> old.client_id
    or new.client_profile_id <> old.client_profile_id
    or new.source <> old.source
    or new.request_id <> old.request_id
    or new.cancel_notice_hours <> old.cancel_notice_hours
    or new.late_tolerance_minutes <> old.late_tolerance_minutes
    or new.total_cents <> old.total_cents
    or new.created_at <> old.created_at then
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
  if (new.starts_at <> old.starts_at or new.ends_at <> old.ends_at)
    and old.status not in ('confirmed', 'attendance_confirmed') then
    raise exception 'invalid_status_transition';
  end if;
  return new;
end;
$$;

create trigger appointments_guard_change
  before update on public.appointments
  for each row execute function private.appointments_guard_change();

-- The services are frozen; only their times move, all together, when the
-- appointment is rescheduled.
create function private.appointment_items_guard_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (to_jsonb(new) - '{starts_at,ends_at,updated_at}'::text[])
    <> (to_jsonb(old) - '{starts_at,ends_at,updated_at}'::text[]) then
    raise exception 'frozen_column';
  end if;
  return new;
end;
$$;

create trigger appointment_items_guard_change
  before update on public.appointment_items
  for each row execute function private.appointment_items_guard_change();

-- ---------------------------------------------------------------------------
-- The status the client sees (research R3): `awaiting_close` ("a confirmar
-- pelo salão") when it is still open and its end has passed. Decided by the
-- server, never by the clock of the phone.
-- ---------------------------------------------------------------------------

create function private.display_status(p_appointment public.appointments, p_now timestamptz)
returns text
language sql
stable
set search_path = ''
as $$
  select case
    when p_appointment.status in ('confirmed', 'attendance_confirmed') and p_appointment.ends_at <= p_now
      then 'awaiting_close'
    else p_appointment.status::text
  end;
$$;

-- ---------------------------------------------------------------------------
-- Policy helpers (contracts/policies.md)
-- ---------------------------------------------------------------------------

-- The appointments with a service done by a professional record of the
-- caller (active, with an active membership).
create function private.my_appointment_ids_as_staff()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select distinct i.appointment_id
  from public.appointment_items i
  where i.staff_member_id in (select private.my_staff_member_ids());
$$;

create function private.my_client_ids_as_staff()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select distinct a.client_id
  from public.appointments a
  where a.id in (select private.my_appointment_ids_as_staff());
$$;

grant execute on function private.my_appointment_ids_as_staff() to authenticated;
grant execute on function private.my_client_ids_as_staff() to authenticated;

-- ---------------------------------------------------------------------------
-- History (research R12): one record per action. The note of the client
-- never goes to the log.
-- ---------------------------------------------------------------------------

create function private.appointment_audit_values(p_row public.appointments)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'status', p_row.status,
    'starts_at', p_row.starts_at,
    'ends_at', p_row.ends_at
  );
$$;

create function private.audit_appointments()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'appointment.created', 'appointments', new.id, null,
      private.appointment_audit_values(new) || jsonb_build_object('total_cents', new.total_cents)
    );
    return null;
  end if;

  if new.starts_at <> old.starts_at or new.ends_at <> old.ends_at then
    perform private.write_audit(
      new.establishment_id, 'appointment.rescheduled', 'appointments', new.id,
      private.appointment_audit_values(old),
      private.appointment_audit_values(new) || jsonb_build_object('late', new.rescheduled_late_at is distinct from old.rescheduled_late_at)
    );
  elsif new.status <> old.status then
    perform private.write_audit(
      new.establishment_id, 'appointment.status_changed', 'appointments', new.id,
      jsonb_build_object('status', old.status),
      jsonb_strip_nulls(jsonb_build_object(
        'status', new.status,
        'cancellation_reason', new.cancellation_reason,
        'cancelled_late', case when new.cancelled_late then true end,
        'closed_automatically', case when new.closed_automatically then true end
      ))
    );
  elsif new.reminder_lead <> old.reminder_lead then
    perform private.write_audit(
      new.establishment_id, 'appointment.reminder_changed', 'appointments', new.id,
      jsonb_build_object('reminder_lead', old.reminder_lead),
      jsonb_build_object('reminder_lead', new.reminder_lead)
    );
  end if;
  return null;
end;
$$;

create trigger appointments_audit
  after insert or update on public.appointments
  for each row execute function private.audit_appointments();

-- ---------------------------------------------------------------------------
-- RLS (contracts/policies.md). Select only; every write goes through the
-- functions (CLAUDE.md, section 7, rule 3).
-- ---------------------------------------------------------------------------

alter table public.clients enable row level security;
alter table public.appointments enable row level security;
alter table public.appointment_items enable row level security;

create policy clients_select_managers on public.clients
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager}')));
create policy clients_select_staff on public.clients
  for select to authenticated
  using (id in (select private.my_client_ids_as_staff()));

create policy appointments_select_own on public.appointments
  for select to authenticated
  using (client_profile_id = (select auth.uid()));
create policy appointments_select_managers on public.appointments
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager}')));
create policy appointments_select_staff on public.appointments
  for select to authenticated
  using (id in (select private.my_appointment_ids_as_staff()));

create policy appointment_items_select_own on public.appointment_items
  for select to authenticated
  using (appointment_id in (select a.id from public.appointments a where a.client_profile_id = (select auth.uid())));
create policy appointment_items_select_managers on public.appointment_items
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager}')));
create policy appointment_items_select_staff on public.appointment_items
  for select to authenticated
  using (staff_member_id in (select private.my_staff_member_ids()));

grant select on public.clients to authenticated;
grant select on public.appointments to authenticated;
grant select on public.appointment_items to authenticated;
