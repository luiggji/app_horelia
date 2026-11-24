-- Public reads of the catalog (spec 004, US-024, US-027, FR-039 to FR-041,
-- FR-047, FR-052): what a visitor sees of salons in each situation, and
-- what never leaves.
begin;

select plan(29);

select tests.create_user('ana@a.test', 'Ana Dona', '1d100000-0000-4000-8000-0000000000a1');
select tests.create_user('joana@a.test', 'Joana', '1d100000-0000-4000-8000-0000000000a2');

-- P: approved and listed, with services in each situation.
select tests.create_establishment('1d100000-0000-4000-8000-0000000000a1', 'Studio Publico', 'studio', '1d100000-0000-4000-8000-0000000000e1');
-- H: a home service. O: approved out of the search. E: approved with no
-- visible service. D: a draft.
select tests.create_establishment('1d100000-0000-4000-8000-0000000000a1', 'Casa da Lu', 'home_service', '1d100000-0000-4000-8000-0000000000e2');
select tests.create_establishment('1d100000-0000-4000-8000-0000000000a1', 'Oculto', 'salon', '1d100000-0000-4000-8000-0000000000e3');
select tests.create_establishment('1d100000-0000-4000-8000-0000000000a1', 'Sem Servico', 'salon', '1d100000-0000-4000-8000-0000000000e4');
select tests.create_establishment('1d100000-0000-4000-8000-0000000000a1', 'Rascunho', 'salon', '1d100000-0000-4000-8000-0000000000e5');
select tests.complete_establishment(id) from public.establishments where id::text like '1d100000-%';
select tests.set_plan(id, 'jardim') from public.establishments where id::text like '1d100000-%';
update public.establishments set slug = 'studio-publico', description = 'Cor e cachos.', amenities = '{wifi}'
where id = '1d100000-0000-4000-8000-0000000000e1';
update public.establishments set slug = 'casa-da-lu', address_complement = 'Casa 2' where id = '1d100000-0000-4000-8000-0000000000e2';
update public.establishments set slug = 'oculto', listed = false where id = '1d100000-0000-4000-8000-0000000000e3';
update public.establishments set slug = 'sem-servico' where id = '1d100000-0000-4000-8000-0000000000e4';
update public.establishments set slug = 'rascunho' where id = '1d100000-0000-4000-8000-0000000000e5';
select tests.complete_catalog(id) from public.establishments
where id in ('1d100000-0000-4000-8000-0000000000e2', '1d100000-0000-4000-8000-0000000000e3', '1d100000-0000-4000-8000-0000000000e5');

insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
values ('1d100000-0000-4000-8000-0000000000e1', 1, '09:00', '19:00'),
       ('1d100000-0000-4000-8000-0000000000e1', 3, '09:00', '12:00'),
       ('1d100000-0000-4000-8000-0000000000e1', 3, '13:00', '18:00');
select tests.add_service('1d100000-0000-4000-8000-0000000000e1', 'cabelo-corte', 'Corte', 9000, 60, '1d100000-0000-4000-8000-0000000005a1');
insert into public.services (id, establishment_id, niche_id, service_type_id, name, price_mode, options_title, position, buffer_after_minutes, maintenance_cycle_days, import_key)
select '1d100000-0000-4000-8000-0000000005a2', '1d100000-0000-4000-8000-0000000000e1', t.niche_id, t.id, 'Coloração', 'fixed', 'Comprimento', 2, 15, 30, 'S02'
from public.service_types t where t.code = 'cabelo-coloracao';
insert into public.service_variants (establishment_id, service_id, name, duration_minutes, price_cents, position)
values ('1d100000-0000-4000-8000-0000000000e1', '1d100000-0000-4000-8000-0000000005a2', 'Curto', 90, 15000, 1),
       ('1d100000-0000-4000-8000-0000000000e1', '1d100000-0000-4000-8000-0000000005a2', 'Médio', 150, 22000, 2);
