-- A code of the authenticator app opens one session only (spec 010, FR-023
-- and FR-025; ADR-0038; finding M2 of the audit F105): after Auth accepts a
-- code, the function second-step records the time step (30 s) for the
-- person and the factor, and the same step or the one before it is refused.
-- The check and the write are one statement; only the service role calls
-- it; the rows live for minutes and go with the factor and the account.
begin;

select plan(22);

select tests.create_user('marta@passo.test', 'Marta Souza', '19300000-0000-4000-8000-000000000001');
select tests.create_user('julia@passo.test', 'Júlia Lima', '19300000-0000-4000-8000-000000000002');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '19300000-0000-4000-8000-000000000001'),
  ('julia', '19300000-0000-4000-8000-000000000002'),
  ('f_marta', '193f0000-0000-4000-8000-000000000001'),
  ('f_marta2', '193f0000-0000-4000-8000-000000000002'),
  ('f_julia', '193f0000-0000-4000-8000-000000000003');
insert into auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret)
values
  (pg_temp.v('f_marta'), pg_temp.v('marta'), 'app', 'totp', 'verified', now(), now(), 'segredo'),
  (pg_temp.v('f_marta2'), pg_temp.v('marta'), 'app 2', 'totp', 'unverified', now(), now(), 'segredo'),
  (pg_temp.v('f_julia'), pg_temp.v('julia'), 'app', 'totp', 'verified', now(), now(), 'segredo');

-- The start of a step of 30 s (epoch 30 000 000 = step 1 000 000).
create function pg_temp.t(p_seconds int) returns timestamptz language sql immutable
as $$ select to_timestamp(30000000 + p_seconds) $$;

-- ---------------------------------------------------------------------------
-- The table: no access by the API
-- ---------------------------------------------------------------------------

select ok(
  (select relrowsecurity from pg_class where oid = 'private.second_step_used_codes'::regclass),
  'the table has row level security'
);
select ok(
  not has_table_privilege('anon', 'private.second_step_used_codes', 'select')
    and not has_table_privilege('authenticated', 'private.second_step_used_codes', 'select')
    and not has_table_privilege('service_role', 'private.second_step_used_codes', 'select')
    and not has_table_privilege('service_role', 'private.second_step_used_codes', 'insert'),
  'no role of the API reads or writes the table'
);
select ok(
  (select confdeltype = 'c' from pg_constraint
   where conrelid = 'private.second_step_used_codes'::regclass and contype = 'f'),
  'the rows go with the account'
);

-- ---------------------------------------------------------------------------
-- The same step, the one before it, the one after
-- ---------------------------------------------------------------------------

select is(private.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta'), pg_temp.t(3)), true,
  'the first code of a step passes');
select is(
  (select time_step from private.second_step_used_codes where profile_id = pg_temp.v('marta')),
  1000000::bigint, 'and its step is recorded'
);
select is(private.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta'), pg_temp.t(20)), false,
  'the same step again is refused');
select is(private.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta'), pg_temp.t(31)), false,
  'in the next step, the step before it is still refused');
select is(
  (select time_step from private.second_step_used_codes where profile_id = pg_temp.v('marta')),
  1000000::bigint, 'a refusal changes nothing'
);
select is(private.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta'), pg_temp.t(60)), true,
  'two steps later, a new code passes');
select is(private.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta'), pg_temp.t(0)), false,
  'a step older than the one recorded is refused');

-- ---------------------------------------------------------------------------
-- Per person and per factor
-- ---------------------------------------------------------------------------

select is(private.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta2'), pg_temp.t(60)), true,
  'another factor of hers has its own steps');
select is(private.use_second_step_code(pg_temp.v('julia'), pg_temp.v('f_julia'), pg_temp.t(60)), true,
  'another person in the same step passes');
select throws_ok(
  format('select private.use_second_step_code(%L, %L, %L)', pg_temp.v('julia'), pg_temp.v('f_marta'), pg_temp.t(120)),
  'P0002', 'not_found', 'a factor of another person is refused'
);
select throws_ok(
  format('select private.use_second_step_code(%L, null, %L)', pg_temp.v('julia'), pg_temp.t(120)),
  'P0001', 'invalid_request', 'with no factor, nothing'
);

-- ---------------------------------------------------------------------------
-- The function of the service role, with the clock of the database
-- ---------------------------------------------------------------------------

delete from private.second_step_used_codes;
set local role service_role;
select is(public.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta')), true,
  'the service role records a code');
select is(public.use_second_step_code(pg_temp.v('marta'), pg_temp.v('f_marta')), false,
  'and the same code a second time is refused');
reset role;
select ok(
  has_function_privilege('service_role', 'public.use_second_step_code(uuid, uuid)', 'execute')
    and not has_function_privilege('authenticated', 'public.use_second_step_code(uuid, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.use_second_step_code(uuid, uuid)', 'execute')
    and not has_function_privilege('service_role', 'private.use_second_step_code(uuid, uuid, timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.use_second_step_code(uuid, uuid, timestamptz)', 'execute'),
  'only the service role calls it, through the public function'
);
select ok(
  (select bool_and(p.prosecdef and p.proconfig @> array['search_path=""'])
   from pg_proc p
   where p.proname in ('use_second_step_code', 'purge_second_step_used_codes')),
  'security definer with an empty search_path'
);

-- ---------------------------------------------------------------------------
-- The hourly cleaning
-- ---------------------------------------------------------------------------

delete from private.second_step_used_codes;
insert into private.second_step_used_codes (profile_id, factor_id, time_step, used_at) values
  (pg_temp.v('marta'), pg_temp.v('f_marta'), 1, now() - interval '11 minutes'),
  (pg_temp.v('marta'), pg_temp.v('f_marta2'), 2, now() - interval '1 minute'),
  (pg_temp.v('julia'), pg_temp.v('f_julia'), 3, now() - interval '1 minute');
delete from auth.mfa_factors where id = pg_temp.v('f_marta2');
select is(private.purge_second_step_used_codes(), 2,
  'the job removes the old rows and those of a factor Auth no longer has');
select is(
  (select array_agg(time_step) from private.second_step_used_codes), array[3::bigint],
  'and keeps the recent one'
);
select ok(
  (select count(*) = 1 from cron.job where jobname = 'second-step-used-codes-purge' and schedule = '23 * * * *'),
  'hourly, at minute 23'
);
select ok(
  not has_function_privilege('service_role', 'private.purge_second_step_used_codes(timestamptz)', 'execute')
    and not has_function_privilege('authenticated', 'private.purge_second_step_used_codes(timestamptz)', 'execute'),
  'no role of the API runs the cleaning'
);

select * from finish();
rollback;
