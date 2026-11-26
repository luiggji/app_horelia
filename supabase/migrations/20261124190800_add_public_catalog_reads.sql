-- Spec 004 (catalog and team), migration C9: the only ways visitors and
-- clients read the catalog (contracts/public-read.md). Eight functions with
-- fixed jsonb keys, the visibility rules in one place, the search in
-- Postgres and the list of spec 001 now requiring a visible service.
-- FR-039 to FR-049, FR-052, FR-053; US-024, US-026, US-027; research R4 to
-- R6. Fields of spec 005 (next_free_slot, free_cancel_hours,
-- late_tolerance_minutes) and of the reviews (rating, review_count) already
-- exist, empty.

-- ---------------------------------------------------------------------------
-- Indexes the search uses (data-model.md, "Índices")
-- ---------------------------------------------------------------------------

-- No trigram index on the name of establishments: the owner edits the row
-- directly, and an index expression runs with the editor's privileges, who
-- cannot execute private.search_fold. With at most 50 salons per city, the
-- name is read sequentially (research R18).
create index establishments_location_gist_idx on public.establishments using gist (location);

-- ---------------------------------------------------------------------------
-- Visibility (data-model.md, "Visibilidade para a cliente"). Internal: no
-- EXECUTE for the API roles; the public reads run as their owner.
-- ---------------------------------------------------------------------------

-- The visible services of every approved salon, as a set (T089): the
-- public reads join it once per query instead of calling a function per
-- row. A plain view in `private` (no grant to any API role), read only by
-- the security definer functions below, which run as its owner.
create view private.visible_services as
select s.id as service_id, s.establishment_id, s.niche_id, s.service_type_id
from public.services s
join public.establishments e on e.id = s.establishment_id
where e.status = 'approved'
  and s.status = 'active'
  and s.deleted_at is null
  and s.taken_down_at is null
  -- Second barrier behind apply_service (security review, finding 6).
  and not s.is_vetoed
  and not exists (
    select 1 from public.service_variants v
    where v.service_id = s.id and v.deleted_at is null and v.is_vetoed
  )
  and not exists (
    select 1 from public.service_addons a
    where a.service_id = s.id and a.deleted_at is null and a.is_vetoed
  )
  and exists (
    select 1 from public.staff_services ss
    join public.staff_members m on m.id = ss.staff_member_id
    where ss.service_id = s.id and m.active
  );

-- The visible professionals: active, doing at least one visible service.
create view private.visible_staff as
select m.id as staff_member_id, m.establishment_id
from public.staff_members m
where m.active
  and exists (
    select 1 from public.staff_services ss
    join private.visible_services v on v.service_id = ss.service_id
    where ss.staff_member_id = m.id
  );

revoke all on private.visible_services, private.visible_staff from public;

-- A service shows when its salon is approved, it is active, not deleted, not
-- taken down, has no vetoed term, and at least one active professional does
-- it (FR-041). Spec 005 calls it.
create function private.visible_service_ids(p_establishment_id uuid)
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select v.service_id from private.visible_services v where v.establishment_id = p_establishment_id;
$$;

-- A professional shows when she is active and does a visible service.
create function private.visible_staff_ids(p_establishment_id uuid)
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select v.staff_member_id from private.visible_staff v where v.establishment_id = p_establishment_id;
$$;

-- What spec 005 can book: the same rule as visible.
create function private.is_bookable_service(p_service_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.services s
    where s.id = p_service_id and s.id in (select vs.service_id from private.visible_services vs where vs.establishment_id = s.establishment_id)
  );
$$;

-- In the lists, the search, the suggestions and the home: approved, listed
-- and with a visible service (FR-040, Q9d).
create function private.establishment_is_listed(p_establishment_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.establishments e
    where e.id = p_establishment_id and e.status = 'approved' and e.listed
      and exists (select 1 from private.visible_services vs where vs.establishment_id = e.id)
  );
$$;

