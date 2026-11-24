-- Spec 004 (catalog and team), migration C6: the hours of the salon, the
-- work schedule of each professional (inside the salon's), closures,
-- national holidays and the salon's choice to open, time off, and "open
-- now". FR-023 to FR-029, US-023; research R7, R8, R17; plan P1 and P4.
--
-- Hours are local times (`time`) read in the IANA time zone of the salon:
-- starts_at from 00:00 to 23:59, ends_at up to 24:00 and always after
-- starts_at, so "never past midnight" is a check. Weekdays are ISO (1 =
-- Monday ... 7 = Sunday). These are the names spec 005 assumed.

-- ---------------------------------------------------------------------------
-- business_hours and work_schedules
-- ---------------------------------------------------------------------------

create table public.business_hours (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  weekday smallint not null,
  starts_at time not null,
  ends_at time not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint business_hours_weekday_range check (weekday between 1 and 7),
  constraint business_hours_range check (starts_at < ends_at and ends_at <= '24:00'::time),
  -- Second barrier; the functions check first and answer hours_overlap.
  constraint business_hours_no_overlap exclude using gist (
    establishment_id with =,
    weekday with =,
    tsrange(date '2000-01-01' + starts_at, date '2000-01-01' + ends_at) with &&
  )
);

create table public.work_schedules (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  staff_member_id uuid not null,
  weekday smallint not null,
  starts_at time not null,
  ends_at time not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint work_schedules_staff_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id),
  constraint work_schedules_weekday_range check (weekday between 1 and 7),
  constraint work_schedules_range check (starts_at < ends_at and ends_at <= '24:00'::time),
  constraint work_schedules_no_overlap exclude using gist (
    staff_member_id with =,
    weekday with =,
    tsrange(date '2000-01-01' + starts_at, date '2000-01-01' + ends_at) with &&
  )
);

create index work_schedules_establishment_idx on public.work_schedules (establishment_id, weekday);

create trigger business_hours_guard_open
  before insert or update on public.business_hours
  for each row execute function private.guard_establishment_open();
create trigger business_hours_set_updated_at
  before update on public.business_hours
  for each row execute function private.set_updated_at();
create trigger work_schedules_guard_open
  before insert or update on public.work_schedules
  for each row execute function private.guard_establishment_open();
create trigger work_schedules_set_updated_at
  before update on public.work_schedules
  for each row execute function private.set_updated_at();

-- The work schedule ranges that do not fit, each one whole, in a range of the
-- salon on the same day (Q6b): [{staff_member_id, display_name, weekday}].
create function private.schedules_outside_hours(p_establishment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(distinct jsonb_build_object(
    'staff_member_id', s.id, 'display_name', s.display_name, 'weekday', w.weekday
  )), '[]'::jsonb)
  from public.work_schedules w
  join public.staff_members s on s.id = w.staff_member_id
  where w.establishment_id = p_establishment_id
    and not exists (
      select 1 from public.business_hours b
      where b.establishment_id = w.establishment_id
        and b.weekday = w.weekday
        and b.starts_at <= w.starts_at
        and w.ends_at <= b.ends_at
    );
$$;

-- Deferred, so the functions and the import write the hours of the salon and
-- the schedules in the same transaction; the functions make it immediate
-- before answering, so the error leaves with its code. Reducing the hours of
-- the salon with schedules outside is refused the same way (P1).
create function private.check_schedule_inside_hours()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_outside jsonb;
begin
  v_outside := private.schedules_outside_hours(
    case when tg_op = 'DELETE' then old.establishment_id else new.establishment_id end
  );
  if jsonb_array_length(v_outside) > 0 then
    raise exception 'work_schedule_outside_business_hours' using detail = v_outside::text;
  end if;
  return null;
end;
$$;

create constraint trigger business_hours_cover_work_schedules
  after insert or update or delete on public.business_hours
  deferrable initially deferred
  for each row execute function private.check_schedule_inside_hours();

create constraint trigger work_schedules_inside_business_hours
  after insert or update on public.work_schedules
  deferrable initially deferred
  for each row execute function private.check_schedule_inside_hours();

-- A new professional's schedule is born equal to the hours of the salon
-- (FR-024).
create function private.copy_business_hours()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
  select b.establishment_id, new.id, b.weekday, b.starts_at, b.ends_at
  from public.business_hours b
  where b.establishment_id = new.establishment_id;
  return null;
end;
$$;

create trigger staff_members_copy_business_hours
  after insert on public.staff_members
  for each row execute function private.copy_business_hours();

