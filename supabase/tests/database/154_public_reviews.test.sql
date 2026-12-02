-- What anyone reads of the reviews (spec 007, M5; US-074; FR-022 to FR-028,
-- FR-026a, FR-039; SC-006): only live reviews of public salons, never the
-- account of the author in any public answer, the rule of 3 reviews, the
-- bars, the average and the highlights, the filters, pages that neither
-- repeat nor skip, photos taken down left out, and a review that leaves the
-- air leaves the list and the rating in the same transaction.
begin;

select plan(34);

select tests.create_user('dona@publico.test', 'Dona Publico', '15400000-0000-4000-8000-000000000001');
select tests.create_client('ana@publico.test', 'Ana Paula Rocha', '+5543990000191', '15400000-0000-4000-8000-000000000002');
select tests.create_client('bia@publico.test', 'Bia Prado', '+5543990000192', '15400000-0000-4000-8000-000000000003');
select tests.create_client('carla@publico.test', 'Carla Nunes', '+5543990000193', '15400000-0000-4000-8000-000000000004');
select tests.create_client('dani@publico.test', 'Dani Alves', '+5543990000194', '15400000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('15400000-0000-4000-8000-000000000001', '154a0000-0000-4000-8000-00000000000a', 'Studio Publico');
select tests.create_agenda_salon('15400000-0000-4000-8000-000000000001', '154a0000-0000-4000-8000-00000000000b', 'Ateliê Suspenso');
select tests.create_agenda_salon('15400000-0000-4000-8000-000000000001', '154a0000-0000-4000-8000-00000000000c', 'Espaço Fechado');
select tests.create_establishment('15400000-0000-4000-8000-000000000001', 'Salão Rascunho', 'salon', '154a0000-0000-4000-8000-00000000000d');

-- A review written as postgres: a completed visit of the author, the
-- review published at p_at, with its highlights, niches and photos.
create function tests.review154(
  p_salon uuid, p_author uuid, p_rating int, p_highlights text[], p_at timestamptz,
  p_niches text[] default '{"unhas"}', p_photos int default 0
)
returns uuid
language plpgsql
as $$
declare
  v_appointment uuid := tests.add_appointment(p_author, tests.ref(p_salon, 'bianca'),
    p_at - interval '3 hours', null, null, 'completed');
  v_id uuid := gen_random_uuid();
begin
  -- An older live review of the same author in the salon is replaced.
  update public.reviews set status = 'replaced', replaced_by_review_id = v_id
  where establishment_id = p_salon and author_profile_id = p_author and status = 'published';
  insert into public.reviews (id, establishment_id, appointment_id, author_profile_id, author_name, rating, highlights,
    service_names, niche_codes, published_at)
  values (v_id, p_salon, v_appointment, p_author, private.review_author_name(p_author), p_rating,
    p_highlights::public.review_highlight[], '{"Manicure"}', p_niches, p_at);
  insert into public.review_photos (establishment_id, review_id, position, path, width, height, byte_size)
  select p_salon, v_id, n, gen_random_uuid()::text || '.jpg', 1536, 2048, 800000 from generate_series(1, p_photos) as n;
  return v_id;
end;
$$;

create temp table rv (label text primary key, id uuid);
insert into rv values
  ('a1', tests.review154('154a0000-0000-4000-8000-00000000000a', '15400000-0000-4000-8000-000000000002', 5,
    array['punctuality', 'result'], now() - interval '5 days', '{"unhas"}', 2)),
  ('b1', tests.review154('154a0000-0000-4000-8000-00000000000a', '15400000-0000-4000-8000-000000000003', 4,
    array['punctuality'], now() - interval '4 days', '{"cabelo"}'));
grant select on rv to anon, authenticated;
create temp table slugs on commit drop as select id, slug from public.establishments where id::text like '154a0000%';
grant select on slugs to anon, authenticated;

-- ---------------------------------------------------------------------------
-- The rule of 3 reviews (answer 5)
-- ---------------------------------------------------------------------------
select tests.act_as_anon();
select is(
  public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'summary',
  '{"average": null, "count": 0, "star_counts": null, "top_highlights": null, "total_live": 2}'::jsonb,
  'with 2 live reviews: no average, no bars, no highlights, and the real number in total_live'
);
select is(jsonb_array_length(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews'), 2,
  'but the list has both');
select is(
  (select p ->> 'rating' from jsonb_array_elements(public.search_public_places(p_limit => 50) -> 'places') as p
   where p ->> 'id' = '154a0000-0000-4000-8000-00000000000a'),
  null, 'the card has no rating yet');
select is(
  (select (p ->> 'review_count')::int from jsonb_array_elements(public.search_public_places(p_limit => 50) -> 'places') as p
   where p ->> 'id' = '154a0000-0000-4000-8000-00000000000a'),
  0, 'and no count');
select tests.act_as_postgres();
insert into rv values ('c1', tests.review154('154a0000-0000-4000-8000-00000000000a', '15400000-0000-4000-8000-000000000004', 4,
  array['result', 'service'], now() - interval '3 days', '{"unhas"}', 1));
select tests.act_as_anon();
select is(
  public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'summary',
  '{"average": 4.3, "count": 3, "star_counts": [1, 2, 0, 0, 0], "total_live": 3,
    "top_highlights": [{"code": "punctuality", "count": 2}, {"code": "result", "count": 2}, {"code": "service", "count": 1}]}'::jsonb,
  'with 3: the average with one decimal, the bars of 5 to 1 and the three highlights, ties by the order of the type'
);
select is(
  (select (p ->> 'rating')::numeric from jsonb_array_elements(public.search_public_places(p_limit => 50) -> 'places') as p
   where p ->> 'id' = '154a0000-0000-4000-8000-00000000000a'),
  4.3, 'the card has the rating');
select is((public.get_public_place((select slug from slugs where id = '154a0000-0000-4000-8000-00000000000a')) ->> 'review_count')::int, 3,
  'and the profile the count');

-- ---------------------------------------------------------------------------
-- The shape and nothing of the author's account (FR-023, FR-039)
-- ---------------------------------------------------------------------------
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a')) as k),
  array['accent_color', 'filters', 'next_cursor', 'reviews', 'summary', 'timezone'],
  'the answer has the keys of the contract'
);
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0) as k),
  array['author_name', 'body', 'highlights', 'id', 'initials', 'photos', 'published_at', 'rating', 'reply', 'service_names'],
  'each review: the name, the initials, the date, the services, the rating, the highlights, the text, the photos and the reply'
);
select is(
  (select array_agg(r ->> 'author_name' order by n) from jsonb_array_elements(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews') with ordinality as x (r, n)),
  array['Carla N.', 'Bia P.', 'Ana R.'],
  'the newest first, each author as "Ana R."'
);
select is(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 ->> 'initials', 'CN', 'with the initials');
select tests.act_as('15400000-0000-4000-8000-000000000005');
select public.set_favorite('154a0000-0000-4000-8000-00000000000a', true);
select tests.act_as_postgres();
create temp table answers on commit drop as
select 'reviews' as what, public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') as j
union all select 'reviews photos', public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'photos')
union all select 'place', public.get_public_place((select slug from slugs where id = '154a0000-0000-4000-8000-00000000000a'))
union all select 'search', public.search_public_places(p_limit => 50)
union all select 'search best rated', public.search_public_places(p_sort => 'best_rated', p_limit => 50);
grant insert on answers to authenticated;
select tests.act_as('15400000-0000-4000-8000-000000000005');
insert into answers select 'favorites', public.list_my_favorites();
insert into answers select 'reviews signed in', public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a');
select tests.act_as_postgres();
-- Every key and every value, at any depth.
create function tests.leaves154(p_value jsonb)
returns setof text
language sql
immutable
as $$
  with recursive walk (v) as (
    select p_value
    union all
    select x.v from walk w, lateral (
      select e.value as v from jsonb_each(case when jsonb_typeof(w.v) = 'object' then w.v else '{}'::jsonb end) as e
      union all
      select to_jsonb(e.key) from jsonb_each(case when jsonb_typeof(w.v) = 'object' then w.v else '{}'::jsonb end) as e
      union all
      select a.value from jsonb_array_elements(case when jsonb_typeof(w.v) = 'array' then w.v else '[]'::jsonb end) as a
    ) as x
  )
  select v #>> '{}' from walk where jsonb_typeof(v) not in ('object', 'array');
$$;
select is(
  (select count(*)::int from answers a, tests.leaves154(a.j) as leaf
   where leaf in ('15400000-0000-4000-8000-000000000002', '15400000-0000-4000-8000-000000000003',
                  '15400000-0000-4000-8000-000000000004', '15400000-0000-4000-8000-000000000005', 'author_profile_id')
      or leaf like '%@publico.test' or leaf like '+55439900001%'),
  0,
  'no key nor value of any public answer (reviews, place, search, favorites) carries an author account, an e-mail or a phone (FR-039)'
);
select ok((select count(*) from answers a, tests.leaves154(a.j)) > 100, 'and the walk did read the answers');

-- ---------------------------------------------------------------------------
-- Filters, photos and pages
-- ---------------------------------------------------------------------------
select tests.act_as_anon();
select is(
  public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'filters',
  '[{"code": "all", "count": 3}, {"code": "photos", "count": 2}, {"code": "cabelo", "name": "Cabelo", "count": 1}, {"code": "unhas", "name": "Unhas", "count": 2}]'::jsonb,
  'the filters: all, with photos and only the niches that have reviews'
);
select is(
  (select array_agg(r ->> 'author_name' order by n) from jsonb_array_elements(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'photos') -> 'reviews') with ordinality as x (r, n)),
  array['Carla N.', 'Ana R.'], 'the filter with photos');
