-- The reads of the salon screens (spec 009, M1; contracts/rpc.md, section 2;
-- policies.md, section 4): each read by role (owner, manager, professional,
-- support with an open access, admin, nobody, another salon, visitor),
-- can_edit and can_manage_time_off decided by the database, the reasons of
-- time off only for who may read them, the professional with her own
-- schedule and time off only, the warnings no_staff and no_schedule, the
-- plan "4 de 3" after a smaller plan, closed and suspended salons read, the
-- color suggestion that passes the same rule as the database, and the owner
-- of salon A refused with not_found in every read of salon B. FR-005 to
-- FR-009, FR-018, FR-019, FR-031, FR-033, FR-035, FR-040, FR-041, FR-047.
begin;

select plan(55);

select tests.create_user('dona@a160.test', 'Dona A', '16000000-0000-4000-8000-00000000000a');
select tests.create_user('dona@b160.test', 'Dona B', '16000000-0000-4000-8000-00000000000b');
select tests.create_user('gerente@a160.test', 'Gerente A', '16000000-0000-4000-8000-0000000000a1');
select tests.create_user('paula@a160.test', 'Paula Dois Salões', '16000000-0000-4000-8000-000000000001');
select tests.create_user('suporte@a160.test', 'Suporte', '16000000-0000-4000-8000-000000000005');
select tests.create_user('admin@a160.test', 'Admin', '16000000-0000-4000-8000-000000000006');
select tests.create_user('ninguem@a160.test', 'Ninguém', '16000000-0000-4000-8000-000000000007');
select tests.create_user('ex@a160.test', 'Ex Profissional', '16000000-0000-4000-8000-000000000008');
select tests.create_agenda_salon('16000000-0000-4000-8000-00000000000a', '160a0000-0000-4000-8000-00000000000a', 'Studio A');
select tests.create_agenda_salon('16000000-0000-4000-8000-00000000000b', '160a0000-0000-4000-8000-00000000000b', 'Espaço B');
select tests.add_member('160a0000-0000-4000-8000-00000000000a', '16000000-0000-4000-8000-0000000000a1', 'manager');
select tests.add_platform_role('16000000-0000-4000-8000-000000000005', 'support');
select tests.add_platform_role('16000000-0000-4000-8000-000000000006', 'admin');
-- Paula is Bianca in A and in B (PER-03).
select tests.link_staff_login(tests.ref('160a0000-0000-4000-8000-00000000000a', 'bianca'), '16000000-0000-4000-8000-000000000001');
select tests.link_staff_login(tests.ref('160a0000-0000-4000-8000-00000000000b', 'bianca'), '16000000-0000-4000-8000-000000000001');
-- Juliana had a login and lost the membership: "sem acesso".
select tests.link_staff_login(tests.ref('160a0000-0000-4000-8000-00000000000a', 'juliana'), '16000000-0000-4000-8000-000000000008');
update public.memberships set status = 'inactive'
where establishment_id = '160a0000-0000-4000-8000-00000000000a' and profile_id = '16000000-0000-4000-8000-000000000008';

select set_config('test.a', '160a0000-0000-4000-8000-00000000000a', true);
select set_config('test.b', '160a0000-0000-4000-8000-00000000000b', true);
select set_config('test.ana', tests.ref('160a0000-0000-4000-8000-00000000000a', 'ana')::text, true);
select set_config('test.juliana', tests.ref('160a0000-0000-4000-8000-00000000000a', 'juliana')::text, true);
select set_config('test.paula', tests.ref('160a0000-0000-4000-8000-00000000000a', 'bianca')::text, true);
select set_config('test.escova', tests.ref('160a0000-0000-4000-8000-00000000000a', 'escova')::text, true);
select set_config('test.escova_b', tests.ref('160a0000-0000-4000-8000-00000000000b', 'escova')::text, true);