-- ---------------------------------------------------------------------------
-- Closures, holidays and the salon's choice to open on one
-- ---------------------------------------------------------------------------

create table public.establishment_closures (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  -- Local days, inclusive.
  starts_on date not null,
  ends_on date not null,
  -- Internal (recess, municipal holiday); never public.
  note text,
  -- 'import' when the import wrote it: a new import replaces only these.
  import_key text,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint establishment_closures_range check (ends_on >= starts_on and ends_on - starts_on <= 365),
  constraint establishment_closures_note_length check (char_length(note) <= 120)
);

create index establishment_closures_live_idx
  on public.establishment_closures (establishment_id, starts_on, ends_on) where deleted_at is null;

create table public.holidays (
  id uuid primary key default gen_random_uuid(),
  holiday_date date not null,
  name text not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint holidays_date_key unique (holiday_date),
  constraint holidays_name_length check (char_length(name) between 2 and 80)
);

comment on table public.holidays is
  'National holidays (spec 004, FR-026, P4). Platform data; the admin adds the years after 2030.';

create table public.establishment_holiday_openings (
  establishment_id uuid not null references public.establishments (id),
  holiday_id uuid not null references public.holidays (id),
  -- 'import' when the import wrote it.
  import_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (establishment_id, holiday_id)
);

create index establishment_holiday_openings_holiday_idx on public.establishment_holiday_openings (holiday_id);

create trigger establishment_closures_guard_open
  before insert or update on public.establishment_closures
  for each row execute function private.guard_establishment_open();
create trigger establishment_closures_set_updated_at
  before update on public.establishment_closures
  for each row execute function private.set_updated_at();
create trigger holidays_set_updated_at
  before update on public.holidays
  for each row execute function private.set_updated_at();
create trigger establishment_holiday_openings_guard_open
  before insert or update on public.establishment_holiday_openings
  for each row execute function private.guard_establishment_open();
create trigger establishment_holiday_openings_set_updated_at
  before update on public.establishment_holiday_openings
  for each row execute function private.set_updated_at();

-- 2026 to 2030: the national holidays of the law and Good Friday. Carnival
-- and Corpus Christi are optional days off: the owner adds a closure if the
-- salon closes (P4).
insert into public.holidays (holiday_date, name)
select make_date(y, h.month, h.day), h.name
from generate_series(2026, 2030) as y
cross join (
  values
    (1, 1, 'Confraternização Universal'),
    (4, 21, 'Tiradentes'),
    (5, 1, 'Dia do Trabalho'),
    (9, 7, 'Independência do Brasil'),
    (10, 12, 'Nossa Senhora Aparecida'),
    (11, 2, 'Finados'),
    (11, 15, 'Proclamação da República'),
    (11, 20, 'Dia Nacional de Zumbi e da Consciência Negra'),
    (12, 25, 'Natal')
) as h (month, day, name)
union all
select d, 'Sexta-feira Santa'
from unnest(array['2026-04-03', '2027-03-26', '2028-04-14', '2029-03-30', '2030-04-19']::date[]) as d;

-- ---------------------------------------------------------------------------
-- staff_time_off (FR-027): UTC instants, launched in the time zone of the
-- salon. Two live ones of the same professional never cross (R8).
-- ---------------------------------------------------------------------------

create table public.staff_time_off (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null,
  staff_member_id uuid not null,
  kind public.time_off_kind not null,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  all_day boolean not null default false,
  -- Internal; never public (FR-052).
  reason text,
  created_by uuid not null references public.profiles (id),
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint staff_time_off_staff_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id),
  constraint staff_time_off_range check (ends_at > starts_at and ends_at - starts_at <= interval '366 days'),
  constraint staff_time_off_reason_length check (char_length(reason) <= 200),
  constraint staff_time_off_no_overlap exclude using gist (
    staff_member_id with =,
    tstzrange(starts_at, ends_at) with &&
  ) where (deleted_at is null)
);

create index staff_time_off_establishment_starts_idx on public.staff_time_off (establishment_id, starts_at);

create trigger staff_time_off_guard_open
  before insert or update on public.staff_time_off
  for each row execute function private.guard_establishment_open();
create trigger staff_time_off_set_updated_at
  before update on public.staff_time_off
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- RLS (policies.md): the professional sees only her own schedule and time
-- off (PER-07); owner and manager see all of the salon.
-- ---------------------------------------------------------------------------

alter table public.business_hours enable row level security;
create policy business_hours_select_team on public.business_hours
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy business_hours_select_admin on public.business_hours
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy business_hours_select_support on public.business_hours
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.business_hours to authenticated;

