-- Spec 005 (agenda and booking), migration M1: the types of the agenda, the
-- booking rules of each salon (EST-06, Q8), the `client` capacity in the
-- audit log and the time helpers that read every day, period and deadline in
-- the IANA time zone of the salon. FR-001, FR-002, FR-066; research R4, R12.

-- ---------------------------------------------------------------------------
-- Types (data-model.md, "Tipos enumerados")
-- ---------------------------------------------------------------------------

create type public.appointment_status as enum (
  'confirmed', 'attendance_confirmed', 'completed', 'no_show',
  'cancelled_by_client', 'cancelled_by_establishment'
);
create type public.appointment_source as enum ('app');
create type public.agenda_block_kind as enum ('appointment', 'buffer', 'time_off', 'block');
create type public.reminder_lead as enum ('minutes_30', 'hours_2', 'hours_6', 'hours_24');
create type public.day_period as enum ('morning', 'afternoon', 'evening');
create type public.cancel_reason as enum ('unforeseen', 'changed_mind', 'found_other_time', 'other');
create type public.waitlist_status as enum ('active', 'booked', 'left', 'removed');
create type public.close_outcome as enum ('completed', 'no_show');
create type public.notification_audience as enum ('client', 'establishment');
create type public.notification_kind as enum (
  'appointment_confirmed',
  'appointment_reminder',
  'appointment_cancelled_by_establishment',
  'waitlist_opening',
  'establishment_new_appointment',
  'establishment_appointment_cancelled',
  'establishment_appointment_rescheduled',
  'establishment_unclosed_summary'
);
create type public.notification_status as enum ('scheduled', 'delivered', 'cancelled');
create type public.delivery_channel as enum ('email', 'whatsapp', 'push');
create type public.delivery_status as enum ('queued', 'sending', 'sent', 'failed', 'skipped');

-- ---------------------------------------------------------------------------
-- The audit log gains the capacity `client` (FR-056; research R12). The old
-- rows already satisfy the new check.
-- ---------------------------------------------------------------------------

alter table public.audit_log drop constraint audit_log_actor_capacity;
alter table public.audit_log add constraint audit_log_actor_capacity check (
  actor_capacity in (
    'owner', 'manager', 'professional', 'platform_admin', 'platform_support', 'self', 'system',
    'client'
  )
);

-- ---------------------------------------------------------------------------
-- Constants of the platform (data-model.md): not rules of a salon.
-- ---------------------------------------------------------------------------

create function private.agenda_limits(
  out note_max_length int,
  out max_lines int,
  out few_slots_max int,
  out quiet_starts time,
  out quiet_ends time,
  out waitlist_per_salon int,
  out waitlist_total int,
  out next_free_slot_days int
)
language sql
immutable
set search_path = ''
as $$
  select 300, 5, 2, time '21:00', time '08:00', 31, 60, 60;
$$;

-- ---------------------------------------------------------------------------
-- Time helpers (research R4, FR-066, FR-067). Every rule reads local days and
-- hours in the time zone of the salon, never in the time zone of the session.
-- ---------------------------------------------------------------------------

-- A local wall-clock time of a day as an instant. Null when the time does not
-- exist (the hour skipped when daylight saving starts); the first occurrence
-- when it repeats (the hour lived twice when it ends). `24:00` is the start of
-- the next day.
create function private.local_instant(p_day date, p_time time, p_tz text)
returns timestamptz
language plpgsql
stable
set search_path = ''
as $$
declare
  v_local timestamp := p_day + p_time;
  v_at timestamptz := v_local at time zone p_tz;
  v_shift interval;
begin
  if (v_at at time zone p_tz) <> v_local then
    return null;
  end if;
  -- The earliest instant with the same wall-clock time (shifts of 30 min to
  -- 2 h exist in the tz database).
  foreach v_shift in array array[interval '2 hours', interval '1 hour', interval '30 minutes'] loop
    if ((v_at - v_shift) at time zone p_tz) = v_local then
      return v_at - v_shift;
    end if;
  end loop;
  return v_at;
end;
$$;

-- The first instant of a local day (01:00 where midnight is skipped).
create function private.local_day_start(p_day date, p_tz text)
returns timestamptz
language plpgsql
stable
set search_path = ''
as $$
declare
  v_at timestamptz := coalesce(
    private.local_instant(p_day, time '00:00', p_tz),
    (p_day::timestamp at time zone p_tz)
  );
