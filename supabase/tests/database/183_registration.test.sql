-- The data of the registration of the salon (spec 010, M3; US-108, FR-055
-- to FR-058, SC-013): the reading by role, the writing by the owner only in
-- one transaction with the validations of spec 001, the document and the
-- e-mail masked in the history, CPF and alphanumeric CNPJ, the address on
-- the web reserved and repeated, a key sent twice written once, what is
-- still missing returned; "appear in the search" only once approved; the
-- point on the map by Horélia with a reason.
begin;

select plan(40);

select tests.create_user('marta@cadastro.test', 'Marta Souza', '18300000-0000-4000-8000-000000000001');
select tests.create_user('julia@cadastro.test', 'Júlia Lima', '18300000-0000-4000-8000-000000000002');
select tests.create_user('carla@cadastro.test', 'Carla Dias', '18300000-0000-4000-8000-000000000003');
select tests.create_user('fora@cadastro.test', 'De Fora', '18300000-0000-4000-8000-000000000004');
select tests.create_user('adm@cadastro.test', 'Admin', '18300000-0000-4000-8000-0000000000a1');
select tests.add_platform_role('18300000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('18300000-0000-4000-8000-000000000001', 'Studio Bela Flor', 'salon', '183e0000-0000-4000-8000-000000000001');
select tests.complete_establishment('183e0000-0000-4000-8000-000000000001');
select tests.add_member('183e0000-0000-4000-8000-000000000001', '18300000-0000-4000-8000-000000000002', 'manager');
select tests.add_member('183e0000-0000-4000-8000-000000000001', '18300000-0000-4000-8000-000000000003', 'professional');
select tests.create_establishment('18300000-0000-4000-8000-000000000004', 'Outro Salão', 'salon', '183e0000-0000-4000-8000-000000000002');
update public.establishments set slug = 'outro-salao' where id = '183e0000-0000-4000-8000-000000000002';

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18300000-0000-4000-8000-000000000001'),
  ('julia', '18300000-0000-4000-8000-000000000002'),
  ('carla', '18300000-0000-4000-8000-000000000003'),
  ('fora', '18300000-0000-4000-8000-000000000004'),
  ('admin', '18300000-0000-4000-8000-0000000000a1'),
  ('salon', '183e0000-0000-4000-8000-000000000001'),
  ('other', '183e0000-0000-4000-8000-000000000002');

-- ---------------------------------------------------------------------------
-- Reading by role (FR-056)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select ok(
  public.get_establishment_registration(pg_temp.v('salon'))
    @> '{"name": "Studio Bela Flor", "document_type": "cpf", "document_number": "52998224725",
         "contact_email": "contato@example.com", "whatsapp_e164": "+5543900000001", "status": "draft"}'::jsonb
    and public.get_establishment_registration(pg_temp.v('salon')) ? 'missing_requirements',
  'the owner reads everything, with what is still missing'
);
select tests.act_as(pg_temp.v('julia'));
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_establishment_registration(pg_temp.v('salon'))) k),
  array['address_complement', 'city', 'district', 'establishment_id', 'name', 'postal_code', 'state',
    'street', 'street_number', 'whatsapp_e164'],
  'the manager reads only the name, the address and the WhatsApp'
);
select tests.act_as(pg_temp.v('carla'));
select throws_ok(
  format('select public.get_establishment_registration(%L)', pg_temp.v('salon')),
  '42501', null, 'the professional does not see the registration'
);
select tests.act_as(pg_temp.v('fora'));
select throws_ok(
  format('select public.get_establishment_registration(%L)', pg_temp.v('salon')),
  'P0002', 'not_found', 'another salon is not found'
);