alter table public.work_schedules enable row level security;
create policy work_schedules_select_management on public.work_schedules
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager}')));
create policy work_schedules_select_own on public.work_schedules
  for select to authenticated
  using (staff_member_id in (select private.my_staff_member_ids()));
create policy work_schedules_select_admin on public.work_schedules
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy work_schedules_select_support on public.work_schedules
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.work_schedules to authenticated;

alter table public.establishment_closures enable row level security;
create policy establishment_closures_select_team on public.establishment_closures
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy establishment_closures_select_admin on public.establishment_closures
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy establishment_closures_select_support on public.establishment_closures
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.establishment_closures to authenticated;

alter table public.holidays enable row level security;
create policy holidays_select_signed_in on public.holidays
  for select to authenticated
  using (true);
grant select on public.holidays to authenticated;

alter table public.establishment_holiday_openings enable row level security;
create policy establishment_holiday_openings_select_team on public.establishment_holiday_openings
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager,professional}')));
create policy establishment_holiday_openings_select_admin on public.establishment_holiday_openings
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy establishment_holiday_openings_select_support on public.establishment_holiday_openings
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.establishment_holiday_openings to authenticated;

alter table public.staff_time_off enable row level security;
create policy staff_time_off_select_management on public.staff_time_off
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager}')));
create policy staff_time_off_select_own on public.staff_time_off
  for select to authenticated
  using (staff_member_id in (select private.my_staff_member_ids()));
create policy staff_time_off_select_admin on public.staff_time_off
  for select to authenticated
  using ((select private.is_platform_admin()));
create policy staff_time_off_select_support on public.staff_time_off
  for select to authenticated
  using (private.has_support_access(establishment_id));
grant select on public.staff_time_off to authenticated;

-- ---------------------------------------------------------------------------
-- Closed days and "open now" (FR-028). The same rule is written in the app
-- (Place.openStatus), with the same table of cases in both tests.
-- ---------------------------------------------------------------------------

-- A local day is closed by a live closure, or by an active holiday the salon
-- did not choose to open on.
create function private.is_closed_day(p_establishment_id uuid, p_day date)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.establishment_closures c
    where c.establishment_id = p_establishment_id
      and c.deleted_at is null
      and p_day between c.starts_on and c.ends_on
  )
  or exists (
    select 1 from public.holidays h
    where h.holiday_date = p_day
      and h.active
      and not exists (
        select 1 from public.establishment_holiday_openings o
        where o.establishment_id = p_establishment_id and o.holiday_id = h.id
      )
  );
$$;

-- The closed local days between two dates, inclusive (spec 005 reads it).
create function private.closed_days(p_establishment_id uuid, p_from date, p_to date)
returns setof date
language sql
stable
security definer
set search_path = ''
as $$
  select d::date
  from generate_series(p_from, p_to, interval '1 day') as d
  where private.is_closed_day(p_establishment_id, d::date)
  order by 1;
$$;

-- Open at an instant, read in the time zone of the salon: not a closed day,
-- and inside a range of that weekday.
create function private.is_open_at(p_establishment_id uuid, p_at timestamptz)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select not private.is_closed_day(e.id, (p_at at time zone e.timezone)::date)
      and exists (
        select 1 from public.business_hours b
        where b.establishment_id = e.id
          and b.weekday = extract(isodow from p_at at time zone e.timezone)
          and (p_at at time zone e.timezone)::time >= b.starts_at
          and (p_at at time zone e.timezone)::time < b.ends_at
      )
    from public.establishments e
    where e.id = p_establishment_id
  ), false);
$$;

-- ---------------------------------------------------------------------------
-- The rules of a week of hours (FR-057): [{weekday, starts_at, ends_at}]
-- with HH:MM local times. A day not in the list is closed. p_staff_member_id
-- null = the salon.
-- ---------------------------------------------------------------------------

