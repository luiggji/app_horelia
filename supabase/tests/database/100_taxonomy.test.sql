-- Horélia taxonomy (spec 004, US-029, FR-001 to FR-003): the 15 niches in
-- the order of VIS-04, the approved service types with "Outro" at the end
-- of each niche, no vetoed term anywhere, and only the admin changes them.
begin;

select plan(29);

select tests.create_user('adm@horelia.test', 'Admin', '10000000-0000-4000-8000-0000000000a1');
select tests.create_user('ana@a.test', 'Ana Dona', '10000000-0000-4000-8000-0000000000a2');
select tests.create_user('sup@horelia.test', 'Suporte', '10000000-0000-4000-8000-0000000000a3');
select tests.add_platform_role('10000000-0000-4000-8000-0000000000a1', 'admin');
select tests.add_platform_role('10000000-0000-4000-8000-0000000000a3', 'support');
select tests.create_establishment('10000000-0000-4000-8000-0000000000a2', 'Salao Ana', 'salon', '10000000-0000-4000-8000-0000000000e1');

-- The load.
select results_eq(
  $$ select code from public.niches order by position $$,
  $$ values ('cabelo'), ('unhas'), ('cilios'), ('sobrancelhas'), ('maquiagem'), ('trancas'),
       ('depilacao'), ('depilacao-laser'), ('estetica-facial'), ('estetica-corporal'),
       ('massagem'), ('podologia'), ('micropigmentacao'), ('bronzeamento'), ('visagismo') $$,
  'the 15 niches in the order of VIS-04'
);
select is(
  (select count(*)::int from public.service_types),
  118,
  'the approved list has 118 service types, "Outro" included'
);
select is_empty(
  $$ select n.code from public.niches n
     where (select count(*) from public.service_types t where t.niche_id = n.id and t.is_other) <> 1 $$,
  'every niche has exactly one "Outro"'
);
select is_empty(
  $$ select n.code from public.niches n
     join public.service_types t on t.niche_id = n.id and t.is_other
     where t.position <> (select max(x.position) from public.service_types x where x.niche_id = n.id)
        or t.name <> 'Outro' $$,
  '"Outro" closes the list of every niche'
);
select results_eq(
  $$ select name from public.service_types t
     where t.niche_id = (select id from public.niches where code = 'cabelo') order by position limit 3 $$,
  $$ values ('Corte'), ('Corte infantil'), ('Corte masculino') $$,
  'types keep the approved order inside the niche'
);
select is(
  (select code from public.service_types where name = 'Progressiva e alisamento'),
  'cabelo-progressiva-e-alisamento',
  'the code of a type is <niche>-<type>'
);
select is(
  (select search_text from public.service_types where name = 'Pé e mão'),
  'pe e mao manicure e pedicure',
  'the search text folds the name and the synonyms'
);
select is(private.search_fold('  Coloração   ÉPICA '), 'coloracao epica', 'search_fold lowers, drops accents and squeezes spaces');

-- No vetoed term (FR-001), the "botox capilar" synonym aside.
select is_empty(
  $$ select x.term from (
       select private.search_fold(name) as term from public.niches
       union all select private.search_fold(name) from public.service_types
       union all select private.search_fold(s) from public.service_types, unnest(synonyms) as s
     ) x
     where replace(x.term, 'botox capilar', '') ~
       '(harmoniza|botox|preenchimento|toxina|bioestimulador|fios de pdo|lipo enzimatica|intradermoterapia|enzimas|pmma|skinbooster)' $$,
  'no vetoed term exists in niches, types or synonyms'
);
select is_empty(
  $$ select x.term from (
       select name as term from public.niches
       union all select name from public.service_types
       union all select s from public.service_types, unnest(synonyms) as s
     ) x
     where private.is_vetoed_text(x.term) $$,
  'and the veto refuses none of the approved names and synonyms (no false refusal)'
);

