-- Favorites of an account (spec 007, M2; US-070; FR-001 to FR-009, FR-040;
-- contracts/rpc-cliente.md, "Favoritos"): keep, take out, the last tap
-- wins, the limit of 500, a place off the air leaves the list and comes
-- back, and the isolation between accounts: no account and no salon reads
-- who kept a place.
begin;

select plan(44);

select tests.create_user('dona@favoritos.test', 'Dona Favoritos', '15000000-0000-4000-8000-000000000001');
select tests.create_client('maria@favoritos.test', 'Maria Favoritos', '+5543990000151', '15000000-0000-4000-8000-000000000002');
select tests.create_client('joana@favoritos.test', 'Joana Favoritos', '+5543990000152', '15000000-0000-4000-8000-000000000003');
select tests.create_user('sem.celular@favoritos.test', 'Sem Celular', '15000000-0000-4000-8000-000000000004');
select tests.create_client('apagada@favoritos.test', 'Conta Apagada', '+5543990000154', '15000000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('15000000-0000-4000-8000-000000000001', '150a0000-0000-4000-8000-00000000000a', 'Studio Favorito Um');
select tests.create_agenda_salon('15000000-0000-4000-8000-000000000001', '150a0000-0000-4000-8000-00000000000b', 'Ateliê Favorito Dois');
select tests.create_agenda_salon('15000000-0000-4000-8000-000000000001', '150a0000-0000-4000-8000-00000000000c', 'Espaço Favorito Três');
-- A salon still in review: never public.
select tests.create_establishment('15000000-0000-4000-8000-000000000001', 'Salão Favorito Rascunho', 'salon', '150a0000-0000-4000-8000-00000000000d');
select tests.complete_establishment('150a0000-0000-4000-8000-00000000000d');
select tests.set_establishment_status('150a0000-0000-4000-8000-00000000000d', 'pending_review');
create temp table s150 on commit drop as select slug from public.establishments where id = '150a0000-0000-4000-8000-00000000000c';
grant select on s150 to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Keep, take out, keep again: a set, the last state wins
-- ---------------------------------------------------------------------------
select tests.act_as('15000000-0000-4000-8000-000000000002');
select is(
  (select public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) - 'favorited_at'),
  '{"establishment_id": "150a0000-0000-4000-8000-00000000000a", "is_favorite": true}'::jsonb,
  'set_favorite keeps a public place and answers the final state'
);
select ok((public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) ->> 'favorited_at') is not null,
  'with the moment it was kept');
select is(
  (select public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) ->> 'favorited_at'),
  (select public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) ->> 'favorited_at'),
  'keeping it again changes nothing (a double tap is safe)'
);
select is(
  public.set_favorite('150a0000-0000-4000-8000-00000000000a', false),
  '{"establishment_id": "150a0000-0000-4000-8000-00000000000a", "is_favorite": false, "favorited_at": null}'::jsonb,
  'set_favorite takes it out'
);
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000a', false) ->> 'is_favorite')::boolean, false,
  'taking it out again changes nothing');
-- Taps in a row (true, false, true, false, true): the last one is the state.
select public.set_favorite('150a0000-0000-4000-8000-00000000000a', v)
from unnest(array[true, false, true, false, true]) with ordinality as t (v, n) order by n;
select is((public.list_my_favorites() ->> 'total')::int, 1, 'taps in a row end in the last state');
select tests.act_as_postgres();
select is((select count(*)::int from public.favorites where profile_id = '15000000-0000-4000-8000-000000000002'), 1,
  'and there is one row for the place');

-- ---------------------------------------------------------------------------
-- The list: public places, the most recent first, with the total
-- ---------------------------------------------------------------------------
update public.favorites set created_at = now() - interval '2 days' where profile_id = '15000000-0000-4000-8000-000000000002';
select tests.act_as('15000000-0000-4000-8000-000000000002');
select public.set_favorite('150a0000-0000-4000-8000-00000000000b', true);
select is(
  (select array_agg(p ->> 'id' order by n) from jsonb_array_elements(public.list_my_favorites() -> 'places') with ordinality as x (p, n)),
  array['150a0000-0000-4000-8000-00000000000b', '150a0000-0000-4000-8000-00000000000a'],
  'list_my_favorites shows the most recent first (FR-004)'
);
select ok(
  (select bool_and((p ->> 'is_favorite')::boolean) from jsonb_array_elements(public.list_my_favorites() -> 'places') as p),
  'each card of the list says is_favorite'
);
select is(
  (select jsonb_array_length(public.list_my_favorites(null, null, 1, 1) -> 'places')),
  1,
  'pages by limit and offset'
);
select is(public.list_my_favorites(null, null, 1, 1) -> 'places' -> 0 ->> 'id', '150a0000-0000-4000-8000-00000000000a',
  'the second page has the older place');
