-- The door of the salon (spec 010, M5; US-104, FR-017, FR-019, FR-023 to
-- FR-030, SC-003, SC-005, SC-006; research R3 to R5): a session deleted is
-- refused at the next call; "Sair de todos os lugares" holds at once; the
-- computer of the salon after 8 hours; the second step by role and by
-- switch (Júlia manager in one salon and professional in another); a TOTP
-- of 31 days; the panel below the minimum build; the admin without the
-- second step with its switch on; one function of each of specs 005, 007,
-- 008 and 009, and the policies, behind the same door.
begin;

select plan(42);

select tests.create_user('marta@porta.test', 'Marta Souza', '18500000-0000-4000-8000-000000000001');
select tests.create_user('julia@porta.test', 'Júlia Lima', '18500000-0000-4000-8000-000000000002');
select tests.create_user('carla@porta.test', 'Carla Dias', '18500000-0000-4000-8000-000000000003');
select tests.create_user('dona.b@porta.test', 'Dona B', '18500000-0000-4000-8000-000000000004');
select tests.create_user('adm@porta.test', 'Admin', '18500000-0000-4000-8000-0000000000a1');
select tests.create_user('fora@porta.test', 'De Fora', '18500000-0000-4000-8000-000000000005');
select tests.add_platform_role('18500000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_agenda_salon('18500000-0000-4000-8000-000000000001', '185e0000-0000-4000-8000-000000000001');
select tests.create_agenda_salon('18500000-0000-4000-8000-000000000004', '185e0000-0000-4000-8000-000000000002', 'Espaço B');
select tests.add_member('185e0000-0000-4000-8000-000000000001', '18500000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('185e0000-0000-4000-8000-000000000002', 'ana'), '18500000-0000-4000-8000-000000000002');
select tests.link_staff_login(tests.ref('185e0000-0000-4000-8000-000000000001', 'ana'), '18500000-0000-4000-8000-000000000003');
select tests.add_salon_client('185e0000-0000-4000-8000-000000000001', 'Dona Cida', '+5543998765432', null, '18500000-0000-4000-8000-000000000001');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18500000-0000-4000-8000-000000000001'),
  ('julia', '18500000-0000-4000-8000-000000000002'),
  ('carla', '18500000-0000-4000-8000-000000000003'),
  ('admin', '18500000-0000-4000-8000-0000000000a1'),
  ('fora', '18500000-0000-4000-8000-000000000005'),
  ('a', '185e0000-0000-4000-8000-000000000001'),
  ('b', '185e0000-0000-4000-8000-000000000002'),
  ('s1', '185f0000-0000-4000-8000-000000000001'),
  ('s2', '185f0000-0000-4000-8000-000000000002'),
  ('s3', '185f0000-0000-4000-8000-000000000003'),
  ('s4', '185f0000-0000-4000-8000-000000000004'),
  ('s5', '185f0000-0000-4000-8000-000000000005');
create function pg_temp.agenda(p_salon uuid) returns text language sql as $$
  select tests.error_message(format('select public.get_salon_agenda(%L, current_date)', p_salon));
$$;
grant execute on function pg_temp.agenda(uuid) to public;

-- ---------------------------------------------------------------------------
-- The session (FR-029, research R5)
-- ---------------------------------------------------------------------------

select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s1'));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'a live session opens the agenda');
select is(public.get_my_access(pg_temp.v('a')) ->> 'session', 'ok', 'and the access says so');
select tests.end_session(pg_temp.v('s1'));
select is(pg_temp.agenda(pg_temp.v('a')), 'session_ended', 'a session Auth deleted is refused at the next call');
select is(public.get_my_access(pg_temp.v('a')) ->> 'session', 'ended', 'get_my_access answers instead of refusing');
select is(
  (select count(*)::int from public.clients where establishment_id = pg_temp.v('a')),
  0, 'and the policies let nothing of the salon through'
);

-- "Sair de todos os lugares" holds at once for every session born before.
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s2'));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'another session works');
select public.sign_out_everywhere();
select is(pg_temp.agenda(pg_temp.v('a')), 'session_ended', 'after "Sair de todos os lugares" the same session is over at once');
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s3'));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'a session born after it works');
select tests.act_as_postgres();
select results_eq(
  $$ select actor_id, actor_capacity, establishment_id from public.audit_log where action = 'session.signed_out_everywhere' $$,
  $$ values (pg_temp.v('marta'), 'self', null::uuid) $$,
  'the history has who signed out everywhere'
);

-- The computer of the salon: 8 hours (FR-028).
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s4'));
select ok(
  (public.mark_shared_device_session() ->> 'expires_at')::timestamptz between now() + interval '7 hours 59 minutes' and now() + interval '8 hours 1 minute',
  'the session of the computer of the salon ends in 8 hours'
);
select is(pg_temp.agenda(pg_temp.v('a')), null, 'and works until then');
select tests.act_as_postgres();
update private.shared_device_sessions set started_at = now() - interval '9 hours', expires_at = now() - interval '1 hour'
where session_id = pg_temp.v('s4');
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s4'));
select is(pg_temp.agenda(pg_temp.v('a')), 'session_ended', 'after 8 hours it is over');
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  $$ select public.mark_shared_device_session() $$,
  'P0001', 'invalid_request', 'a token with no session marks nothing'
);

-- ---------------------------------------------------------------------------
-- The build of the panel (R10)
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
update private.app_compatibility set min_build = 10 where app = 'negocios';
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s5'), 'aal1', null, '9');
select is(pg_temp.agenda(pg_temp.v('a')), 'client_outdated', 'a panel older than the minimum build is refused');
select results_eq(
  $$ select x ->> 'client', (x ->> 'min_build')::int from (select public.get_my_access(pg_temp.v('a')) as x) s $$,
  $$ values ('outdated', 10) $$,
  'and told so, with the minimum'
);
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s5'), 'aal1', null, '10');
select is(pg_temp.agenda(pg_temp.v('a')), null, 'the minimum build works');
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s5'));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'without the header (the client app, the tool) it works');
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s5'), 'aal1', null, '9');
select tests.end_session(pg_temp.v('s5'));
select is(pg_temp.agenda(pg_temp.v('a')), 'session_ended', 'an ended session is said before an old panel');
select tests.act_as_postgres();
update private.app_compatibility set min_build = 0 where app = 'negocios';

-- ---------------------------------------------------------------------------
-- The second step, by role and by switch (FR-023, FR-025)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('julia'));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'with the switch off, the manager needs no second step');
select is(public.get_my_access(pg_temp.v('a')) ->> 'second_step', 'ok', 'and the access says ok');
select tests.act_as_postgres();
update private.security_switches set enabled = true where key = 'salon_second_step';
select tests.act_as(pg_temp.v('julia'));
select is(pg_temp.agenda(pg_temp.v('a')), 'second_step_required', 'with it on, the manager needs the second step in salon A');
select is(public.get_my_access(pg_temp.v('a')) ->> 'second_step', 'enroll', 'and has to create it first');
select is(pg_temp.agenda(pg_temp.v('b')), null, 'but not in salon B, where she is a professional');
select is(
  (select jsonb_object_agg(x ->> 'name', x -> 'second_step_needed') from jsonb_array_elements(public.list_my_establishments() -> 'establishments') x),
  '{"Studio Bela Flor": true, "Espaço B": false}'::jsonb,
  'her list says which salon needs it'
);
select tests.act_as_postgres();
insert into auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret)
values (gen_random_uuid(), pg_temp.v('julia'), 'app', 'totp', 'verified', now(), now(), 'segredo');
select tests.act_as(pg_temp.v('julia'));
select is(public.get_my_access(pg_temp.v('a')) ->> 'second_step', 'verify', 'with a factor, she is asked the code');
select tests.act_as_session(pg_temp.v('julia'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'with the second step done, she opens salon A');
select is(public.get_my_access(pg_temp.v('a')) ->> 'second_step', 'ok', 'and the access says ok');
select tests.act_as_session(pg_temp.v('julia'), gen_random_uuid(), 'aal2', tests.totp_amr(31));
select is(pg_temp.agenda(pg_temp.v('a')), 'second_step_required', 'a second step of 31 days is asked again');
select tests.act_as_session(pg_temp.v('julia'), gen_random_uuid(), 'aal2', tests.totp_amr(29));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'one of 29 days still holds');
select tests.act_as(pg_temp.v('carla'));
select is(pg_temp.agenda(pg_temp.v('a')), null, 'the professional needs no second step');

