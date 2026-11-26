-- Spec 005 (agenda and booking), migration M13: the public reads of spec
-- 004 with the agenda filled in (research R19): the next free time of each
-- salon and professional, the commitments of the salon (deadline to cancel,
-- tolerance), whether "sem preferência" is offered, the filters "Horário
-- hoje" and "Quando: amanhã" on the results page, and the suggestions "Com
-- horário hoje por aqui". The functions of 004 keep their logic: each one
-- moves aside under a new name, out of the API, and the function of the
-- same name and signature adds the keys of this spec around it. FR-009,
-- FR-010; CLI-12, CLI-13, CLI-15b, CLI-22, CLI-30.

-- ---------------------------------------------------------------------------
-- The summary of a place (cards of the home, the search and the favorites)
-- and the public professional: the next free time (FR-009)
-- ---------------------------------------------------------------------------

alter function private.place_summary(uuid, extensions.geography, boolean, uuid[], bigint, jsonb)
  rename to place_summary_without_agenda;

create function private.place_summary(
  p_establishment_id uuid,
  p_ref extensions.geography,
  p_known boolean,
  p_counting uuid[] default null,
  p_min_price bigint default null,
  p_niches jsonb default null
)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  -- With the time zone of the salon, to read the next free time (FR-066).
  select private.place_summary_without_agenda(p_establishment_id, p_ref, p_known, p_counting, p_min_price, p_niches)
    || jsonb_build_object(
      'next_free_slot', private.next_free_slot_for_establishment(p_establishment_id, now()),
      'timezone', (select e.timezone from public.establishments e where e.id = p_establishment_id)
    );
$$;

alter function private.public_staff_json(uuid) rename to public_staff_json_without_agenda;

create function private.public_staff_json(p_staff_member_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.public_staff_json_without_agenda(p_staff_member_id)
    || jsonb_build_object(
      'next_free_slot', private.next_free_slot_for_staff(p_staff_member_id, now()),
      'timezone', (
        select e.timezone from public.staff_members s
        join public.establishments e on e.id = s.establishment_id
        where s.id = p_staff_member_id
      )
    );
$$;

-- ---------------------------------------------------------------------------
-- The profile of a place: the commitments and "sem preferência" (CLI-22)
-- ---------------------------------------------------------------------------

alter function public.get_public_place(text, double precision, double precision) set schema private;
alter function private.get_public_place(text, double precision, double precision) rename to public_place_without_agenda;
revoke execute on function private.public_place_without_agenda(text, double precision, double precision) from anon, authenticated;

create function public.get_public_place(
  p_slug text,
  p_latitude double precision default null,
  p_longitude double precision default null
)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select x.place || jsonb_build_object(
    'free_cancel_hours', r.free_cancel_hours,
    'late_tolerance_minutes', r.late_tolerance_minutes,
    'accepts_no_preference', r.no_preference_enabled
  )
  from (select private.public_place_without_agenda(p_slug, p_latitude, p_longitude) as place) as x
  join public.establishment_booking_rules r on r.establishment_id = (x.place ->> 'id')::uuid
  where x.place is not null;
$$;

grant execute on function public.get_public_place(text, double precision, double precision) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- The search: "Horário hoje" and "Quando: amanhã" (CLI-13), on the results
-- page only, before the count and the pages (architecture, section 10)
-- ---------------------------------------------------------------------------

alter function public.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
) set schema private;
alter function private.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
) rename to search_places_without_agenda;
revoke execute on function private.search_places_without_agenda(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
) from anon, authenticated;

