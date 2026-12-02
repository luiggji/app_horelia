-- Spec 007 (favorites and reviews), migration M5: what anyone reads of the
-- reviews (contracts/rpc-cliente.md, "Avaliações do lugar"), and the real
-- rating in the cards, the profile and the search: "Melhor avaliados" by
-- the rating, the filter of a minimum rating and the rating in the
-- relevance (research R7). The rating of a place shows only from 3 live
-- reviews on (answer 5; FR-026a). Nothing of the author's account leaves a
-- public read (FR-039). US-074; FR-022 to FR-028.

-- ---------------------------------------------------------------------------
-- The public rating, in one place
-- ---------------------------------------------------------------------------

-- {average, count, star_counts, top_highlights} with 3 live reviews or more;
-- below that, null, 0, null and null. top_highlights: the three most marked,
-- ties by the order of the type, only the ones marked at least once.
create function private.public_rating(p_establishment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select case when coalesce(r.live_count, 0) >= 3 then jsonb_build_object(
    'average', r.average,
    'count', r.live_count,
    'star_counts', to_jsonb(r.star_counts),
    'top_highlights', coalesce((
      select jsonb_agg(jsonb_build_object('code', h.code, 'count', h.n) order by h.n desc, h.ord)
      from (
        select x.code, x.n, x.ord
        from (
          select k.code, coalesce((r.highlight_counts ->> k.code)::int, 0) as n, k.ord
          from unnest(enum_range(null::public.review_highlight)::text[]) with ordinality as k (code, ord)
        ) as x
        where x.n >= 1
        order by x.n desc, x.ord
        limit 3
      ) as h
    ), '[]'::jsonb)
  ) else jsonb_build_object('average', null, 'count', 0, 'star_counts', null, 'top_highlights', null) end
  from (select 1) as one
  left join public.establishment_ratings r on r.establishment_id = p_establishment_id;
$$;

-- ---------------------------------------------------------------------------
-- The reviews of a place (CLI-24), for visitors and clients
-- ---------------------------------------------------------------------------

-- Only live reviews of an approved salon; a salon that is not public answers
-- not_found, as an id that does not exist. Pages by the cursor
-- "<published_at in microseconds>.<id>" of the last item, so a review
-- published meanwhile neither repeats nor skips an item (US-074, scenario 4).
create function public.get_public_place_reviews(
  p_establishment_id uuid,
  p_filter text default 'all',
  p_cursor text default null,
  p_limit int default 20
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_establishment public.establishments;
  v_filter text := coalesce(nullif(btrim(p_filter), ''), 'all');
  v_after_at timestamptz;
  v_after_id uuid;
  v_rows public.reviews[];
  v_rating jsonb;
begin
  select * into v_establishment from public.establishments e
  where e.id = p_establishment_id and e.status = 'approved';
  if v_establishment.id is null then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if coalesce(p_limit, 0) not between 1 and 50
    or (v_filter not in ('all', 'photos') and not exists (select 1 from public.niches n where n.code = v_filter))
    or (p_cursor is not null and p_cursor !~ '^[0-9]{1,18}\.[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') then
    raise exception 'invalid_filter';
  end if;
  if p_cursor is not null then
    v_after_at := to_timestamp(split_part(p_cursor, '.', 1)::numeric / 1000000);
    v_after_id := split_part(p_cursor, '.', 2)::uuid;
  end if;

  select array(
    select r from public.reviews r
    where r.establishment_id = v_establishment.id and r.status = 'published'
      and (v_filter = 'all'
        or (v_filter = 'photos' and exists (
          select 1 from public.review_photos p where p.review_id = r.id and p.taken_down_at is null))
        or (v_filter not in ('all', 'photos') and v_filter = any (r.niche_codes)))
      and (v_after_at is null or (r.published_at, r.id) < (v_after_at, v_after_id))
    order by r.published_at desc, r.id desc
    limit p_limit + 1
  ) into v_rows;

  v_rating := private.public_rating(v_establishment.id);
  return jsonb_build_object(
    'summary', v_rating || jsonb_build_object('total_live', (
      select count(*)::int from public.reviews r where r.establishment_id = v_establishment.id and r.status = 'published'
    )),
    'filters', jsonb_build_array(
      jsonb_build_object('code', 'all', 'count', (
        select count(*)::int from public.reviews r where r.establishment_id = v_establishment.id and r.status = 'published'
      )),
      jsonb_build_object('code', 'photos', 'count', (
        select count(*)::int from public.reviews r
        where r.establishment_id = v_establishment.id and r.status = 'published'
          and exists (select 1 from public.review_photos p where p.review_id = r.id and p.taken_down_at is null)
      ))
    ) || coalesce((
      select jsonb_agg(jsonb_build_object('code', x.code, 'name', x.name, 'count', x.n) order by x.position, x.code)
      from (
        select n.code, n.name, n.position, count(*)::int as n
        from public.reviews r
        cross join unnest(r.niche_codes) as c (code)
        join public.niches n on n.code = c.code
        where r.establishment_id = v_establishment.id and r.status = 'published'
        group by n.code, n.name, n.position
      ) as x
    ), '[]'::jsonb),
    'reviews', coalesce((
      select jsonb_agg(private.review_json(v_rows[i], 'public') order by i)
      from generate_subscripts(v_rows, 1) as i
      where i <= p_limit
    ), '[]'::jsonb),
    'next_cursor', case when cardinality(v_rows) > p_limit then
      (floor(extract(epoch from (v_rows[p_limit]).published_at) * 1000000))::bigint::text || '.' || (v_rows[p_limit]).id::text end,
    'accent_color', v_establishment.accent_color,
    'timezone', v_establishment.timezone
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- The cards and the profile: the real rating and how many reviews (the
-- summary of M2 with rating and review_count from public_rating; the
-- profile of a place reads the summary).
-- ---------------------------------------------------------------------------

create or replace function private.place_summary(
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
      'timezone', (select e.timezone from public.establishments e where e.id = p_establishment_id),
      -- Only whether the account calling kept it; never anyone else's.
      'is_favorite', exists (
        select 1 from public.favorites f
        where f.profile_id = (select auth.uid()) and f.establishment_id = p_establishment_id
      ),
      'rating', (private.public_rating(p_establishment_id) -> 'average'),
      'review_count', (private.public_rating(p_establishment_id) -> 'count')
    );
$$;

-- ---------------------------------------------------------------------------
-- The search (research R7): the signature gains p_min_rating (4.0 or 4.5 in
-- the app; a place without a rating never passes), so the inner function of
-- spec 004 and the public one of spec 005 are dropped and created again,
-- with the same logic plus the rating. An app that does not send the new
-- parameter keeps working.
-- ---------------------------------------------------------------------------

drop function public.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
);
drop function private.search_places_without_agenda(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
);

-- The search of spec 004 (FR-040 to FR-046) with the rating: the filter
-- p_min_rating, "Melhor avaliados" by the rating (without one at the end,
-- then more reviews, then nearer) and the rating in the relevance.
create function private.search_places_without_agenda(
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
  p_offset int default 0,
  p_min_rating numeric default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_known boolean := p_latitude is not null and p_longitude is not null;
  v_client extensions.geography;
  v_area extensions.geography;
  v_city public.cities;
  v_ref extensions.geography;
  v_query text;
  v_words text[];
  v_patterns text[];
  v_word_count int := 0;
  v_total int;
  v_places jsonb;
  v_alternatives jsonb := '[]'::jsonb;
begin
  perform private.check_public_input(p_query, p_latitude, p_longitude);
  perform private.check_public_input(null, p_area_latitude, p_area_longitude);
  v_query := private.search_doc(p_query);
  if p_max_distance_km is not null and p_max_distance_km not in (1, 3, 5, 10)
    or p_min_price_cents < 0 or p_max_price_cents < 0
    or p_min_price_cents > p_max_price_cents
    or coalesce(p_when, '') not in ('any', 'today', 'tomorrow')
    or coalesce(p_sort, '') not in ('relevance', 'nearest', 'best_rated', 'lowest_price')
    or coalesce(p_limit, 0) not between 1 and 50
    or coalesce(p_offset, -1) < 0
    or (p_min_rating is not null and p_min_rating not between 1 and 5)
    or (p_area_radius_m is not null and (p_area_radius_m not between 1 and 50000
      or p_area_latitude is null or p_area_longitude is null)) then
    raise exception 'invalid_filter';
  end if;
  if not v_known and (p_sort = 'nearest' or p_max_distance_km is not null) then
    raise exception 'location_required';
  end if;

  if v_known then
    v_client := extensions.st_setsrid(extensions.st_makepoint(
      round(p_longitude::numeric, 3)::double precision, round(p_latitude::numeric, 3)::double precision
    ), 4326)::extensions.geography;
  end if;
  if p_area_radius_m is not null then
    v_area := extensions.st_setsrid(extensions.st_makepoint(p_area_longitude, p_area_latitude), 4326)::extensions.geography;
  end if;
  v_city := private.reference_city(v_client);
  v_ref := coalesce(v_client, v_city.center);

  if v_query is not null then
    if private.is_vetoed_query(p_query) then
      return jsonb_build_object(
        'places', '[]'::jsonb, 'total', 0, 'city', private.city_json(v_city),
        'location_known', v_known, 'alternatives', '[]'::jsonb
      );
    end if;
    select array_agg(w order by n), array_agg(private.swap_pattern(w) order by n) into v_words, v_patterns
    from regexp_split_to_table(v_query, ' ') with ordinality as q (w, n)
    where char_length(w) >= 3 and length(to_tsvector('pg_catalog.portuguese'::regconfig, w)) > 0;
  end if;
  v_word_count := (select count(distinct w)::int from unnest(coalesce(v_words, '{}'::text[])) as w);

  with listed as (
    select e.id, e.name, e.location,
      -- The rating shown to clients: only from 3 live reviews on (answer 5).
      case when r.live_count >= 3 then r.average end as rating,
      case when r.live_count >= 3 then r.live_count else 0 end as review_count
    from public.establishments e
    left join public.establishment_ratings r on r.establishment_id = e.id
    where e.status = 'approved' and e.listed
      and (p_min_rating is null or (r.live_count >= 3 and r.average >= p_min_rating))
      and (p_place_ids is null or e.id = any (p_place_ids))
      and (not coalesce(p_goes_to_client, false) or e.goes_to_client)
      and (not coalesce(p_wheelchair_accessible, false) or 'accessible' = any (e.amenities))
      and (p_max_distance_km is null or extensions.st_dwithin(e.location, v_client, p_max_distance_km * 1000))
      and (v_area is null or extensions.st_dwithin(e.location, v_area, p_area_radius_m))
      and (not coalesce(p_open_now, false) or private.is_open_at(e.id, now()))
  ),
  visible as materialized (
    select vs.establishment_id, vs.service_id, vs.service_type_id, vs.niche_id,
      s.search_name as name_doc,
      s.search_tsv as name_tsv,
      case when s.price_mode = 'on_evaluation' then null else coalesce(s.price_cents, vm.min_price) end as price
    from listed l
    join private.visible_services vs on vs.establishment_id = l.id
    join public.services s on s.id = vs.service_id
    left join (
      select sv.service_id, min(sv.price_cents) as min_price
      from public.service_variants sv
      where sv.deleted_at is null
      group by sv.service_id
    ) vm on vm.service_id = s.id
  ),
  words as (
    select distinct x.w, x.p as swaps from unnest(coalesce(v_words, '{}'::text[]), v_patterns) as x (w, p)
  ),
  -- The folded synonyms once per type, not once per matched service.
  type_docs as materialized (
    select t.id, t.search_text as doc, private.search_doc(t.name) as name_doc,
      array(select private.search_doc(x) from unnest(t.synonyms) as x) as synonym_docs
    from public.service_types t
    where t.id in (select v.service_type_id from visible v)
  ),
  niche_docs as materialized (
    select n.id, private.search_doc(n.name) as doc from public.niches n
  ),
  -- Each query word against each part, once.
  type_hits as materialized (
    select t.id, w.w from type_docs t cross join words w
    where private.word_matches(w.w, t.doc) or t.doc ~ w.swaps
  ),
  niche_hits as materialized (
    select n.id, w.w from niche_docs n cross join words w
    where private.word_matches(w.w, n.doc) or n.doc ~ w.swaps
  ),
  -- The rule of private.word_matches written out, with the stored
  -- dictionary form of the name (search_tsv): a function with its own
  -- search_path is never inlined, and calling it once per visible service
  -- and word cost about a third of the search (T089, re-check).
  name_hits as materialized (
    select v.service_id, w.w
    from visible v cross join words w
    where (' ' || v.name_doc) like ('% ' || w.w || '%')
      or (char_length(w.w) >= 5 and extensions.word_similarity(w.w, v.name_doc) >= 0.5)
      or v.name_tsv @@ to_tsquery('pg_catalog.portuguese'::regconfig, w.w)
      or v.name_doc ~ w.swaps
  ),
  service_hits as (
    select v.service_id, h.w from visible v join type_hits h on h.id = v.service_type_id
    union
    select v.service_id, h.w from visible v join niche_hits h on h.id = v.niche_id
    union
    select h.service_id, h.w from name_hits h
  ),
  matched as materialized (
    select v.*,
      case
        when v_query is null then 1.0
        when t.name_doc = v_query or v_query = any (t.synonym_docs) then 1.0
        else extensions.similarity(v_query, concat_ws(' ', v.name_doc, t.doc, n.doc))::numeric
      end as text_score
    from visible v
    join type_docs t on t.id = v.service_type_id
    join niche_docs n on n.id = v.niche_id
    where v_word_count = 0
      or v.service_id in (
        select h.service_id from service_hits h group by h.service_id having count(*) = v_word_count
      )
  ),
  matched_salons as (
    select m.establishment_id, max(m.text_score) as best from matched m group by m.establishment_id
  ),
  candidates as (
    select l.id, l.name, l.location, l.rating, l.review_count, ms.establishment_id is not null as by_service, ms.best,
      v_word_count > 0 and private.words_match(v_words, v_patterns, private.search_doc(l.name)) as by_name
    from listed l
    join (select distinct v.establishment_id from visible v) vl on vl.establishment_id = l.id
    left join matched_salons ms on ms.establishment_id = l.id
  ),
  found as (
    select c.*
    from candidates c
    where v_word_count = 0 or c.by_service or c.by_name
  ),
  -- The services that count for the price: the ones the text found; with no
  -- text, or a match by name only, every visible one.
  counting as (
    select m.establishment_id, m.service_id, m.price
    from matched m join found f on f.id = m.establishment_id
    where f.by_service and v_query is not null
    union all
    select v.establishment_id, v.service_id, v.price
    from visible v join found f on f.id = v.establishment_id
    where not (f.by_service and v_query is not null)
  ),
  prices as (
    select c.establishment_id,
      array_agg(c.service_id) as counting,
      min(c.price) as min_price,
      bool_or(
        c.price is not null
        and c.price >= coalesce(p_min_price_cents, 0)
        and (p_max_price_cents is null or c.price <= p_max_price_cents)
      ) as in_range
    from counting c
    group by c.establishment_id
  ),
  scored as (
    select f.id, f.name, f.rating, f.review_count, p.counting, p.min_price,
      extensions.st_distance(f.location, v_ref) as meters,
      greatest(
        coalesce(f.best, 0),
        case when f.by_name then
          case when private.search_doc(f.name) = v_query then 1.0
            else extensions.similarity(v_query, private.search_doc(f.name))::numeric end
          else 0 end
      ) as text_score
    from found f
    join prices p on p.establishment_id = f.id
    where (p_min_price_cents is null and p_max_price_cents is null) or p.in_range
  ),
  ordered as (
    select x.*,
      -- Research R7: 0.5 text + 0.3 distance + 0.2 rating, the rating from
      -- 1 to 5 as 0 to 1 and 0.5 (three stars) for a place without one, so a
      -- new salon does not sink. Paid plans weigh nowhere (FR-027).
      0.5 * least(x.text_score, 1.0) + 0.3 * (1.0 / (1.0 + coalesce(x.meters, 0) / 3000.0))
        + 0.2 * coalesce((x.rating - 1) / 4.0, 0.5) as score
    from scored x
  ),
  page_niches as (
    select x.establishment_id,
      jsonb_build_object(
        'codes', jsonb_agg(x.code order by x.salon_position nulls last, x.position),
        'names', jsonb_agg(x.name order by x.salon_position nulls last, x.position)
      ) as niches
    from (
      select distinct v.establishment_id, nc.code, nc.name, nc.position, en.position as salon_position
      from visible v
      join public.niches nc on nc.id = v.niche_id
      left join public.establishment_niches en on en.establishment_id = v.establishment_id and en.niche_id = v.niche_id
    ) x
    group by x.establishment_id
  ),
  numbered as (
    select o.*, row_number() over (
      order by
        case when p_sort = 'relevance' then o.score end desc nulls last,
        case when p_sort = 'lowest_price' then o.min_price end asc nulls last,
        case when p_sort = 'best_rated' then o.rating end desc nulls last,
        case when p_sort = 'best_rated' then o.review_count end desc nulls last,
        o.meters asc nulls last,
        o.name, o.id
    ) as n,
    count(*) over () as total
    from ordered o
  )
  select coalesce(max(o.total), 0)::int,
    coalesce(jsonb_agg(private.place_summary(o.id, v_ref, v_known, o.counting, o.min_price, pn.niches) order by o.n)
      filter (where o.n > p_offset and o.n <= p_offset + p_limit), '[]'::jsonb)
  into v_total, v_places
  from numbered o
  left join page_niches pn on pn.establishment_id = o.id;

  -- No result for a text: up to three service types that do have places
  -- near the reference (CLI-15b).
  if v_total = 0 and v_query is not null then
    select coalesce(jsonb_agg(x.name order by x.similarity desc, x.places desc, x.name), '[]'::jsonb)
    into v_alternatives
    from (
      select t.name, extensions.word_similarity(v_query, t.search_text) as similarity,
        count(distinct e.id) as places
      from private.visible_services vs
      join public.service_types t on t.id = vs.service_type_id
      join public.establishments e on e.id = vs.establishment_id and e.listed
      where t.active and not t.is_other
        and extensions.st_dwithin(e.location, v_ref, 50000)
      group by t.id, t.name, t.search_text
      order by 2 desc, 3 desc, 1
      limit 3
    ) x;
  end if;

  return jsonb_build_object(
    'places', v_places,
    'total', v_total,
    'city', private.city_json(v_city),
    'location_known', v_known,
    'alternatives', v_alternatives
  );
end;
$$;



-- The public search of spec 005 (M13): "Horário hoje" and "Quando: amanhã"
-- before the count and the pages, and now p_min_rating passed along.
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
  p_offset int default 0,
  p_min_rating numeric default null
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
    p_sort, p_area_latitude, p_area_longitude, p_area_radius_m, v_ids, p_limit, p_offset, p_min_rating
  );
end;
$$;


-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.public_rating(uuid) from public, anon, authenticated, service_role;
revoke execute on function private.place_summary(uuid, extensions.geography, boolean, uuid[], bigint, jsonb)
  from public, anon, authenticated, service_role;
revoke execute on function private.search_places_without_agenda(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int, numeric
) from public, anon, authenticated, service_role;
revoke execute on function public.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int, numeric
) from public, service_role;
revoke execute on function public.get_public_place_reviews(uuid, text, text, int) from public, service_role;

grant execute on function public.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int, numeric
) to anon, authenticated;
grant execute on function public.get_public_place_reviews(uuid, text, text, int) to anon, authenticated;