-- ---------------------------------------------------------------------------
-- Writing: the owner only, the validations of spec 001 (FR-055)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"name": "Outro"}'),
  '42501', null, 'the manager does not edit'
);
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"accent_color": "#000000"}'),
  'P0001', 'invalid_request', 'the identity of spec 009 is not written here'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', pg_temp.v('salon'), '{"document_type": "cpf", "document_number": "52998224724"}'),
  'P0001', 'invalid_document', 'a CPF with a wrong digit is refused'
);
select lives_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', pg_temp.v('salon'), '{"document_type": "cnpj", "document_number": "12ABC34501DE35"}'),
  'an alphanumeric CNPJ is taken'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"slug": "admin"}'),
  'P0001', 'slug_reserved', 'a reserved address on the web is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"slug": "outro-salao"}'),
  'P0001', 'slug_unavailable', 'an address on the web of another salon is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"whatsapp_e164": "123"}'),
  'P0001', 'invalid_phone', 'a WhatsApp that is not Brazilian is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"timezone": "Lua/Base"}'),
  'P0001', 'invalid_timezone', 'a time zone that does not exist is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, %L, gen_random_uuid())', pg_temp.v('salon'),
    '{"name": "Studio Novo"}', '{"contact_email": "nada"}'),
  'P0001', 'invalid_email', 'a wrong e-mail refuses everything'
);
select is(
  (select name from public.establishments where id = pg_temp.v('salon')),
  'Studio Bela Flor', 'nothing of a refused save is written (one transaction)'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, null)', pg_temp.v('salon'), '{"name": "Studio Novo"}'),
  'P0001', 'invalid_request', 'the key of the request is required'
);

insert into v values ('request', '183f0000-0000-4000-8000-000000000001');
select is(
  public.save_establishment_registration(pg_temp.v('salon'),
    '{"name": "Studio Bela Flor Novo", "slug": "bela-flor", "city": "Jacarezinho", "street": null}',
    '{"document_type": "cpf", "document_number": "52998224725", "contact_email": "Marta.Contato@Example.com"}',
    pg_temp.v('request')) - 'missing_requirements' - 'establishment_id' - 'latitude' - 'longitude' - 'status' - 'listed' - 'kind' - 'timezone'
    - 'postal_code' - 'street_number' - 'address_complement' - 'district' - 'state' - 'whatsapp_e164',
  '{"name": "Studio Bela Flor Novo", "slug": "bela-flor", "city": "Jacarezinho", "street": null,
    "document_type": "cpf", "document_number": "52998224725", "contact_email": "marta.contato@example.com"}'::jsonb,
  'the owner saves both tables and gets the registration back'
);
select ok(
  public.save_establishment_registration(pg_temp.v('salon'), '{}', '{}', pg_temp.v('request'))
    -> 'missing_requirements' @> '["address"]',
  'what is still missing comes back (the street was emptied, the address is missing)'
);
select public.save_establishment_registration(pg_temp.v('salon'), '{"name": "Nome Repetido"}', null, pg_temp.v('request'));
select tests.act_as_postgres();
select results_eq(
  $$ select count(*)::int, max(new_data ->> 'name') from public.audit_log
     where record_id = pg_temp.v('salon') and action = 'establishment.registration_updated' $$,
  $$ values (2, 'Studio Bela Flor Novo') $$,
  'a key sent again is not written twice'
);
select results_eq(
  $$ select actor_capacity, new_data ->> 'document_number', new_data ->> 'contact_email', old_data ->> 'document_number'
     from public.audit_log
     where record_id = pg_temp.v('salon') and action = 'establishment.registration_updated'
       and new_data ->> 'request_id' = pg_temp.v('request')::text $$,
  $$ values ('owner', '***25', 'm***@example.com', '***35') $$,
  'the history has the document and the e-mail masked (FR-057)'
);
select is(
  (select count(*)::int from public.audit_log
   where record_id = pg_temp.v('salon') and action = 'establishment.registration_updated'
     and (new_data::text like '%52998224725%' or old_data::text like '%52998224725%' or new_data::text ilike '%marta.contato@%')),
  0, 'never the document nor the e-mail in clear in that record'
);

