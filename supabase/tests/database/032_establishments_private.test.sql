-- establishments_private (spec 001, FR-012, US-001 scenario 2): only the
-- owner reads and edits the document and the contacts with Horélia; since
-- spec 010 (note R-N2), she edits them through the function of the
-- registration.
begin;

select plan(20);

select tests.create_user('ana@example.com', 'Ana Dona', 'd0000000-0000-4000-8000-000000000001');
select tests.create_user('mia@example.com', 'Mia Gerente', 'd0000000-0000-4000-8000-000000000002');
select tests.create_user('pri@example.com', 'Pri Profissional', 'd0000000-0000-4000-8000-000000000003');
select tests.create_user('cli@example.com', 'Cli Cliente', 'd0000000-0000-4000-8000-000000000004');

select tests.create_establishment(
  'd0000000-0000-4000-8000-000000000001', 'Studio Bela Flor', 'studio',
  'da000000-0000-4000-8000-000000000001'
);
select tests.add_member('da000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000002', 'manager');
select tests.add_member('da000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000003', 'professional');
select tests.complete_establishment('da000000-0000-4000-8000-000000000001');
select tests.set_establishment_status('da000000-0000-4000-8000-000000000001', 'approved');

-- Who reads.
select tests.act_as('d0000000-0000-4000-8000-000000000001');
select is((select count(*)::int from public.establishments_private), 1, 'the owner reads the private data');
select tests.act_as('d0000000-0000-4000-8000-000000000002');
select is_empty($$ select * from public.establishments_private $$, 'the manager does not (Q5)');
select tests.act_as('d0000000-0000-4000-8000-000000000003');
select is_empty($$ select * from public.establishments_private $$, 'the professional does not');
select tests.act_as('d0000000-0000-4000-8000-000000000004');
select is_empty($$ select * from public.establishments_private $$, 'a client does not, even with the salon approved');
select tests.act_as_anon();
select throws_ok($$ select * from public.establishments_private $$, '42501', null, 'a visitor cannot read it');

-- The owner edits through save_establishment_registration (spec 010, note
-- R-N2: no column of this table is written straight through the Data API);
-- the document is stored without punctuation.
select tests.act_as('d0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ update public.establishments_private set contact_email = 'por@fora.test' $$,
  '42501', null, 'the owner does not write the private data straight'
);
select lives_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"document_type": "cpf", "document_number": "529.982.247-25", "contact_email": " Contato@Example.com "}'),
  'the owner uses her CPF in place of a CNPJ'
);
select results_eq(
  $$ select document_number, contact_email from public.establishments_private $$,
  $$ values ('52998224725', 'contato@example.com') $$,
  'the CPF is stored without punctuation and the e-mail in lower case'
);
select lives_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"document_type": "cnpj", "document_number": "12.abc.345/01de-35"}'),
  'an alphanumeric CNPJ is accepted'
);
select is(
  (select document_number from public.establishments_private),
  '12ABC34501DE35',
  'and stored in upper case'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"document_type": "cpf", "document_number": "529.982.247-26"}'),
  'P0001', 'invalid_document', 'a CPF with wrong check digits is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"document_type": "cnpj", "document_number": "11.222.333/0001-82"}'),
  'P0001', 'invalid_document', 'a CNPJ with wrong check digits is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"document_number": null}'),
  'P0001', 'invalid_document', 'a type without a number is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"document_type": "rg"}'),
  'P0001', 'invalid_document', 'only cpf and cnpj are document types'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"contact_email": "contato@"}'),
  'P0001', 'invalid_email', 'the contact e-mail must be valid'
);
-- The contact phone has no screen: the rule of the table still holds for
-- whoever writes it (Horélia).
select tests.act_as_postgres();
select throws_ok(
  $$ update public.establishments_private set contact_phone_e164 = '3000-0000' $$,
  'P0001', 'invalid_phone', 'the contact phone must be in E.164'
);
select tests.act_as('d0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ update public.establishments_private set establishment_id = gen_random_uuid() $$,
  '42501', null, 'the establishment of the row is not editable'
);

-- The team cannot edit, and nobody inserts or deletes.
select tests.act_as('d0000000-0000-4000-8000-000000000002');
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"contact_email": "mia@example.com"}'),
  '42501', null, 'the manager cannot edit the private data'
);
select tests.act_as('d0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ delete from public.establishments_private $$,
  '42501', null, 'nobody deletes the private data'
);

-- Read-only when closed.
select tests.act_as_postgres();
select tests.set_establishment_status('da000000-0000-4000-8000-000000000001', 'closed');
select tests.act_as('d0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.save_establishment_registration(%L, null, %L, gen_random_uuid())', 'da000000-0000-4000-8000-000000000001', '{"contact_email": "novo@example.com"}'),
  'P0001', 'establishment_closed', 'the private data of a closed establishment are read-only'
);

select * from finish();
rollback;
