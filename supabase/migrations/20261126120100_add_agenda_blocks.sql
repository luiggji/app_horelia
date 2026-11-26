-- Spec 005 (agenda and booking), migration M2: agenda_blocks, everything that
-- takes the agenda of a professional, with the exclusion that makes a double
-- booking impossible by construction (ADR-0006). The time off of spec 004 is
-- mirrored as blocks, the agenda owner follows the linked account, and time
-- off, closures and holidays over an appointment are refused (Q5, P1).
-- FR-022, FR-024, FR-028, FR-058; research R1, R2.

-- ---------------------------------------------------------------------------
-- The agenda owner (research R1): the linked account, so a professional who
-- works in two salons has one agenda; else the record.
-- ---------------------------------------------------------------------------

create function private.agenda_owner_of(p_staff_member_id uuid)
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(s.profile_id, s.id) from public.staff_members s where s.id = p_staff_member_id;
$$;

-- ---------------------------------------------------------------------------
-- agenda_blocks (data-model.md)
-- ---------------------------------------------------------------------------

create table public.agenda_blocks (
  id uuid primary key default gen_random_uuid(),
  establishment_id uuid not null references public.establishments (id),
  staff_member_id uuid not null,
  -- Written only by the triggers below; the API never writes.
  agenda_owner_id uuid not null,
  period tstzrange not null,
  kind public.agenda_block_kind not null,
  active boolean not null default true,
  -- Foreign keys added by M3, where the tables are born.
  appointment_id uuid,
  appointment_item_id uuid,
  time_off_id uuid references public.staff_time_off (id),
  -- Only in `block`: the note of the salon. Never leaves to a client, a
  -- visitor, a log or a notice.
  note text,
  -- No foreign key, like audit_log.actor_id.
  created_by uuid,
  released_at timestamptz,
  released_by uuid,
  -- Time off of the same owner in two salons may cross (the same vacation
  -- entered in both): each one gets its own lane, which never overlaps the
  -- lane of another time off, while every other block takes the whole range
  -- and conflicts with all. Everything else is one rule: one owner, one
  -- active block at a time.
  lane_seq bigint generated always as identity,
  lane int8range generated always as (
    case when kind = 'time_off' then int8range(lane_seq, lane_seq + 1) else int8range(0, null) end
  ) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint agenda_blocks_staff_fkey foreign key (establishment_id, staff_member_id)
    references public.staff_members (establishment_id, id),
  constraint agenda_blocks_period_bounded check (
    not isempty(period) and not lower_inf(period) and not upper_inf(period)
    and lower_inc(period) and not upper_inc(period)
  ),
  constraint agenda_blocks_block_length check (kind <> 'block' or upper(period) - lower(period) <= interval '24 hours'),
  constraint agenda_blocks_note_only_in_block check (note is null or kind = 'block'),
  constraint agenda_blocks_note_length check (char_length(note) <= 300),
  constraint agenda_blocks_appointment_ref check (kind not in ('appointment', 'buffer') or appointment_id is not null),
  constraint agenda_blocks_item_ref check (kind <> 'appointment' or appointment_item_id is not null),
  constraint agenda_blocks_time_off_ref check ((kind = 'time_off') = (time_off_id is not null)),
  constraint agenda_blocks_released_pair check (active or released_at is not null),
  -- FR-022: no two active blocks of one owner at the same time. `[)` lets a
  -- block start exactly when another ends.
  constraint agenda_blocks_no_overlap exclude using gist (
    agenda_owner_id with =,
    period with &&,
    lane with &&
  ) where (active)
);

comment on table public.agenda_blocks is
  'Everything that takes the agenda of a professional (spec 005, ADR-0006). Written only by functions and triggers.';

create index agenda_blocks_establishment_staff_starts_idx
  on public.agenda_blocks (establishment_id, staff_member_id, lower(period));
create index agenda_blocks_appointment_idx on public.agenda_blocks (appointment_id);
create unique index agenda_blocks_time_off_active_key on public.agenda_blocks (time_off_id) where active;

-- ---------------------------------------------------------------------------
-- What stands in the way: the active blocks of an owner that cross a period,
-- as [{starts_at, ends_at, kind}], with no service and no salon (Q5). An
-- appointment of the salon given (p_establishment_id) carries the name of
-- its client as client_name, only for its owner or manager or for the
-- professional of that time; one of another salon never does.
-- ---------------------------------------------------------------------------

create function private.agenda_conflicts(
  p_owner uuid,
  p_period tstzrange,
  p_except uuid default null,
  p_time_off_too boolean default true,
  p_establishment_id uuid default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_names boolean := p_establishment_id is not null and private.has_role(p_establishment_id, '{owner,manager}');
begin
  return coalesce((
    select jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
      'starts_at', lower(b.period), 'ends_at', upper(b.period), 'kind', b.kind,
      'client_name', case
        when b.kind = 'appointment' and b.establishment_id = p_establishment_id
          and (v_names or b.staff_member_id in (select private.my_staff_member_ids()))
        then (select p.full_name from public.appointments a join public.profiles p on p.id = a.client_profile_id
              where a.id = b.appointment_id)
      end
    )) order by lower(b.period))
    from public.agenda_blocks b
    where b.agenda_owner_id = p_owner
      and b.active
      and b.period && p_period
      and b.id is distinct from p_except
      and (p_time_off_too or b.kind <> 'time_off')
  ), '[]'::jsonb);