-- The price that counts for a service (Q10b): its price, or the cheapest
-- variant; null on evaluation.
create function private.service_price_from(p_service_id uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select case when s.price_mode = 'on_evaluation' then null else coalesce(
    s.price_cents,
    (select min(v.price_cents) from public.service_variants v where v.service_id = s.id and v.deleted_at is null)
  ) end
  from public.services s
  where s.id = p_service_id;
$$;

-- ---------------------------------------------------------------------------
-- Search text: folded words only (letters and digits), so a word boundary is
-- a space. A query word matches a document by the start of a word, by
-- trigrams (five letters or more, one typo, CHK011) or by the Portuguese
-- dictionary (plural and variations).
-- ---------------------------------------------------------------------------

create function private.word_matches(p_word text, p_doc text)
returns boolean
language sql
immutable
parallel safe
set search_path = ''
as $$
  select coalesce(
    (' ' || p_doc) like ('% ' || p_word || '%')
    or (char_length(p_word) >= 5 and extensions.word_similarity(p_word, p_doc) >= 0.5)
    or to_tsvector('pg_catalog.portuguese'::regconfig, p_doc) @@ to_tsquery('pg_catalog.portuguese'::regconfig, p_word),
    false
  );
$$;

-- Two letters traded with their neighbor in a word of five letters or more
-- (contracts/public-read.md, "um erro"): trigrams miss it (escvoa is about
-- 0.43 from escova), so the search builds, once per query, the variants of
-- each word with one adjacent pair swapped, and a document matches when a
-- variant starts one of its words. Null for a shorter word.
create function private.swap_variants(p_word text)
returns text[]
language sql
immutable
parallel safe
set search_path = ''
as $$
  select coalesce(array_agg(distinct
      substr(p_word, 1, i - 1) || substr(p_word, i + 1, 1) || substr(p_word, i, 1) || substr(p_word, i + 2)), '{}'::text[])
  from generate_series(1, char_length(p_word) - 1) as i
  where char_length(p_word) >= 5
    and substr(p_word, i, 1) ~ '[a-z0-9]' and substr(p_word, i + 1, 1) ~ '[a-z0-9]'
    and substr(p_word, i, 1) <> substr(p_word, i + 1, 1);
$$;

create function private.swap_pattern(p_word text)
returns text
language sql
immutable
parallel safe
set search_path = ''
as $$
  select '(^| )(' || string_agg(v, '|') || ')'
  from unnest(private.swap_variants(p_word)) as v;
$$;

-- Every query word matches the document (p_patterns: the swap pattern of
-- each word, in the same order, built once per query).
create function private.words_match(p_words text[], p_patterns text[], p_doc text)
returns boolean
language sql
immutable
parallel safe
set search_path = ''
as $$
  select coalesce(bool_and(private.word_matches(x.w, p_doc) or coalesce(p_doc ~ x.p, false)), true)
  from unnest(p_words, p_patterns) as x (w, p);
$$;

-- A query that is a vetoed term with two neighbor letters traded (btoox)
-- finds nothing either: the query is read again with each swap variant of
-- each word in its place.
create function private.is_vetoed_query(p_query text)
returns boolean
language sql
immutable
parallel safe
set search_path = ''
as $$
  select private.is_vetoed_text(p_query) or exists (
    select 1
    from regexp_split_to_table(coalesce(private.search_doc(p_query), ''), ' ') with ordinality as q (w, n)
    cross join unnest(private.swap_variants(q.w)) as v (x)
    where private.is_vetoed_text((
      select string_agg(case when r.n = q.n then v.x else r.w end, ' ' order by r.n)
      from regexp_split_to_table(private.search_doc(p_query), ' ') with ordinality as r (w, n)
    ))
  );
$$;

-- What anyone may send to the public reads, checked before any work, so a
-- crafted call cannot burn the database (security review, finding 2): a
-- text of at most 200 characters raw, 100 folded and 8 words; coordinates
-- inside the globe. Anything else is refused with invalid_filter, never
-- truncated (contracts/public-read.md).
create function private.check_public_input(
  p_query text,
  p_latitude double precision,
  p_longitude double precision
)
returns void
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_doc text;
begin
  if char_length(p_query) > 200 then
    raise exception 'invalid_filter' using detail = 'query';
  end if;
  v_doc := private.search_doc(p_query);
  if char_length(v_doc) > 100 or cardinality(string_to_array(v_doc, ' ')) > 8 then
    raise exception 'invalid_filter' using detail = 'query';
  end if;
  if p_latitude not between -90 and 90 or p_longitude not between -180 and 180 then
    raise exception 'invalid_filter' using detail = 'location';
  end if;
end;
$$;

-- ---------------------------------------------------------------------------
-- Shapes that repeat (public-read.md, "Formas que se repetem")
-- ---------------------------------------------------------------------------

create function private.photo_json(p_photo public.catalog_photos)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select case when p_photo.id is null then null else jsonb_build_object(
    'id', p_photo.id,
    'path', p_photo.path,
    'small_path', private.small_path(p_photo.path),
    'description', p_photo.description
  ) end;
$$;

create function private.live_photo(p_establishment_id uuid, p_kind public.photo_kind)
returns public.catalog_photos
language sql
stable
security definer
set search_path = ''
as $$
  select p.* from public.catalog_photos p
  where p.establishment_id = p_establishment_id and p.kind = p_kind
    and p.deleted_at is null and p.taken_down_at is null
  order by p.position, p.created_at
  limit 1;
$$;

-- The summary of a place. p_ref: the client, or the center of the default
-- city; p_known: whether the client's location is known (distance or null).
-- p_counting: the services that count for the price (null = all visible).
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
  select jsonb_build_object(
    'id', e.id,
    'slug', e.slug,
    'name', e.name,
    'kind', e.kind,
    'district', e.district,
    'city', e.city,
    'state', e.state,
    'latitude', case when e.kind = 'home_service' then round(e.latitude::numeric, 2)::double precision else e.latitude end,
    'longitude', case when e.kind = 'home_service' then round(e.longitude::numeric, 2)::double precision else e.longitude end,
    'distance_meters', case when p_known and e.location is not null
      then round(extensions.st_distance(e.location, p_ref))::int end,
    'cover', private.photo_json(private.live_photo(e.id, 'cover')),
    'accent_color', e.accent_color,
    'initials', coalesce(e.initials, private.suggest_initials(e.name)),
    'niche_codes', coalesce(p_niches -> 'codes', n.codes, '[]'::jsonb),
    'niche_names', coalesce(p_niches -> 'names', n.names, '[]'::jsonb),
    -- With p_counting, the search already has the price (p_min_price).
    'min_price_cents', case when p_counting is not null then p_min_price else (
      select min(case when sv.price_mode = 'on_evaluation' then null else coalesce(
        sv.price_cents,
        (select min(x.price_cents) from public.service_variants x where x.service_id = sv.id and x.deleted_at is null)
      ) end)
      from private.visible_services v
      join public.services sv on sv.id = v.service_id
      where v.establishment_id = e.id
    ) end,
    'goes_to_client', e.goes_to_client,
    'rating', null,
    'review_count', 0,
    'next_free_slot', null
  )
  from public.establishments e
  left join lateral (
    select jsonb_agg(x.code order by x.salon_position nulls last, x.position) as codes,
      jsonb_agg(x.name order by x.salon_position nulls last, x.position) as names
    from (
      select distinct nc.code, nc.name, nc.position, en.position as salon_position
      from public.services s
      join public.niches nc on nc.id = s.niche_id
      left join public.establishment_niches en on en.establishment_id = e.id and en.niche_id = nc.id
      where s.id in (select vs.service_id from private.visible_services vs where vs.establishment_id = e.id)
        and p_niches is null
    ) x
  ) n on true
  where e.id = p_establishment_id;
$$;

-- A public service (public-read.md, "list_public_services"). With variants:
-- the cheapest price and the shortest duration, "from" when the prices
-- differ (FR-006). Nothing internal leaves.
create function private.public_service_json(p_service_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'id', s.id,
    'establishment_id', s.establishment_id,
    'niche_code', n.code,
    'niche_name', n.name,
    'niche_image_path', n.image_path,
    'name', s.name,
    'description', s.description,
    'preparation_note', s.preparation_note,
    'price_mode', case
      when v.count = 0 then s.price_mode::text
      when v.min_price = v.max_price then 'fixed'
      else 'from'
    end,
    'price_cents', case when v.count = 0 then s.price_cents else v.min_price end,
    'duration_minutes', case when v.count = 0 then s.duration_minutes else v.min_duration end,
    'options_title', case when v.count = 0 then null else s.options_title end,
    'variants', coalesce(v.items, '[]'::jsonb),
    'addons', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', a.id, 'name', a.name, 'duration_minutes', a.duration_minutes, 'price_cents', a.price_cents
      ) order by a.position)
      from public.service_addons a where a.service_id = s.id and a.deleted_at is null
    ), '[]'::jsonb),
    'photo', (
      select private.photo_json(p) from public.catalog_photos p
      where p.service_id = s.id and p.kind = 'service' and p.deleted_at is null and p.taken_down_at is null
    )
  )
  from public.services s
  join public.niches n on n.id = s.niche_id
  cross join lateral (
    select count(*) as count, min(sv.price_cents) as min_price, max(sv.price_cents) as max_price,
      min(sv.duration_minutes) as min_duration,
      jsonb_agg(jsonb_build_object(
        'id', sv.id, 'name', sv.name, 'duration_minutes', sv.duration_minutes, 'price_cents', sv.price_cents
      ) order by sv.position) as items
    from public.service_variants sv where sv.service_id = s.id and sv.deleted_at is null
  ) v
  where s.id = p_service_id;
