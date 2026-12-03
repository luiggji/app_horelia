-- Spec 009 (Horélia Negócios: catalog and team by the salon), migration M7
-- (owner's choice P1-B, 03/12/2026): the list "Para decidir" (NGW-17), where
-- the owner finds again the booked times a change left with a mark, and
-- "Manter", which takes a time off the list until a new mark shows on it.
-- US-090, US-091; FR-013, FR-020, FR-023.
--
-- "Cancelar" is the cancellation by the salon of spec 005, unchanged.

-- ---------------------------------------------------------------------------
-- appointment_flag_reviews (data-model.md, 2.3): the marks a time had when
-- the owner or the manager kept it. A different mark brings the time back to
-- the list. No data of the client. RLS on, no policy and no privilege for
-- the API roles: read and written only by the two functions below.
-- ---------------------------------------------------------------------------

create table public.appointment_flag_reviews (
  appointment_id uuid primary key,
  establishment_id uuid not null,
  flags text[] not null,
  kept_by uuid references public.profiles (id) on delete set null,
  kept_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint appointment_flag_reviews_appointment_fkey foreign key (establishment_id, appointment_id)
    references public.appointments (establishment_id, id)
);

comment on table public.appointment_flag_reviews is
  'Booked times the salon kept despite their marks (spec 009, NGW-17). Written only by keep_flagged_appointment.';

create index appointment_flag_reviews_establishment_idx on public.appointment_flag_reviews (establishment_id);
create index appointment_flag_reviews_kept_by_idx on public.appointment_flag_reviews (kept_by);

create trigger appointment_flag_reviews_guard_open
  before insert or update on public.appointment_flag_reviews
  for each row execute function private.guard_establishment_open();
create trigger appointment_flag_reviews_set_updated_at
  before update on public.appointment_flag_reviews
  for each row execute function private.set_updated_at();

alter table public.appointment_flag_reviews enable row level security;
revoke all on public.appointment_flag_reviews from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- The marks that ask for a decision (the ones a change of the salon leaves):
-- outside the schedule, an inactive professional, a service no longer
-- offered, a professional who no longer does the service.
-- ---------------------------------------------------------------------------

create function private.decision_flags(p_appointment_id uuid, p_now timestamptz)
returns text[]
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(array_agg(distinct f order by f), '{}'::text[])
  from public.appointment_items i
  cross join lateral jsonb_array_elements_text(private.appointment_flags(i, p_now)) as f
  where i.appointment_id = p_appointment_id
    and f in ('outside_schedule', 'staff_inactive', 'service_unavailable', 'staff_service_removed');
$$;

-- The future valid times of the salon with a mark to decide, without the
-- ones kept with the same marks, with the total for the counter of the menu.
-- The client is named as the agenda names her (spec 005, Q7).
create function private.flagged_appointments_at(p_establishment_id uuid, p_now timestamptz)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer record := private.salon_viewer(p_establishment_id);
begin
  if v_viewer.role not in ('owner', 'manager') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return (
    with open_times as (
      select a.id, a.starts_at, a.ends_at, a.client_profile_id, private.decision_flags(a.id, p_now) as flags
      from public.appointments a
      where a.establishment_id = p_establishment_id
        and a.status in ('confirmed', 'attendance_confirmed')
        and a.ends_at > p_now
    ),
    to_decide as (
      select t.*
      from open_times t
      left join public.appointment_flag_reviews r on r.appointment_id = t.id
      where cardinality(t.flags) > 0
        and (r.appointment_id is null or not (t.flags <@ r.flags))
    )
    select jsonb_build_object(
      'total', (select count(*)::int from to_decide),
      'appointments', coalesce((
        select jsonb_agg(jsonb_build_object(
          'appointment_id', d.id,
          'starts_at', d.starts_at,
          'ends_at', d.ends_at,
          'client_label', coalesce((select p.full_name from public.profiles p where p.id = d.client_profile_id), 'Cliente'),
          'staff', (
            select jsonb_agg(distinct jsonb_build_object('id', s.id, 'display_name', s.display_name))
            from public.appointment_items i join public.staff_members s on s.id = i.staff_member_id
            where i.appointment_id = d.id
          ),
          'services', (
            select jsonb_agg(i.service_name order by i.position) from public.appointment_items i where i.appointment_id = d.id
          ),
          'flags', to_jsonb(d.flags)
        ) order by d.starts_at, d.id)
        from to_decide d
      ), '[]'::jsonb)
    )
  );
end;
$$;

create function public.list_flagged_appointments(p_establishment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.flagged_appointments_at(p_establishment_id, now());
$$;

-- "Manter": the owner or the manager keeps a time with the marks it has now
-- (as the cancellation by the salon, minus the professional). It leaves the
-- list until a new mark shows.
create function public.keep_flagged_appointment(p_appointment_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_appointment public.appointments;
  v_flags text[];
begin
  perform private.assert_staff_action(p_appointment_id, '{owner,manager}');
  select * into v_appointment from public.appointments a where a.id = p_appointment_id for update;
  if exists (select 1 from public.establishments e where e.id = v_appointment.establishment_id and e.status = 'closed') then
    raise exception 'establishment_closed';
  end if;
  if v_appointment.status not in ('confirmed', 'attendance_confirmed') or v_appointment.ends_at <= now() then
    raise exception 'invalid_appointment_status';
  end if;
  v_flags := private.decision_flags(p_appointment_id, now());
  insert into public.appointment_flag_reviews (appointment_id, establishment_id, flags, kept_by, kept_at)
  values (p_appointment_id, v_appointment.establishment_id, v_flags, (select auth.uid()), now())
  on conflict (appointment_id) do update
  set flags = excluded.flags, kept_by = excluded.kept_by, kept_at = excluded.kept_at;
end;
$$;


-- ---------------------------------------------------------------------------
-- A deleted account leaves no pointer here (rule 7.12 of CLAUDE.md; security
-- review of the spec 009 database, N3): who kept a time to decide and who
-- last edited a salon go to null. The profile is never deleted, only made
-- anonymous, so `on delete set null` would never run. A trigger on
-- profiles.deleted_at, the column private.erase_account fills in its own
-- transaction (with the horelia.erasure mark, so a closed salon takes it),
-- as spec 004 (detach_staff_records) and spec 007 (erase_reviews_of_profile)
-- do. Neither pointer holds content, so the summary of the deletion and the
-- copy of the data do not list them.
-- ---------------------------------------------------------------------------

create function private.forget_salon_pointers_of_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.appointment_flag_reviews set kept_by = null where kept_by = new.id;
  update private.salon_catalog_edits set last_edited_by = null where last_edited_by = new.id;
  return null;
end;
$$;

create trigger profiles_forget_salon_pointers
  after update of deleted_at on public.profiles
  for each row
  when (old.deleted_at is null and new.deleted_at is not null)
  execute function private.forget_salon_pointers_of_profile();

-- ---------------------------------------------------------------------------
-- Grants (policies.md, section 3)
-- ---------------------------------------------------------------------------

revoke execute on function private.forget_salon_pointers_of_profile() from public, anon, authenticated, service_role;
revoke execute on function private.decision_flags(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function private.flagged_appointments_at(uuid, timestamptz) from public, anon, authenticated, service_role;
revoke execute on function public.list_flagged_appointments(uuid) from public, anon, service_role;
revoke execute on function public.keep_flagged_appointment(uuid) from public, anon, service_role;
grant execute on function public.list_flagged_appointments(uuid) to authenticated;
grant execute on function public.keep_flagged_appointment(uuid) to authenticated;