insert into public.service_addons (establishment_id, service_id, name, duration_minutes, price_cents, position)
values ('1d100000-0000-4000-8000-0000000000e1', '1d100000-0000-4000-8000-0000000005a2', 'Hidratação', 20, 4000, 1);
select tests.add_service('1d100000-0000-4000-8000-0000000000e1', 'cabelo-escova', 'Escova sem ninguem', 7000, 45, '1d100000-0000-4000-8000-0000000005a3');
select tests.add_service('1d100000-0000-4000-8000-0000000000e1', 'unhas-manicure', 'Manicure pausada', 4000, 40, '1d100000-0000-4000-8000-0000000005a4', 'paused');
select tests.add_service('1d100000-0000-4000-8000-0000000000e1', 'unhas-pedicure', 'Pedicure fora do ar', 4000, 40, '1d100000-0000-4000-8000-0000000005a5');
-- Written past apply_service, as postgres: the reads hide it (finding 6).
select tests.add_service('1d100000-0000-4000-8000-0000000000e1', 'estetica-facial-outro', 'Harmonisação facial', 40000, 60, '1d100000-0000-4000-8000-0000000005a6');
update public.services set taken_down_at = now(), taken_down_reason = 'Motivo interno da moderação'
where id = '1d100000-0000-4000-8000-0000000005a5';
select tests.add_staff('1d100000-0000-4000-8000-0000000000e1', 'Joana', '1d100000-0000-4000-8000-0000000000a2', true, '1d100000-0000-4000-8000-00000000f001');
select tests.add_staff('1d100000-0000-4000-8000-0000000000e1', 'Lia sem servico', null, true, '1d100000-0000-4000-8000-00000000f002');
select tests.add_staff('1d100000-0000-4000-8000-0000000000e1', 'Bia desativada', null, false, '1d100000-0000-4000-8000-00000000f003');
select tests.add_staff_service('1d100000-0000-4000-8000-00000000f001', id) from public.services
where id in ('1d100000-0000-4000-8000-0000000005a1', '1d100000-0000-4000-8000-0000000005a2',
             '1d100000-0000-4000-8000-0000000005a4', '1d100000-0000-4000-8000-0000000005a5',
             '1d100000-0000-4000-8000-0000000005a6');
select tests.add_staff_service('1d100000-0000-4000-8000-00000000f003', '1d100000-0000-4000-8000-0000000005a3');
insert into public.catalog_photos (id, establishment_id, kind, staff_member_id, service_id, title, path, width, height, byte_size, position, created_by)
values
  ('1d100000-0000-4000-8000-0000000c0001', '1d100000-0000-4000-8000-0000000000e1', 'portfolio', '1d100000-0000-4000-8000-00000000f001',
    '1d100000-0000-4000-8000-0000000005a1', 'Corte bob',
    '1d100000-0000-4000-8000-0000000000e1/staff/1d100000-0000-4000-8000-00000000f001/1d100000-0000-4000-8000-0000000c0001.jpg', 800, 800, 1000, 1,
    '1d100000-0000-4000-8000-0000000000a1'),
  ('1d100000-0000-4000-8000-0000000c0002', '1d100000-0000-4000-8000-0000000000e1', 'portfolio', '1d100000-0000-4000-8000-00000000f001',
    '1d100000-0000-4000-8000-0000000005a4', 'Unhas',
    '1d100000-0000-4000-8000-0000000000e1/staff/1d100000-0000-4000-8000-00000000f001/1d100000-0000-4000-8000-0000000c0002.jpg', 800, 800, 1000, 2,
    '1d100000-0000-4000-8000-0000000000a1'),
  ('1d100000-0000-4000-8000-0000000c0003', '1d100000-0000-4000-8000-0000000000e1', 'gallery', null, null, null,
    '1d100000-0000-4000-8000-0000000000e1/gallery/1d100000-0000-4000-8000-0000000c0003.jpg', 800, 800, 1000, 1,
    '1d100000-0000-4000-8000-0000000000a1'),
  ('1d100000-0000-4000-8000-0000000c0004', '1d100000-0000-4000-8000-0000000000e1', 'cover', null, null, null,
    '1d100000-0000-4000-8000-0000000000e1/brand/1d100000-0000-4000-8000-0000000c0004.jpg', 800, 800, 1000, 0,
    '1d100000-0000-4000-8000-0000000000a1');
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, reason, created_by)
values ('1d100000-0000-4000-8000-0000000000e1', '1d100000-0000-4000-8000-00000000f001', 'day_off',
  now() + interval '1 day', now() + interval '2 days', 'Motivo secreto da folga', '1d100000-0000-4000-8000-0000000000a1');