end;
$$;

-- ---------------------------------------------------------------------------
-- Triggers of agenda_blocks
-- ---------------------------------------------------------------------------

create trigger agenda_blocks_guard_open
  before insert or update on public.agenda_blocks
  for each row execute function private.guard_establishment_open();

create trigger agenda_blocks_set_updated_at
  before update on public.agenda_blocks
  for each row execute function private.set_updated_at();

-- The owner, the rules of a block, and the conflict as agenda_conflict with
-- the list (the exclusion stays the final guarantee for races, 23P01).
create function private.agenda_blocks_prepare()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_conflicts jsonb;
begin
  if tg_op = 'INSERT' or new.staff_member_id is distinct from old.staff_member_id then
    new.agenda_owner_id := private.agenda_owner_of(new.staff_member_id);
    if new.agenda_owner_id is null then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
  end if;

  if isempty(new.period) or lower(new.period) >= upper(new.period) then
    raise exception 'invalid_period';
  end if;

  if new.kind = 'block' then
    if char_length(new.note) > (private.agenda_limits()).note_max_length then
      raise exception 'reason_too_long';
    end if;
    if upper(new.period) - lower(new.period) > interval '24 hours' then
      raise exception 'invalid_period';
    end if;
    if tg_op = 'INSERT' and lower(new.period) < now() - interval '1 minute' then
      raise exception 'block_in_past';
    end if;
  end if;

  if not new.active then
    if tg_op = 'UPDATE' and old.active and new.released_at is null then
      new.released_at := now();
    end if;
    return new;
  end if;

  -- Blocks and time off over something active are refused with the list;
  -- appointments rely on the exclusion, which the booking functions turn
  -- into slot_unavailable.
  if new.kind in ('block', 'time_off')
    and (tg_op = 'INSERT' or new.period <> old.period or not old.active) then
    v_conflicts := private.agenda_conflicts(new.agenda_owner_id, new.period, new.id, new.kind <> 'time_off', new.establishment_id);
    if jsonb_array_length(v_conflicts) > 0 then
      raise exception 'agenda_conflict' using detail = v_conflicts::text;
    end if;
  end if;
  return new;
end;
$$;

create trigger agenda_blocks_prepare
  before insert or update on public.agenda_blocks
  for each row execute function private.agenda_blocks_prepare();

-- History of the blocks of the salon (research R12); time off is logged by
-- spec 004, appointments by their own table.
create function private.audit_agenda_blocks()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.kind <> 'block' then
    return null;
  end if;
  if tg_op = 'INSERT' then
    perform private.write_audit(
      new.establishment_id, 'agenda_block.created', 'agenda_blocks', new.id, null,
      jsonb_build_object(
        'staff_member_id', new.staff_member_id,
        'starts_at', lower(new.period),
        'ends_at', upper(new.period)
      )
    );
  elsif old.active and not new.active then
    perform private.write_audit(
      new.establishment_id, 'agenda_block.released', 'agenda_blocks', new.id,
      jsonb_build_object('active', true),
      jsonb_build_object('active', false, 'released_at', new.released_at)
    );
  end if;
  return null;
end;
$$;

create trigger agenda_blocks_audit
  after insert or update on public.agenda_blocks
  for each row execute function private.audit_agenda_blocks();

-- ---------------------------------------------------------------------------
-- RLS (contracts/policies.md): owner and manager read the salon; the
-- professional reads hers. No policy reads a block of another salon.
-- ---------------------------------------------------------------------------

alter table public.agenda_blocks enable row level security;

create policy agenda_blocks_select_managers on public.agenda_blocks
  for select to authenticated
  using (establishment_id in (select private.establishment_ids_for('{owner,manager}')));

create policy agenda_blocks_select_own_staff on public.agenda_blocks
  for select to authenticated
  using (staff_member_id in (select private.my_staff_member_ids()));

grant select on public.agenda_blocks to authenticated;

-- ---------------------------------------------------------------------------
-- The time off of spec 004 mirrored as `time_off` blocks (the four kinds),
-- refused over an appointment (Q5).
-- ---------------------------------------------------------------------------

create function private.mirror_staff_time_off()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.deleted_at is not null then
    update public.agenda_blocks
    set active = false, released_at = coalesce(new.deleted_at, now()), released_by = (select auth.uid())
    where time_off_id = new.id and active;
    return null;
  end if;

  if tg_op = 'UPDATE' and exists (select 1 from public.agenda_blocks b where b.time_off_id = new.id and b.active) then
    update public.agenda_blocks
    set period = tstzrange(new.starts_at, new.ends_at, '[)'),
      staff_member_id = new.staff_member_id
    where time_off_id = new.id and active
      and (period <> tstzrange(new.starts_at, new.ends_at, '[)') or staff_member_id <> new.staff_member_id);
    return null;
  end if;

  insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, time_off_id, created_by)
  values (
    new.establishment_id, new.staff_member_id, tstzrange(new.starts_at, new.ends_at, '[)'),
    'time_off', new.id, new.created_by
  );
  return null;