-- ---------------------------------------------------------------------------
-- No way around the function (note R-N2): the address on the web, the name,
-- the time zone and the private data are not written straight through the
-- Data API; the function keeps writing them.
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select tests.error_message(format('update public.establishments set %s where id = %L', c, pg_temp.v('salon')))
     from (values ('slug = ''outro-salao'''), ('name = ''Por Fora'''), ('timezone = ''America/Manaus''')) as t (c) $$,
  $$ values ('permission denied for table establishments'), ('permission denied for table establishments'),
            ('permission denied for table establishments') $$,
  'the owner does not write the address on the web, the name nor the time zone straight'
);
select results_eq(
  $$ select tests.error_message(format('update public.establishments_private set %s where establishment_id = %L', c, pg_temp.v('salon')))
     from (values ('document_type = ''cpf'''), ('document_number = ''52998224725'''), ('contact_email = ''por@fora.test'''),
                  ('contact_phone_e164 = ''+5543999990000''')) as t (c) $$,
  $$ values ('permission denied for table establishments_private'), ('permission denied for table establishments_private'),
            ('permission denied for table establishments_private'), ('permission denied for table establishments_private') $$,
  'nor the four columns of the private data'
);
select is(
  public.save_establishment_registration(pg_temp.v('salon'),
    '{"name": "Studio Bela Flor Novo", "slug": "bela-flor-nova", "timezone": "America/Sao_Paulo"}',
    '{"contact_email": "contato@belaflor.test"}', gen_random_uuid()) - array(
      select k from jsonb_object_keys(public.get_establishment_registration(pg_temp.v('salon'))) as k
      where k not in ('name', 'slug', 'timezone', 'contact_email')),
  '{"name": "Studio Bela Flor Novo", "slug": "bela-flor-nova", "timezone": "America/Sao_Paulo",
    "contact_email": "contato@belaflor.test"}'::jsonb,
  'the function keeps writing them'
);
-- Nor the address, the kind and the WhatsApp (note R-N6): the screen "Dados
-- do salão" is the only way, with its record in the history.
select results_eq(
  $$ select tests.error_message(format('update public.establishments set %s where id = %L', c, pg_temp.v('salon')))
     from (values ('street = ''Rua Por Fora'''), ('street_number = ''9'''), ('district = ''Centro'''),
                  ('city = ''Jacarezinho'''), ('state = ''SP'''), ('postal_code = ''86400-000'''),
                  ('address_complement = ''Sala 2'''), ('kind = ''home_service'''),
                  ('whatsapp_e164 = ''+5543999990000''')) as t (c) $$,
  $$ select 'permission denied for table establishments' from generate_series(1, 9) $$,
  'the owner does not write the address, the kind nor the WhatsApp straight'
);
select is(
  public.save_establishment_registration(pg_temp.v('salon'),
    '{"street": "Rua das Flores", "street_number": "120", "district": "Centro", "city": "Jacarezinho",
      "state": "PR", "postal_code": "86400-000", "address_complement": "Sala 2", "kind": "studio",
      "whatsapp_e164": "+5543999012233"}',
    null, '18300000-0000-4000-8000-0000000000f6') - array(
      select k from jsonb_object_keys(public.get_establishment_registration(pg_temp.v('salon'))) as k
      where k not in ('street', 'street_number', 'district', 'city', 'state', 'postal_code',
        'address_complement', 'kind', 'whatsapp_e164')),
  '{"street": "Rua das Flores", "street_number": "120", "district": "Centro", "city": "Jacarezinho",
    "state": "PR", "postal_code": "86400000", "address_complement": "Sala 2", "kind": "studio",
    "whatsapp_e164": "+5543999012233"}'::jsonb,
  'the function keeps writing them'
);
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log
   where record_id = pg_temp.v('salon') and action = 'establishment.registration_updated'
     and new_data ->> 'request_id' = '18300000-0000-4000-8000-0000000000f6'),
  1, 'with its record in the history'
);
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"slug": "outro-salao"}'),
  'P0001', 'slug_unavailable', 'and keeps refusing an address on the web of another salon'
);

