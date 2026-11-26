-- Services, variants and add-ons (spec 004, US-021, FR-004 to FR-012): each
-- price mode, the document rules, pause, reactivate and delete, and only
-- the owner writes, through the functions.
begin;

select plan(52);

select tests.create_user('ana@a.test', 'Ana Dona', '13000000-0000-4000-8000-0000000000a1');
select tests.create_user('mia@a.test', 'Mia Gerente', '13000000-0000-4000-8000-0000000000a2');
select tests.create_user('pri@a.test', 'Pri Profissional', '13000000-0000-4000-8000-0000000000a3');
select tests.create_user('adm@horelia.test', 'Admin', '13000000-0000-4000-8000-0000000000a4');
select tests.add_platform_role('13000000-0000-4000-8000-0000000000a4', 'admin');
select tests.create_establishment('13000000-0000-4000-8000-0000000000a1', 'Salao Ana', 'salon', '13000000-0000-4000-8000-0000000000e1');
select tests.add_member('13000000-0000-4000-8000-0000000000e1', '13000000-0000-4000-8000-0000000000a2', 'manager');
select tests.add_member('13000000-0000-4000-8000-0000000000e1', '13000000-0000-4000-8000-0000000000a3', 'professional');

create function tests.doc103(p_fields jsonb)
returns jsonb
language sql
as $$
  select jsonb_build_object(
    'service_type_id', tests.type_id('cabelo-corte'),
    'name', 'Corte feminino',
    'price_mode', 'fixed',
    'price_cents', 9000,
    'duration_minutes', 60
  ) || p_fields;
$$;
create function tests.doc103(p_fields text)
returns jsonb
language sql
as $$ select tests.doc103(p_fields::jsonb); $$;
grant execute on function tests.doc103(jsonb) to authenticated;
grant execute on function tests.doc103(text) to authenticated;

select tests.act_as('13000000-0000-4000-8000-0000000000a1');

-- Fixed price: active, in its niche, at the end of its order (scenario 1).
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000501"}')),
  'the owner creates a fixed price service'
);
select results_eq(
  $$ select s.status::text, n.code, s.position, s.price_cents, s.duration_minutes
     from public.services s join public.niches n on n.id = s.niche_id
     where s.id = '13000000-0000-4000-8000-000000000501' $$,
  $$ values ('active', 'cabelo', 1, 9000::bigint, 60) $$,
  'the service is active, in the niche of its type, first of the niche'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000502", "name": "Escova", "service_type_id": "' || tests.type_id('cabelo-escova') || '", "price_mode": "from"}')),
  'a "from" price service is accepted'
);
select is(
  (select position from public.services where id = '13000000-0000-4000-8000-000000000502'),
  2,
  'a new service goes to the end of its niche'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000501", "name": "Corte feminino", "price_cents": 9500}')),
  'saving the same document again updates it'
);
select is(
  (select count(*)::int from public.services where establishment_id = '13000000-0000-4000-8000-0000000000e1'),
  2,
  'saving again with the same id does not duplicate (double tap)'
);

-- On evaluation (scenario 3).
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Mega hair", "service_type_id": "' || tests.type_id('cabelo-mega-hair-e-extensao') || '", "price_mode": "on_evaluation", "price_cents": null, "duration_minutes": 240}')),
  'an on evaluation service without price is accepted'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Avaliação", "price_mode": "on_evaluation"}')),
  'P0001', 'price_not_allowed', 'on evaluation with a price is refused'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Avaliação", "price_mode": "on_evaluation", "price_cents": null, "duration_minutes": null}')),
  'P0001', 'invalid_duration', 'on evaluation still needs the duration'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Avaliação", "price_mode": "on_evaluation", "price_cents": null, "options_title": "Comprimento", "variants": [{"name": "A", "duration_minutes": 30, "price_cents": 100}, {"name": "B", "duration_minutes": 30, "price_cents": 100}]}')),
  'P0001', 'variants_not_allowed', 'on evaluation has no variants'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Avaliação", "price_mode": "on_evaluation", "price_cents": null, "addons": [{"name": "A", "duration_minutes": 10, "price_cents": 100}]}')),
  'P0001', 'addons_not_allowed', 'on evaluation has no add-ons'
);