select is(
  (select array_agg(r ->> 'author_name') from jsonb_array_elements(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'cabelo') -> 'reviews') as r),
  array['Bia P.'], 'the filter by niche');
select is(jsonb_array_length(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'sobrancelhas') -> 'reviews'), 0,
  'a niche without reviews answers an empty list');
select throws_ok($$ select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'nao-existe') $$, 'P0001', 'invalid_filter',
  'an unknown filter is refused');
select throws_ok($$ select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'all', null, 51) $$, 'P0001', 'invalid_filter',
  'a limit above 50 is refused');
select throws_ok($$ select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'all', 'abc') $$, 'P0001', 'invalid_filter',
  'a cursor out of shape is refused');
select is(jsonb_array_length(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 -> 'photos'), 1,
  'a review with its live photos');
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 -> 'photos' -> 0) as k),
  array['height', 'path', 'small_path', 'width'], 'each photo with its two addresses and size, no id');
select tests.act_as_postgres();
update public.review_photos set taken_down_at = now(), taken_down_reason = 'Foto inadequada para o público'
where review_id = (select id from rv where label = 'c1');
select tests.act_as_anon();
select is(jsonb_array_length(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 -> 'photos'), 0,
  'a photo taken down leaves the public read');

-- Pages of 2, with a review published between the two calls.
create temp table page1 on commit drop as select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'all', null, 2) as j;
grant select on page1 to anon;
select tests.act_as_postgres();
insert into rv values ('d1', tests.review154('154a0000-0000-4000-8000-00000000000a', '15400000-0000-4000-8000-000000000005', 3,
  '{}', now(), '{"unhas"}'));
