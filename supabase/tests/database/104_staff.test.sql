-- The team of a salon (spec 004, US-022, FR-013, FR-014, FR-020, FR-021):
-- records with and without an account, what each one does, the profile the
-- professional edits herself, and one record per salon for whoever works in
-- two.
begin;

select plan(30);

select tests.create_user('ana@a.test', 'Ana Dona', '14000000-0000-4000-8000-0000000000a1');
select tests.create_user('mia@a.test', 'Mia Gerente', '14000000-0000-4000-8000-0000000000a2');
select tests.create_user('pri@ab.test', 'Pri Profissional', '14000000-0000-4000-8000-0000000000a3');
select tests.create_user('lia@a.test', 'Lia Desativada', '14000000-0000-4000-8000-0000000000a4');
select tests.create_user('bob@b.test', 'Bob Dono B', '14000000-0000-4000-8000-0000000000a5');
select tests.create_establishment('14000000-0000-4000-8000-0000000000a1', 'Salao A', 'salon', '14000000-0000-4000-8000-0000000000e1');
select tests.create_establishment('14000000-0000-4000-8000-0000000000a5', 'Salao B', 'salon', '14000000-0000-4000-8000-0000000000e2');
select tests.set_plan('14000000-0000-4000-8000-0000000000e1', 'jardim');
select tests.set_plan('14000000-0000-4000-8000-0000000000e2', 'jardim');
select tests.add_member('14000000-0000-4000-8000-0000000000e1', '14000000-0000-4000-8000-0000000000a2', 'manager');
select tests.add_member('14000000-0000-4000-8000-0000000000e1', '14000000-0000-4000-8000-0000000000a3', 'professional');
select tests.add_member('14000000-0000-4000-8000-0000000000e2', '14000000-0000-4000-8000-0000000000a3', 'professional');
select tests.add_member('14000000-0000-4000-8000-0000000000e1', '14000000-0000-4000-8000-0000000000a4', 'professional', 'inactive');
select tests.add_staff('14000000-0000-4000-8000-0000000000e1', 'Pri', '14000000-0000-4000-8000-0000000000a3', true, '14000000-0000-4000-8000-00000000f0a1');
select tests.add_staff('14000000-0000-4000-8000-0000000000e2', 'Pri', '14000000-0000-4000-8000-0000000000a3', true, '14000000-0000-4000-8000-00000000f0b1');
select tests.add_staff('14000000-0000-4000-8000-0000000000e1', 'Lia', '14000000-0000-4000-8000-0000000000a4', true, '14000000-0000-4000-8000-00000000f0a2');
select tests.add_service('14000000-0000-4000-8000-0000000000e1', 'cabelo-corte', 'Corte', 9000, 60, '14000000-0000-4000-8000-0000000005a1');
select tests.add_service('14000000-0000-4000-8000-0000000000e1', 'cabelo-escova', 'Escova', 7000, 45, '14000000-0000-4000-8000-0000000005a2');
select tests.add_service('14000000-0000-4000-8000-0000000000e1', 'unhas-manicure', 'Manicure', 4000, 40, '14000000-0000-4000-8000-0000000005a3', 'deleted');
select tests.add_service('14000000-0000-4000-8000-0000000000e2', 'cabelo-corte', 'Corte B', 9000, 60, '14000000-0000-4000-8000-0000000005b1');

-- A record without an account (scenario 1).
select tests.act_as('14000000-0000-4000-8000-0000000000a1');
select lives_ok(
  $$ select public.save_staff_member('14000000-0000-4000-8000-0000000000e1',
       '{"id": "14000000-0000-4000-8000-00000000f0a3", "display_name": "Joana", "role_short": "Cabeleireira · cor"}') $$,
  'the owner adds a professional without an account'
);
select results_eq(
  $$ select active, profile_id is null, position from public.staff_members where id = '14000000-0000-4000-8000-00000000f0a3' $$,
  $$ values (true, true, 3) $$,
  'she is active, with no account, at the end of the team'
);
select lives_ok(
  $$ select public.save_staff_member('14000000-0000-4000-8000-0000000000e1',
       '{"id": "14000000-0000-4000-8000-00000000f0a3", "display_name": "Joana", "bio": "Cor e cachos."}') $$,
  'saving the same record again'
);
select is(
  (select count(*)::int from public.staff_members where establishment_id = '14000000-0000-4000-8000-0000000000e1'),
  3,
  'saving again with the same id does not duplicate'
);
select throws_ok(
  $$ select public.save_staff_member('14000000-0000-4000-8000-0000000000e1', '{"display_name": "J"}') $$,
  'P0001', 'invalid_display_name', 'the display name has 2 to 40 characters'
);
select throws_ok(
  format('select public.save_staff_member(%L, %L)', '14000000-0000-4000-8000-0000000000e1',
    jsonb_build_object('display_name', 'Longa', 'role_short', repeat('a', 41))),
  'P0001', 'text_too_long', 'a short specialty over 40 characters is refused'
);

-- What she does (scenario 2).
select lives_ok(
  $$ select public.set_staff_services('14000000-0000-4000-8000-00000000f0a3',
       array['14000000-0000-4000-8000-0000000005a1', '14000000-0000-4000-8000-0000000005a2']::uuid[]) $$,
  'the owner marks the services she does'
);
select is(
  (select count(*)::int from public.staff_services where staff_member_id = '14000000-0000-4000-8000-00000000f0a3'),
  2,
  'both services are kept'
);
select throws_ok(
  $$ select public.set_staff_services('14000000-0000-4000-8000-00000000f0a3', array['14000000-0000-4000-8000-0000000005a3']::uuid[]) $$,
  'P0001', 'staff_service_mismatch', 'a deleted service is refused'
);
select throws_ok(
  $$ select public.set_staff_services('14000000-0000-4000-8000-00000000f0a3', array['14000000-0000-4000-8000-0000000005b1']::uuid[]) $$,
  'P0001', 'staff_service_mismatch', 'a service of another salon is refused'
);
select public.set_service_status('14000000-0000-4000-8000-0000000005a2', 'paused');
select public.set_service_status('14000000-0000-4000-8000-0000000005a1', 'deleted');
select results_eq(
  $$ select service_id from public.staff_services where staff_member_id = '14000000-0000-4000-8000-00000000f0a3' $$,
  $$ values ('14000000-0000-4000-8000-0000000005a2'::uuid) $$,
  'a deleted service leaves "who does what", a paused one stays'
);

