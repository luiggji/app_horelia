-- Devices that receive push (spec 006, M1; US-062; FR-019, FR-022, FR-023,
-- FR-024, FR-046; research R4, R5, R13): one code belongs to one account at
-- a time, no API role reads the codes, and one account never touches the
-- devices of another one. Isolation is between accounts (no establishment).
begin;

select plan(40);

select tests.create_client('maria@aparelhos.test', 'Maria Aparelhos', '+5543990000141', '14000000-0000-4000-8000-000000000001');
select tests.create_client('joana@aparelhos.test', 'Joana Aparelhos', '+5543990000142', '14000000-0000-4000-8000-000000000002');
select tests.create_client('lia@aparelhos.test', 'Lia Aparelhos', '+5543990000143', '14000000-0000-4000-8000-000000000003');

create temp table r (label text primary key, device_id uuid) on commit drop;
grant all on r to authenticated, service_role;

-- ---------------------------------------------------------------------------
-- Register: the same code keeps its id in the same account
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000001');
insert into r select 'a1', (public.register_push_device('codigo-falso-000000-a1', 'stg', '0.1.0+1') ->> 'device_id')::uuid;
select isnt((select device_id from r where label = 'a1'), null, 'registering returns the device id');
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.register_push_device('codigo-falso-000000-a1', 'stg', '0.1.0+1')) as k),
  array['device_id'],
  'the answer has only the device id, never the code'
);
select tests.act_as_postgres();
update public.push_devices set last_seen_at = now() - interval '3 days' where token = 'codigo-falso-000000-a1';
select tests.act_as('14000000-0000-4000-8000-000000000001');
insert into r select 'a1b', (public.register_push_device('codigo-falso-000000-a1', 'prod', '0.2.0+5') ->> 'device_id')::uuid;
select tests.act_as_postgres();
select is((select device_id from r where label = 'a1b'), (select device_id from r where label = 'a1'),
  'the same code again in the same account keeps the id');
select results_eq(
  $$ select app_flavor, app_version, last_seen_at > now() - interval '1 minute', count(*) over ()::int
     from public.push_devices where token = 'codigo-falso-000000-a1' $$,
  $$ values ('prod', '0.2.0+5', true, 1) $$,
  'and updates the flavor, the version and the last opening, in one row'
);

-- ---------------------------------------------------------------------------
-- The same code by another active account stays with its account (audit
-- F105; FR-019 changed): refused with push_token_taken
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000002');
select throws_ok($$ select public.register_push_device('codigo-falso-000000-a1', 'stg') $$, 'P0001', 'push_token_taken',
  'the code of another active account is refused');
select tests.act_as_postgres();
select results_eq(
  $$ select profile_id, id from public.push_devices where token = 'codigo-falso-000000-a1' $$,
  format($$ values (%L::uuid, %L::uuid) $$, '14000000-0000-4000-8000-000000000001', (select device_id from r where label = 'a1b')),
  'the code stays with its account, with its id'
);
-- Her own code: the first account signed out and the phone got a new one.
delete from public.push_devices where token = 'codigo-falso-000000-a1';
select tests.act_as('14000000-0000-4000-8000-000000000002');
insert into r select 'b1', (public.register_push_device('codigo-falso-000000-a1', 'stg') ->> 'device_id')::uuid;
select isnt((select device_id from r where label = 'b1'), (select device_id from r where label = 'a1'),
  'a code no longer of anyone is hers, with a new id');
select tests.act_as_postgres();
select is((select count(*)::int from public.push_devices where profile_id = '14000000-0000-4000-8000-000000000001'), 0,
  'the first account has no device left');

-- Forgetting by the old id (a late answer of Firebase about the first
-- account) never touches the row that moved to the new account.
grant select on r to service_role;
set local role service_role;
select public.forget_push_device((select device_id from r where label = 'a1'));
reset role;
select is(
  (select profile_id from public.push_devices where token = 'codigo-falso-000000-a1'),
  '14000000-0000-4000-8000-000000000002'::uuid,
  'forget_push_device with the old id keeps the row of the new account'
);