-- In A: a service nobody does, one whose only professional has no schedule,
-- a paused one, one taken down by the admin and a deleted one; an option and
-- an add-on on the escova; Ana with a long presentation and a portfolio.
select tests.add_service(current_setting('test.a')::uuid, 'cabelo-coloracao', 'Coloração', 15000, 120, tests.ref(current_setting('test.a')::uuid, 'coloracao'));
select tests.add_service(current_setting('test.a')::uuid, 'unhas-esmaltacao-em-gel', 'Esmaltação em gel', 7000, 60, tests.ref(current_setting('test.a')::uuid, 'gel'));
select tests.add_staff(current_setting('test.a')::uuid, 'Sem Jornada', null, true, tests.ref(current_setting('test.a')::uuid, 'sem_jornada'));
delete from public.work_schedules where staff_member_id = tests.ref(current_setting('test.a')::uuid, 'sem_jornada');
select tests.add_staff_service(tests.ref(current_setting('test.a')::uuid, 'sem_jornada'), tests.ref(current_setting('test.a')::uuid, 'gel'));
select tests.add_service(current_setting('test.a')::uuid, 'unhas-pe-e-mao', 'Pé e mão', 7000, 80, tests.ref(current_setting('test.a')::uuid, 'pausado'), 'paused');
select tests.add_service(current_setting('test.a')::uuid, 'cabelo-corte', 'Corte', 7000, 45, tests.ref(current_setting('test.a')::uuid, 'tirado'));
update public.services set taken_down_at = now(), taken_down_reason = 'Foto de outro salão na descrição'
where id = tests.ref(current_setting('test.a')::uuid, 'tirado');
select tests.add_service(current_setting('test.a')::uuid, 'cabelo-hidratacao-e-tratamento', 'Hidratação', 6000, 40, tests.ref(current_setting('test.a')::uuid, 'excluido'), 'deleted');
insert into public.service_addons (establishment_id, service_id, name, duration_minutes, price_cents, position)
values (current_setting('test.a')::uuid, current_setting('test.escova')::uuid, 'Hidratação rápida', 15, 2000, 1);
update public.staff_members set role_long = 'Cabeleireira e colorista', bio = 'Apaixonada por cachos.'
where id = current_setting('test.ana')::uuid;
insert into public.catalog_photos (establishment_id, kind, staff_member_id, path, width, height, byte_size, title, created_by)
values (current_setting('test.a')::uuid, 'portfolio', current_setting('test.ana')::uuid,
  current_setting('test.a') || '/staff/' || current_setting('test.ana') || '/' || gen_random_uuid() || '.jpg',
  800, 800, 1000, 'Cachos', '16000000-0000-4000-8000-00000000000a');
-- Time off ahead with a reason for Ana and for Paula, and one under way for
-- Juliana (started).
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, all_day, reason, created_by)
values
  (current_setting('test.a')::uuid, current_setting('test.ana')::uuid, 'vacation',
    tests.at(tests.agenda_day(3), '00:00'), tests.at(tests.agenda_day(3) + 2, '00:00'), true, 'viagem',
    '16000000-0000-4000-8000-00000000000a'),
  (current_setting('test.a')::uuid, current_setting('test.paula')::uuid, 'day_off',
    tests.at(tests.agenda_day(4), '00:00'), tests.at(tests.agenda_day(4) + 1, '00:00'), true, 'consulta',
    '16000000-0000-4000-8000-00000000000a'),
  (current_setting('test.a')::uuid, current_setting('test.juliana')::uuid, 'other',
    now() - interval '1 hour', now() + interval '2 days', false, 'curso',
    '16000000-0000-4000-8000-00000000000a');
-- A plan smaller than the active team: four active in Flor (limit 3).
select tests.set_plan(current_setting('test.a')::uuid, 'flor');

-- ===========================================================================
-- 1. Services
-- ===========================================================================
select tests.act_as('16000000-0000-4000-8000-00000000000a');
select set_config('test.r', public.get_salon_services(current_setting('test.a')::uuid)::text, true);
select tests.act_as_postgres();

