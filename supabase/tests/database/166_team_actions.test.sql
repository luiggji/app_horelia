-- The team actions of the owner (spec 009, M2; research R6, R7; FR-010,
-- FR-017, FR-018, FR-024, SC-007): who does a service with an inactive
-- record, a record of another salon and a deleted service, all or nothing;
-- the order of the team with an incomplete, repeated or foreign list; "Eu
-- também atendo" at the limit, already linked and in the Botão plan; the
-- last owner deactivated as a professional stays owner; the limit of the
-- plan on adding and on activating again.
begin;

select plan(26);

select tests.create_user('dona@a166.test', 'Dona A', '16600000-0000-4000-8000-00000000000a');
select tests.create_user('gerente@a166.test', 'Gerente A', '16600000-0000-4000-8000-0000000000a1');
select tests.create_user('dona@b166.test', 'Dona B', '16600000-0000-4000-8000-00000000000b');
select tests.create_user('dona@c166.test', 'Dona C', '16600000-0000-4000-8000-00000000000c');
select tests.create_agenda_salon('16600000-0000-4000-8000-00000000000a', '166a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('16600000-0000-4000-8000-00000000000b', '166a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.add_member('166a0000-0000-4000-8000-00000000000a', '16600000-0000-4000-8000-0000000000a1', 'manager');
-- C: a new salon in the Botão plan, with nobody in the team yet.
select tests.create_establishment('16600000-0000-4000-8000-00000000000c', 'Salão C', 'salon', '166a0000-0000-4000-8000-00000000000c');
insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
values ('166a0000-0000-4000-8000-00000000000c', 2, '09:00', '18:00');

select set_config('test.a', '166a0000-0000-4000-8000-00000000000a', true);
select set_config('test.b', '166a0000-0000-4000-8000-00000000000b', true);
select set_config('test.c', '166a0000-0000-4000-8000-00000000000c', true);
select set_config('test.escova', tests.ref('166a0000-0000-4000-8000-00000000000a', 'escova')::text, true);
select set_config('test.ana', tests.ref('166a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.juliana', tests.ref('166a0000-0000-4000-8000-00000000000a', 'juliana')::text, true);
select set_config('test.bianca', tests.ref('166a0000-0000-4000-8000-00000000000a', 'bianca')::text, true);
select set_config('test.ana_b', tests.ref('166a0000-0000-4000-8000-00000000000b', 'ana')::text, true);
select tests.add_service(current_setting('test.a')::uuid, 'cabelo-corte', 'Corte', 7000, 45, tests.ref(current_setting('test.a')::uuid, 'excluido'), 'deleted');
update public.staff_members set active = false where id = current_setting('test.juliana')::uuid;

create function pg_temp.escova_staff() returns uuid[] language sql as $$
  select coalesce(array_agg(staff_member_id order by staff_member_id), '{}') from public.staff_services
  where service_id = current_setting('test.escova')::uuid $$;

-- ===========================================================================
-- 1. set_service_staff
-- ===========================================================================
select tests.act_as('16600000-0000-4000-8000-00000000000a');
select lives_ok(
  $$ select public.set_service_staff(current_setting('test.escova')::uuid, array[current_setting('test.bianca')::uuid]) $$,
  'the owner sets who does the escova'
);
select tests.act_as_postgres();
select is(pg_temp.escova_staff(), array[current_setting('test.bianca')::uuid], 'the whole list is replaced');
select tests.act_as('16600000-0000-4000-8000-00000000000a');
select throws_ok(
  $$ select public.set_service_staff(current_setting('test.escova')::uuid,
       array[current_setting('test.ana')::uuid, current_setting('test.juliana')::uuid]) $$,
  'staff_member_inactive', 'an inactive record is refused'
);
select throws_ok(
  $$ select public.set_service_staff(current_setting('test.escova')::uuid,
       array[current_setting('test.ana')::uuid, current_setting('test.ana_b')::uuid]) $$,
  'staff_service_mismatch', 'a record of another salon is refused'
);
select tests.act_as_postgres();
select is(pg_temp.escova_staff(), array[current_setting('test.bianca')::uuid], 'a refusal writes nothing, not even half');
select tests.act_as('16600000-0000-4000-8000-00000000000a');
select throws_ok(
  $$ select public.set_service_staff(tests.ref(current_setting('test.a')::uuid, 'excluido'), array[current_setting('test.ana')::uuid]) $$,
  'service_deleted', 'a deleted service is refused'
);
select lives_ok(
  $$ select public.set_service_staff(current_setting('test.escova')::uuid, '{}') $$,
  'an empty list leaves the service with nobody'
);
select tests.act_as_postgres();
select is(pg_temp.escova_staff(), '{}'::uuid[], 'nobody does the escova now');
select tests.act_as('16600000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.set_service_staff(current_setting('test.escova')::uuid, array[current_setting('test.ana')::uuid]) $$,
  '42501', 'forbidden', 'the manager is refused'
);
select tests.act_as('16600000-0000-4000-8000-00000000000b');
select throws_ok(
  $$ select public.set_service_staff(current_setting('test.escova')::uuid, array[current_setting('test.ana_b')::uuid]) $$,
  'P0002', 'not_found', 'the owner of another salon gets not_found'
);

-- ===========================================================================
-- 2. reorder_staff_members
-- ===========================================================================
select tests.act_as('16600000-0000-4000-8000-00000000000a');
select lives_ok(
  $$ select public.reorder_staff_members(current_setting('test.a')::uuid,
       array[current_setting('test.bianca')::uuid, current_setting('test.juliana')::uuid, current_setting('test.ana')::uuid]) $$,
  'the owner orders the whole team, the inactive record included'
);
select is(
  (select array_agg(display_name order by position) from public.staff_members where establishment_id = current_setting('test.a')::uuid),
  array['Bianca', 'Juliana', 'Ana Paula'], 'the new order is kept'
);
select throws_ok(
  $$ select public.reorder_staff_members(current_setting('test.a')::uuid,
       array[current_setting('test.bianca')::uuid, current_setting('test.ana')::uuid]) $$,
  'invalid_order', 'an incomplete list is refused'
);
select throws_ok(
  $$ select public.reorder_staff_members(current_setting('test.a')::uuid,
       array[current_setting('test.bianca')::uuid, current_setting('test.bianca')::uuid, current_setting('test.ana')::uuid]) $$,
  'invalid_order', 'a repeated record is refused'
);
select throws_ok(
  $$ select public.reorder_staff_members(current_setting('test.a')::uuid,
       array[current_setting('test.bianca')::uuid, current_setting('test.ana_b')::uuid, current_setting('test.ana')::uuid]) $$,
  'invalid_order', 'a record of another salon is refused'
);

-- ===========================================================================
-- 3. add_me_as_staff_member and the limit of the plan
-- ===========================================================================
select tests.act_as_postgres();
select tests.set_plan(current_setting('test.a')::uuid, 'flor');
-- Flor allows 3; Ana and Bianca are active, Juliana is not.
select tests.act_as('16600000-0000-4000-8000-00000000000a');
select set_config('test.me', public.add_me_as_staff_member(current_setting('test.a')::uuid,
  '{"display_name": "Dona A", "role_short": "Cabeleireira"}')::text, true);
select is(
  (select array[profile_id::text, active::text] from public.staff_members where id = current_setting('test.me')::uuid),
  array['16600000-0000-4000-8000-00000000000a', 'true'], 'the record of the owner is born active and linked to her account'
);
select throws_ok(
  $$ select public.add_me_as_staff_member(current_setting('test.a')::uuid, '{"display_name": "Dona A de novo"}') $$,
  'account_already_linked', 'an owner already linked is refused'
);
select throws_ok(
  $$ select public.set_staff_member_active(current_setting('test.juliana')::uuid, true) $$,
  'staff_limit_reached', 'with three active in Flor, activating again is refused'
);
select is(
  tests.error_detail($$ select public.save_staff_member(current_setting('test.a')::uuid, '{"display_name": "Nova"}') $$),
  'buque', 'adding a fourth is refused with the next plan'
);

-- The last owner, deactivated as a professional, stays owner.
select lives_ok(
  $$ select public.set_staff_member_active(current_setting('test.me')::uuid, false) $$,
  'the owner deactivates her own record'
);
select is(
  (select role::text from public.memberships where establishment_id = current_setting('test.a')::uuid
     and profile_id = '16600000-0000-4000-8000-00000000000a'),
  'owner', 'and is still the owner of the salon'
);

-- In Botão (one place) activated, the record of the owner takes the only
-- place (spec 010: the limit holds once the plan is activated).
select tests.act_as_postgres();
select tests.set_plan(current_setting('test.c')::uuid, 'botao');
select tests.act_as('16600000-0000-4000-8000-00000000000c');
select lives_ok(
  $$ select public.add_me_as_staff_member(current_setting('test.c')::uuid, '{"display_name": "Dona C"}') $$,
  'in Botão, the owner adds herself'
);
select is(
  tests.error_message($$ select public.save_staff_member(current_setting('test.c')::uuid, '{"display_name": "Ajudante"}') $$),
  'staff_limit_reached', 'and the only place of Botão is taken'
);
select tests.act_as('16600000-0000-4000-8000-0000000000a1');
select throws_ok(
  $$ select public.add_me_as_staff_member(current_setting('test.a')::uuid, '{"display_name": "Gerente"}') $$,
  '42501', 'forbidden', 'the manager cannot add herself by this action'
);

-- 4. The size of the lists (security review, M2): 201 ids are refused
-- before any work.
select tests.act_as('16600000-0000-4000-8000-00000000000a');
select set_config('test.many', (select array_agg(gen_random_uuid())::text from generate_series(1, 201)), true);
select is(
  array[tests.error_message($$ select public.set_service_staff(current_setting('test.escova')::uuid, current_setting('test.many')::uuid[]) $$),
        tests.error_message($$ select public.set_staff_services(current_setting('test.ana')::uuid, current_setting('test.many')::uuid[]) $$)],
  array['too_many_items', 'too_many_items'], 'who does a service, from either side, takes at most 200 ids'
);
select is(
  array[tests.error_message($$ select public.reorder_staff_members(current_setting('test.a')::uuid, current_setting('test.many')::uuid[]) $$),
        tests.error_message($$ select public.reorder_services(current_setting('test.a')::uuid,
          (select niche_id from public.services where id = current_setting('test.escova')::uuid), current_setting('test.many')::uuid[]) $$),
        tests.error_message($$ select public.reorder_niches(current_setting('test.a')::uuid, current_setting('test.many')::uuid[]) $$),
        tests.error_message($$ select public.reorder_photos(current_setting('test.a')::uuid, 'gallery', current_setting('test.many')::uuid[]) $$)],
  array_fill('invalid_order'::text, array[4]), 'every order takes at most 200 ids'
);

select * from finish();
rollback;