begin
  -- Step back while the instant before is still the same local day (repeated
  -- midnight), then forward while it is still the day before (skipped one).
  while ((v_at - interval '1 minute') at time zone p_tz)::date = p_day loop
    v_at := v_at - interval '1 minute';
  end loop;
  while (v_at at time zone p_tz)::date < p_day loop
    v_at := v_at + interval '1 minute';
  end loop;
  return v_at;
end;
$$;

-- The instants of a local day: [start, start of the next day).
create function private.local_day_range(p_day date, p_tz text)
returns tstzrange
language sql
stable
set search_path = ''
as $$
  select tstzrange(private.local_day_start(p_day, p_tz), private.local_day_start(p_day + 1, p_tz), '[)');
$$;

-- The local day of an instant.
create function private.local_date(p_at timestamptz, p_tz text)
returns date
language sql
stable
set search_path = ''
as $$
  select (p_at at time zone p_tz)::date;
$$;

-- The period of an instant (FR-007): morning before noon, afternoon from 12h
-- to 18h, evening from 18h on.
create function private.day_period_of(p_at timestamptz, p_tz text)
returns public.day_period
language sql
stable
set search_path = ''
as $$
  select case
    when (p_at at time zone p_tz)::time < time '12:00' then 'morning'::public.day_period
    when (p_at at time zone p_tz)::time < time '18:00' then 'afternoon'::public.day_period
    else 'evening'::public.day_period
  end;
$$;

-- ---------------------------------------------------------------------------
-- establishment_booking_rules (EST-06): the defaults of Q8, one row per salon
-- ---------------------------------------------------------------------------

create table public.establishment_booking_rules (
  establishment_id uuid primary key references public.establishments (id),
  min_advance_minutes int not null default 30,
  horizon_days int not null default 60,
  slot_step_minutes int not null default 30,
  free_cancel_hours int not null default 24,
  late_tolerance_minutes int not null default 15,
  max_future_bookings_per_client int not null default 3,
  no_preference_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint booking_rules_min_advance_range check (min_advance_minutes between 0 and 1440),
  constraint booking_rules_horizon_range check (horizon_days between 1 and 365),
  constraint booking_rules_slot_step_range check (slot_step_minutes between 5 and 120),
  constraint booking_rules_free_cancel_range check (free_cancel_hours between 0 and 168),
  constraint booking_rules_late_tolerance_range check (late_tolerance_minutes between 0 and 120),
  constraint booking_rules_max_future_range check (max_future_bookings_per_client between 1 and 20)
);

comment on table public.establishment_booking_rules is
  'Booking rules of a salon (spec 005, EST-06, Q8). Changed only by update_booking_rules.';

-- The salons that already exist get the defaults (FR-001).
insert into public.establishment_booking_rules (establishment_id)
select e.id from public.establishments e;

-- A new salon is born with the defaults.
create function private.create_booking_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.establishment_booking_rules (establishment_id) values (new.id)
  on conflict (establishment_id) do nothing;
  return null;
end;
$$;

create trigger establishments_create_booking_rules
  after insert on public.establishments
  for each row execute function private.create_booking_rules();

create trigger establishment_booking_rules_guard_open
  before insert or update on public.establishment_booking_rules
  for each row execute function private.guard_establishment_open();

create trigger establishment_booking_rules_set_updated_at
  before update on public.establishment_booking_rules
  for each row execute function private.set_updated_at();

-- One record per change, with the rules before and after (research R12).
create function private.booking_rules_values(p_row public.establishment_booking_rules)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'min_advance_minutes', p_row.min_advance_minutes,
    'horizon_days', p_row.horizon_days,
    'slot_step_minutes', p_row.slot_step_minutes,
    'free_cancel_hours', p_row.free_cancel_hours,
    'late_tolerance_minutes', p_row.late_tolerance_minutes,
    'max_future_bookings_per_client', p_row.max_future_bookings_per_client,
    'no_preference_enabled', p_row.no_preference_enabled
  );
$$;

create function private.audit_booking_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_old jsonb := private.booking_rules_values(old);
  v_new jsonb := private.booking_rules_values(new);
begin
  if v_old is distinct from v_new then
    perform private.write_audit(
      new.establishment_id, 'booking_rules.updated', 'establishment_booking_rules',
      new.establishment_id, v_old, v_new
    );
  end if;
  return null;
end;
$$;

create trigger establishment_booking_rules_audit
  after update on public.establishment_booking_rules
  for each row execute function private.audit_booking_rules();

-- RLS (contracts/policies.md): the team of the salon reads its rules; the
-- public reads the commitments through the public reads of spec 004.
alter table public.establishment_booking_rules enable row level security;

create policy booking_rules_select_team on public.establishment_booking_rules
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));

grant select on public.establishment_booking_rules to authenticated;