-- One function of each spec, and the policies, behind the same door.
insert into v select 'carla_membership', m.id from public.memberships m where m.profile_id = pg_temp.v('carla');
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid());
select is(
  array[tests.error_message(format('select public.list_salon_reviews(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.list_salon_clients(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.get_salon_team(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.list_team_access(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.get_establishment_registration(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.deactivate_membership(%L)', pg_temp.v('carla_membership')))],
  array['second_step_required', 'second_step_required', 'second_step_required', 'second_step_required',
    'second_step_required', 'second_step_required'],
  'specs 007, 008, 009 and 010 and the team of spec 001 ask the owner for the second step'
);
select is(
  (select count(*)::int from public.clients where establishment_id = pg_temp.v('a')),
  0, 'the policies let nothing through without it'
);
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
select is(
  (select count(*)::int from public.clients where establishment_id = pg_temp.v('a')),
  1, 'with it, the owner reads her clients'
);
select is(
  array[tests.error_message(format('select public.list_salon_reviews(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.list_salon_clients(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.get_salon_team(%L)', pg_temp.v('a')))],
  array[null, null, null]::text[],
  'and opens every screen'
);
select tests.act_as(pg_temp.v('carla'));
select is(
  array[tests.error_message(format('select public.get_salon_team(%L)', pg_temp.v('a'))),
        tests.error_message(format('select public.list_salon_reviews(%L)', pg_temp.v('a')))],
  array[null, null]::text[],
  'the professional opens her screens without it'
);