-- The professional with login edits only her own profile (scenario 9).
select tests.act_as('14000000-0000-4000-8000-0000000000a3');
select lives_ok(
  $$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0a1', '{"role_short": "Cachos", "bio": "Especialista em cachos."}') $$,
  'the professional edits her own profile'
);
select is(
  (select role_short from public.staff_members where id = '14000000-0000-4000-8000-00000000f0a1'),
  'Cachos',
  'with no approval of the owner'
);
select throws_ok(
  $$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0a3', '{"bio": "Outra"}') $$,
  '42501', null, 'she cannot edit the profile of another professional'
);
select throws_ok(
  $$ select public.set_staff_services('14000000-0000-4000-8000-00000000f0a1', '{}'::uuid[]) $$,
  '42501', null, 'nor change the services she does'
);
select throws_ok(
  $$ select public.save_staff_member('14000000-0000-4000-8000-0000000000e1', '{"display_name": "Nova"}') $$,
  '42501', null, 'nor add a professional'
);
select tests.act_as('14000000-0000-4000-8000-0000000000a2');
select throws_ok(
  $$ select public.save_staff_member('14000000-0000-4000-8000-0000000000e1', '{"display_name": "Nova"}') $$,
  '42501', null, 'the manager cannot add a professional'
);
select tests.act_as('14000000-0000-4000-8000-0000000000a4');
select throws_ok(
  $$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0a2', '{"bio": "Voltei"}') $$,
  '42501', null, 'with the membership deactivated, she no longer edits her own profile'
);
select is_empty($$ select * from private.my_staff_member_ids() $$, 'nor is she a professional with login');

-- Deactivate (scenario 8): the record stays.
select tests.act_as('14000000-0000-4000-8000-0000000000a1');
select lives_ok(
  $$ select public.set_staff_member_active('14000000-0000-4000-8000-00000000f0a3', false) $$,
  'the owner deactivates a professional'
);
select tests.act_as_postgres();
select results_eq(
  $$ select action, actor_capacity from public.audit_log
     where record_id = '14000000-0000-4000-8000-00000000f0a3' order by action $$,
  $$ values ('staff_member.activated', 'owner'), ('staff_member.deactivated', 'owner') $$,
  'creating active and deactivating are logged once each, by the owner'
);

-- A deactivated record gives no self-service right (finding 9b).
select tests.act_as_postgres();
update public.staff_members set active = false where id = '14000000-0000-4000-8000-00000000f0b1';
select tests.act_as('14000000-0000-4000-8000-0000000000a3');
select throws_ok(
  $$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0b1', '{"bio": "Ainda aqui"}') $$,
  '42501', null, 'a deactivated professional no longer edits her own profile'
);
select results_eq(
  $$ select * from private.my_staff_member_ids() $$,
  $$ values ('14000000-0000-4000-8000-00000000f0a1'::uuid) $$,
  'and that record is no longer hers to act on'
);
select tests.act_as_postgres();
update public.staff_members set active = true where id = '14000000-0000-4000-8000-00000000f0b1';

-- One record per salon for whoever works in two (scenario 10).
select tests.act_as('14000000-0000-4000-8000-0000000000a3');
select results_eq(
  $$ select * from private.my_staff_member_ids() order by 1 $$,
  $$ values ('14000000-0000-4000-8000-00000000f0a1'::uuid), ('14000000-0000-4000-8000-00000000f0b1'::uuid) $$,
  'the professional of both salons has one record in each'
);
select tests.act_as('14000000-0000-4000-8000-0000000000a5');
select is_empty(
  $$ select * from public.staff_members where establishment_id = '14000000-0000-4000-8000-0000000000e1' $$,
  'the owner of B does not see the record that A has of her'
);
select tests.act_as('14000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ update public.staff_members set display_name = 'Mudou' $$,
  '42501', null, 'nobody edits a record directly'
);

-- No harmonization nor injectable term in the public profile of a
-- professional (FR-001; security re-check, finding D).
select tests.act_as('14000000-0000-4000-8000-0000000000a3');
select throws_ok(
  $$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0a1', '{"role_short": "Harmonização facial"}') $$,
  'P0001', 'vetoed_term', 'the professional cannot call herself what Horélia does not offer'
);
select is(
  tests.error_detail($$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0a1', '{"bio": "Faço b.o.t.o.x e preenchimento"}') $$),
  'bio', 'the refusal names the field'
);
select tests.act_as('14000000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.save_staff_member('14000000-0000-4000-8000-0000000000e1',
       '{"display_name": "Nova", "role_long": "Especialista em hamonizacao"}') $$,
  'P0001', 'vetoed_term', 'nor does the owner, misspelled'
);
select lives_ok(
  $$ select public.update_staff_profile('14000000-0000-4000-8000-00000000f0a1',
       '{"role_short": "Visagista", "bio": "Cortes que harmonizam com o rosto; botox capilar e peeling enzimático."}') $$,
  'a profile in the words of the salon is accepted'
);

select * from finish();
rollback;