-- ---------------------------------------------------------------------------
-- "Appear in the search" (FR-058)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.set_establishment_listed(%L, true)', pg_temp.v('salon')),
  'P0001', 'establishment_not_approved', 'not before the approval'
);
select tests.act_as_postgres();
select tests.set_establishment_status(pg_temp.v('salon'), 'approved');
select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  format('select public.set_establishment_listed(%L, true)', pg_temp.v('salon')),
  '42501', null, 'the manager does not choose'
);
select tests.act_as(pg_temp.v('marta'));
select is(
  public.set_establishment_listed(pg_temp.v('salon'), false),
  jsonb_build_object('establishment_id', pg_temp.v('salon'), 'listed', false),
  'the owner takes the approved salon out of the search'
);
select tests.act_as_postgres();
select results_eq(
  $$ select old_data, new_data, actor_capacity from public.audit_log
     where record_id = pg_temp.v('salon') and action = 'establishment.listed_changed' $$,
  $$ values ('{"listed": true}'::jsonb, '{"listed": false}'::jsonb, 'owner') $$,
  'the choice is in the history'
);

-- ---------------------------------------------------------------------------
-- The point on the map by Horélia (choice P1-A)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.admin_set_establishment_location(%L, -23.3, -50.1, %L)', pg_temp.v('salon'), 'Pelo mapa'),
  '42501', null, 'only the admin puts the point'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select public.admin_set_establishment_location(%L, -23.3, -50.1, %L)', pg_temp.v('salon'), ' '),
  'P0001', 'reason_required', 'with a reason'
);
select throws_ok(
  format('select public.admin_set_establishment_location(%L, -123.3, -50.1, %L)', pg_temp.v('salon'), 'Pelo mapa'),
  'P0001', 'invalid_address', 'a point out of the globe is refused'
);
select public.admin_set_establishment_location(pg_temp.v('salon'), -23.3, -50.1, 'Conferido no Google Maps com a dona');
select tests.act_as_postgres();
select results_eq(
  $$ select e.latitude, e.longitude,
       (select reason from public.audit_log a where a.record_id = e.id and a.action = 'establishment.updated'
        and (a.new_data ->> 'latitude')::double precision = -23.3)
     from public.establishments e where e.id = pg_temp.v('salon') $$,
  $$ values (-23.3::double precision, -50.1::double precision, 'Conferido no Google Maps com a dona') $$,
  'the point is saved with the reason in the history'
);
-- The owner does not move it (note R-N3): the keys of the point are not of
-- her screen.
select tests.act_as(pg_temp.v('marta'));
select results_eq(
  $$ select tests.error_message(format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())',
              pg_temp.v('salon'), j)),
            tests.error_detail(format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())',
              pg_temp.v('salon'), j))
     from (values ('{"latitude": -22.0}'), ('{"name": "Studio", "longitude": -49.0}')) as t (j) $$,
  $$ values ('invalid_request', 'latitude'), ('invalid_request', 'longitude') $$,
  'the owner does not send the point: refused with the key'
);
select tests.act_as_postgres();
select results_eq(
  $$ select latitude, longitude from public.establishments where id = pg_temp.v('salon') $$,
  $$ values (-23.3::double precision, -50.1::double precision) $$,
  'the point stays the one Horélia put'
);
select tests.act_as(pg_temp.v('admin'));
select public.admin_set_establishment_location(pg_temp.v('salon'), -23.29, -50.08, 'Ajuste fino com a dona');
select tests.act_as_postgres();
select results_eq(
  $$ select latitude, longitude from public.establishments where id = pg_temp.v('salon') $$,
  $$ values (-23.29::double precision, -50.08::double precision) $$,
  'the admin still moves it'
);

-- ---------------------------------------------------------------------------
-- A closed salon
-- ---------------------------------------------------------------------------

update public.establishments set status = 'closed' where id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', pg_temp.v('salon'), '{"name": "Outro"}'),
  'P0001', 'establishment_closed', 'a closed salon is not edited'
);
select throws_ok(
  format('select public.set_establishment_listed(%L, true)', pg_temp.v('salon')),
  'P0001', 'establishment_closed', 'nor goes back to the search'
);

select * from finish();
rollback;