-- ---------------------------------------------------------------------------
-- get_my_access never refuses by these states; outsiders are not found
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('fora'));
select throws_ok(
  format('select public.get_my_access(%L)', pg_temp.v('a')),
  'P0002', 'not_found', 'whoever was never of the team: not found'
);
select tests.act_as_postgres();
update public.memberships set status = 'inactive' where profile_id = pg_temp.v('carla') and establishment_id = pg_temp.v('a');
select tests.act_as(pg_temp.v('carla'));
select results_eq(
  $$ select x ->> 'role', (x ->> 'active')::boolean, x ->> 'establishment_status' from (select public.get_my_access(pg_temp.v('a')) as x) s $$,
  $$ values ('professional', false, 'approved') $$,
  'whoever lost the access is told so (FR-019)'
);
select is(pg_temp.agenda(pg_temp.v('a')), 'forbidden', 'and is out at the next call');

-- ---------------------------------------------------------------------------
-- The admin (FR-027)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('admin'));
select lives_ok(
  $$ select * from public.admin_create_establishment_draft('Salão Teste', 'salon', 'nova@porta.test') $$,
  'with its switch off, the admin acts without the second step'
);
select tests.act_as_postgres();
update private.security_switches set enabled = true where key = 'admin_second_step';
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  $$ select * from public.admin_create_establishment_draft('Salão Teste 2', 'salon', 'nova2@porta.test') $$,
  '42501', null, 'with it on, the admin without the second step is refused'
);
select tests.act_as_session(pg_temp.v('admin'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
select lives_ok(
  $$ select * from public.admin_create_establishment_draft('Salão Teste 3', 'salon', 'nova3@porta.test') $$,
  'with the second step, the admin acts'
);
select ok(
  has_function_privilege('authenticated', 'public.get_my_access(uuid)', 'execute')
    and has_function_privilege('authenticated', 'public.sign_out_everywhere()', 'execute')
    and has_function_privilege('authenticated', 'public.mark_shared_device_session()', 'execute')
    and not has_function_privilege('anon', 'public.get_my_access(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.salon_gate(uuid)', 'execute')
    and not has_function_privilege('authenticated', 'private.session_is_live()', 'execute'),
  'the door is for signed-in people; its pieces for nobody'
);

select * from finish();
rollback;