-- The veto reads past spellings (security re-check, finding D): signs and
-- digits inside a word, letters one by one, repeated letters, and one
-- letter away from the long terms.
select is(
  (select array_agg(v order by v) from unnest(array[
    'Harmonização facial', 'Hamonizacao facial', 'Armonização facial', 'Harmonisação', 'B.o.t.o.x labial',
    'bo-tox', 'b o t o x', 'b0t0x', 'Bótox', 'Bottox', 'Preeenchimento labial', 'Preenchimeto', 'Prenchimento',
    'Toxina botulínica', 'Skin booster', 'Skinbooster', 'Fios de PDO', 'PMMA', 'Lipo enzimática',
    'Intradermoterapia', 'Bioestimulador de colágeno', 'Enzimas para gordura localizada',
    'Botulínica', 'Aplicação de botulinica', 'Botulinca'
  ]) as v where not private.is_vetoed_text(v)),
  null,
  'every vetoed spelling is refused'
);
select is(
  (select array_agg(v order by v) from unnest(array[
    'Botox capilar', 'BOTOX CAPILAR orgânico', 'Botox-capilar', 'Harmonia', 'Um corte que harmoniza com o seu rosto',
    'Detox capilar', 'Peeling enzimático', 'Livre de substâncias tóxicas', 'Bioestimulação capilar',
    'Armação de cílios', 'Drenagem linfática pós-operatória', 'Microagulhamento', 'Lash lifting',
    'Brow lamination', 'Fio a fio', 'Pé e mão', 'Pacote 3 sessões', 'Corte + escova', 'Corte/escova',
    'Spa dos pés', 'Escova progressiva', 'Massagem relaxante', 'Coloração pessoal'
  ]) as v where private.is_vetoed_text(v)),
  null,
  'common beauty words are not refused, "botox capilar" and the verb "harmoniza" included'
);
-- "Preenchimento de sobrancelha(s)" is brow design with henna or pencil
-- (owner's decision of 26/11/2026); every other "preenchimento" stays out.
select is(
  (select array_agg(v order by v) from unnest(array[
    'Preenchimento de sobrancelha', 'Preenchimento de Sobrancelhas da Ju', 'PREENCHIMENTO DE SOBRANCELHAS',
    'Preenchimento sobrancelha', 'Preenchimento das sobrancelhas com henna', 'Preenchimento de sombrancelha',
    'Preenchimeto de sobrancelhas', 'Preeenchimento de sobrancelha', 'Design e preenchimento de sobrancelhas',
    'Preenchimento de sobrancelha com lápis', 'Preenchimento na sobrancelha',
    'Design de sobrancelha com preenchimento', 'Preenchimento com henna de sobrancelha',
    'Sobrancelha com preenchimento de henna', 'Preenchimento com henna'
  ]) as v where private.is_vetoed_text(v)),
  null,
  'the brow fill passes, in any order, with the usual spelling tolerance'
);
select is(
  (select array_agg(v order by v) from unnest(array[
    'Preenchimento', 'Preenchimento labial', 'Preenchimento de lábios', 'Preenchimento facial',
    'Preenchimento do rosto', 'Preenchimento de bigode chinês', 'Preenchimento de olheiras',
    'Preenchimento de sobrancelha e lábios', 'Preenchimento de sobrancelha e preenchimento labial',
    'Preenchimento de queixo', 'Preenchimento malar',
    'Preenchimento de sobrancelha com toxina', 'Preenchimentos',
    'Preenchimento labial e design de sobrancelha', 'Preenchimento facial com henna',
    'Harmonização com preenchimento de sobrancelha'
  ]) as v where not private.is_vetoed_text(v)),
  null,
  '"preenchimento" on its own or with lip and face words stays refused'
);

-- Visitors read nothing; any signed-in person reads both tables.
select tests.act_as_anon();
select throws_ok($$ select * from public.niches $$, '42501', null, 'visitors do not read niches');
select throws_ok($$ select * from public.service_types $$, '42501', null, 'visitors do not read service types');
select tests.act_as('10000000-0000-4000-8000-0000000000a2');
select is((select count(*)::int from public.niches), 15, 'a signed-in person reads the niches');

-- Only the admin changes the taxonomy.
select throws_ok(
  $$ select public.admin_save_niche('{"name": "Harmonização"}') $$,
  '42501', null, 'the owner cannot create a niche'
);
select throws_ok(
  $$ select public.admin_save_service_type('{"niche_code": "cabelo", "name": "Novo"}') $$,
  '42501', null, 'the owner cannot create a service type'
);
select throws_ok(
  format('select public.admin_set_service_type_active(%L, false)', (select id from public.service_types where code = 'cabelo-corte')),
  '42501', null, 'the owner cannot deactivate a type'
);
select tests.act_as('10000000-0000-4000-8000-0000000000a3');
select throws_ok(
  $$ select public.admin_save_service_type('{"niche_code": "cabelo", "name": "Novo"}') $$,
  '42501', null, 'support cannot create a service type'
);

select tests.act_as('10000000-0000-4000-8000-0000000000a1');
select lives_ok(
  $$ select public.admin_save_service_type('{"niche_code": "cabelo", "name": "Acidificação", "synonyms": ["selagem ácida"]}') $$,
  'the admin creates a type'
);
select is(
  (select position from public.service_types where name = 'Acidificação'),
  12,
  'a new type goes before "Outro"'
);
select throws_ok(
  $$ select public.admin_save_service_type('{"niche_code": "cabelo", "name": "ACIDIFICACAO"}') $$,
  'P0001', 'already_exists', 'the same name in the niche, accents and case aside, is refused'
);
select throws_ok(
  $$ select public.admin_save_service_type('{"niche_code": "cabelo", "name": "X"}') $$,
  'P0001', 'invalid_name', 'a name out of 2 to 60 characters is refused'
);
select throws_ok(
  format('select public.admin_set_service_type_active(%L, false)', (select id from public.service_types where code = 'cabelo-outro')),
  'P0001', 'service_type_required', '"Outro" cannot be deactivated'
);
select lives_ok(
  format('select public.admin_set_service_type_active(%L, false)', (select id from public.service_types where name = 'Acidificação')),
  'the admin deactivates a type'
);
select lives_ok(
  $$ select public.admin_save_niche('{"name": "Spa capilar", "position": 16}') $$,
  'the admin creates a niche'
);
select results_eq(
  $$ select t.name, t.is_other from public.service_types t
     join public.niches n on n.id = t.niche_id where n.code = 'spa-capilar' $$,
  $$ values ('Outro', true) $$,
  'a new niche is born with its "Outro"'
);

select * from finish();
rollback;
