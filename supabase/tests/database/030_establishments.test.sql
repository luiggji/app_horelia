-- establishments (spec 001, FR-003 to FR-009, FR-017): direct edits by the
-- owner, validation codes, status cycle, read-only when closed, and the
-- last owner; then the owner's functions of migration 7.
begin;

select plan(60);

select tests.create_user('ana@example.com', 'Ana Dona', 'c0000000-0000-4000-8000-000000000001');
select tests.create_user('mia@example.com', 'Mia Gerente', 'c0000000-0000-4000-8000-000000000002');
select tests.create_user('pri@example.com', 'Pri Profissional', 'c0000000-0000-4000-8000-000000000003');
select tests.create_user('cli@example.com', 'Cli Cliente', 'c0000000-0000-4000-8000-000000000004');
select tests.create_user('bea@example.com', 'Bea Sócia', 'c0000000-0000-4000-8000-000000000005');

select tests.create_establishment(
  'c0000000-0000-4000-8000-000000000001', 'Studio Bela Flor', 'studio',
  'ca000000-0000-4000-8000-000000000001'
);
select tests.create_establishment(
  'c0000000-0000-4000-8000-000000000005', 'Espaço Bea', 'salon',
  'ca000000-0000-4000-8000-000000000002'
);
update public.establishments set slug = 'espaco-bea' where id = 'ca000000-0000-4000-8000-000000000002';
select tests.add_member('ca000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000002', 'manager');
select tests.add_member('ca000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000003', 'professional');

-- Defaults (FR-004, FR-007, FR-008).
select results_eq(
  $$ select status::text, listed, timezone from public.establishments where id = 'ca000000-0000-4000-8000-000000000001' $$,
  $$ values ('draft', true, 'America/Sao_Paulo') $$,
  'a new establishment is a draft, listed, in America/Sao_Paulo'
);

-- Who reads the establishment.
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select id from public.establishments $$,
  $$ values ('ca000000-0000-4000-8000-000000000001'::uuid) $$,
  'the owner reads her establishment and no other'
);
select tests.act_as('c0000000-0000-4000-8000-000000000002');
select is((select count(*)::int from public.establishments), 1, 'the manager reads it too');
select tests.act_as('c0000000-0000-4000-8000-000000000003');
select is((select count(*)::int from public.establishments), 1, 'the professional reads it too');
select tests.act_as('c0000000-0000-4000-8000-000000000004');
select is_empty($$ select * from public.establishments $$, 'a client reads no establishment from the table');

-- The owner edits the identity directly; the team does not. The name, the
-- address on the web, the time zone (spec 010, note R-N2), the address, the
-- kind and the WhatsApp (note R-N6) go only through
-- save_establishment_registration.
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select is(
  tests.affected($$
    update public.establishments
    set accent_color = '#b63b64', tagline = 'Beleza no seu tempo'
    where id = 'ca000000-0000-4000-8000-000000000001'
  $$),
  1,
  'the owner edits color and tagline'
);
select throws_ok(
  $$ update public.establishments set name = 'Por Fora', slug = 'por-fora', timezone = 'America/Manaus'
     where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'the name, the address on the web and the time zone are not edited directly'
);
select throws_ok(
  $$ update public.establishments set whatsapp_e164 = '+5543900000001', city = 'Jacarezinho', kind = 'studio'
     where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'nor the address, the kind and the WhatsApp'
);
select public.save_establishment_registration('ca000000-0000-4000-8000-000000000001',
  '{"name": "  Studio Bela Flor Centro ", "whatsapp_e164": "+5543900000001"}', null, gen_random_uuid());
-- Spec 010 (security review B5): the listing and the point on the map go
-- only through the functions (set_establishment_listed and Horélia's
-- admin_set_establishment_location).
select throws_ok(
  $$ update public.establishments set listed = false, latitude = -23.3, longitude = -50.1
     where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null, 'the listing and the point on the map are not edited directly'
);
select results_eq(
  $$ select name, accent_color from public.establishments where id = 'ca000000-0000-4000-8000-000000000001' $$,
  $$ values ('Studio Bela Flor Centro', '#B63B64') $$,
  'the name is trimmed and the color stored in upper case'
);
select throws_ok(
  $$ update public.establishments set status = 'approved' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null,
  'the status is not editable directly'
);
select throws_ok(
  $$ update public.establishments set organization_id = gen_random_uuid() where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null,
  'the organization is not editable'
);
select throws_ok(
  $$ insert into public.establishments (organization_id, slug, name, kind) values (gen_random_uuid(), 'novo-salao', 'Novo', 'salon') $$,
  '42501', null,
  'nobody inserts an establishment directly'
);
select throws_ok(
  $$ delete from public.establishments where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null,
  'nobody deletes an establishment'
);