select throws_ok($$ select public.list_my_favorites(null, null, 51, 0) $$, 'P0001', 'invalid_filter', 'a limit above 50 is refused');
select throws_ok($$ select public.list_my_favorites(null, null, 20, -1) $$, 'P0001', 'invalid_filter', 'a negative offset is refused');
select throws_ok($$ select public.set_favorite('150a0000-0000-4000-8000-00000000000d', true) $$, 'P0002', 'not_found',
  'a place still in review cannot be kept');
select throws_ok($$ select public.set_favorite(gen_random_uuid(), true) $$, 'P0002', 'not_found',
  'nor a place that does not exist');

-- ---------------------------------------------------------------------------
-- A place off the air leaves the list and the total, and comes back (FR-006)
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.set_establishment_status('150a0000-0000-4000-8000-00000000000b', 'suspended');
select tests.act_as('15000000-0000-4000-8000-000000000002');
select is((public.list_my_favorites() ->> 'total')::int, 1, 'a suspended place leaves the total');
select is(public.list_my_favorites() -> 'places' -> 0 ->> 'id', '150a0000-0000-4000-8000-00000000000a', 'and the list');
select tests.act_as_postgres();
update public.establishments set status = 'approved' where id = '150a0000-0000-4000-8000-00000000000b';
select tests.act_as('15000000-0000-4000-8000-000000000002');
select is((public.list_my_favorites() ->> 'total')::int, 2, 'and comes back when the salon comes back');
select tests.act_as_postgres();
update public.establishments set listed = false where id = '150a0000-0000-4000-8000-00000000000b';
insert into public.favorites (profile_id, establishment_id) values ('15000000-0000-4000-8000-000000000002', '150a0000-0000-4000-8000-00000000000d');
select tests.act_as('15000000-0000-4000-8000-000000000002');
select is((public.list_my_favorites() ->> 'total')::int, 1, 'an unlisted place and one not approved are not in the list');
select tests.act_as_postgres();
update public.establishments set listed = true where id = '150a0000-0000-4000-8000-00000000000b';
select tests.set_establishment_status('150a0000-0000-4000-8000-00000000000b', 'closed');
select tests.act_as('15000000-0000-4000-8000-000000000002');
select is((public.list_my_favorites() ->> 'total')::int, 1, 'a closed place leaves the list');
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000b', false) ->> 'is_favorite')::boolean, false,
  'a place off the air can always be taken out');
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000d', false) ->> 'is_favorite')::boolean, false,
  'also one never approved');
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.favorites where profile_id = '15000000-0000-4000-8000-000000000002'), 1,
  'and their rows are gone'
);

-- ---------------------------------------------------------------------------
-- The limit of 500 per account
-- ---------------------------------------------------------------------------
insert into public.organizations (id, name, owner_profile_id)
values ('150b0000-0000-4000-8000-0000000000aa', 'Rede de Testes 150', '15000000-0000-4000-8000-000000000001');
insert into public.establishments (id, organization_id, slug, name, kind)
select tests.ref('150b0000-0000-4000-8000-0000000000aa', 'place-' || n), '150b0000-0000-4000-8000-0000000000aa',
  'lugar-150-' || n, 'Lugar 150 ' || n, 'salon'
from generate_series(1, 499) as n;
insert into public.favorites (profile_id, establishment_id)
select '15000000-0000-4000-8000-000000000003', tests.ref('150b0000-0000-4000-8000-0000000000aa', 'place-' || n)
from generate_series(1, 499) as n;
select tests.act_as('15000000-0000-4000-8000-000000000003');
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) ->> 'is_favorite')::boolean, true,
  'the 500th place is kept');