$$;

-- A public professional. The linked account never leaves (FR-052); the
-- service of a portfolio photo is empty when it is not visible or she no
-- longer does it (FR-034).
create function private.public_staff_json(p_staff_member_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with vis as materialized (
    select v.service_id from private.visible_services v
    where v.establishment_id = (select x.establishment_id from public.staff_members x where x.id = p_staff_member_id)
  )
  select jsonb_build_object(
    'id', m.id,
    'establishment_id', m.establishment_id,
    'display_name', m.display_name,
    'role_short', m.role_short,
    'role_long', m.role_long,
    'bio', m.bio,
    'photo', (
      select private.photo_json(p) from public.catalog_photos p
      where p.staff_member_id = m.id and p.kind = 'staff' and p.deleted_at is null and p.taken_down_at is null
    ),
    'service_ids', coalesce((
      select jsonb_agg(ss.service_id order by s.niche_id, s.position)
      from public.staff_services ss
      join public.services s on s.id = ss.service_id
      where ss.staff_member_id = m.id and s.id in (select vis.service_id from vis)
    ), '[]'::jsonb),
    'portfolio', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', p.id,
        'path', p.path,
        'small_path', private.small_path(p.path),
        'title', p.title,
        'tag', p.tag,
        'description', p.description,
        'service_id', case
          when p.service_id in (select vis.service_id from vis)
            and private.staff_does_service(m.id, p.service_id) then p.service_id
        end
      ) order by p.position, p.created_at)
      from public.catalog_photos p
      where p.staff_member_id = m.id and p.kind = 'portfolio' and p.deleted_at is null and p.taken_down_at is null
    ), '[]'::jsonb),
    'next_free_slot', null
  )
  from public.staff_members m
  where m.id = p_staff_member_id;
