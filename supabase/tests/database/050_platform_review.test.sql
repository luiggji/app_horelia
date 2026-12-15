-- Review by the Horélia admin (spec 001, US-005 scenarios 1 to 3 and 6,
-- FR-020, SC-006, edge cases "admin que também é dona" and "mesmo CPF ou
-- CNPJ em dois salões").
begin;

select plan(32);

select tests.create_user('adm@horelia.test', 'Admin Horelia', '30000000-0000-4000-8000-000000000001');
select tests.create_user('ana@example.com', 'Ana Dona', '30000000-0000-4000-8000-000000000002');
select tests.create_user('sup@horelia.test', 'Suporte', '30000000-0000-4000-8000-000000000003');
select tests.create_user('cli@example.com', 'Cliente', '30000000-0000-4000-8000-000000000004');
select tests.add_platform_role('30000000-0000-4000-8000-000000000001', 'admin');
select tests.add_platform_role('30000000-0000-4000-8000-000000000003', 'support');

select tests.create_establishment('30000000-0000-4000-8000-000000000002', 'Studio Ana', 'studio', '3a000000-0000-4000-8000-000000000001');
select tests.create_establishment('30000000-0000-4000-8000-000000000001', 'Salao da Admin', 'salon', '3a000000-0000-4000-8000-000000000002');
select tests.create_establishment('30000000-0000-4000-8000-000000000002', 'Ana Segunda', 'salon', '3a000000-0000-4000-8000-000000000003');
select tests.complete_establishment(id) from public.establishments where id::text like '3a000000-%';
-- Spec 004: the catalog the review and the lists need.
select tests.complete_catalog(id) from public.establishments where id::text like '3a000000-%';
update public.establishments set slug = 'studio-ana' where id = '3a000000-0000-4000-8000-000000000001';
-- A CPF no seed uses, so the repeated-document count is only about these.
update public.establishments_private set document_number = '10000002810'
where establishment_id::text like '3a000000-%';
select tests.set_establishment_status('3a000000-0000-4000-8000-000000000001', 'pending_review');
select tests.set_establishment_status('3a000000-0000-4000-8000-000000000002', 'pending_review');

select set_config('tests.establishment_total', (select count(*) from public.establishments)::text, true);

-- Scenario 6: without a platform role, even an owner is refused.
select tests.act_as('30000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'an owner cannot approve her own establishment'
);
select throws_ok(
  $$ select public.suspend_establishment('3a000000-0000-4000-8000-000000000001', 'x') $$,
  '42501', null, 'nor suspend it'
);
select throws_ok(
  $$ select * from public.get_establishment_review('3a000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'nor see the review data'
);
select tests.act_as('30000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000001') $$,
  '42501', null, 'support cannot approve'
);
select tests.act_as('30000000-0000-4000-8000-000000000004');
select throws_ok(
  $$ select public.return_establishment_to_draft('3a000000-0000-4000-8000-000000000001', 'x') $$,
  '42501', null, 'a client cannot send it back'
);

-- Scenario 2: sent back to draft with a reason the owner reads.
select tests.act_as('30000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.return_establishment_to_draft('3a000000-0000-4000-8000-000000000001', '  ') $$,
  'P0001', 'reason_required', 'sending back needs a reason'
);
select lives_ok(
  $$ select public.return_establishment_to_draft('3a000000-0000-4000-8000-000000000001', 'Faltam as fotos da fachada') $$,
  'the admin sends it back with a reason'
);
select tests.act_as('30000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select e.status::text, l.reason
     from public.establishments e
     join public.audit_log l on l.record_id = e.id and l.action = 'establishment.status_changed'
       and l.new_data ->> 'status' = 'draft'
     where e.id = '3a000000-0000-4000-8000-000000000001' $$,
  $$ values ('draft', 'Faltam as fotos da fachada') $$,
  'the owner sees it back in draft and why'
);

-- Transitions outside the list are refused.
select tests.act_as('30000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000001') $$,
  'P0001', 'invalid_status_transition', 'a draft cannot be approved'
);
select throws_ok(
  $$ select public.approve_establishment(gen_random_uuid()) $$,
  'P0002', 'not_found', 'an unknown establishment is not found'
);

-- Spec 010, choice P1-A: the point on the map no longer stops the sending;
-- Horélia puts it during the review, and the approval asks for it.
select tests.act_as_postgres();
update public.establishments set latitude = null, longitude = null where id = '3a000000-0000-4000-8000-000000000001';
select tests.act_as('30000000-0000-4000-8000-000000000002');
select lives_ok(
  $$ select public.submit_establishment_for_review('3a000000-0000-4000-8000-000000000001') $$,
  'with no point on the map, the owner sends for review (P1-A)'
);
select tests.act_as('30000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000001') $$,
  'P0001', 'location_required', 'the approval asks for the point on the map'
);
select lives_ok(
  $$ select public.admin_set_establishment_location('3a000000-0000-4000-8000-000000000001', -23.29, -50.07, 'Conferido no mapa') $$,
  'Horélia puts the point during the review'
);