-- ---------------------------------------------------------------------------
-- Refusals
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000001');
select throws_ok($$ select public.register_push_device('', 'stg') $$, 'P0001', 'invalid_push_token', 'an empty code is refused');
select throws_ok($$ select public.register_push_device('   ', 'stg') $$, 'P0001', 'invalid_push_token', 'a blank code is refused');
select throws_ok($$ select public.register_push_device(null, 'stg') $$, 'P0001', 'invalid_push_token', 'a missing code is refused');
select throws_ok(
  format('select public.register_push_device(%L, %L)', repeat('x', 4097), 'stg'),
  'P0001', 'invalid_push_token', 'a code of 4097 characters is refused'
);
select lives_ok(
  format('select public.register_push_device(%L, %L)', repeat('y', 4096), 'stg'),
  'a code of 4096 characters is accepted'
);
select throws_ok($$ select public.register_push_device('codigo-falso-000000-x', 'beta') $$, 'P0001', 'invalid_push_flavor',
  'an unknown flavor is refused');
-- The format of a Firebase code (security review, finding 2): letters,
-- digits, '_', '-' and ':', from 20 to 4096 characters.
select throws_ok($$ select public.register_push_device('codigo com espaco 0000000', 'stg') $$, 'P0001', 'invalid_push_token',
  'a code with spaces is refused');
select throws_ok($$ select public.register_push_device(' codigo-falso-000000-pad ', 'stg') $$, 'P0001', 'invalid_push_token',
  'a code padded with spaces is refused');
select throws_ok($$ select public.register_push_device(E'codigo-falso-000000\nlinha2', 'stg') $$, 'P0001', 'invalid_push_token',
  'a code with a line break is refused');
select throws_ok($$ select public.register_push_device(E'codigo-falso-000000\x01ctl', 'stg') $$, 'P0001', 'invalid_push_token',
  'a code with a control character is refused');
select throws_ok($$ select public.register_push_device('codigo-falso-000000<script>', 'stg') $$, 'P0001', 'invalid_push_token',
  'a code with markup is refused');
select throws_ok($$ select public.register_push_device('curto-0000', 'stg') $$, 'P0001', 'invalid_push_token',
  'a code shorter than 20 characters is refused');
select lives_ok($$ select public.register_push_device('fAbC_dEf-123:APA91bH_falso-000000', 'stg') $$,
  'a code in the Firebase format (letters, digits, _, - and :) is accepted');
select public.register_push_device('codigo-falso-000000-ver1', 'stg', E'0.1.0+1 <b>\n');
select public.register_push_device('codigo-falso-000000-ver2', 'stg', '0.2.0-beta.1+15');
select public.register_push_device('codigo-falso-000000-ver3', 'stg', repeat('9', 33));
select tests.act_as_postgres();
select results_eq(
  $$ select right(token, 4), app_version from public.push_devices where token like 'codigo-falso-000000-ver%' order by token $$,
  $$ values ('ver1', null::text), ('ver2', '0.2.0-beta.1+15'), ('ver3', null) $$,
  'an app version outside the format (markup, line break, more than 32 characters) is kept as null'
);
select tests.act_as('14000000-0000-4000-8000-000000000001');
select tests.act_as_anon();
select throws_ok($$ select public.register_push_device('codigo-falso-000000-anon', 'stg') $$, '42501', null,
  'a visitor cannot register');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Up to 10 devices per account: the 11th deletes the oldest
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000003');
select public.register_push_device('codigo-falso-000000-lia-' || i, 'prod') from generate_series(1, 10) as i;
select tests.act_as_postgres();
update public.push_devices set last_seen_at = now() - make_interval(days => 20 - (substring(token from 25))::int)
where profile_id = '14000000-0000-4000-8000-000000000003';
select tests.act_as('14000000-0000-4000-8000-000000000003');
select public.register_push_device('codigo-falso-000000-lia-11', 'prod');
select tests.act_as_postgres();
select is((select count(*)::int from public.push_devices where profile_id = '14000000-0000-4000-8000-000000000003'), 10,
  'an account keeps at most 10 devices');