$$;

-- The services of a salon in the order of its niches, then the owner's.
create function private.ordered_visible_services(p_establishment_id uuid)
returns table (service_id uuid, n bigint)
language sql
stable
security definer
set search_path = ''
as $$
  select s.id, row_number() over (order by en.position nulls last, nc.position, s.position, s.id)
  from public.services s
  join public.niches nc on nc.id = s.niche_id
  left join public.establishment_niches en on en.establishment_id = s.establishment_id and en.niche_id = s.niche_id
  where s.id in (select vs.service_id from private.visible_services vs where vs.establishment_id = p_establishment_id);
$$;

-- ---------------------------------------------------------------------------
-- The public reads (contracts/public-read.md)
-- ---------------------------------------------------------------------------

create function public.list_public_taxonomy()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'code', n.code,
    'name', n.name,
    'image_path', n.image_path,
    'listed_place_count', (
      select count(distinct vs.establishment_id)::int
      from private.visible_services vs
      join public.establishments e on e.id = vs.establishment_id and e.listed
      where vs.niche_id = n.id
    ),
    'types', coalesce((
      select jsonb_agg(jsonb_build_object('id', t.id, 'code', t.code, 'name', t.name, 'is_other', t.is_other)
        order by t.position)
      from public.service_types t where t.niche_id = n.id and t.active
    ), '[]'::jsonb)
  ) order by n.position), '[]'::jsonb)
  from public.niches n
  where n.active;
