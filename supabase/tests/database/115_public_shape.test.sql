-- The shape of every public answer (spec 004, FR-052, SC-002;
-- contracts/public-read.md): the keys of each response equal the lists of
-- the contract. A new key fails here until it is classified there, like the
-- column guard of spec 001. Spec 005 adds its keys here when it recreates
-- the reads.
begin;

select plan(18);

select tests.create_user('ana@a.test', 'Ana Dona', '1f100000-0000-4000-8000-0000000000a1');
select tests.create_establishment('1f100000-0000-4000-8000-0000000000a1', 'Studio Forma', 'studio', '1f100000-0000-4000-8000-0000000000e1');
select tests.complete_establishment('1f100000-0000-4000-8000-0000000000e1');
select tests.complete_catalog('1f100000-0000-4000-8000-0000000000e1');
update public.establishments set slug = 'studio-forma' where id = '1f100000-0000-4000-8000-0000000000e1';
insert into public.services (id, establishment_id, niche_id, service_type_id, name, price_mode, options_title, position)
select '1f100000-0000-4000-8000-0000000005a2', '1f100000-0000-4000-8000-0000000000e1', t.niche_id, t.id, 'Coloração', 'fixed', 'Comprimento', 2
from public.service_types t where t.code = 'cabelo-coloracao';
insert into public.service_variants (establishment_id, service_id, name, duration_minutes, price_cents, position)
values ('1f100000-0000-4000-8000-0000000000e1', '1f100000-0000-4000-8000-0000000005a2', 'Curto', 90, 15000, 1),
       ('1f100000-0000-4000-8000-0000000000e1', '1f100000-0000-4000-8000-0000000005a2', 'Médio', 150, 22000, 2);
insert into public.service_addons (establishment_id, service_id, name, duration_minutes, price_cents, position)
values ('1f100000-0000-4000-8000-0000000000e1', '1f100000-0000-4000-8000-0000000005a2', 'Hidratação', 20, 4000, 1);
select tests.add_staff_service(s.id, '1f100000-0000-4000-8000-0000000005a2')
from public.staff_members s where s.establishment_id = '1f100000-0000-4000-8000-0000000000e1';
insert into public.catalog_photos (establishment_id, kind, service_id, staff_member_id, title, path, width, height, byte_size, created_by)
select '1f100000-0000-4000-8000-0000000000e1', k.kind::public.photo_kind,
  case when k.kind in ('service', 'portfolio') then '1f100000-0000-4000-8000-0000000005a2'::uuid end,
  case when k.kind in ('staff', 'portfolio') then s.id end,
  case when k.kind = 'portfolio' then 'Cor' end,
  '1f100000-0000-4000-8000-0000000000e1/' || case k.kind when 'logo' then 'brand' when 'gallery' then 'gallery'
    when 'service' then 'services' else 'staff/' || s.id end || '/' || gen_random_uuid() || '.jpg',
  800, 800, 1000, '1f100000-0000-4000-8000-0000000000a1'
from (values ('logo'), ('gallery'), ('service'), ('staff'), ('portfolio')) as k (kind),
  public.staff_members s
where s.establishment_id = '1f100000-0000-4000-8000-0000000000e1';
select tests.set_establishment_status('1f100000-0000-4000-8000-0000000000e1', 'approved');

create function tests.keys115(p_value jsonb)
returns text[]
language sql
immutable
as $$
  select array_agg(k order by k) from jsonb_object_keys(p_value) as k;
$$;
create function tests.sorted115(p_keys text[])
returns text[]
language sql
immutable
as $$
  select array_agg(k order by k) from unnest(p_keys) as k;
$$;
grant execute on all functions in schema tests to anon;

select tests.act_as_anon();

