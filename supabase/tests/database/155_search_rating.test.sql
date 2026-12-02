-- The rating in the search (spec 007, M5; US-074; FR-027; research R7):
-- "Melhor avaliados" by the rating with the places without one at the end,
-- the minimum rating (a place without a rating never passes; 4.0 exact
-- passes), the rating in the relevance (a place without one in the middle of
-- the scale), a paid plan changes neither the rating nor the order, and a
-- call without the new parameter answers as before.
begin;

select plan(12);

select tests.create_user('dona@busca.test', 'Dona Busca Nota', '15500000-0000-4000-8000-000000000001');
-- Four salons in the same spot (the same distance from the reference), so
-- only the rating tells them apart.
select tests.create_agenda_salon('15500000-0000-4000-8000-000000000001', '155a0000-0000-4000-8000-00000000000a', 'Studio Nota Alta');
select tests.create_agenda_salon('15500000-0000-4000-8000-000000000001', '155a0000-0000-4000-8000-00000000000b', 'Studio Nota Quatro');
select tests.create_agenda_salon('15500000-0000-4000-8000-000000000001', '155a0000-0000-4000-8000-00000000000c', 'Studio Sem Nota');
select tests.create_agenda_salon('15500000-0000-4000-8000-000000000001', '155a0000-0000-4000-8000-00000000000d', 'Studio Nota Baixa');

create temp sequence s155;
-- Reviews of accounts already deleted (no author), as postgres: the rating
-- of each salon from its ratings.
create function tests.reviews155(p_salon uuid, p_ratings int[])
returns void
language plpgsql
as $$
declare
  v_rating int;
begin
  foreach v_rating in array p_ratings loop
    insert into public.reviews (establishment_id, appointment_id, author_profile_id, author_name, rating, service_names, niche_codes)
    values (p_salon, tests.add_appointment(tests.busy_client(), tests.ref(p_salon, 'bianca'),
      now() - make_interval(days => 3, hours => 2 * nextval('s155')::int),
      null, null, 'completed'), null, 'Cliente da Horélia', v_rating, '{"Manicure"}', '{"unhas"}');
  end loop;
end;
$$;
select tests.reviews155('155a0000-0000-4000-8000-00000000000a', array[5, 5, 4]);      -- 4.7
select tests.reviews155('155a0000-0000-4000-8000-00000000000b', array[4, 4, 4, 4]);   -- 4.0
select tests.reviews155('155a0000-0000-4000-8000-00000000000c', array[5, 5]);         -- below 3: no rating
select tests.reviews155('155a0000-0000-4000-8000-00000000000d', array[1, 1, 2]);      -- 1.3

create temp table mine on commit drop as
select array['155a0000-0000-4000-8000-00000000000a', '155a0000-0000-4000-8000-00000000000b',
             '155a0000-0000-4000-8000-00000000000c', '155a0000-0000-4000-8000-00000000000d']::uuid[] as ids;
grant select on mine to anon;
create function tests.order155(p_sort text, p_min numeric default null)
returns text[]
language sql
as $$
  select array_agg(p ->> 'name' order by n)
  from jsonb_array_elements(public.search_public_places(
    p_sort => p_sort, p_place_ids => (select ids from mine), p_min_rating => p_min
  ) -> 'places') with ordinality as x (p, n);
$$;
grant execute on function tests.order155(text, numeric) to anon;

select tests.act_as_anon();
select is(tests.order155('best_rated'), array['Studio Nota Alta', 'Studio Nota Quatro', 'Studio Nota Baixa', 'Studio Sem Nota'],
  '"Melhor avaliados": by the rating, the place without one at the end');
select is(tests.order155('relevance'), array['Studio Nota Alta', 'Studio Nota Quatro', 'Studio Sem Nota', 'Studio Nota Baixa'],
  'the relevance counts the rating, with the place without one in the middle of the scale (as 3 stars)');
select is(tests.order155('best_rated', 4.0), array['Studio Nota Alta', 'Studio Nota Quatro'],
  '"4 ou mais": 4.0 exact passes, a place without a rating does not');
select is(tests.order155('best_rated', 4.5), array['Studio Nota Alta'], '"4,5 ou mais"');
select is((public.search_public_places(p_place_ids => (select ids from mine), p_min_rating => 4.5) ->> 'total')::int, 1,
  'the total counts only the places that pass');
select throws_ok($$ select public.search_public_places(p_min_rating => 6) $$, 'P0001', 'invalid_filter', 'a minimum above 5 is refused');
select throws_ok($$ select public.search_public_places(p_min_rating => 0.5) $$, 'P0001', 'invalid_filter', 'and below 1');

-- Four reviews of 5 more for the place without a rating: the order follows
-- the new average, by the count when two tie.
select tests.act_as_postgres();
select tests.reviews155('155a0000-0000-4000-8000-00000000000c', array[4, 5]);   -- 4.75 → 4.8
select tests.reviews155('155a0000-0000-4000-8000-00000000000b', array[5, 5, 5, 5, 5, 5, 5]);   -- 4.6363 → 4.6
select tests.act_as_anon();
select is(tests.order155('best_rated'), array['Studio Sem Nota', 'Studio Nota Alta', 'Studio Nota Quatro', 'Studio Nota Baixa'],
  'a place that reaches 3 reviews enters the order by its rating');

-- A paid plan weighs nowhere (FR-027).
select tests.act_as_postgres();
select tests.set_plan('155a0000-0000-4000-8000-00000000000d', 'botao');
select tests.set_plan('155a0000-0000-4000-8000-00000000000a', 'jardim');
select tests.act_as_anon();
select is(tests.order155('best_rated'), array['Studio Sem Nota', 'Studio Nota Alta', 'Studio Nota Quatro', 'Studio Nota Baixa'],
  'changing the plan changes nothing in "Melhor avaliados"');
select is(tests.order155('relevance'), array['Studio Sem Nota', 'Studio Nota Alta', 'Studio Nota Quatro', 'Studio Nota Baixa'],
  'nor in the relevance');
select is(
  (select (p ->> 'rating')::numeric from jsonb_array_elements(public.search_public_places(p_place_ids => (select ids from mine)) -> 'places') as p
   where p ->> 'name' = 'Studio Nota Baixa'),
  1.3, 'nor in the rating');

-- The app of today does not send p_min_rating: the same answer.
select is(
  public.search_public_places(p_place_ids => (select ids from mine)),
  public.search_public_places(p_place_ids => (select ids from mine), p_min_rating => null),
  'a call without the new parameter answers the same as with it null'
);

select * from finish();
rollback;