-- Price and duration of a service without variants.
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Sem preço", "price_cents": null}')),
  'P0001', 'price_required', 'a fixed price service needs the price'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Grátis", "price_cents": 0}')),
  'P0001', 'invalid_price', 'the price is above zero'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Rápido", "duration_minutes": 4}')),
  'P0001', 'invalid_duration', 'the duration is 5 to 720 minutes'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "C"}')),
  'P0001', 'invalid_service_name', 'the name has 2 to 60 characters'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "corte FEMININO", "service_type_id": "' || tests.type_id('cabelo-corte-infantil') || '"}')),
  'P0001', 'service_name_taken', 'the same name in the niche, accents and case aside, is refused'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Corte feminino", "service_type_id": "' || tests.type_id('visagismo-visagismo') || '"}')),
  'the same name in another niche is accepted'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103(jsonb_build_object('name', 'Longo', 'description', repeat('a', 301)))),
  'P0001', 'text_too_long', 'a description over 300 characters is refused'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Limpeza longa", "buffer_after_minutes": 121}')),
  'P0001', 'invalid_buffer', 'the cleaning interval is 0 to 120 minutes'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Ciclo longo", "maintenance_cycle_days": 400}')),
  'P0001', 'invalid_maintenance_cycle', 'the maintenance cycle is 1 to 365 days'
);

-- Harmonization and injectables under any name are refused (FR-001,
-- security review, finding 6); "botox capilar" is a hair treatment.
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Harmonização facial", "service_type_id": "' || tests.type_id('estetica-facial-outro') || '"}')),
  'P0001', 'vetoed_term', 'a vetoed name under "Outro"'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Harmonisacao", "service_type_id": "' || tests.type_id('estetica-facial-outro') || '"}')),
  'P0001', 'vetoed_term', 'misspelled'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Rejuvenescimento", "description": "Botox e prenchimento labial", "service_type_id": "' || tests.type_id('estetica-facial-outro') || '"}')),
  'P0001', 'vetoed_term', 'in the description'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Pacote rosto", "service_type_id": "' || tests.type_id('estetica-facial-outro') || '", "addons": [{"name": "Toxina", "duration_minutes": 10, "price_cents": 100}]}')),
  'P0001', 'vetoed_term', 'in the name of an add-on'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Botox capilar", "service_type_id": "' || tests.type_id('visagismo-outro') || '"}')),
  '"Botox capilar" is a hair treatment and is accepted'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Preenchimento de Sobrancelhas da Ju", "service_type_id": "' || tests.type_id('sobrancelhas-outro') || '"}')),
  'the brow fill is a brow service and is accepted (owner''s decision of 26/11/2026)'
);
-- The spellings that slipped through before (security re-check, finding D).
select is(
  (select array_agg(n order by n) from unnest(array['Hamonizacao facial', 'Armonização facial', 'B.o.t.o.x labial', 'Preeenchimento labial']) as n
   where tests.error_message(format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
     tests.doc103(jsonb_build_object('name', n, 'service_type_id', tests.type_id('estetica-facial-outro'))))) is distinct from 'vetoed_term'),
  null,
  'misspelled, spaced and doubled terms are refused too'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103(jsonb_build_object('name', 'Visagismo completo', 'service_type_id', tests.type_id('visagismo-visagismo'),
      'description', 'Um corte que harmoniza com o seu rosto, com peeling enzimático no couro cabeludo'))),
  'a description that harmonizes with the face is accepted'
);

-- Variants and add-ons (scenarios 4 to 6).
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Coloração", "service_type_id": "' || tests.type_id('cabelo-coloracao') || '", "options_title": "Comprimento", "variants": [{"name": "Curto", "duration_minutes": 90, "price_cents": 15000}]}')),
  'P0001', 'variants_too_few', 'one variant alone is refused'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Coloração", "service_type_id": "' || tests.type_id('cabelo-coloracao') || '", "options_title": "Comprimento", "variants": [{"name": "Curto", "duration_minutes": 90, "price_cents": 15000}, {"name": "Médio", "duration_minutes": 150}]}')),
  'P0001', 'variant_incomplete', 'a variant without price is refused'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Coloração", "service_type_id": "' || tests.type_id('cabelo-coloracao') || '", "variants": [{"name": "Curto", "duration_minutes": 90, "price_cents": 15000}, {"name": "Médio", "duration_minutes": 150, "price_cents": 22000}]}')),
  'P0001', 'variant_incomplete', 'variants need the question of the options'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000503", "name": "Coloração", "service_type_id": "' || tests.type_id('cabelo-coloracao') || '", "options_title": "Escolha o comprimento", "variants": [{"id": "13000000-0000-4000-8000-000000000601", "name": "Curto", "duration_minutes": 90, "price_cents": 15000}, {"id": "13000000-0000-4000-8000-000000000602", "name": "Médio", "duration_minutes": 150, "price_cents": 22000}], "addons": [{"id": "13000000-0000-4000-8000-000000000701", "name": "Hidratação", "duration_minutes": 20, "price_cents": 4000}]}')),
  'a service with two variants and an add-on is accepted'
);
select results_eq(
  $$ select price_cents, duration_minutes from public.services where id = '13000000-0000-4000-8000-000000000503' $$,
  $$ values (null::bigint, null::int) $$,
  'with variants, the service keeps no price nor duration of its own'
);
select results_eq(
  $$ select v.duration_minutes + a.duration_minutes, v.price_cents + a.price_cents
     from public.service_variants v, public.service_addons a
     where v.id = '13000000-0000-4000-8000-000000000602' and a.id = '13000000-0000-4000-8000-000000000701' $$,
  $$ values (170, 26000::bigint) $$,
  '"Médio" (2h30, R$ 220,00) with "Hidratação" (20 min, R$ 40,00) is 2h50 and R$ 260,00'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000503", "name": "Coloração", "service_type_id": "' || tests.type_id('cabelo-coloracao') || '", "options_title": "Escolha o comprimento", "variants": [{"id": "13000000-0000-4000-8000-000000000602", "name": "Médio", "duration_minutes": 150, "price_cents": 22000}, {"name": "Longo", "duration_minutes": 180, "price_cents": 26000}]}')),
  'saving again without a variant and the add-on'
);
select results_eq(
  $$ select name, position, deleted_at is null from public.service_variants
     where service_id = '13000000-0000-4000-8000-000000000503' order by deleted_at nulls first, position $$,
  $$ values ('Médio', 1, true), ('Longo', 2, true), ('Curto', 1, false) $$,
  'a variant that left is soft deleted, the others follow the new order'
);
select is(
  (select count(*)::int from public.service_addons where service_id = '13000000-0000-4000-8000-000000000503' and deleted_at is null),
  0,
  'the add-on that left is soft deleted'
);