create function public.search_public_places(
  p_query text default null,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_max_distance_km int default null,
  p_min_price_cents bigint default null,
  p_max_price_cents bigint default null,
  p_goes_to_client boolean default false,
  p_wheelchair_accessible boolean default false,
  p_open_now boolean default false,
  p_when text default 'any',
  p_sort text default 'relevance',
  p_area_latitude double precision default null,
  p_area_longitude double precision default null,
  p_area_radius_m int default null,
  p_place_ids uuid[] default null,
  p_limit int default 20,
  p_offset int default 0
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_ids uuid[] := p_place_ids;
  v_client extensions.geography;
  v_area extensions.geography;
begin
  -- The salons with a free time on the day (in the time zone of each one),
  -- looked for only among the salons the cheap filters of spec 004 keep
  -- (listed, chosen, goes to the client, accessible, distance, area), after
  -- the same checks of the input; the query and the prices stay with 004.
  if p_when in ('today', 'tomorrow') then
    perform private.check_public_input(p_query, p_latitude, p_longitude);
    perform private.check_public_input(null, p_area_latitude, p_area_longitude);
    if coalesce(p_limit, 0) not between 1 and 50 or coalesce(p_offset, -1) < 0
      or (p_max_distance_km is not null and p_max_distance_km not in (1, 3, 5, 10))
      or (p_area_radius_m is not null and (p_area_radius_m not between 1 and 50000
        or p_area_latitude is null or p_area_longitude is null)) then
      raise exception 'invalid_filter';
    end if;
    if p_latitude is not null and p_longitude is not null then
      v_client := extensions.st_setsrid(extensions.st_makepoint(
        round(p_longitude::numeric, 3)::double precision, round(p_latitude::numeric, 3)::double precision
      ), 4326)::extensions.geography;
    end if;
    if p_area_radius_m is not null then
      v_area := extensions.st_setsrid(extensions.st_makepoint(p_area_longitude, p_area_latitude), 4326)::extensions.geography;
    end if;
    select coalesce(array_agg(e.id), '{}') into v_ids
    from public.establishments e
    where e.status = 'approved' and e.listed
      and (p_place_ids is null or e.id = any (p_place_ids))
      and (not coalesce(p_goes_to_client, false) or e.goes_to_client)
      and (not coalesce(p_wheelchair_accessible, false) or 'accessible' = any (e.amenities))
      and (p_max_distance_km is null or v_client is null
        or extensions.st_dwithin(e.location, v_client, p_max_distance_km * 1000))
      and (v_area is null or extensions.st_dwithin(e.location, v_area, p_area_radius_m))
      and private.has_free_slot_on(
        e.id,
        private.local_date(now(), e.timezone) + case when p_when = 'tomorrow' then 1 else 0 end,
        now()
      );
  end if;
  return private.search_places_without_agenda(
    p_query, p_latitude, p_longitude, p_max_distance_km, p_min_price_cents, p_max_price_cents,
    p_goes_to_client, p_wheelchair_accessible, p_open_now,
    case when p_when in ('today', 'tomorrow') then 'any' else p_when end,
    p_sort, p_area_latitude, p_area_longitude, p_area_radius_m, v_ids, p_limit, p_offset
  );
end;
$$;

grant execute on function public.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- The suggestions: "Com horário hoje por aqui" (CLI-15b), the three nearest
-- listed salons with a free time still today
-- ---------------------------------------------------------------------------

alter function public.suggest_public_search(text, double precision, double precision) set schema private;
alter function private.suggest_public_search(text, double precision, double precision) rename to suggest_without_agenda;
revoke execute on function private.suggest_without_agenda(text, double precision, double precision) from anon, authenticated;

create function public.suggest_public_search(
  p_query text,
  p_latitude double precision default null,
  p_longitude double precision default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_known boolean := p_latitude is not null and p_longitude is not null;
  v_ref extensions.geography;
  v_suggestions jsonb := private.suggest_without_agenda(p_query, p_latitude, p_longitude);
  v_vetoed boolean := private.is_vetoed_text(p_query);
  v_check text := 'private.is_vetoed_query';
begin
  -- A refused term answers exactly as spec 004 does. The check of 004 for
  -- traded letters (is_vetoed_query) is used when the base has it.
  if not v_vetoed and to_regprocedure('private.is_vetoed_query(text)') is not null then
    execute 'select ' || v_check || '($1)' into v_vetoed using p_query;
  end if;
  if v_vetoed then
    return v_suggestions;
  end if;
  if v_known then
    v_ref := extensions.st_setsrid(extensions.st_makepoint(
      round(p_longitude::numeric, 3)::double precision, round(p_latitude::numeric, 3)::double precision
    ), 4326)::extensions.geography;
  end if;
  v_ref := coalesce(v_ref, (private.reference_city(null)).center);
  return v_suggestions || jsonb_build_object('places_with_slot_today', coalesce((
    select jsonb_agg(private.place_summary(x.id, v_ref, v_known) order by x.meters nulls last, x.name)
    from (
      select e.id, e.name, extensions.st_distance(e.location, v_ref) as meters
      from public.establishments e
      where private.establishment_is_listed(e.id)
        and private.has_free_slot_on(e.id, private.local_date(now(), e.timezone), now())
      order by 3 nulls last, 2
      limit 3
    ) as x
  ), '[]'::jsonb));
end;
$$;

grant execute on function public.suggest_public_search(text, double precision, double precision) to anon, authenticated;