select results_eq(
  $$ select exists (select 1 from public.push_devices where token = 'codigo-falso-000000-lia-1'),
            exists (select 1 from public.push_devices where token = 'codigo-falso-000000-lia-11') $$,
  $$ values (false, true) $$,
  'the 11th deletes the one not seen for longest and keeps the new one'
);

-- ---------------------------------------------------------------------------
-- Unregister: only a device of her own, and it says nothing about others
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000001');
insert into r select 'a2', (public.register_push_device('codigo-falso-000000-a2', 'stg') ->> 'device_id')::uuid;
select tests.act_as('14000000-0000-4000-8000-000000000002');
select lives_ok(
  format('select public.unregister_push_device(%L)', (select device_id from r where label = 'a2')),
  'another account calling unregister on her device gets no error'
);
select lives_ok(
  $$ select public.unregister_push_device('14000000-0000-4000-8000-0000000000ff') $$,
  'nor for a device that does not exist (no not_found, nothing revealed)'
);
select tests.act_as_postgres();
select ok(exists (select 1 from public.push_devices where token = 'codigo-falso-000000-a2'),
  'and the device of the first account is still there');
select tests.act_as('14000000-0000-4000-8000-000000000001');
select public.unregister_push_device((select device_id from r where label = 'a2'));
select tests.act_as_postgres();
select ok(not exists (select 1 from public.push_devices where token = 'codigo-falso-000000-a2'),
  'the owner of the device unregisters it');

-- ---------------------------------------------------------------------------
-- No API role reads the table (FR-023)
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000002');
select throws_ok($$ select token from public.push_devices $$, '42501', null, 'an account cannot read the codes, not even hers');
select throws_ok($$ select count(*) from public.push_devices $$, '42501', null, 'nor count the devices');
select throws_ok($$ delete from public.push_devices $$, '42501', null, 'nor delete them directly');
select throws_ok(
  format('select public.forget_push_device(%L)', (select device_id from r where label = 'b1')),
  '42501', null, 'forget_push_device is for the service role only'
);
select tests.act_as_anon();
select throws_ok($$ select token from public.push_devices $$, '42501', null, 'a visitor cannot read the codes');
select tests.act_as_postgres();

set local role service_role;
select public.forget_push_device((select device_id from r where label = 'b1'));
reset role;
select ok(not exists (select 1 from public.push_devices where token = 'codigo-falso-000000-a1'),
  'the service role forgets a device Firebase no longer knows');

-- ---------------------------------------------------------------------------
-- A deleted account: no registration, but unregistering works (FR-024)
-- ---------------------------------------------------------------------------
select tests.act_as('14000000-0000-4000-8000-000000000002');
insert into r select 'b2', (public.register_push_device('codigo-falso-000000-b2', 'stg') ->> 'device_id')::uuid;
select tests.act_as_postgres();
select private.erase_account('14000000-0000-4000-8000-000000000002', 'admin');
select tests.act_as('14000000-0000-4000-8000-000000000002');
select throws_ok($$ select public.register_push_device('codigo-falso-000000-b3', 'stg') $$, 'P0001', 'account_deleted',
  'a deleted account cannot register a device');
select lives_ok(
  format('select public.unregister_push_device(%L)', (select device_id from r where label = 'b2')),
  'but may unregister one'
);
select throws_ok($$ select public.register_push_device('codigo-falso-000000-ver2', 'stg') $$, 'P0001', 'account_deleted',
  'a deleted account registering a code of another account is refused');
select tests.act_as_postgres();
select is((select profile_id from public.push_devices where token = 'codigo-falso-000000-ver2'),
  '14000000-0000-4000-8000-000000000001'::uuid, 'and the code stays with its account (nothing moves)');

select * from finish();
rollback;