create function private.apply_week_hours(p_establishment_id uuid, p_staff_member_id uuid, p_week jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_item jsonb;
  v_ranges jsonb := '[]'::jsonb;
  v_weekday int;
  v_start text;
  v_end text;
begin
  if p_week is null or jsonb_typeof(p_week) <> 'array' then
    raise exception 'invalid_time_range';
  end if;
  for v_item in select e from jsonb_array_elements(p_week) as e loop
    if coalesce(jsonb_typeof(v_item -> 'weekday'), '') <> 'number'
      or (v_item ->> 'weekday')::numeric not in (1, 2, 3, 4, 5, 6, 7) then
      raise exception 'invalid_weekday';
    end if;
    v_weekday := (v_item ->> 'weekday')::int;
    v_start := btrim(v_item ->> 'starts_at');
    v_end := btrim(v_item ->> 'ends_at');
    if coalesce(v_start, '') !~ '^([01]?[0-9]|2[0-3]):[0-5][0-9]$'
      or coalesce(v_end, '') !~ '^(([01]?[0-9]|2[0-3]):[0-5][0-9]|24:00)$'
      or v_end::time <= v_start::time then
      raise exception 'invalid_time_range' using detail = v_weekday::text;
    end if;
    v_ranges := v_ranges || jsonb_build_object('weekday', v_weekday, 'starts_at', v_start, 'ends_at', v_end);
  end loop;

  if exists (
    select 1
    from jsonb_array_elements(v_ranges) with ordinality as a (r, i)
    join jsonb_array_elements(v_ranges) with ordinality as b (r, j) on a.i < b.j
    where (a.r ->> 'weekday') = (b.r ->> 'weekday')
      and (a.r ->> 'starts_at')::time < (b.r ->> 'ends_at')::time
      and (b.r ->> 'starts_at')::time < (a.r ->> 'ends_at')::time
  ) then
    raise exception 'hours_overlap';
  end if;

  if p_staff_member_id is null then
    delete from public.business_hours where establishment_id = p_establishment_id;
    insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
    select p_establishment_id, (r ->> 'weekday')::smallint, (r ->> 'starts_at')::time, (r ->> 'ends_at')::time
    from jsonb_array_elements(v_ranges) as r;
  else
    delete from public.work_schedules where staff_member_id = p_staff_member_id;
    insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
    select p_establishment_id, p_staff_member_id, (r ->> 'weekday')::smallint, (r ->> 'starts_at')::time, (r ->> 'ends_at')::time
    from jsonb_array_elements(v_ranges) as r;
  end if;
exception
  -- Second barrier: never the raw 23P01, which the app reads as a taken slot.
  when exclusion_violation then
    raise exception 'hours_overlap';
end;
$$;

-- Runs the deferred check now, so the error leaves with its code.
create function private.check_schedules_now()
returns void
language plpgsql
set search_path = ''
as $$
begin
  set constraints public.business_hours_cover_work_schedules, public.work_schedules_inside_business_hours immediate;
  set constraints public.business_hours_cover_work_schedules, public.work_schedules_inside_business_hours deferred;
end;
$$;

-- ---------------------------------------------------------------------------
-- Owner functions (contracts/rpc.md, "Horários e ausências")
-- ---------------------------------------------------------------------------

create function public.set_business_hours(p_establishment_id uuid, p_week jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  perform private.apply_week_hours(p_establishment_id, null, p_week);
  perform private.check_schedules_now();
end;
$$;

create function public.set_work_schedule(p_staff_member_id uuid, p_week jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_staff(p_staff_member_id);
begin
  perform private.apply_week_hours(v_staff.establishment_id, v_staff.id, p_week);
  perform private.check_schedules_now();
end;
$$;

create function private.apply_closure(
  p_establishment_id uuid,
  p_starts_on date,
  p_ends_on date,
  p_note text,
  p_import_key text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  if p_starts_on is null or p_ends_on is null or p_ends_on < p_starts_on or p_ends_on - p_starts_on > 365 then
    raise exception 'invalid_closure_range';
  end if;
  insert into public.establishment_closures (establishment_id, starts_on, ends_on, note, import_key)
  values (p_establishment_id, p_starts_on, p_ends_on, private.clean_text(p_note, 120, 'note'), p_import_key)
  returning id into v_id;
  return v_id;
end;
$$;

create function public.add_establishment_closure(
  p_establishment_id uuid,
  p_starts_on date,
  p_ends_on date,
  p_note text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  return private.apply_closure(p_establishment_id, p_starts_on, p_ends_on, p_note);
end;
$$;

create function public.remove_establishment_closure(p_closure_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_establishment uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select c.establishment_id into v_establishment from public.establishment_closures c where c.id = p_closure_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.require_owner(v_establishment);
  update public.establishment_closures set deleted_at = now() where id = p_closure_id and deleted_at is null;
end;
$$;

create function public.set_holiday_opening(p_establishment_id uuid, p_holiday_id uuid, p_opens boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform private.require_owner(p_establishment_id);
  if not exists (select 1 from public.holidays h where h.id = p_holiday_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if coalesce(p_opens, false) then
    insert into public.establishment_holiday_openings (establishment_id, holiday_id)
    values (p_establishment_id, p_holiday_id)
    on conflict do nothing;
  else
    delete from public.establishment_holiday_openings
    where establishment_id = p_establishment_id and holiday_id = p_holiday_id;
  end if;
end;
$$;

-- The record of a time off function: signed in, exists, the owner or the
-- manager of its salon, or the professional herself with login (Q5c); salon
-- not closed.
create function private.acting_time_off_staff(p_staff_member_id uuid)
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
  select * into v_staff from public.staff_members s where s.id = p_staff_member_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not (
    private.has_role(v_staff.establishment_id, '{owner,manager}')
    or v_staff.id in (select private.my_staff_member_ids())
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

-- With p_all_day, the start and the end are read as local days in the time
-- zone of the salon and kept from midnight to midnight (the end is the
-- midnight after the last day). The same id again returns it unchanged.
create function public.create_time_off(
  p_staff_member_id uuid,
  p_kind public.time_off_kind,
  p_starts_at timestamptz,
  p_ends_at timestamptz,
  p_all_day boolean default false,
  p_reason text default null,
  p_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff public.staff_members := private.acting_time_off_staff(p_staff_member_id);
  v_timezone text;
  v_starts timestamptz := p_starts_at;
  v_ends timestamptz := p_ends_at;
  v_id uuid;
begin
  if p_id is not null and exists (
    select 1 from public.staff_time_off t where t.id = p_id and t.staff_member_id = v_staff.id
  ) then
    return p_id;
  end if;
  -- An id taken by a time off of anyone else: refused, never a raw 23505.
  if p_id is not null and exists (select 1 from public.staff_time_off t where t.id = p_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if p_kind is null or v_starts is null or v_ends is null then
    raise exception 'invalid_time_off_range';
  end if;
  if coalesce(p_all_day, false) then
    select e.timezone into v_timezone from public.establishments e where e.id = v_staff.establishment_id;
    v_starts := ((p_starts_at at time zone v_timezone)::date)::timestamp at time zone v_timezone;
    v_ends := ((p_ends_at at time zone v_timezone)::date + 1)::timestamp at time zone v_timezone;
  end if;
  if v_ends <= v_starts or v_ends - v_starts > interval '366 days' then
    raise exception 'invalid_time_off_range';
  end if;
  if exists (
    select 1 from public.staff_time_off t
    where t.staff_member_id = v_staff.id
      and t.deleted_at is null
      and tstzrange(t.starts_at, t.ends_at) && tstzrange(v_starts, v_ends)
  ) then
    raise exception 'time_off_overlaps';
  end if;
  begin
    insert into public.staff_time_off (
      id, establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, reason, created_by
    )
    values (
      coalesce(p_id, gen_random_uuid()), v_staff.establishment_id, v_staff.id, p_kind, v_starts, v_ends,
      coalesce(p_all_day, false), private.clean_text(p_reason, 200, 'reason'), (select auth.uid())
    )
    returning id into v_id;
  exception
    when exclusion_violation then
      raise exception 'time_off_overlaps';
  end;
  return v_id;
end;
$$;

create function public.cancel_time_off(p_time_off_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_staff uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select t.staff_member_id into v_staff from public.staff_time_off t where t.id = p_time_off_id;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  perform private.acting_time_off_staff(v_staff);
  update public.staff_time_off set deleted_at = now() where id = p_time_off_id and deleted_at is null;
end;
$$;

-- Admin: adds or switches off a national holiday.
create function public.admin_save_holiday(p_holiday_date date, p_name text, p_active boolean)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := btrim(p_name);
  v_id uuid;
begin
  perform private.require_platform_admin();
  if p_holiday_date is null or v_name is null or char_length(v_name) not between 2 and 80 then
    raise exception 'invalid_name';
  end if;
  insert into public.holidays (holiday_date, name, active)
  values (p_holiday_date, v_name, coalesce(p_active, true))
  on conflict (holiday_date) do update set name = excluded.name, active = excluded.active
  returning id into v_id;
  return v_id;
end;
$$;

grant execute on function public.set_business_hours(uuid, jsonb) to authenticated;
grant execute on function public.set_work_schedule(uuid, jsonb) to authenticated;
grant execute on function public.add_establishment_closure(uuid, date, date, text) to authenticated;
grant execute on function public.remove_establishment_closure(uuid) to authenticated;
grant execute on function public.set_holiday_opening(uuid, uuid, boolean) to authenticated;
grant execute on function public.create_time_off(uuid, public.time_off_kind, timestamptz, timestamptz, boolean, text, uuid) to authenticated;
grant execute on function public.cancel_time_off(uuid) to authenticated;
grant execute on function public.admin_save_holiday(date, text, boolean) to authenticated;
