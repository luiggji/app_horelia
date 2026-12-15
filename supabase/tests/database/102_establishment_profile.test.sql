-- Public profile of the establishment (spec 004, FR-030, FR-031, Q9b), the
-- order of its categories (FR-011) and the reference cities (Q10a).
begin;

select plan(38);

select tests.create_user('ana@a.test', 'Ana Dona', '12000000-0000-4000-8000-0000000000a1');
select tests.create_user('mia@a.test', 'Mia Gerente', '12000000-0000-4000-8000-0000000000a2');
select tests.create_user('pri@a.test', 'Pri Profissional', '12000000-0000-4000-8000-0000000000a3');
select tests.create_establishment('12000000-0000-4000-8000-0000000000a1', 'Studio Bela Flor', 'studio', '12000000-0000-4000-8000-0000000000e1');
select tests.add_member('12000000-0000-4000-8000-0000000000e1', '12000000-0000-4000-8000-0000000000a2', 'manager');
select tests.add_member('12000000-0000-4000-8000-0000000000e1', '12000000-0000-4000-8000-0000000000a3', 'professional');

select is(
  (select initials from public.establishments where id = '12000000-0000-4000-8000-0000000000e1'),
  'SF',
  'initials are suggested by the first and the last word of the name'
);
select is(private.suggest_initials('Ateliê Íris'), 'AI', 'the suggestion has no accents');
select is(private.suggest_initials('Jasmim'), 'J', 'a one-word name gives one letter');

-- The owner edits the profile directly.
select tests.act_as('12000000-0000-4000-8000-0000000000a1');
select is(
  tests.affected($$
    update public.establishments
    set description = '  Um studio de cor e cachos.  ', instagram_handle = ' @Bela.Flor_SAP ',
      amenities = '{coffee,wifi,coffee}', payment_methods = '{cash,pix}', goes_to_client = true,
      initials = 'bf'
    where id = '12000000-0000-4000-8000-0000000000e1'
  $$),
  1,
  'the owner edits the public profile'
);
select results_eq(
  $$ select description, instagram_handle, amenities::text, payment_methods::text, goes_to_client, initials
     from public.establishments where id = '12000000-0000-4000-8000-0000000000e1' $$,
  $$ values ('Um studio de cor e cachos.', 'bela.flor_sap', '{wifi,coffee}', '{pix,cash}', true, 'BF') $$,
  'texts are trimmed, the handle loses @ and case, lists lose repeats and follow the type order'
);
-- The two amenities the owner added on 26/11/2026.
update public.establishments set amenities = '{private_room,kids_area,wifi}'
where id = '12000000-0000-4000-8000-0000000000e1';
select is(
  (select amenities::text from public.establishments where id = '12000000-0000-4000-8000-0000000000e1'),
  '{wifi,kids_area,private_room}',
  'the owner offers the kids area and the private room'
);
select throws_ok(
  format('update public.establishments set description = %L where id = %L', repeat('a', 301), '12000000-0000-4000-8000-0000000000e1'),
  'P0001', 'invalid_description', 'a description over 300 characters is refused'
);
select throws_ok(
  $$ update public.establishments set instagram_handle = '.belaflor' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'invalid_instagram', 'a handle starting with a dot is refused'
);
select throws_ok(
  $$ update public.establishments set instagram_handle = 'bela..flor' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'invalid_instagram', 'a handle with two dots in a row is refused'
);
select throws_ok(
  $$ update public.establishments set instagram_handle = 'belaflor.' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'invalid_instagram', 'a handle ending with a dot is refused'
);
select throws_ok(
  format('update public.establishments set instagram_handle = %L where id = %L', repeat('a', 31), '12000000-0000-4000-8000-0000000000e1'),
  'P0001', 'invalid_instagram', 'a handle over 30 characters is refused'
);
select throws_ok(
  $$ update public.establishments set instagram_handle = 'bela flor' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'invalid_instagram', 'a handle with a space is refused'
);
select throws_ok(
  $$ update public.establishments set initials = 'ABCD' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'invalid_initials', 'more than three letters is refused'
);
select throws_ok(
  $$ update public.establishments set initials = 'B1' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'invalid_initials', 'initials are letters only'
);
select lives_ok(
  $$ update public.establishments set initials = null where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'clearing the initials brings the suggestion back'
);
select is(
  (select initials from public.establishments where id = '12000000-0000-4000-8000-0000000000e1'),
  'SF',
  'the suggestion is back'
);

-- Only the owner (spec 001, establishments_update_owner).
select tests.act_as('12000000-0000-4000-8000-0000000000a2');
select is(
  tests.affected($$ update public.establishments set description = 'Gerente' where id = '12000000-0000-4000-8000-0000000000e1' $$),
  0,
  'the manager does not edit the public profile'
);
select tests.act_as('12000000-0000-4000-8000-0000000000a3');
select is(
  tests.affected($$ update public.establishments set goes_to_client = false where id = '12000000-0000-4000-8000-0000000000e1' $$),
  0,
  'the professional does not edit the public profile'
);