end;
$$;

create trigger staff_time_off_mirror_agenda
  after insert or update on public.staff_time_off
  for each row execute function private.mirror_staff_time_off();

-- The live time off that already exists.
insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind, time_off_id, created_by)
select t.establishment_id, t.staff_member_id, tstzrange(t.starts_at, t.ends_at, '[)'), 'time_off', t.id, t.created_by
from public.staff_time_off t
join public.establishments e on e.id = t.establishment_id
where t.deleted_at is null and e.status <> 'closed';

-- ---------------------------------------------------------------------------
-- The agenda follows the linked account (research R1): only the active
-- blocks that have not ended change owner; a conflict with another salon of
-- the same account refuses the link.
-- ---------------------------------------------------------------------------

create function private.rekey_agenda_blocks()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owner uuid := coalesce(new.profile_id, new.id);
  v_conflicts jsonb;
begin
  select coalesce(jsonb_agg(jsonb_build_object(
    'starts_at', lower(o.period), 'ends_at', upper(o.period), 'kind', o.kind
  ) order by lower(o.period)), '[]'::jsonb)
  into v_conflicts
  from public.agenda_blocks o
  where o.agenda_owner_id = v_owner
    and o.active
    and o.staff_member_id <> new.id
    and exists (
      select 1 from public.agenda_blocks b
      where b.staff_member_id = new.id
        and b.active
        and upper(b.period) > now()
        and b.period && o.period
        and not (b.kind = 'time_off' and o.kind = 'time_off')
    );
  if jsonb_array_length(v_conflicts) > 0 then
    raise exception 'agenda_conflict' using detail = v_conflicts::text;
  end if;

  update public.agenda_blocks
  set agenda_owner_id = v_owner
  where staff_member_id = new.id
    and active
    and upper(period) > now()
    and agenda_owner_id <> v_owner;
  return null;
end;
$$;

create trigger staff_members_rekey_agenda
  after update of profile_id on public.staff_members
  for each row
  when (old.profile_id is distinct from new.profile_id)
  execute function private.rekey_agenda_blocks();

-- ---------------------------------------------------------------------------
-- P1: a closure (new or longer) and a holiday the salon stops opening on are
-- refused over an active appointment, with the list. Deferred to the end of
-- the transaction, because the import of spec 004 deletes and writes the
-- closures and openings again in one go; the functions of 004 answer when
-- they commit.
-- ---------------------------------------------------------------------------

create function private.appointments_on_closed_days(p_establishment_id uuid, p_from date, p_to date)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_names boolean := private.has_role(p_establishment_id, '{owner,manager}');
begin
  return coalesce((
    select jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
      'starts_at', lower(b.period), 'ends_at', upper(b.period), 'kind', b.kind,
      'client_name', case when v_names then (
        select p.full_name from public.appointments a join public.profiles p on p.id = a.client_profile_id
        where a.id = b.appointment_id) end
    )) order by lower(b.period))
    from public.agenda_blocks b
    join public.establishments e on e.id = b.establishment_id
    where b.establishment_id = p_establishment_id
      and b.kind = 'appointment'
      and b.active
      and upper(b.period) > now()
      and private.local_date(lower(b.period), e.timezone) between p_from and p_to
      and private.is_closed_day(p_establishment_id, private.local_date(lower(b.period), e.timezone))
  ), '[]'::jsonb);
end;
$$;

create function private.refuse_closure_over_appointments()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_conflicts jsonb;
begin
  if new.deleted_at is not null then
    return null;
  end if;
  v_conflicts := private.appointments_on_closed_days(new.establishment_id, new.starts_on, new.ends_on);
  if jsonb_array_length(v_conflicts) > 0 then
    raise exception 'agenda_conflict' using detail = v_conflicts::text;
  end if;
  return null;
end;
$$;

create constraint trigger establishment_closures_refuse_over_appointments
  after insert or update on public.establishment_closures
  deferrable initially deferred
  for each row execute function private.refuse_closure_over_appointments();

create function private.refuse_holiday_closing_over_appointments()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_day date;
  v_conflicts jsonb;
begin
  select h.holiday_date into v_day from public.holidays h where h.id = old.holiday_id;
  if v_day is null then
    return null;
  end if;
  v_conflicts := private.appointments_on_closed_days(old.establishment_id, v_day, v_day);
  if jsonb_array_length(v_conflicts) > 0 then
    raise exception 'agenda_conflict' using detail = v_conflicts::text;
  end if;
  return null;
end;
$$;

create constraint trigger establishment_holiday_openings_refuse_over_appointments
  after delete on public.establishment_holiday_openings
  deferrable initially deferred
  for each row execute function private.refuse_holiday_closing_over_appointments();
