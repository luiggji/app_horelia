-- Spec 005 (agenda and booking), migration M9: the waitlist rounds
-- (research R16). Whatever may open time on the agenda puts a message on
-- the pgmq queue agenda_openings; the job of the minute reads it, groups by
-- salon and day, and tells every entry that a new free time serves, all with
-- the same moment, reserving it for nobody: whoever confirms first keeps it
-- (FR-041). FR-041, FR-042, FR-044; SC-007.

-- ---------------------------------------------------------------------------
-- The queue
-- ---------------------------------------------------------------------------

-- {establishment_id, local_date (null = every day of the horizon), reason}.
create function private.enqueue_opening(
  p_establishment_id uuid,
  p_local_date date,
  p_reason text,
  p_delay_seconds int default 0
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_establishment_id is null then
    return;
  end if;
  perform pgmq.send(
    'agenda_openings',
    jsonb_build_object('establishment_id', p_establishment_id, 'local_date', p_local_date, 'reason', p_reason),
    greatest(coalesce(p_delay_seconds, 0), 0)
  );
end;
$$;

-- A block that stops counting (cancelled, no show, rescheduled, a block or a
-- time off released or shortened) opens time on each local day it touched,
-- in every salon where the same professional works (one agenda).
create function private.enqueue_block_opening()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_salon record;
  v_day date;
begin
  if not old.active or (new.active and new.period = old.period) then
    return null;
  end if;
  for v_salon in
    select distinct s.establishment_id, e.timezone
    from public.staff_members s
    join public.establishments e on e.id = s.establishment_id
    where coalesce(s.profile_id, s.id) = old.agenda_owner_id and e.status = 'approved'
  loop
    for v_day in
      select d::date from generate_series(
        private.local_date(lower(old.period), v_salon.timezone),
        private.local_date(upper(old.period) - interval '1 microsecond', v_salon.timezone),
        interval '1 day'
      ) as d
    loop
      perform private.enqueue_opening(v_salon.establishment_id, v_day, 'block_released');
    end loop;
  end loop;
  return null;
end;
$$;

create trigger agenda_blocks_enqueue_opening
  after update of active, period on public.agenda_blocks
  for each row execute function private.enqueue_block_opening();

-- The tables of spec 004 that may open time: the hours and schedules, a
-- closure withdrawn, a holiday the salon now opens on, a professional or a
-- service active again, a service done by one more professional. Every day
-- of the horizon is checked (local_date null).
create function private.enqueue_catalog_opening()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row jsonb := to_jsonb(case when tg_op = 'DELETE' then old else new end);
  v_old jsonb := case when tg_op = 'UPDATE' then to_jsonb(old) end;
  v_day date;
begin
  case tg_table_name
    when 'staff_members' then
      if not (new.active and not old.active) then
        return null;
      end if;
    when 'services' then
      if not (new.status = 'active' and old.status <> 'active') and not (new.taken_down_at is null and old.taken_down_at is not null) then
        return null;
      end if;
    when 'establishment_closures' then
      -- A closure withdrawn or shortened; a new one closes, never opens.
      if tg_op = 'INSERT' or (tg_op = 'UPDATE' and new.deleted_at is null
        and new.starts_on <= old.starts_on and new.ends_on >= old.ends_on and old.deleted_at is null) then
        return null;
      end if;
    when 'establishment_holiday_openings' then
      select h.holiday_date into v_day from public.holidays h where h.id = new.holiday_id;
    else
      null;
  end case;
  perform private.enqueue_opening((v_row ->> 'establishment_id')::uuid, v_day, tg_table_name);
  return null;
end;
$$;

create trigger business_hours_enqueue_opening
  after insert or update or delete on public.business_hours
  for each row execute function private.enqueue_catalog_opening();
create trigger work_schedules_enqueue_opening
  after insert or update or delete on public.work_schedules
  for each row execute function private.enqueue_catalog_opening();
create trigger establishment_closures_enqueue_opening
  after update or delete on public.establishment_closures
  for each row execute function private.enqueue_catalog_opening();
create trigger establishment_holiday_openings_enqueue_opening
  after insert on public.establishment_holiday_openings
  for each row execute function private.enqueue_catalog_opening();
create trigger staff_members_enqueue_opening
  after update of active on public.staff_members
  for each row execute function private.enqueue_catalog_opening();
create trigger services_enqueue_opening
  after update of status, taken_down_at on public.services
  for each row execute function private.enqueue_catalog_opening();
create trigger staff_services_enqueue_opening
  after insert on public.staff_services
  for each row execute function private.enqueue_catalog_opening();

-- ---------------------------------------------------------------------------
-- One entry: does a new free time serve it? (FR-042)
-- ---------------------------------------------------------------------------

create function private.period_label(p_periods public.day_period[])
returns text
language sql
immutable
set search_path = ''
as $$
  select string_agg(case p when 'morning' then 'manhã' when 'afternoon' then 'tarde' else 'noite' end, ' e ' order by p)
  from unnest(p_periods) as p;
$$;

-- The notice goes only with a start that was not in the last notice and 5
-- minutes after it (openings together become one notice, Q8); inside those
-- 5 minutes the salon and day go back to the queue for when they end. A
-- notice about the same local day goes at once, another day at 8h in the
-- quiet hours. An expired entry, a service down or a professional who left
-- never serve.
create function private.offer_waitlist_entry(
  p_entry_id uuid,
  p_now timestamptz,
  p_deliver_at timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_entry public.waitlist_entries;
  v_tz text;
  v_lines private.booking_line[];
  v_slots timestamptz[];
  v_new timestamptz[];
  v_notice uuid;
begin
  select * into v_entry from public.waitlist_entries w where w.id = p_entry_id for update;
  if v_entry.id is null or v_entry.status <> 'active' or private.waitlist_is_expired(v_entry, p_now) then
    return null;
  end if;
  select e.timezone into v_tz from public.establishments e where e.id = v_entry.establishment_id and e.status = 'approved';
  if v_tz is null then
    return null;
  end if;
  begin
    v_lines := array(select l from private.resolve_booking_lines(v_entry.establishment_id, v_entry.lines) as l);
  exception
    when raise_exception then
      return null;
  end;

  select coalesce(array_agg(s.starts_at order by s.starts_at), '{}') into v_slots
  from private.compute_slots(v_entry.establishment_id, v_lines, v_entry.local_date, v_entry.local_date, p_now) as s
  where private.day_period_of(s.starts_at, v_tz) = any (v_entry.periods);

  if cardinality(v_slots) = 0 then
    update public.waitlist_entries set last_offered_slots = '{}' where id = v_entry.id and cardinality(last_offered_slots) > 0;
    return null;
  end if;
  select coalesce(array_agg(x order by x), '{}') into v_new
  from unnest(v_slots) as x where x <> all (v_entry.last_offered_slots);
  if cardinality(v_new) = 0 then
    return null;
  end if;
  if v_entry.last_offered_at is not null and p_now < v_entry.last_offered_at + interval '5 minutes' then
    perform private.enqueue_opening(v_entry.establishment_id, v_entry.local_date, 'waitlist_together',
      ceil(extract(epoch from v_entry.last_offered_at + interval '5 minutes' - p_now))::int);
    return null;
  end if;

  v_notice := private.notify(
    'waitlist_opening', v_entry.establishment_id, v_entry.client_profile_id, null, v_entry.id,
    private.quiet_hours_adjust(v_entry.establishment_id, coalesce(p_deliver_at, p_now), v_entry.local_date, p_now),
    jsonb_build_object(
      'establishment_name', (select e.name from public.establishments e where e.id = v_entry.establishment_id),
      'services', (select jsonb_agg(l.service_name order by l."position") from unnest(v_lines) as l),
      'local_date', v_entry.local_date,
      'period_label', private.period_label(array(
        select distinct private.day_period_of(x, v_tz) from unnest(v_new) as x
      ))
    ),
    'waitlist:' || v_entry.id || ':' || extract(epoch from p_now)::bigint || ':' || md5(v_new::text),
    p_now
  );
  update public.waitlist_entries set last_offered_at = p_now, last_offered_slots = v_slots where id = v_entry.id;
  return v_notice;
end;
$$;

-- An entry that arrives with a free time already open is told at once
-- (FR-044).
create function private.offer_new_waitlist_entry()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'active' and (tg_op = 'INSERT' or new.lines <> old.lines or new.periods <> old.periods) then
    perform private.offer_waitlist_entry(new.id, now());
  end if;
  return null;
end;
$$;

create trigger waitlist_entries_offer_on_entry
  after insert or update of lines, periods on public.waitlist_entries
  for each row execute function private.offer_new_waitlist_entry();

-- ---------------------------------------------------------------------------
-- The round (the job of the minute, M11): up to 100 messages, invisible for
-- 60 s (if the job falls in the middle, they come back), grouped by salon
-- and day; every entry that serves is told with the same moment, and the
-- outside sendings leave in a random order (claim_notification_deliveries).
-- A message of a salon that is not approved is archived with no round.
-- ---------------------------------------------------------------------------

create function private.process_agenda_openings(p_now timestamptz default now())
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_messages jsonb;
  v_ids bigint[];
  v_group record;
  v_entry uuid;
  v_told int := 0;
begin
  select coalesce(jsonb_agg(jsonb_build_object(
      'msg_id', m.msg_id,
      'establishment_id', m.message ->> 'establishment_id',
      'local_date', m.message ->> 'local_date'
    )), '[]'::jsonb),
    coalesce(array_agg(m.msg_id), '{}')
  into v_messages, v_ids
  from pgmq.read('agenda_openings', 60, 100) as m;
  if cardinality(v_ids) = 0 then
    return 0;
  end if;

  for v_group in
    select e.id as establishment_id, bool_or(r ->> 'local_date' is null) as every_day,
      array_agg(distinct (r ->> 'local_date')::date) as days
    from jsonb_array_elements(v_messages) as r
    join public.establishments e on e.id = (r ->> 'establishment_id')::uuid and e.status = 'approved'
    group by e.id
  loop
    for v_entry in
      select w.id from public.waitlist_entries w
      where w.establishment_id = v_group.establishment_id
        and w.status = 'active'
        and (v_group.every_day or w.local_date = any (v_group.days))
        and not private.waitlist_is_expired(w, p_now)
      order by w.local_date, w.created_at
    loop
      if private.offer_waitlist_entry(v_entry, p_now, p_now) is not null then
        v_told := v_told + 1;
      end if;
    end loop;
  end loop;

  -- Deleted, not archived: an opening already told is worth nothing, and
  -- the archive would only grow.
  perform pgmq.delete('agenda_openings', v_ids);
  return v_told;
end;
$$;