-- Order of the categories.
select tests.act_as('12000000-0000-4000-8000-0000000000a1');
select lives_ok(
  format(
    'select public.reorder_niches(%L, array[%L, %L]::uuid[])',
    '12000000-0000-4000-8000-0000000000e1',
    (select id from public.niches where code = 'unhas'),
    (select id from public.niches where code = 'cabelo')
  ),
  'the owner orders her categories'
);
select results_eq(
  $$ select n.code from public.establishment_niches en join public.niches n on n.id = en.niche_id
     where en.establishment_id = '12000000-0000-4000-8000-0000000000e1' order by en.position $$,
  $$ values ('unhas'), ('cabelo') $$,
  'the order is kept'
);
select throws_ok(
  format(
    'select public.reorder_niches(%L, array[%L, %L]::uuid[])',
    '12000000-0000-4000-8000-0000000000e1',
    (select id from public.niches where code = 'unhas'),
    (select id from public.niches where code = 'unhas')
  ),
  'P0001', 'invalid_order', 'a repeated niche is refused'
);
select throws_ok(
  $$ select public.reorder_niches('12000000-0000-4000-8000-0000000000e1', array[gen_random_uuid()]) $$,
  'P0001', 'invalid_order', 'an unknown niche is refused'
);
select tests.act_as('12000000-0000-4000-8000-0000000000a2');
select throws_ok(
  format('select public.reorder_niches(%L, array[]::uuid[])', '12000000-0000-4000-8000-0000000000e1'),
  '42501', null, 'the manager cannot order the categories'
);
select results_eq(
  $$ select count(*)::int from public.establishment_niches $$,
  $$ values (2) $$,
  'the team reads the order of the categories'
);
select throws_ok(
  $$ insert into public.establishment_niches (establishment_id, niche_id, position)
     select '12000000-0000-4000-8000-0000000000e1', id, 9 from public.niches where code = 'cilios' $$,
  '42501', null, 'nobody writes the order directly'
);

-- No harmonization nor injectable term in the description or the phrase
-- of the salon (FR-001; security re-check, finding D).
select tests.act_as('12000000-0000-4000-8000-0000000000a1');
-- Nor in the name (owner's decision of 26/11/2026): the owner's save of the
-- registration (spec 010) and create_establishment (the import: 116).
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', '12000000-0000-4000-8000-0000000000e1', '{"name": "Clínica de Harmonização Facial"}'),
  'P0001', 'vetoed_term', 'a vetoed term in the name of the salon is refused'
);
select is(
  tests.error_detail(format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', '12000000-0000-4000-8000-0000000000e1', '{"name": "Botox Express"}')),
  'name', 'naming the field'
);
-- create_establishment is closed to accounts since the audit before the beta
-- (A3): its rules are checked as postgres, with the token of the person.
select tests.claims_as('12000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.create_establishment('Botox Express', 'studio') $$,
  'P0001', 'vetoed_term', 'nor does a new salon get a vetoed name'
);
select throws_ok(
  $$ select public.create_establishment('Clínica de Harmonização Facial', 'clinic') $$,
  'P0001', 'vetoed_term', 'harmonization neither'
);
select tests.act_as('12000000-0000-4000-8000-0000000000a1');
select is(
  public.save_establishment_registration('12000000-0000-4000-8000-0000000000e1', '{"name": "Studio Harmonia"}', null, gen_random_uuid()) ->> 'name',
  'Studio Harmonia', 'an ordinary name passes ("Harmonia" is not harmonization)'
);
select tests.claims_as('12000000-0000-4000-8000-0000000000a1');
select lives_ok(
  $$ select public.create_establishment('Espaço Bela Flor', 'salon') $$,
  'and a new salon with an ordinary name is created'
);
select tests.act_as('12000000-0000-4000-8000-0000000000a1');
select is(
  public.save_establishment_registration('12000000-0000-4000-8000-0000000000e1', '{"name": "Studio Bela Flor"}', null, gen_random_uuid()) ->> 'name',
  'Studio Bela Flor', 'the name comes back'
);
select throws_ok(
  $$ update public.establishments set description = 'Botox e harmonização facial' where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'P0001', 'vetoed_term', 'a vetoed term in the description is refused'
);
select is(
  tests.error_detail($$ update public.establishments set tagline = 'Preeenchimento labial' where id = '12000000-0000-4000-8000-0000000000e1' $$),
  'tagline', 'so is one in the phrase, naming the field'
);
select is(
  tests.affected($$ update public.establishments set tagline = 'Beleza que harmoniza com você'
    where id = '12000000-0000-4000-8000-0000000000e1' $$),
  1, 'a phrase in the words of the salon is accepted'
);
select tests.act_as_postgres();
update public.establishments set description = 'Botox e harmonização facial' where false;
select lives_ok(
  $$ update public.establishments set listed = listed where id = '12000000-0000-4000-8000-0000000000e1' $$,
  'and a change elsewhere in the row does not check the texts again'
);

-- Cities.
select results_eq(
  $$ select name, is_default from public.cities order by name $$,
  $$ values ('Jacarezinho', false), ('Santo Antônio da Platina', true) $$,
  'the two cities of the launch, Santo Antônio da Platina by default'
);
select tests.act_as_anon();
select throws_ok($$ select * from public.cities $$, '42501', null, 'visitors do not read cities directly');

select * from finish();
rollback;