create function pg_temp.svc(p_id uuid) returns jsonb language sql as $$
  select s from jsonb_array_elements(current_setting('test.r')::jsonb -> 'categories') as c,
    jsonb_array_elements(c -> 'services') as s
  where s ->> 'id' = p_id::text $$;

select is((current_setting('test.r')::jsonb ->> 'can_edit')::boolean, true, 'the owner may edit the services');
select is(
  (select count(*)::int from jsonb_array_elements(current_setting('test.r')::jsonb -> 'categories') as c,
     jsonb_array_elements(c -> 'services') as s),
  6, 'the list has the six live services, paused and taken down included, and never the deleted one'
);
select is(pg_temp.svc(tests.ref(current_setting('test.a')::uuid, 'excluido')), null, 'a deleted service never comes');
select is(pg_temp.svc(tests.ref(current_setting('test.a')::uuid, 'coloracao')) -> 'warnings', '["no_staff"]'::jsonb,
  'a service nobody does carries no_staff');
select is(pg_temp.svc(tests.ref(current_setting('test.a')::uuid, 'gel')) -> 'warnings', '["no_schedule"]'::jsonb,
  'a service whose professional has no schedule carries no_schedule');
select is(pg_temp.svc(current_setting('test.escova')::uuid) -> 'warnings', '[]'::jsonb,
  'a service done by professionals with a schedule has no warning');
select is(pg_temp.svc(tests.ref(current_setting('test.a')::uuid, 'pausado')) ->> 'status', 'paused',
  'a paused service comes with its status');
select is(pg_temp.svc(tests.ref(current_setting('test.a')::uuid, 'tirado')) -> 'taken_down' ->> 'reason',
  'Foto de outro salão na descrição', 'a service taken down comes with the reason of the admin');
select is(
  (select jsonb_agg(x ->> 'display_name' order by x ->> 'display_name')
   from jsonb_array_elements(pg_temp.svc(current_setting('test.escova')::uuid) -> 'staff') as x),
  '["Ana Paula", "Juliana"]'::jsonb, 'each service lists who does it'
);

select tests.act_as('16000000-0000-4000-8000-00000000000a');
select is(
  jsonb_array_length(public.get_salon_services(current_setting('test.a')::uuid, current_setting('test.escova')::uuid) -> 'service' -> 'addons'),
  1, 'with a service id, the whole service comes with its add-ons'
);
select throws_ok(
  $$ select public.get_salon_services(current_setting('test.a')::uuid, current_setting('test.escova_b')::uuid) $$,
  'P0002', 'not_found', 'a service of another salon is not_found in the detail'
);
select throws_ok(
  $$ select public.get_salon_services(current_setting('test.a')::uuid, tests.ref(current_setting('test.a')::uuid, 'excluido')) $$,
  'P0002', 'not_found', 'a deleted service is not_found in the detail'
);

-- ===========================================================================
-- 2. Who reads, and what each one may do
-- ===========================================================================
select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select is((public.get_salon_services(current_setting('test.a')::uuid) ->> 'can_edit')::boolean, false,
  'the manager reads the services and may not edit');
select is((public.get_salon_team(current_setting('test.a')::uuid) ->> 'can_manage_time_off')::boolean, true,
  'the manager manages time off');
select tests.act_as('16000000-0000-4000-8000-000000000001');
select is((public.get_salon_services(current_setting('test.a')::uuid) ->> 'can_edit')::boolean, false,
  'the professional reads the services and may not edit');
select is((public.get_salon_team(current_setting('test.a')::uuid) ->> 'can_manage_time_off')::boolean, true,
  'the professional with login manages her own time off');
select tests.act_as('16000000-0000-4000-8000-000000000005');
select throws_ok($$ select public.get_salon_services(current_setting('test.a')::uuid) $$, 'P0002', 'not_found',
  'support without an open access gets not_found');
