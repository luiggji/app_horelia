-- Search of the Descobrir (spec 004, US-026, FR-042 to FR-046, SC-007;
-- quickstart.md, section 4): the 30 searches, the vetoed terms, filters,
-- orders, the relevance formula, no location, the alternatives of an empty
-- search and the suggestions.
--
-- Scenario: 21 listed salons in Santo Antônio da Platina, about 1.1 km apart
-- from north to south, each with one visible service of one type. Prices
-- grow with the number of the salon (R$ 101,00, R$ 102,00...); salon 21 has
-- only a service on evaluation.
begin;

select plan(75);

-- Only the salons of this scenario in the search: the ones of seed.sql (if
-- loaded) leave it for this transaction.
update public.establishments set listed = false where listed and id::text not like '1e100000-%';

select tests.create_user('ana@a.test', 'Ana Dona', '1e100000-0000-4000-8000-0000000000a1');

create function tests.place114(p_n int, p_name text, p_type_code text, p_service_name text default null)
returns uuid
language plpgsql
as $$
declare
  v_id uuid := ('1e100000-0000-4000-8000-0000000000' || lpad(p_n::text, 2, '0'))::uuid;
  v_type public.service_types;
  v_staff uuid;
begin
  perform tests.create_establishment('1e100000-0000-4000-8000-0000000000a1', p_name, 'salon', v_id);
  perform tests.complete_establishment(v_id);
  perform tests.set_plan(v_id, 'jardim');
  update public.establishments
  set latitude = -23.2900 - p_n * 0.01, longitude = -50.0700
  where id = v_id;
  select * into v_type from public.service_types t where t.code = p_type_code;
  insert into public.services (id, establishment_id, niche_id, service_type_id, name, price_mode, price_cents, duration_minutes, position)
  values (
    ('1e100000-0000-4000-8000-0000000005' || lpad(p_n::text, 2, '0'))::uuid, v_id, v_type.niche_id, v_type.id,
    coalesce(p_service_name, v_type.name),
    case when p_n = 21 then 'on_evaluation' else 'fixed' end::public.price_mode,
    case when p_n = 21 then null else 10000 + p_n * 100 end, 60, 1
  );
  v_staff := tests.add_staff(v_id, 'Equipe');
  perform tests.add_staff_service(v_staff, ('1e100000-0000-4000-8000-0000000005' || lpad(p_n::text, 2, '0'))::uuid);
  perform tests.set_establishment_status(v_id, 'approved');
  return v_id;
end;
$$;

select tests.place114(1, 'Studio Bela Flor', 'cabelo-progressiva-e-alisamento');
select tests.place114(2, 'Lugar Dois', 'estetica-facial-limpeza-de-pele');
select tests.place114(3, 'Lugar Tres', 'estetica-corporal-drenagem-linfatica');
select tests.place114(4, 'Lugar Quatro', 'unhas-manicure');
select tests.place114(5, 'Lugar Cinco', 'unhas-pedicure');
select tests.place114(6, 'Lugar Seis', 'sobrancelhas-design');
select tests.place114(7, 'Lugar Sete', 'cilios-extensao-fio-a-fio');
select tests.place114(8, 'Lugar Oito', 'depilacao-pernas');
select tests.place114(9, 'Lugar Nove', 'depilacao-laser-laser-axilas');
select tests.place114(10, 'Espaço Dália', 'cabelo-escova');
select tests.place114(11, 'Lugar Onze', 'unhas-esmaltacao-em-gel');
select tests.place114(12, 'Lugar Doze', 'unhas-alongamento');
select tests.place114(13, 'Lugar Treze', 'cabelo-mechas-e-luzes');
select tests.place114(14, 'Lugar Catorze', 'trancas-box-braids');
select tests.place114(15, 'Lugar Quinze', 'micropigmentacao-sobrancelha-fio-a-fio');
select tests.place114(16, 'Lugar Dezesseis', 'bronzeamento-bronze-natural');
select tests.place114(17, 'Lugar Dezessete', 'visagismo-visagismo');
select tests.place114(18, 'Lugar Dezoito', 'podologia-podologia');
select tests.place114(19, 'Ateliê Íris', 'estetica-facial-drenagem-facial');
select tests.place114(20, 'Lugar Vinte', 'massagem-massagem-relaxante');
select tests.place114(21, 'Lugar Vinte e Um', 'maquiagem-maquiagem-de-noiva');
update public.establishments set goes_to_client = true where id = '1e100000-0000-4000-8000-000000000003';
update public.establishments set amenities = '{accessible}' where id = '1e100000-0000-4000-8000-000000000004';
-- Salon 2 is open all day every day, holidays included.
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
select '1e100000-0000-4000-8000-000000000002', d, '00:00', '24:00' from generate_series(1, 7) as d;
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select '1e100000-0000-4000-8000-000000000002', id from public.holidays;