-- Scenario 1 and SC-006: approved and listed, it appears on the next query.
select lives_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000001') $$,
  'the admin approves an establishment in review'
);
select tests.act_as_anon();
select results_eq(
  $$ select slug from public.list_public_establishments() where id::text like '3a000000-%' $$,
  $$ values ('studio-ana') $$,
  'it appears to visitors on the next query'
);

-- Scenario 3: suspended with a reason, gone for clients, the team still in.
select tests.act_as('30000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.suspend_establishment('3a000000-0000-4000-8000-000000000001', null) $$,
  'P0001', 'reason_required', 'suspending needs a reason'
);
select lives_ok(
  $$ select public.suspend_establishment('3a000000-0000-4000-8000-000000000001', 'Denúncia em análise') $$,
  'the admin suspends it with a reason'
);
select tests.act_as_anon();
select is_empty(
  $$ select * from public.list_public_establishments() where id::text like '3a000000-%' $$,
  'a suspended establishment is gone for visitors'
);
select is_empty($$ select * from public.get_public_establishment('studio-ana') $$, 'even by its web address');
select tests.act_as('30000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select status::text from public.establishments where id = '3a000000-0000-4000-8000-000000000001' $$,
  $$ values ('suspended') $$,
  'the team still reads it and sees it is suspended'
);
select tests.act_as('30000000-0000-4000-8000-000000000001');
select lives_ok(
  $$ select public.reactivate_establishment('3a000000-0000-4000-8000-000000000001') $$,
  'the admin reactivates it'
);
select throws_ok(
  $$ select public.reactivate_establishment('3a000000-0000-4000-8000-000000000001') $$,
  'P0001', 'invalid_status_transition', 'only a suspended establishment is reactivated'
);
select is(
  (select count(*)::int from public.establishments),
  current_setting('tests.establishment_total')::int,
  'the admin reads every establishment (FR-020)'
);

-- An admin who owns an establishment acts on it as admin.
select lives_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000002') $$,
  'the admin approves her own establishment'
);
select tests.act_as_postgres();
select is(
  (select actor_capacity from public.audit_log
   where record_id = '3a000000-0000-4000-8000-000000000002' and new_data ->> 'status' = 'approved'),
  'platform_admin',
  'and the log records it as an admin action'
);

-- The same document in two establishments is accepted and flagged.
select tests.act_as('30000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select owner_names, same_document_count from public.get_establishment_review('3a000000-0000-4000-8000-000000000001') $$,
  $$ values (array['Ana Dona'], 2) $$,
  'the review lists the owners and how many other establishments share the document'
);
select tests.act_as_postgres();
update public.establishments_private
set document_type = 'cnpj', document_number = '10000008000101'
where establishment_id = '3a000000-0000-4000-8000-000000000001';
select tests.act_as('30000000-0000-4000-8000-000000000001');
select is(
  (select same_document_count from public.get_establishment_review('3a000000-0000-4000-8000-000000000001')),
  0,
  'with its own document, nothing is flagged'
);
select tests.act_as('30000000-0000-4000-8000-000000000002');
select is(
  public.establishment_missing_requirements('3a000000-0000-4000-8000-000000000003'),
  '{}'::text[],
  'the owner keeps her own tools on the second establishment'
);

-- ---------------------------------------------------------------------------
-- The owner edits freely while in review, but approving checks again that
-- nothing required is missing (no new review on edit: owner's decision).
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_establishment('30000000-0000-4000-8000-000000000002', 'Ana Terceira', 'salon', '3a000000-0000-4000-8000-000000000004');
select tests.complete_establishment('3a000000-0000-4000-8000-000000000004');
select tests.complete_catalog('3a000000-0000-4000-8000-000000000004');
select tests.set_establishment_status('3a000000-0000-4000-8000-000000000004', 'pending_review');
select tests.act_as('30000000-0000-4000-8000-000000000002');
select lives_ok(
  format('select public.save_establishment_registration(%L, %L, null, gen_random_uuid())',
    '3a000000-0000-4000-8000-000000000004', '{"whatsapp_e164": null}'),
  'the owner can still edit while in review'
);
select tests.act_as('30000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.approve_establishment('3a000000-0000-4000-8000-000000000004') $$,
  'P0001', 'establishment_incomplete', 'the admin cannot approve it with a required field missing'
);
select is(
  tests.error_detail($$ select public.approve_establishment('3a000000-0000-4000-8000-000000000004') $$),
  'whatsapp',
  'and the refusal says what is missing'
);
-- Spec 004 (FR-060): the catalog counts too, checked again on approval.
select tests.act_as_postgres();
update public.catalog_photos set deleted_at = now()
where establishment_id = '3a000000-0000-4000-8000-000000000004' and kind = 'cover';
select tests.act_as('30000000-0000-4000-8000-000000000001');
select is(
  tests.error_detail($$ select public.approve_establishment('3a000000-0000-4000-8000-000000000004') $$),
  'whatsapp,cover',
  'a cover removed while in review is also missing on approval'
);

select * from finish();
rollback;