select tests.act_as_postgres();
select tests.add_support_access(current_setting('test.a')::uuid, '16000000-0000-4000-8000-000000000005');
select tests.act_as('16000000-0000-4000-8000-000000000005');
select is(
  (select array[(public.get_salon_services(current_setting('test.a')::uuid) ->> 'can_edit')::boolean,
     (public.get_salon_team(current_setting('test.a')::uuid) ->> 'can_manage_time_off')::boolean,
     (public.get_booking_rules(current_setting('test.a')::uuid) ->> 'can_edit')::boolean]),
  array[false, false, false], 'support with an open access reads and edits nothing'
);
select tests.act_as('16000000-0000-4000-8000-000000000006');
select is(
  (select array[(public.get_salon_services(current_setting('test.a')::uuid) ->> 'can_edit')::boolean,
     (public.get_salon_identity(current_setting('test.a')::uuid) ->> 'can_edit')::boolean,
     (public.get_booking_rules(current_setting('test.a')::uuid) ->> 'can_edit')::boolean]),
  array[false, false, false], 'the admin reads with can_edit false'
);
select tests.act_as('16000000-0000-4000-8000-000000000007');
select throws_ok($$ select public.get_salon_team(current_setting('test.a')::uuid) $$, 'P0002', 'not_found',
  'a person with no bond gets not_found');
select throws_ok($$ select public.get_salon_schedule(gen_random_uuid()) $$, 'P0002', 'not_found',
  'an unknown salon is not_found');
select tests.act_as_postgres();
select ok(
  not has_function_privilege('anon', 'public.get_salon_services(uuid, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.get_salon_team(uuid, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.get_salon_schedule(uuid, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.get_salon_identity(uuid)', 'execute')
    and not has_function_privilege('anon', 'public.suggest_accent_color(text)', 'execute')
    and not has_function_privilege('anon', 'public.get_booking_rules(uuid)', 'execute'),
  'a visitor executes none of the reads'
);

-- The owner of B reads nothing of A, by any read.
select tests.act_as('16000000-0000-4000-8000-00000000000b');
select throws_ok($$ select public.get_salon_services(current_setting('test.a')::uuid) $$, 'P0002', 'not_found', 'owner of B: services of A not_found');
select throws_ok($$ select public.get_salon_team(current_setting('test.a')::uuid) $$, 'P0002', 'not_found', 'owner of B: team of A not_found');
select throws_ok($$ select public.get_salon_schedule(current_setting('test.a')::uuid) $$, 'P0002', 'not_found', 'owner of B: schedule of A not_found');
select throws_ok($$ select public.get_salon_identity(current_setting('test.a')::uuid) $$, 'P0002', 'not_found', 'owner of B: identity of A not_found');
select throws_ok($$ select public.get_booking_rules(current_setting('test.a')::uuid) $$, 'P0002', 'not_found', 'owner of B: rules of A not_found');
select throws_ok($$ select public.get_salon_team(current_setting('test.b')::uuid, current_setting('test.ana')::uuid) $$, 'P0002', 'not_found',
  'a record of A asked through B is not_found');

-- ===========================================================================
-- 3. Team
-- ===========================================================================
select tests.act_as('16000000-0000-4000-8000-00000000000a');
select set_config('test.r', public.get_salon_team(current_setting('test.a')::uuid)::text, true);
select tests.act_as_postgres();
create function pg_temp.member(p_id uuid) returns jsonb language sql as $$
  select s from jsonb_array_elements(current_setting('test.r')::jsonb -> 'staff') as s where s ->> 'id' = p_id::text $$;

select is(current_setting('test.r')::jsonb -> 'plan',
  '{"code": "flor", "name": "Flor", "max_active_staff": 3, "active_staff": 4, "next": {"code": "buque", "name": "Buquê", "max_active_staff": 5}}'::jsonb,
  'a smaller plan shows "4 de 3" and the next plan; nobody is deactivated');