insert into public.establishment_closures (establishment_id, starts_on, ends_on, note)
values ('1d100000-0000-4000-8000-0000000000e1', current_date + 2, current_date + 3, 'Nota secreta do recesso');
select set_config('tests.cabelo_before', (
  select x ->> 'listed_place_count' from jsonb_array_elements(public.list_public_taxonomy()) as x where x ->> 'code' = 'cabelo'
), true);
select tests.set_establishment_status(id, 'approved') from public.establishments
where id::text like '1d100000-%' and id <> '1d100000-0000-4000-8000-0000000000e5';

select tests.act_as_anon();

-- By address (FR-011, Q9d).
select ok((public.get_public_place('studio-publico') ->> 'has_visible_services')::boolean, 'a visitor opens an approved salon by its address');
select is(public.get_public_place('rascunho'), null, 'a draft does not open');
select is(public.get_public_place('nao-existe'), null, 'nor an address that does not exist, the same null');
select is(public.get_public_place(' Oculto ') ->> 'slug', 'oculto', 'an approved salon out of the search opens by its address');
select is(
  (public.get_public_place('sem-servico') ->> 'has_visible_services')::boolean,
  false,
  'an approved salon with no visible service opens with "no services at the moment"'
);
select is(
  public.get_public_place('studio-publico') -> 'week_hours' -> 2,
  '{"weekday": 3, "ranges": [{"start_minute": 540, "end_minute": 720}, {"start_minute": 780, "end_minute": 1080}]}'::jsonb,
  'the hours of a day come as ranges in minutes since midnight'
);
select is(
  public.get_public_place('studio-publico') -> 'week_hours' -> 6 -> 'ranges',
  '[]'::jsonb,
  'a day with no range is closed'
);
select ok(
  public.get_public_place('studio-publico') -> 'closed_days' ? to_char(current_date + 2, 'YYYY-MM-DD'),
  'the closed days of the next 14 days come with the profile'
);
select results_eq(
  $$ select x ->> 'id' from jsonb_array_elements(public.get_public_place('studio-publico') -> 'photos') as x $$,
  $$ values ('1d100000-0000-4000-8000-0000000c0004'), ('1d100000-0000-4000-8000-0000000c0003') $$,
  'the photos: the cover first, then the gallery'
);
select results_eq(
  $$ select x -> 'niche_codes', (x ->> 'min_price_cents')::bigint, x ->> 'initials'
     from public.get_public_place('studio-publico') as x $$,
  $$ values ('["cabelo"]'::jsonb, 9000::bigint, 'SP') $$,
  'the niches come from the visible services, and the lowest price counts the cheapest variant'
);

-- Services (FR-041).
select results_eq(
  $$ select x ->> 'name' from jsonb_array_elements(public.list_public_services('1d100000-0000-4000-8000-0000000000e1')) as x $$,
  $$ values ('Corte'), ('Coloração') $$,
  'only services that are active, not taken down and done by an active professional'
);
select results_eq(
  $$ select x ->> 'price_mode', (x ->> 'price_cents')::bigint, (x ->> 'duration_minutes')::int,
       jsonb_array_length(x -> 'variants'), jsonb_array_length(x -> 'addons')
     from public.get_public_service('1d100000-0000-4000-8000-0000000005a2') as x $$,
  $$ values ('from', 15000::bigint, 90, 2, 1) $$,
  'with variants of different prices: "from" the cheapest, the shortest duration'
);
select is(public.get_public_service('1d100000-0000-4000-8000-0000000005a3'), null, 'a service nobody active does is not public');
select is(public.get_public_service('1d100000-0000-4000-8000-0000000005a4'), null, 'nor a paused one');
select is(public.get_public_service('1d100000-0000-4000-8000-0000000005a5'), null, 'nor one taken down');
select is(public.get_public_service('1d100000-0000-4000-8000-0000000005a6'), null, 'nor one with a vetoed term, written past the rules');
select is(public.list_public_services('1d100000-0000-4000-8000-0000000000e5'), '[]'::jsonb, 'a draft has no public service');