-- Whether every one of the expected salons is on the first page.
create function tests.found114(p_query text, p_expected int[])
returns boolean
language sql
as $$
  select bool_and(exists (
    select 1 from jsonb_array_elements(public.search_public_places(p_query, p_limit => 50) -> 'places') as x
    where x ->> 'id' = '1e100000-0000-4000-8000-0000000000' || lpad(e::text, 2, '0')
  ))
  from unnest(p_expected) as e;
$$;
create function tests.total114(p_query text)
returns int
language sql
as $$
  select (public.search_public_places(p_query) ->> 'total')::int;
$$;
grant execute on all functions in schema tests to anon;

select tests.act_as_anon();

-- The 30 searches of SC-007.
select ok(tests.found114('progressiva', array[1]), '1. progressiva: type');
select ok(tests.found114('PROGRESSIVA', array[1]), '2. PROGRESSIVA: upper case');
select ok(tests.found114('estetica', array[2, 3]), '3. estetica: no accent, niche');
select ok(tests.found114('manicuri', array[4]), '4. manicuri: typo');
select ok(tests.found114('pedicuri', array[5]), '5. pedicuri: typo');
select ok(tests.found114('sobrancelha', array[6]), '6. sobrancelha: niche');
select ok(tests.found114('sombrancelha', array[6]), '7. sombrancelha: extra letter');
select ok(tests.found114('cilios', array[7]), '8. cilios: no accent');
select ok(tests.found114('cilio', array[7]), '9. cilio: singular');
select ok(tests.found114('depilacao', array[8, 9]), '10. depilacao: both niches');
select ok(tests.found114('escovas', array[10]), '11. escovas: plural');
select ok(tests.found114('escova modelada', array[10]), '12. escova modelada: synonym');
select ok(tests.found114('unha em gel', array[11]), '13. unha em gel: several words');
select ok(tests.found114('alongamento de unha', array[12]), '14. alongamento de unha: several words');
select ok(tests.found114('limpesa de pele', array[2]), '15. limpesa de pele: swapped letter');
select ok(tests.found114('luses', array[13]), '16. luses: swapped letter');
select ok(tests.found114('balayage', array[13]), '17. balayage: synonym');
select ok(tests.found114('trança', array[14]), '18. trança: niche');
select ok(tests.found114('tranca', array[14]), '19. tranca: no accent');
select ok(tests.found114('box braids', array[14]), '20. box braids: type');
select ok(tests.found114('micropigmentacao', array[15]), '21. micropigmentacao: no accent');
select ok(tests.found114('microbleding', array[15]), '22. microbleding: synonym with a typo');
select ok(tests.found114('bronze', array[16]), '23. bronze: start of a word');
select ok(tests.found114('visagismo', array[17]), '24. visagismo: type');
select ok(tests.found114('podologa', array[18]), '25. podologa: synonym without accent');
select ok(tests.found114('drenagem', array[3, 19]), '26. drenagem: two types');
select ok(tests.found114('massagem relaxante', array[20]), '27. massagem relaxante: type');
select ok(tests.found114('studio bela flor', array[1]), '28. studio bela flor: name of the salon');
select ok(tests.found114('espaco dalia', array[10]), '29. espaco dalia: name without accent');
select ok(tests.found114('atelie iris', array[19]), '30. atelie iris: name without accent');