select is(
  (select array_agg(pg_temp.member(x) ->> 'access' order by n)
   from unnest(array[current_setting('test.ana')::uuid, current_setting('test.paula')::uuid, current_setting('test.juliana')::uuid]) with ordinality as u (x, n)),
  array['none', 'linked', 'no_access'], 'the login of each record: none, linked and no_access'
);
select is(pg_temp.member(current_setting('test.ana')::uuid) ->> 'bio', 'Apaixonada por cachos.', 'the owner reads the presentation');
select is((pg_temp.member(current_setting('test.ana')::uuid) ->> 'portfolio_count')::int, 1, 'the owner reads the size of the portfolio');

select tests.act_as('16000000-0000-4000-8000-000000000001');
select set_config('test.r', public.get_salon_team(current_setting('test.a')::uuid)::text, true);
select tests.act_as_postgres();
select is(
  array[pg_temp.member(current_setting('test.ana')::uuid) ->> 'bio', pg_temp.member(current_setting('test.ana')::uuid) ->> 'portfolio_count'],
  array[null, null]::text[], 'the professional reads a colleague without presentation and portfolio'
);
select is((pg_temp.member(current_setting('test.paula')::uuid) ->> 'is_me')::boolean, true, 'the professional finds herself');
select is(
  array[(pg_temp.member(current_setting('test.paula')::uuid) ->> 'can_edit_profile')::boolean,
        (pg_temp.member(current_setting('test.ana')::uuid) ->> 'can_edit_profile')::boolean],
  array[true, false], 'the professional edits only her own profile'
);
select tests.act_as('16000000-0000-4000-8000-000000000001');
select is(
  public.get_salon_team(current_setting('test.a')::uuid, current_setting('test.ana')::uuid) -> 'staff' -> 'portfolio',
  'null'::jsonb, 'the professional gets no portfolio of a colleague in the detail'
);
select tests.act_as('16000000-0000-4000-8000-00000000000a');
select is(
  jsonb_array_length(public.get_salon_team(current_setting('test.a')::uuid, current_setting('test.ana')::uuid) -> 'staff' -> 'portfolio'),
  1, 'the owner gets the portfolio of a record in the detail'
);

-- ===========================================================================
-- 4. Hours, time off and their reasons
-- ===========================================================================
select tests.act_as('16000000-0000-4000-8000-00000000000a');
select set_config('test.r', public.get_salon_schedule(current_setting('test.a')::uuid)::text, true);
select tests.act_as_postgres();
select is(current_setting('test.r')::jsonb ->> 'timezone', 'America/Sao_Paulo', 'the schedule carries the time zone of the salon');
select is(
  (select array_agg(x ->> 'reason' order by x ->> 'reason') from jsonb_array_elements(current_setting('test.r')::jsonb -> 'time_off') as x),
  array['consulta', 'curso', 'viagem'], 'the owner reads the reasons of all time off'
);
select is(
  (select x ->> 'started' from jsonb_array_elements(current_setting('test.r')::jsonb -> 'time_off') as x where x ->> 'reason' = 'curso'),
  'true', 'a time off under way is marked as started'
);
select is(
  (select count(distinct extract(year from (x ->> 'date')::date))::int from jsonb_array_elements(current_setting('test.r')::jsonb -> 'holidays') as x),
  2, 'the holidays of this year and the next come'
);
select is(
  (select x -> 'ranges' -> 0 from jsonb_array_elements(current_setting('test.r')::jsonb -> 'work_schedules') as x
   where x ->> 'staff_member_id' = current_setting('test.ana')),
  '{"weekday": 1, "starts_at": "09:00", "ends_at": "12:00"}'::jsonb, 'the schedules come as local HH:MM ranges'
);