select throws_ok($$ select public.set_favorite('150a0000-0000-4000-8000-00000000000c', true) $$, 'P0001', 'favorites_limit_reached',
  'the 501st is refused');
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) ->> 'is_favorite')::boolean, true,
  'a place already kept answers the same at the limit');
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000a', false) ->> 'is_favorite')::boolean, false,
  'taking one out at the limit works');
select is((public.set_favorite('150a0000-0000-4000-8000-00000000000c', true) ->> 'is_favorite')::boolean, true,
  'and then there is room for another');
select is((public.list_my_favorites() ->> 'total')::int, 1, 'the places that are not public do not count in the total');

-- ---------------------------------------------------------------------------
-- Refusals: a deleted account, an incomplete sign-up, visitors
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select private.erase_account('15000000-0000-4000-8000-000000000005', 'admin');
select tests.act_as('15000000-0000-4000-8000-000000000005');
select throws_ok($$ select public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) $$, 'P0001', 'account_deleted',
  'a deleted account cannot keep a place (FR-044)');
select throws_ok($$ select public.list_my_favorites() $$, 'P0001', 'account_deleted', 'nor read the list');
select tests.act_as('15000000-0000-4000-8000-000000000004');
select throws_ok($$ select public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) $$, 'P0001', 'profile_incomplete',
  'an incomplete sign-up cannot keep a place');
select tests.act_as_anon();
select throws_ok($$ select public.set_favorite('150a0000-0000-4000-8000-00000000000a', true) $$, '42501', null,
  'visitors cannot call set_favorite');
select throws_ok($$ select public.list_my_favorites() $$, '42501', null, 'nor list_my_favorites');

-- ---------------------------------------------------------------------------
-- Isolation between accounts (FR-040) and no read says who kept a place
-- (FR-009)
-- ---------------------------------------------------------------------------
select tests.act_as('15000000-0000-4000-8000-000000000002');
select throws_ok($$ select count(*) from public.favorites $$, '42501', null, 'authenticated cannot read favorites directly');
select throws_ok(
  $$ insert into public.favorites (profile_id, establishment_id) values ('15000000-0000-4000-8000-000000000003', '150a0000-0000-4000-8000-00000000000c') $$,
  '42501', null, 'nor write them directly');
select tests.act_as_anon();
select throws_ok($$ select count(*) from public.favorites $$, '42501', null, 'anon cannot read favorites');
select tests.act_as('15000000-0000-4000-8000-000000000002');
select ok(
  not exists (select 1 from jsonb_array_elements(public.list_my_favorites() -> 'places') as p
              where p ->> 'id' = '150a0000-0000-4000-8000-00000000000c'),
  'the list of an account never has the places of another'
);
-- What Joana keeps, seen from Maria, the owner and a visitor: no place says
-- who kept it, and is_favorite is only about the account calling.
select is((public.get_public_place((select slug from s150)) ->> 'is_favorite')::boolean,
  false, 'another account sees is_favorite false on a place Joana keeps');
select tests.act_as('15000000-0000-4000-8000-000000000003');
select is(
  (select (p ->> 'is_favorite')::boolean from jsonb_array_elements(public.search_public_places(p_limit => 50) -> 'places') as p
   where p ->> 'id' = '150a0000-0000-4000-8000-00000000000c'),
  true, 'is_favorite is true in the search for the account that kept the place');
select is(
  (select (p ->> 'is_favorite')::boolean from jsonb_array_elements(public.suggest_public_search('Espaço Favorito') -> 'places') as p
   where p ->> 'id' = '150a0000-0000-4000-8000-00000000000c'),
  true, 'in the suggestions');
select is((public.get_public_place((select slug from s150)) ->> 'is_favorite')::boolean,
  true, 'and in the profile of the place');
select tests.act_as_anon();
select is((public.get_public_place((select slug from s150)) ->> 'is_favorite')::boolean,
  false, 'a guest sees is_favorite false');
select tests.act_as('15000000-0000-4000-8000-000000000001');
select is(
  (select count(*)::int from (
     select public.get_public_place((select slug from s150))::text as j
     union all select public.search_public_places(p_limit => 50)::text
     union all select public.list_my_establishments()::text
   ) as r where r.j like '%15000000-0000-4000-8000-000000000003%'),
  0, 'no read of the owner carries the account that kept the place'
);

select * from finish();
rollback;