-- Harmonization and injectables find nothing (FR-001).
select is(tests.total114('harmonização'), 0, 'harmonização finds nothing');
select is(tests.total114('botox'), 0, 'botox finds nothing');
select is(tests.total114('preenchimento labial'), 0, 'preenchimento labial finds nothing');
select is(tests.total114('toxina'), 0, 'toxina finds nothing');
select is(tests.total114('harmonisacao') + tests.total114('botoks') + tests.total114('prenchimento'), 0,
  'nor do their misspellings (security review, finding 6)');
select is(tests.total114('hamonizacao') + tests.total114('b.o.t.o.x') + tests.total114('preeenchimento'), 0,
  'nor the spellings of the re-check (finding D)');

-- Two neighbor letters traded in a word of five letters or more
-- (contracts/public-read.md, "um erro"), without lowering the trigrams.
select ok(tests.found114('escvoa', array[10]), 'escvoa: two letters traded finds escova');
select ok(tests.found114('unahs', array[4, 5, 11, 12]), 'unahs finds the nail niche');
select ok(tests.found114('manciure', array[4]), 'manciure finds manicure');
select is(tests.total114('unah'), 0, 'a word of four letters with letters traded does not match');
select is(tests.total114('btoox') + tests.total114('toxnia') + tests.total114('hramonizacao'), 0,
  'a vetoed term with letters traded still finds nothing');
select ok(
  public.suggest_public_search('escvoa') -> 'service_types' @> '[{"name": "Escova"}]'::jsonb
    and public.suggest_public_search('btoox') = '{"places": [], "service_types": []}'::jsonb,
  'the suggestions read the traded letters too, and refuse a vetoed term with letters traded'
);

-- The text narrows: a word that matches nothing leaves the salon out.
select ok(not tests.found114('manicure', array[5]), 'manicure does not bring the pedicure salon');
select ok(not tests.found114('alongamento de unha', array[1]), 'nor does hair extension come with nail extension');

-- Relevance (Q10c): 0.6 × text + 0.4 × proximity, no plan in it.
select is(
  public.search_public_places('escova') -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000010',
  'the exact name of a type comes first'
);
select is(
  public.search_public_places(p_latitude => -23.341, p_longitude => -50.070) -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000005',
  'without text, the nearest comes first'
);

-- No location (Q10a).
select results_eq(
  $$ select (x ->> 'location_known')::boolean, x -> 'places' -> 0 ->> 'distance_meters', x -> 'city' ->> 'name'
     from public.search_public_places() as x $$,
  $$ values (false, null::text, 'Santo Antônio da Platina') $$,
  'without location: no distance, the default city'
);
select is(
  public.search_public_places(p_latitude => -23.16, p_longitude => -49.97) -> 'city' ->> 'name',
  'Jacarezinho',
  'the title is the active city nearest to the client'
);
select throws_ok(
  $$ select public.search_public_places(p_sort => 'nearest') $$,
  'P0001', 'location_required', '"nearest" needs the location'
);
select throws_ok(
  $$ select public.search_public_places(p_max_distance_km => 3) $$,
  'P0001', 'location_required', 'a distance needs the location'
);

-- Filters.
select is(
  (public.search_public_places(p_latitude => -23.299, p_longitude => -50.070, p_max_distance_km => 1) ->> 'total')::int,
  1,
  'up to 1 km: one salon'
);
select results_eq(
  $$ select x ->> 'id' from jsonb_array_elements(
       public.search_public_places(p_min_price_cents => 10500, p_max_price_cents => 10700, p_sort => 'lowest_price') -> 'places') as x $$,
  $$ values ('1e100000-0000-4000-8000-000000000005'), ('1e100000-0000-4000-8000-000000000006'), ('1e100000-0000-4000-8000-000000000007') $$,
  'the price range keeps the salons with a service inside it'
);
select is(
  public.search_public_places(p_goes_to_client => true) -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000003',
  '"goes to the client"'
);
select is(
  public.search_public_places(p_wheelchair_accessible => true) -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000004',
  'accessible'
);
select is(
  public.search_public_places(p_open_now => true) -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000002',
  'open now, by the hour of the server in the time zone of the salon'
);
select is(
  (public.search_public_places(p_place_ids => array['1e100000-0000-4000-8000-000000000001', '1e100000-0000-4000-8000-000000000002']::uuid[]) ->> 'total')::int,
  2,
  'only the ids asked for (favorites, P3)'
);
select is(
  (public.search_public_places(p_area_latitude => -23.300, p_area_longitude => -50.070, p_area_radius_m => 1500) ->> 'total')::int,
  2,
  '"search in this area" of the map'
);
select is(
  jsonb_array_length(public.search_public_places(p_limit => 5) -> 'places'),
  5,
  'a page has at most the limit'
);