select tests.act_as('16000000-0000-4000-8000-0000000000a1');
select is(
  (select count(*)::int from jsonb_array_elements(public.get_salon_schedule(current_setting('test.a')::uuid) -> 'time_off') as x where x ->> 'reason' is not null),
  3, 'the manager reads the reasons'
);
select tests.act_as('16000000-0000-4000-8000-000000000001');
select set_config('test.r', public.get_salon_schedule(current_setting('test.a')::uuid)::text, true);
select tests.act_as_postgres();
select is(
  (select jsonb_agg(x ->> 'reason') from jsonb_array_elements(current_setting('test.r')::jsonb -> 'time_off') as x),
  '["consulta"]'::jsonb, 'the professional reads only her own time off, with its reason'
);
select is(
  (select jsonb_agg(x ->> 'staff_member_id') from jsonb_array_elements(current_setting('test.r')::jsonb -> 'work_schedules') as x),
  jsonb_build_array(current_setting('test.paula')), 'the professional reads only her own schedule'
);
select tests.act_as('16000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.get_salon_schedule(current_setting('test.a')::uuid, current_setting('test.ana')::uuid) $$,
  '42501', 'forbidden', 'the professional cannot ask for the schedule of a colleague'
);
select tests.act_as('16000000-0000-4000-8000-000000000005');
select is(
  (select count(*)::int from jsonb_array_elements(public.get_salon_schedule(current_setting('test.a')::uuid) -> 'time_off') as x where x ->> 'reason' is not null),
  0, 'support reads the time off without the reasons'
);

-- ===========================================================================
-- 5. Identity, color and rules
-- ===========================================================================
select tests.act_as('16000000-0000-4000-8000-00000000000a');
select is(
  (select array[r ->> 'suggested_initials', r -> 'photos' -> 'limits' ->> 'gallery', (r -> 'cover' ->> 'path' is not null)::text]
   from (select public.get_salon_identity(current_setting('test.a')::uuid) as r) as x),
  array['SA', '12', 'true'], 'the identity brings the suggested initials, the limits and the cover'
);
select is(public.suggest_accent_color('#B63B64'), '{"chosen": "#B63B64", "valid": true, "suggested": "#B63B64"}'::jsonb,
  'a color that reads is kept');
select set_config('test.color', public.suggest_accent_color('#e8a0b4')::text, true);
select tests.act_as_postgres();
select ok(
  (select (r ->> 'valid')::boolean = false and private.is_valid_accent_color(r ->> 'suggested')
   from (select current_setting('test.color')::jsonb as r) as x),
  'a light color gets a darker tone that passes the rule of the database'
);
select tests.act_as('16000000-0000-4000-8000-00000000000a');
select throws_ok($$ select public.suggest_accent_color('rosa') $$, 'invalid_accent_color',
  'a color out of #RRGGBB is refused');
select is(
  (select array[r -> 'defaults' ->> 'min_advance_minutes', r -> 'defaults' ->> 'no_preference_enabled',
     r -> 'limits' ->> 'horizon_days', r -> 'rules' ->> 'slot_step_minutes']
   from (select public.get_booking_rules(current_setting('test.a')::uuid) as r) as x),
  array['30', 'true', '[1, 365]', '30'], 'the rules come with the defaults and the limits read from the table'
);
select is(
  (select count(*)::int from jsonb_object_keys(public.get_booking_rules(current_setting('test.a')::uuid) -> 'limits')),
  6, 'every numeric rule has its limits'
);

-- ===========================================================================
-- 6. Closed and suspended salons are read
-- ===========================================================================
select tests.act_as_postgres();
select tests.set_establishment_status(current_setting('test.b')::uuid, 'suspended');
select tests.act_as('16000000-0000-4000-8000-00000000000b');
select is((public.get_salon_services(current_setting('test.b')::uuid) ->> 'can_edit')::boolean, true,
  'a suspended salon is read and still edited by the owner (7A)');
select tests.act_as_postgres();
select tests.set_establishment_status(current_setting('test.b')::uuid, 'closed');
select tests.act_as('16000000-0000-4000-8000-00000000000b');
select is(
  (select array[(public.get_salon_services(current_setting('test.b')::uuid) ->> 'can_edit')::boolean,
     (public.get_salon_team(current_setting('test.b')::uuid) ->> 'can_manage_time_off')::boolean,
     (public.get_salon_identity(current_setting('test.b')::uuid) ->> 'can_edit')::boolean]),
  array[false, false, false], 'a closed salon is read and edited by nobody'
);

select * from finish();
rollback;