$$;

-- The profile of an approved salon, listed or not (FR-011); null for the
-- others and for one that does not exist, without telling them apart.
create function public.get_public_place(
  p_slug text,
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
  v_establishment public.establishments;
  v_known boolean := p_latitude is not null and p_longitude is not null;
  v_ref extensions.geography;
  v_today date;
begin
  perform private.check_public_input(null, p_latitude, p_longitude);
  select * into v_establishment from public.establishments e
  where e.slug = lower(btrim(p_slug)) and e.status = 'approved';
  if not found then
    return null;
  end if;
  if v_known then
    v_ref := extensions.st_setsrid(extensions.st_makepoint(
      round(p_longitude::numeric, 3)::double precision, round(p_latitude::numeric, 3)::double precision
    ), 4326)::extensions.geography;
  end if;
  v_today := (now() at time zone v_establishment.timezone)::date;

  return private.place_summary(v_establishment.id, v_ref, v_known) || jsonb_build_object(
    'tagline', v_establishment.tagline,
    'description', v_establishment.description,
    'instagram_handle', v_establishment.instagram_handle,
    'whatsapp_e164', v_establishment.whatsapp_e164,
    'amenities', to_jsonb(v_establishment.amenities),
    'payment_methods', to_jsonb(v_establishment.payment_methods),
    'timezone', v_establishment.timezone,
    'postal_code', case when v_establishment.kind = 'home_service' then null else v_establishment.postal_code end,
    'street', case when v_establishment.kind = 'home_service' then null else v_establishment.street end,
    'street_number', case when v_establishment.kind = 'home_service' then null else v_establishment.street_number end,
    'address_complement', case when v_establishment.kind = 'home_service' then null else v_establishment.address_complement end,
    'logo', private.photo_json(private.live_photo(v_establishment.id, 'logo')),
    'photos', coalesce((
      select jsonb_agg(private.photo_json(p) order by case when p.kind = 'cover' then 0 else 1 end, p.position, p.created_at)
      from public.catalog_photos p
      where p.establishment_id = v_establishment.id and p.kind in ('cover', 'gallery')
        and p.deleted_at is null and p.taken_down_at is null
    ), '[]'::jsonb),
    'week_hours', (
      select jsonb_agg(jsonb_build_object(
        'weekday', d,
        'ranges', coalesce((
          select jsonb_agg(jsonb_build_object(
            'start_minute', (extract(epoch from b.starts_at) / 60)::int,
            'end_minute', (extract(epoch from b.ends_at) / 60)::int
          ) order by b.starts_at)
          from public.business_hours b where b.establishment_id = v_establishment.id and b.weekday = d
        ), '[]'::jsonb)
      ) order by d)
      from generate_series(1, 7) as d
    ),
    'closed_days', coalesce((
      select jsonb_agg(to_char(c, 'YYYY-MM-DD') order by c)
      from private.closed_days(v_establishment.id, v_today, v_today + 13) as c
    ), '[]'::jsonb),
    'has_visible_services', exists (select 1 from private.visible_services vs where vs.establishment_id = v_establishment.id),
    'free_cancel_hours', null,
    'late_tolerance_minutes', null
  );
end;
$$;

create function public.list_public_services(p_establishment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(private.public_service_json(o.service_id) order by o.n), '[]'::jsonb)
  from private.ordered_visible_services(p_establishment_id) as o;
$$;

-- Null when it is not visible (paused, deleted, taken down, nobody does it,
-- salon out): the app shows the state with a way to the salon (FR-062).
create function public.get_public_service(p_service_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.public_service_json(s.id) || jsonb_build_object('establishment_slug', e.slug)
  from public.services s
  join public.establishments e on e.id = s.establishment_id
  where s.id = p_service_id and private.is_bookable_service(s.id);
$$;

create function public.list_public_team(p_establishment_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(private.public_staff_json(m.id) order by m.position, m.id), '[]'::jsonb)
  from public.staff_members m
  where m.id in (select vt.staff_member_id from private.visible_staff vt where vt.establishment_id = p_establishment_id);
$$;

create function public.get_public_staff_member(p_staff_member_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select private.public_staff_json(m.id) || jsonb_build_object('establishment_slug', e.slug)
  from public.staff_members m
  join public.establishments e on e.id = m.establishment_id
  where m.id = p_staff_member_id and m.id in (select vt.staff_member_id from private.visible_staff vt where vt.establishment_id = m.establishment_id);
$$;

-- The reference city (FR-045): the active city nearest to the client, or
-- the default one.
create function private.reference_city(p_client extensions.geography)
returns public.cities
language sql
stable
security definer
set search_path = ''
as $$
  select c.* from public.cities c
  where c.active
  order by
    case when p_client is null then null else extensions.st_distance(c.center, p_client) end nulls last,
    c.is_default desc,
    c.name
  limit 1;
$$;

create function private.city_json(p_city public.cities)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select jsonb_build_object(
    'name', p_city.name,
    'state', p_city.state,
    'latitude', extensions.st_y(p_city.center::extensions.geometry),
    'longitude', extensions.st_x(p_city.center::extensions.geometry)
  );
$$;

-- The search of the Descobrir (FR-040 to FR-046; public-read.md). The
-- client's position arrives rounded to three decimals and is rounded again;
-- it is never kept, logged or returned (FR-046). Paid plans never weigh in
-- (architecture, section 10; NEG-12).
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
    select e.id, e.name, e.location
    from public.establishments e
    where e.status = 'approved' and e.listed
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
    select l.id, l.name, l.location, ms.establishment_id is not null as by_service, ms.best,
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
    select f.id, f.name, p.counting, p.min_price,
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
      0.6 * least(x.text_score, 1.0) + 0.4 * (1.0 / (1.0 + coalesce(x.meters, 0) / 3000.0)) as score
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

-- Suggestions while typing (CLI-14), from two letters (FR-043).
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
  v_query text;
  v_known boolean := p_latitude is not null and p_longitude is not null;
  v_client extensions.geography;
  v_ref extensions.geography;
  v_pattern text;
begin
  perform private.check_public_input(p_query, p_latitude, p_longitude);
  v_query := private.search_doc(p_query);
  if v_query is null or char_length(v_query) < 2 or private.is_vetoed_query(p_query) then
    return jsonb_build_object('service_types', '[]'::jsonb, 'places', '[]'::jsonb);
  end if;
  v_pattern := private.swap_pattern(v_query);
  if v_known then
    v_client := extensions.st_setsrid(extensions.st_makepoint(
      round(p_longitude::numeric, 3)::double precision, round(p_latitude::numeric, 3)::double precision
    ), 4326)::extensions.geography;
  end if;
  v_ref := coalesce(v_client, (private.reference_city(null)).center);

  return jsonb_build_object(
    'service_types', coalesce((
      select jsonb_agg(jsonb_build_object(
        'name', x.name, 'niche_code', x.niche_code, 'niche_name', x.niche_name, 'place_count', x.place_count
      ) order by x.place_count desc, x.name)
      from (
        select t.name, n.code as niche_code, n.name as niche_name, count(distinct e.id)::int as place_count
        from public.service_types t
        join public.niches n on n.id = t.niche_id
        join private.visible_services vs on vs.service_type_id = t.id
        join public.establishments e on e.id = vs.establishment_id and e.listed
        where t.active
          and ((' ' || private.search_doc(t.search_text)) like ('% ' || v_query || '%')
            or private.search_doc(t.search_text) ~ v_pattern)
        group by t.id, t.name, n.code, n.name
        order by 4 desc, 1
        limit 6
      ) x
    ), '[]'::jsonb),
    'places', coalesce((
      select jsonb_agg(private.place_summary(x.id, v_ref, v_known) order by x.meters nulls last, x.name)
      from (
        select e.id, e.name, extensions.st_distance(e.location, v_ref) as meters
        from public.establishments e
        where e.status = 'approved' and e.listed
          and ((' ' || private.search_doc(e.name)) like ('% ' || v_query || '%')
            or private.search_doc(e.name) ~ v_pattern)
          and exists (select 1 from private.visible_services vs where vs.establishment_id = e.id)
        order by 3 nulls last, 2
        limit 3
      ) x
    ), '[]'::jsonb)
  );
end;
$$;

-- Spec 001's list keeps its signature and columns, and now requires a
-- visible service (FR-040, Q9d). get_public_establishment does not change.
create or replace function public.list_public_establishments()
returns table (
  id uuid,
  slug text,
  name text,
  kind public.establishment_kind,
  timezone text,
  postal_code text,
  street text,
  street_number text,
  address_complement text,
  district text,
  city text,
  state text,
  latitude double precision,
  longitude double precision,
  whatsapp_e164 text,
  accent_color text,
  tagline text,
  logo_path text,
  cover_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    e.id, e.slug, e.name, e.kind, e.timezone,
    case when e.kind = 'home_service' then null else e.postal_code end,
    case when e.kind = 'home_service' then null else e.street end,
    case when e.kind = 'home_service' then null else e.street_number end,
    case when e.kind = 'home_service' then null else e.address_complement end,
    e.district, e.city, e.state,
    case when e.kind = 'home_service' then round(e.latitude::numeric, 2)::double precision else e.latitude end,
    case when e.kind = 'home_service' then round(e.longitude::numeric, 2)::double precision else e.longitude end,
    e.whatsapp_e164, e.accent_color, e.tagline, e.logo_path, e.cover_path
  from public.establishments e
  where e.status = 'approved' and e.listed
    and exists (select 1 from private.visible_services vs where vs.establishment_id = e.id)
  order by e.name, e.id;
$$;

grant execute on function public.list_public_taxonomy() to anon, authenticated;
grant execute on function public.get_public_place(text, double precision, double precision) to anon, authenticated;
grant execute on function public.list_public_services(uuid) to anon, authenticated;
grant execute on function public.get_public_service(uuid) to anon, authenticated;
grant execute on function public.list_public_team(uuid) to anon, authenticated;
grant execute on function public.get_public_staff_member(uuid) to anon, authenticated;
grant execute on function public.search_public_places(
  text, double precision, double precision, int, bigint, bigint, boolean, boolean, boolean, text, text,
  double precision, double precision, int, uuid[], int, int
) to anon, authenticated;
grant execute on function public.suggest_public_search(text, double precision, double precision) to anon, authenticated;