-- Orders.
select is(
  public.search_public_places(p_sort => 'lowest_price', p_limit => 50) -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000001',
  '"lowest price" first'
);
select is(
  (select x ->> 'id' from jsonb_array_elements(public.search_public_places(p_sort => 'lowest_price', p_limit => 50) -> 'places')
     with ordinality as t (x, n) where x ->> 'id' like '1e100000-%' order by n desc limit 1),
  '1e100000-0000-4000-8000-000000000021',
  'a salon with only services on evaluation goes to the end'
);
select is(
  public.search_public_places(p_latitude => -23.311, p_longitude => -50.070, p_sort => 'nearest') -> 'places' -> 0 ->> 'id',
  '1e100000-0000-4000-8000-000000000002',
  '"nearest"'
);

-- Invalid filters.
select throws_ok($$ select public.search_public_places(p_latitude => -23.3, p_longitude => -50.07, p_max_distance_km => 2) $$,
  'P0001', 'invalid_filter', 'a distance out of the list');
select throws_ok($$ select public.search_public_places(p_min_price_cents => 500, p_max_price_cents => 100) $$,
  'P0001', 'invalid_filter', 'a minimum above the maximum');
select throws_ok($$ select public.search_public_places(p_when => 'later') $$, 'P0001', 'invalid_filter', 'an unknown "when"');
select throws_ok($$ select public.search_public_places(p_limit => 51) $$, 'P0001', 'invalid_filter', 'a page above 50');

-- Crafted input is refused before any work (security review, findings 2
-- and 10): no truncation, invalid_filter.
select throws_ok($$ select public.search_public_places(repeat('cabelos ', 50)) $$,
  'P0001', 'invalid_filter', 'a text over 200 characters');
select throws_ok($$ select public.search_public_places(repeat('a', 200000)) $$,
  'P0001', 'invalid_filter', 'one huge word');
select throws_ok($$ select public.search_public_places('um dois tres quatro cinco seis sete oito nove') $$,
  'P0001', 'invalid_filter', 'more than eight words');
select lives_ok($$ select public.search_public_places('escova progressiva com hidratacao para cabelo cacheado longo') $$,
  'eight words are accepted');
select throws_ok($$ select public.suggest_public_search(repeat('es', 101)) $$,
  'P0001', 'invalid_filter', 'the suggestions have the same cap');
select throws_ok($$ select public.search_public_places(p_latitude => 95, p_longitude => -50) $$,
  'P0001', 'invalid_filter', 'a latitude outside the globe');
select throws_ok($$ select public.search_public_places(p_area_latitude => -23.3, p_area_longitude => 500, p_area_radius_m => 100) $$,
  'P0001', 'invalid_filter', 'an area outside the globe');
select throws_ok($$ select public.get_public_place('studio-bela-flor', -23.3, -190) $$,
  'P0001', 'invalid_filter', 'the profile checks the position too');

-- The empty search and the suggestions.
select results_eq(
  $$ select (x ->> 'total')::int, jsonb_array_length(x -> 'alternatives') between 1 and 3
     from public.search_public_places('xyzwk') as x $$,
  $$ values (0, true) $$,
  'an empty search brings up to three alternatives'
);
select ok(
  public.suggest_public_search('es') -> 'service_types' @> '[{"name": "Escova", "place_count": 1}]'::jsonb
    and public.suggest_public_search('es') -> 'places' @> '[{"name": "Espaço Dália"}]'::jsonb,
  'suggestions from two letters: types with their number of places, and places by name'
);

select * from finish();
rollback;