select tests.act_as('c0000000-0000-4000-8000-000000000002');
select is(
  tests.affected($$ update public.establishments set tagline = 'Outra frase' where id = 'ca000000-0000-4000-8000-000000000001' $$),
  0,
  'the manager cannot edit the establishment'
);
select tests.act_as('c0000000-0000-4000-8000-000000000003');
select is(
  tests.affected($$ update public.establishments set tagline = 'Outra frase' where id = 'ca000000-0000-4000-8000-000000000001' $$),
  0,
  'the professional cannot edit the establishment'
);

-- Validation codes (ADR-0019). The name, the address on the web and the
-- time zone through the function of the registration (note R-N2).
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"slug": "Bela Flor"}'),
  'P0001', 'slug_invalid', 'a web address with spaces is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"slug": "admin"}'),
  'P0001', 'slug_reserved', 'a reserved word is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"slug": "espaco-bea"}'),
  'P0001', 'slug_unavailable', 'a web address already in use is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"name": "A"}'),
  'P0001', 'invalid_name', 'the name needs 2 to 80 characters'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"timezone": "America/Atlantida"}'),
  'P0001', 'invalid_timezone', 'the time zone must exist'
);
select throws_ok(
  $$ update public.establishments set accent_color = '#C9A1D9' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_accent_color', 'a color without AA contrast is refused'
);
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"whatsapp_e164": "43900000001"}'),
  'P0001', 'invalid_phone', 'the WhatsApp must be in E.164'
);
select tests.act_as_postgres();
select throws_ok(
  $$ update public.establishments set latitude = -23.3 where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_address', 'latitude without longitude is refused'
);
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select throws_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())', 'ca000000-0000-4000-8000-000000000001', '{"state": "XX"}'),
  'P0001', 'invalid_address', 'the state must be a UF'
);
select throws_ok(
  format($$ update public.establishments set tagline = %L where id = 'ca000000-0000-4000-8000-000000000001' $$, repeat('a', 81)),
  'P0001', 'invalid_tagline', 'the tagline has at most 80 characters'
);

-- Status cycle (FR-004), whoever writes.
select tests.act_as_postgres();
select throws_ok(
  $$ update public.establishments set status = 'approved' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_status_transition', 'a draft cannot jump to approved'
);
select tests.set_establishment_status('ca000000-0000-4000-8000-000000000002', 'approved');
select throws_ok(
  $$ update public.establishments set status = 'draft' where id = 'ca000000-0000-4000-8000-000000000002' $$,
  'P0001', 'invalid_status_transition', 'an approved establishment cannot go back to draft'
);

-- Always one active owner (FR-017).
select throws_ok(
  $$ update public.memberships set status = 'inactive'
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and establishment_id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'last_owner', 'the last owner cannot be deactivated'
);
select throws_ok(
  $$ update public.memberships set role = 'manager'
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and establishment_id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'last_owner', 'the last owner cannot be demoted'
);
update public.memberships set role = 'owner'
where profile_id = 'c0000000-0000-4000-8000-000000000002' and establishment_id = 'ca000000-0000-4000-8000-000000000001';
select lives_ok(
  $$ update public.memberships set status = 'inactive'
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and establishment_id = 'ca000000-0000-4000-8000-000000000001' $$,
  'with a second owner, the first one can leave'
);

