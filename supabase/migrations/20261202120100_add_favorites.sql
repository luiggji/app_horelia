-- Spec 007 (favorites and reviews), migration M2: the places an account
-- keeps (data-model.md, "public.favorites"). Data of the account, like the
-- devices of spec 006: no establishment owns the row, no API role reads the
-- table, and only the functions below write it. Taking a place out deletes
-- the row: there is no history to keep of a heart (research R1). The heart
-- of the cards comes from private.place_summary, so the search, the
-- suggestions and the profile of a place all say is_favorite for the
-- signed-in account (false for a guest), and no read of a salon or of the
-- public says who kept a place. US-070; FR-001 to FR-009, FR-040.

-- ---------------------------------------------------------------------------
-- favorites
-- ---------------------------------------------------------------------------

create table public.favorites (
  profile_id uuid not null references public.profiles (id) on delete cascade,
  establishment_id uuid not null references public.establishments (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint favorites_pkey primary key (profile_id, establishment_id)
);

comment on table public.favorites is
  'Places an account keeps (spec 007). Of the account, not of the salon: no API role reads it; '
  'only set_favorite and list_my_favorites touch it, and no read says who kept a place.';

-- The tab Favoritos, the most recent first (FR-004).
create index favorites_profile_created_idx on public.favorites (profile_id, created_at desc);
create index favorites_establishment_idx on public.favorites (establishment_id);

create trigger favorites_set_updated_at
  before update on public.favorites
  for each row execute function private.set_updated_at();

-- RLS on, no policy and no grant to anon or authenticated (FR-040, FR-041).
alter table public.favorites enable row level security;
revoke all on public.favorites from anon, authenticated;

-- ---------------------------------------------------------------------------
-- What counts as a public place for the favorites: approved, listed and with
-- a visible service, as in the search (spec 004, FR-040). A place that stops
-- being public keeps its row; the reads just leave it out until it comes
-- back (FR-006).
-- ---------------------------------------------------------------------------

-- At most 500 places per account (favorites_limit_reached).
create function private.favorites_limit()
returns int
language sql
immutable
set search_path = ''
as $$
  select 500;
$$;

-- ---------------------------------------------------------------------------
-- For the app of the client (authenticated)
-- ---------------------------------------------------------------------------

-- Keeps or takes out a place and answers the final state. A set, not a
-- toggle: the last tap wins even with answers out of order, and a double
-- tap changes nothing (FR-003; research R1). Taking out never refuses a
-- place that went off the air: the client can always take it out.
create function public.set_favorite(p_establishment_id uuid, p_favorite boolean)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_created timestamptz;
begin
  perform private.require_complete_profile(v_uid);
  if p_establishment_id is null or p_favorite is null then
    raise exception 'invalid_request';
  end if;
  -- One change of the favorites of an account at a time: two phones never
  -- go over the limit together.
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('favorites:' || v_uid::text, 0));

  if not p_favorite then
    delete from public.favorites f where f.profile_id = v_uid and f.establishment_id = p_establishment_id;
    return jsonb_build_object('establishment_id', p_establishment_id, 'is_favorite', false, 'favorited_at', null);
  end if;

  select f.created_at into v_created
  from public.favorites f where f.profile_id = v_uid and f.establishment_id = p_establishment_id;
  if v_created is null then
    if not private.establishment_is_listed(p_establishment_id) then
      raise exception 'not_found' using errcode = 'P0002';
    end if;
    if (select count(*) from public.favorites f where f.profile_id = v_uid) >= private.favorites_limit() then
      raise exception 'favorites_limit_reached' using detail = private.favorites_limit()::text;
    end if;
    insert into public.favorites (profile_id, establishment_id)
    values (v_uid, p_establishment_id)
    returning created_at into v_created;
  end if;
  return jsonb_build_object('establishment_id', p_establishment_id, 'is_favorite', true, 'favorited_at', v_created);
end;
$$;

-- The public places the account keeps, the most recent first, each one in
-- the shape of the cards of the search (private.place_summary). The location
-- follows spec 004: rounded, used only for this query, never kept.
create function public.list_my_favorites(
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_limit int default 20,
  p_offset int default 0
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := private.require_signed_in();
  v_known boolean := p_latitude is not null and p_longitude is not null;
  v_ref extensions.geography;
  v_total int;
  v_places jsonb;
begin
  perform private.assert_profile_active(v_uid);
  perform private.check_public_input(null, p_latitude, p_longitude);
  if coalesce(p_limit, 0) not between 1 and 50 or coalesce(p_offset, -1) < 0 then
    raise exception 'invalid_filter';
  end if;
  if v_known then
    v_ref := extensions.st_setsrid(extensions.st_makepoint(
      round(p_longitude::numeric, 3)::double precision, round(p_latitude::numeric, 3)::double precision
    ), 4326)::extensions.geography;
  end if;
  v_ref := coalesce(v_ref, (private.reference_city(null)).center);

  with kept as (
    select f.establishment_id, f.created_at,
      row_number() over (order by f.created_at desc, f.establishment_id) as n
    from public.favorites f
    where f.profile_id = v_uid and private.establishment_is_listed(f.establishment_id)
  )
  select count(*)::int,
    coalesce(jsonb_agg(private.place_summary(k.establishment_id, v_ref, v_known) order by k.n)
      filter (where k.n > p_offset and k.n <= p_offset + p_limit), '[]'::jsonb)
  into v_total, v_places
  from kept k;

  return jsonb_build_object('total', v_total, 'places', v_places);
end;
$$;

-- ---------------------------------------------------------------------------
-- The heart in every card and in the profile of a place. The summary of
-- spec 005 (M13) gains is_favorite for the signed-in account; get_public_place,
-- search_public_places, suggest_public_search and list_my_favorites read it
-- from here, so their shape changes only by this key.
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
      )
    );
$$;

-- ---------------------------------------------------------------------------
-- Grants (contracts/policies.md)
-- ---------------------------------------------------------------------------

revoke execute on function private.favorites_limit() from public, anon, authenticated, service_role;
revoke execute on function private.place_summary(uuid, extensions.geography, boolean, uuid[], bigint, jsonb)
  from public, anon, authenticated, service_role;
revoke execute on function public.set_favorite(uuid, boolean) from public, anon, service_role;
revoke execute on function public.list_my_favorites(double precision, double precision, int, int)
  from public, anon, service_role;

grant execute on function public.set_favorite(uuid, boolean) to authenticated;
grant execute on function public.list_my_favorites(double precision, double precision, int, int) to authenticated;