select tests.act_as_anon();
select is(
  (select array_agg(r ->> 'author_name' order by n) from page1, jsonb_array_elements(j -> 'reviews') with ordinality as x (r, n)),
  array['Carla N.', 'Bia P.'], 'the first page');
select is(
  (select array_agg(r ->> 'author_name' order by n)
   from jsonb_array_elements(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'all', (select j ->> 'next_cursor' from page1), 2) -> 'reviews')
     with ordinality as x (r, n)),
  array['Ana R.'], 'the second page goes on from the cursor, with no repeat and no skip, even with a new review on top');
select is(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a', 'all', (select j ->> 'next_cursor' from page1), 2) -> 'next_cursor',
  'null'::jsonb, 'and has no next page');

-- ---------------------------------------------------------------------------
-- Leaving the air leaves the list and the rating, in the same transaction
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
update public.reviews set status = 'taken_down', taken_down_reason = 'Texto ofensivo contra a equipe'
where id = (select id from rv where label = 'd1');
select tests.act_as_anon();
select is((public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'summary' ->> 'total_live')::int, 3,
  'a review taken down leaves the list (FR-028, SC-006)');
select is((public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'summary' ->> 'average')::numeric, 4.3,
  'and the rating at once');
select tests.act_as_postgres();
update public.appointments set status = 'no_show'
where id = (select appointment_id from public.reviews where id = (select id from rv where label = 'b1'));
select tests.act_as_anon();
select is(public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000a') -> 'summary',
  '{"average": null, "count": 0, "star_counts": null, "top_highlights": null, "total_live": 2}'::jsonb,
  'a review cancelled by the no show leaves too, and below 3 the rating hides again');

-- ---------------------------------------------------------------------------
-- Only public salons (FR-014, FR-022)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.review154('154a0000-0000-4000-8000-00000000000b', '15400000-0000-4000-8000-000000000002', 5, '{}', now() - interval '1 day');
select tests.review154('154a0000-0000-4000-8000-00000000000c', '15400000-0000-4000-8000-000000000002', 5, '{}', now() - interval '1 day');
select tests.set_establishment_status('154a0000-0000-4000-8000-00000000000b', 'suspended');
select tests.set_establishment_status('154a0000-0000-4000-8000-00000000000c', 'closed');
select tests.act_as_anon();
select throws_ok($$ select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000b') $$, 'P0002', 'not_found',
  'a suspended salon answers not_found');
select throws_ok($$ select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000c') $$, 'P0002', 'not_found',
  'a closed one too');
select throws_ok($$ select public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000d') $$, 'P0002', 'not_found',
  'one not approved too');
select throws_ok($$ select public.get_public_place_reviews(gen_random_uuid()) $$, 'P0002', 'not_found', 'as one that does not exist');
select tests.act_as_postgres();
update public.establishments set status = 'approved' where id = '154a0000-0000-4000-8000-00000000000b';
select tests.act_as_anon();
select is((public.get_public_place_reviews('154a0000-0000-4000-8000-00000000000b') -> 'summary' ->> 'total_live')::int, 1,
  'the review of a suspended salon comes back with it');

select * from finish();
rollback;