-- Closed is read-only (edge case "Salão encerrado").
select tests.set_establishment_status('ca000000-0000-4000-8000-000000000001', 'closed');
select tests.act_as('c0000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ update public.establishments set tagline = 'Reaberto' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'establishment_closed', 'a closed establishment cannot be edited'
);
select tests.act_as_postgres();
select throws_ok(
  $$ update public.establishments set status = 'approved' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'establishment_closed', 'a closed establishment never comes back'
);
select throws_ok(
  $$ update public.memberships set role = 'manager' where profile_id = 'c0000000-0000-4000-8000-000000000003' $$,
  'P0001', 'establishment_closed', 'its memberships are read-only too'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 7 (US-001 scenarios 1 to 5).
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('lia@example.com', 'Lia Nova Dona', 'c1000000-0000-4000-8000-000000000001');
select tests.create_user('rui@example.com', 'Rui Outro Dono', 'c1000000-0000-4000-8000-000000000002');
select tests.create_user('adm@horelia.test', 'Admin', 'c1000000-0000-4000-8000-000000000003');
select tests.add_platform_role('c1000000-0000-4000-8000-000000000003', 'admin');

-- Scenario 1: born a draft, with its own web address, the creator as owner.
-- create_establishment is closed to accounts since the audit before the beta
-- (A3): its rules are checked as postgres, with the token of the person.
select tests.claims_as('c1000000-0000-4000-8000-000000000001');
select set_config('tests.lia_salon', public.create_establishment('Ateliê Lia Cílios', 'studio')::text, true);
select tests.act_as('c1000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select slug, status::text, kind::text from public.establishments
     where id = current_setting('tests.lia_salon')::uuid $$,
  $$ values ('atelie-lia-cilios', 'draft', 'studio') $$,
  'the establishment is born a draft with a web address from its name'
);
select results_eq(
  $$ select role::text, status::text from public.memberships
     where establishment_id = current_setting('tests.lia_salon')::uuid $$,
  $$ values ('owner', 'active') $$,
  'and its creator is the active owner'
);
select results_eq(
  $$ select name from public.organizations $$,
  $$ values ('Ateliê Lia Cílios') $$,
  'an organization is created for her (FR-002)'
);
select tests.claims_as('c1000000-0000-4000-8000-000000000001');
select set_config('tests.lia_second', public.create_establishment('Lia Unidade Dois', 'salon')::text, true);
select tests.act_as('c1000000-0000-4000-8000-000000000001');
select is(
  (select count(distinct organization_id)::int from public.establishments),
  1,
  'her second establishment joins the same organization'
);

-- The web address is unique and never a reserved word.
select tests.claims_as('c1000000-0000-4000-8000-000000000002');
select set_config('tests.rui_same', public.create_establishment('Ateliê Lia Cílios', 'salon')::text, true);
select set_config('tests.rui_admin', public.create_establishment('Admin', 'salon')::text, true);
select is(
  (select slug from public.establishments where id = current_setting('tests.rui_same')::uuid),
  'atelie-lia-cilios-2',
  'the same name gets the next free web address'
);
select is(
  (select slug from public.establishments where id = current_setting('tests.rui_admin')::uuid),
  'admin-2',
  'a reserved word gets a suffix'
);
select throws_ok(
  $$ select public.create_establishment('A', 'salon') $$,
  'P0001', 'invalid_name', 'the name needs 2 to 80 characters'
);

-- Scenario 3: sending is refused, saying what is missing.
select tests.act_as('c1000000-0000-4000-8000-000000000001');
select is(
  public.establishment_missing_requirements(current_setting('tests.lia_salon')::uuid),
  array['document', 'address', 'whatsapp', 'contact_email',
    'service', 'business_hours', 'cover', 'accent_color'],
  'a new draft lacks document, address, WhatsApp, contact e-mail and, since spec 004, the catalog (the point on the map is Horélia''s since spec 010, P1-A)'
);
select throws_ok(
  format('select public.submit_establishment_for_review(%L)', current_setting('tests.lia_salon')),
  'P0001', 'establishment_incomplete', 'an incomplete draft cannot be sent for review'
);
select is(
  tests.error_detail(format('select public.submit_establishment_for_review(%L)', current_setting('tests.lia_salon'))),
  'document,address,whatsapp,contact_email,service,business_hours,cover,accent_color',
  'and the refusal lists what is missing'
);

-- Scenarios 2 and 4: her CPF in place of a CNPJ, then sent for review.
select public.save_establishment_registration(current_setting('tests.lia_salon')::uuid,
  '{"postal_code": "86430-000", "street": "Rua Rui Barbosa", "street_number": "s/n", "district": "Centro",
    "city": "Santo Antônio da Platina", "state": "pr", "whatsapp_e164": "+5543900000001"}', null, gen_random_uuid());
-- The point on the map is Horélia's (spec 010, choice P1-A).
select tests.act_as_postgres();
update public.establishments set latitude = -23.29, longitude = -50.07
where id = current_setting('tests.lia_salon')::uuid;
select tests.act_as('c1000000-0000-4000-8000-000000000001');
select public.save_establishment_registration(current_setting('tests.lia_salon')::uuid, null,
  '{"document_type": "cpf", "document_number": "529.982.247-25", "contact_email": "lia@example.com"}', gen_random_uuid());
-- Spec 004: a service done by a professional, the hours, a cover and a color.
select tests.act_as_postgres();
select tests.complete_catalog(current_setting('tests.lia_salon')::uuid);
select tests.act_as('c1000000-0000-4000-8000-000000000001');
select is(
  public.establishment_missing_requirements(current_setting('tests.lia_salon')::uuid),
  '{}'::text[],
  'with her CPF and the rest filled, nothing is missing'
);
select lives_ok(
  format('select public.submit_establishment_for_review(%L)', current_setting('tests.lia_salon')),
  'the complete draft is sent for review'
);
select results_eq(
  $$ select status::text from public.establishments where id = current_setting('tests.lia_salon')::uuid $$,
  $$ values ('pending_review') $$,
  'it is now in review'
);
select throws_ok(
  format('select public.submit_establishment_for_review(%L)', current_setting('tests.lia_salon')),
  'P0001', 'invalid_status_transition', 'and cannot be sent twice'
);
select tests.act_as_anon();
select is_empty(
  $$ select * from public.list_public_establishments() where id = current_setting('tests.lia_salon')::uuid $$,
  'in review, it is still invisible to visitors'
);

-- Scenario 5: a visitor cannot create an establishment.
select tests.act_as_anon();
select throws_ok(
  $$ select public.create_establishment('Salão Visitante', 'salon') $$,
  '42501', null, 'a visitor cannot create an establishment'
);

-- Only the owner sends and closes; the admin also sees what is missing.
select tests.act_as('c1000000-0000-4000-8000-000000000002');
select throws_ok(
  format('select public.close_establishment(%L)', current_setting('tests.lia_second')),
  '42501', null, 'another owner cannot close her establishment'
);
select throws_ok(
  format('select public.establishment_missing_requirements(%L)', current_setting('tests.lia_second')),
  '42501', null, 'nor see what it lacks'
);
select throws_ok(
  $$ select public.close_establishment(gen_random_uuid()) $$,
  'P0002', 'not_found', 'an unknown establishment is not found'
);
select tests.act_as('c1000000-0000-4000-8000-000000000003');
select is(
  cardinality(public.establishment_missing_requirements(current_setting('tests.lia_second')::uuid)),
  8,
  'the admin sees what is missing'
);

-- Closing.
select tests.act_as('c1000000-0000-4000-8000-000000000001');
select lives_ok(
  format('select public.close_establishment(%L)', current_setting('tests.lia_second')),
  'the owner closes her establishment, in any status'
);
select throws_ok(
  format('select public.close_establishment(%L)', current_setting('tests.lia_second')),
  'P0001', 'invalid_status_transition', 'a closed establishment cannot be closed again'
);

-- ---------------------------------------------------------------------------
-- Limits of create_establishment: at most 3 drafts per account, and a
-- bounded search for a free web address.
-- ---------------------------------------------------------------------------
select tests.claims_as('c1000000-0000-4000-8000-000000000002');
select lives_ok(
  $$ select public.create_establishment('Terceiro Rascunho', 'salon') $$,
  'an account can keep up to 3 establishments in draft'
);
select throws_ok(
  $$ select public.create_establishment('Quarto Rascunho', 'salon') $$,
  'P0001', 'too_many_drafts', 'a fourth draft is refused'
);

select tests.act_as_postgres();
select tests.create_user('cheio@example.test', 'Dono Cheio', 'c1000000-0000-4000-8000-000000000004');
select tests.create_user('vic@example.test', 'Vic Nova', 'c1000000-0000-4000-8000-000000000005');
do $$
begin
  for i in 1..50 loop
    perform tests.create_establishment('c1000000-0000-4000-8000-000000000004', 'Cheio ' || i);
    update public.establishments
    set slug = case when i = 1 then 'cheio' else 'cheio-' || i end
    where name = 'Cheio ' || i;
  end loop;
end;
$$;
select tests.claims_as('c1000000-0000-4000-8000-000000000005');
select throws_ok(
  $$ select public.create_establishment('Cheio', 'salon') $$,
  'P0001', 'slug_unavailable', 'after 50 taken addresses the search stops'
);
select set_config('tests.long_one', public.create_establishment(repeat('Bela ', 16), 'salon')::text, true);
select set_config('tests.long_two', public.create_establishment(repeat('Bela ', 16), 'salon')::text, true);
select results_eq(
  $$ select char_length(slug) <= 60, slug ~ '-2$' from public.establishments
     where id = current_setting('tests.long_two')::uuid $$,
  $$ values (true, true) $$,
  'a long name leaves room for the suffix within 60 characters'
);

select * from finish();
rollback;