-- Pause, reactivate and delete (scenarios 7 and 8).
select lives_ok($$ select public.set_service_status('13000000-0000-4000-8000-000000000501', 'paused') $$, 'the owner pauses a service');
select lives_ok($$ select public.set_service_status('13000000-0000-4000-8000-000000000501', 'active') $$, 'and reactivates it');
select is((select position from public.services where id = '13000000-0000-4000-8000-000000000501'), 1, 'it comes back to the same place');
select lives_ok($$ select public.set_service_status('13000000-0000-4000-8000-000000000502', 'deleted') $$, 'the owner deletes a service');
select throws_ok(
  $$ select public.set_service_status('13000000-0000-4000-8000-000000000502', 'active') $$,
  'P0001', 'service_deleted', 'a deleted service never comes back'
);
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000502", "name": "Escova"}')),
  'P0001', 'service_deleted', 'nor is it saved again'
);
select lives_ok(
  format('select public.reorder_services(%L, %L, array[%L, %L, %L]::uuid[])',
    '13000000-0000-4000-8000-0000000000e1', (select id from public.niches where code = 'cabelo'),
    '13000000-0000-4000-8000-000000000503',
    (select id from public.services where name = 'Mega hair'),
    '13000000-0000-4000-8000-000000000501'),
  'the owner orders the live services of a niche'
);
select throws_ok(
  format('select public.reorder_services(%L, %L, array[%L]::uuid[])',
    '13000000-0000-4000-8000-0000000000e1', (select id from public.niches where code = 'cabelo'),
    '13000000-0000-4000-8000-000000000503'),
  'P0001', 'invalid_order', 'an order missing services is refused'
);

-- A deactivated type blocks new services and keeps the old ones (FR-003).
select tests.act_as('13000000-0000-4000-8000-0000000000a4');
select public.admin_set_service_type_active(tests.type_id('cabelo-corte'), false);
select tests.act_as('13000000-0000-4000-8000-0000000000a1');
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"name": "Corte novo"}')),
  'P0001', 'service_type_inactive', 'a deactivated type takes no new service'
);
select lives_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1',
    tests.doc103('{"id": "13000000-0000-4000-8000-000000000501", "name": "Corte feminino", "price_cents": 9800}')),
  'the service that already used it is still saved'
);
select tests.act_as('13000000-0000-4000-8000-0000000000a4');
select throws_ok(
  format('select public.admin_save_service_type(%L)', jsonb_build_object(
    'id', tests.type_id('cabelo-coloracao'), 'name', 'Coloração', 'niche_code', 'unhas')),
  'P0001', 'service_type_in_use', 'a type in use keeps its niche'
);

-- Only the owner (scenario 9), and nobody writes directly.
select tests.act_as('13000000-0000-4000-8000-0000000000a2');
select throws_ok(
  format('select public.save_service(%L, %L)', '13000000-0000-4000-8000-0000000000e1', tests.doc103('{"name": "Gerente"}')),
  '42501', null, 'the manager cannot create a service'
);
select tests.act_as('13000000-0000-4000-8000-0000000000a3');
select throws_ok(
  $$ select public.set_service_status('13000000-0000-4000-8000-000000000501', 'paused') $$,
  '42501', null, 'the professional cannot pause a service'
);
select throws_ok(
  $$ update public.services set price_cents = 1 $$,
  '42501', null, 'nobody changes a price directly'
);
select is(
  (select count(*)::int from public.services where establishment_id = '13000000-0000-4000-8000-0000000000e1'),
  8,
  'the professional reads the services of her salon, deleted included'
);

select * from finish();
rollback;