select is(
  tests.keys115(public.search_public_places('forma')),
  tests.sorted115(array['places', 'total', 'city', 'location_known', 'alternatives']),
  'search_public_places'
);
select is(
  tests.keys115(public.search_public_places('forma') -> 'city'),
  tests.sorted115(array['name', 'state', 'latitude', 'longitude']),
  'search_public_places: city'
);
select is(
  tests.keys115(public.search_public_places('forma') -> 'places' -> 0),
  tests.sorted115(array[
    'id', 'slug', 'name', 'kind', 'district', 'city', 'state', 'latitude', 'longitude',
    'distance_meters', 'cover', 'accent_color', 'initials', 'niche_codes', 'niche_names',
    'min_price_cents', 'goes_to_client', 'rating', 'review_count', 'next_free_slot',
    -- Spec 005 (M13): the time zone of the salon, beside the next free time.
    'timezone',
    -- Spec 007 (M2): the heart of the account calling.
    'is_favorite'
  ]),
  'place_summary'
);
select is(
  tests.keys115(public.search_public_places('forma') -> 'places' -> 0 -> 'cover'),
  tests.sorted115(array['id', 'path', 'small_path', 'description']),
  'photo'
);
select is(
  tests.keys115(public.suggest_public_search('forma')),
  -- Spec 005 (M13): the suggestions "Com horário hoje por aqui".
  tests.sorted115(array['service_types', 'places', 'places_with_slot_today']),
  'suggest_public_search'
);
select is(
  tests.keys115(public.suggest_public_search('colo') -> 'service_types' -> 0),
  tests.sorted115(array['name', 'niche_code', 'niche_name', 'place_count']),
  'suggest_public_search: service type'
);
select is(
  tests.keys115(public.get_public_place('studio-forma')),
  tests.sorted115(array[
    'id', 'slug', 'name', 'kind', 'district', 'city', 'state', 'latitude', 'longitude',
    'distance_meters', 'cover', 'accent_color', 'initials', 'niche_codes', 'niche_names',
    'min_price_cents', 'goes_to_client', 'rating', 'review_count', 'next_free_slot',
    'tagline', 'description', 'instagram_handle', 'whatsapp_e164', 'amenities', 'payment_methods',
    'timezone', 'postal_code', 'street', 'street_number', 'address_complement', 'logo', 'photos',
    'week_hours', 'closed_days', 'has_visible_services', 'free_cancel_hours', 'late_tolerance_minutes',
    -- Spec 005 (M13).
    'accepts_no_preference',
    -- Spec 007 (M2).
    'is_favorite'
  ]),
  'get_public_place'
);
select is(
  tests.keys115(public.get_public_place('studio-forma') -> 'week_hours' -> 0),
  tests.sorted115(array['weekday', 'ranges']),
  'get_public_place: a day of the week'
);
select is(
  tests.keys115(public.get_public_place('studio-forma') -> 'week_hours' -> 0 -> 'ranges' -> 0),
  tests.sorted115(array['start_minute', 'end_minute']),
  'get_public_place: a range'
);
select is(
  tests.keys115(public.get_public_service('1f100000-0000-4000-8000-0000000005a2')),
  tests.sorted115(array[
    'id', 'establishment_id', 'niche_code', 'niche_name', 'niche_image_path', 'name', 'description',
    'preparation_note', 'price_mode', 'price_cents', 'duration_minutes', 'options_title', 'variants',
    'addons', 'photo', 'establishment_slug'
  ]),
  'get_public_service (list_public_services without establishment_slug)'
);
select is(
  tests.keys115(public.list_public_services('1f100000-0000-4000-8000-0000000000e1') -> 1)
    || array['establishment_slug'],
  tests.keys115(public.get_public_service('1f100000-0000-4000-8000-0000000005a2') - 'establishment_slug')
    || array['establishment_slug'],
  'list_public_services has the same keys'
);
select is(
  tests.keys115(public.get_public_service('1f100000-0000-4000-8000-0000000005a2') -> 'variants' -> 0),
  tests.sorted115(array['id', 'name', 'duration_minutes', 'price_cents']),
  'variant'
);
select is(
  tests.keys115(public.get_public_service('1f100000-0000-4000-8000-0000000005a2') -> 'addons' -> 0),
  tests.sorted115(array['id', 'name', 'duration_minutes', 'price_cents']),
  'add-on'
);
select is(
  tests.keys115(public.list_public_team('1f100000-0000-4000-8000-0000000000e1') -> 0),
  tests.sorted115(array[
    'id', 'establishment_id', 'display_name', 'role_short', 'role_long', 'bio', 'photo',
    'service_ids', 'portfolio', 'next_free_slot', 'timezone'
  ]),
  'list_public_team: professional'
);
select is(
  tests.keys115(public.list_public_team('1f100000-0000-4000-8000-0000000000e1') -> 0 -> 'portfolio' -> 0),
  tests.sorted115(array['id', 'path', 'small_path', 'title', 'tag', 'description', 'service_id']),
  'portfolio item'
);
select is(
  tests.keys115(public.get_public_staff_member((public.list_public_team('1f100000-0000-4000-8000-0000000000e1') -> 0 ->> 'id')::uuid)),
  tests.sorted115(array[
    'id', 'establishment_id', 'display_name', 'role_short', 'role_long', 'bio', 'photo',
    'service_ids', 'portfolio', 'next_free_slot', 'timezone', 'establishment_slug'
  ]),
  'get_public_staff_member'
);
select is(
  array[
    public.search_public_places('forma') -> 'places' -> 0 ->> 'timezone',
    public.list_public_team('1f100000-0000-4000-8000-0000000000e1') -> 0 ->> 'timezone'
  ],
  array[
    public.get_public_place(public.search_public_places('forma') -> 'places' -> 0 ->> 'slug') ->> 'timezone',
    public.get_public_place('studio-forma') ->> 'timezone'
  ],
  'the time zone beside the next free time is the one of the salon (spec 005, FR-066)'
);
select is(
  tests.keys115(public.list_public_taxonomy() -> 0) || tests.keys115(public.list_public_taxonomy() -> 0 -> 'types' -> 0),
  tests.sorted115(array['code', 'name', 'image_path', 'listed_place_count', 'types'])
    || tests.sorted115(array['id', 'code', 'name', 'is_other']),
  'list_public_taxonomy: niche and type'
);

select * from finish();
rollback;