-- Team (FR-020, FR-034).
select results_eq(
  $$ select x ->> 'display_name', x -> 'service_ids'
     from jsonb_array_elements(public.list_public_team('1d100000-0000-4000-8000-0000000000e1')) as x $$,
  $$ values ('Joana', '["1d100000-0000-4000-8000-0000000005a1", "1d100000-0000-4000-8000-0000000005a2"]'::jsonb) $$,
  'only active professionals with a visible service, with the visible services they do'
);
select results_eq(
  $$ select p ->> 'title', p ->> 'service_id'
     from public.get_public_staff_member('1d100000-0000-4000-8000-00000000f001') as x,
       jsonb_array_elements(x -> 'portfolio') as p $$,
  $$ values ('Corte bob', '1d100000-0000-4000-8000-0000000005a1'), ('Unhas', null) $$,
  'a portfolio photo of a service no longer visible stays, without the service'
);
select is(public.get_public_staff_member('1d100000-0000-4000-8000-00000000f002'), null, 'a professional with no service is not public');
select is(public.get_public_staff_member('1d100000-0000-4000-8000-00000000f003'), null, 'nor a deactivated one');

-- Home service (FR-047): no street, a rounded point, also in the distance.
select results_eq(
  $$ select x ->> 'street', x ->> 'postal_code', x ->> 'address_complement', (x ->> 'latitude')::numeric, (x ->> 'longitude')::numeric
     from public.get_public_place('casa-da-lu') as x $$,
  $$ values (null, null, null, -23.30::numeric, -50.08::numeric) $$,
  'a home service shows no street and a point rounded to about 1 km'
);
select is(
  (public.get_public_place('casa-da-lu', -23.295123, -50.076789) ->> 'distance_meters')::int,
  round(extensions.st_distance(
    extensions.st_setsrid(extensions.st_makepoint(-50.08, -23.30), 4326)::extensions.geography,
    extensions.st_setsrid(extensions.st_makepoint(-50.077, -23.295), 4326)::extensions.geography
  ))::int,
  'the distance is measured to the rounded point, from a client point rounded to three decimals'
);

-- Lists (FR-040): listed and with a visible service.
select results_eq(
  $$ select slug from public.list_public_establishments() where id::text like '1d100000-%' order by slug $$,
  $$ values ('casa-da-lu'), ('studio-publico') $$,
  'the list of spec 001 keeps only listed salons with a visible service'
);
select results_eq(
  $$ select x ->> 'slug' from jsonb_array_elements(public.search_public_places(p_limit => 50) -> 'places') as x
     where x ->> 'id' like '1d100000-%' order by 1 $$,
  $$ values ('casa-da-lu'), ('studio-publico') $$,
  'the search too'
);

-- Nothing of FR-052 in any answer.
select ok(
  (public.get_public_place('studio-publico')::text || public.list_public_team('1d100000-0000-4000-8000-0000000000e1')::text
    || public.list_public_services('1d100000-0000-4000-8000-0000000000e1')::text
    || public.search_public_places()::text || public.suggest_public_search('cor')::text)
  !~ '(1d100000-0000-4000-8000-0000000000a2|Motivo|secret|S02|buffer|maintenance|import_key|profile_id|taken_down|reason)',
  'no linked account, reason, note, import code nor internal field leaves'
);
select is(
  (select (x ->> 'listed_place_count')::int - current_setting('tests.cabelo_before')::int
   from jsonb_array_elements(public.list_public_taxonomy()) as x where x ->> 'code' = 'cabelo'),
  2,
  'the taxonomy counts the listed salons with a visible service of the niche (not the hidden one)'
);
select throws_ok($$ select * from public.services $$, '42501', null, 'visitors still read no table');
select tests.act_as('1d100000-0000-4000-8000-0000000000a2');
select ok(public.get_public_place('studio-publico') is not null, 'a signed-in client reads the same functions');

select * from finish();
rollback;
