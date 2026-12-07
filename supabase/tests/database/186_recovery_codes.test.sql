-- The recovery codes and the lock of the second step (spec 010, M5; US-104,
-- FR-024 to FR-026; research R3 and R4): a batch of 10 shown once, only
-- with the second step; one use each; a hash no function gives back; a new
-- batch deletes the old; five errors lock for 15 minutes and recovery codes
-- count; the reset by Horélia, with the request read by the function
-- second-step, the history and the e-mail to the person.
begin;

select plan(30);

select tests.create_user('marta@codigos.test', 'Marta Souza', '18600000-0000-4000-8000-000000000001');
select tests.create_user('julia@codigos.test', 'Júlia Lima', '18600000-0000-4000-8000-000000000002');
select tests.create_user('adm@codigos.test', 'Admin', '18600000-0000-4000-8000-0000000000a1');
select tests.add_platform_role('18600000-0000-4000-8000-0000000000a1', 'admin');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18600000-0000-4000-8000-000000000001'),
  ('julia', '18600000-0000-4000-8000-000000000002'),
  ('admin', '18600000-0000-4000-8000-0000000000a1');
create temp table codes (batch int, i int, code text) on commit drop;
grant all on codes to public;

-- ---------------------------------------------------------------------------
-- The batch (FR-024)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  $$ select public.create_recovery_codes() $$,
  'P0001', 'second_step_required', 'the codes come only with the second step done'
);
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
insert into codes select 1, x.i, x.code from unnest(public.create_recovery_codes()) with ordinality as x (code, i);
select is((select count(distinct code)::int from codes where batch = 1), 10, 'ten different codes');
select ok(
  (select bool_and(code ~ '^[a-hj-km-np-z2-9]{5}-[a-hj-km-np-z2-9]{5}$') from codes),
  'each one easy to read and type: two groups of five, no 0, 1, i, l nor o'
);
select tests.act_as_postgres();
select results_eq(
  $$ select count(*)::int, count(distinct batch_id)::int, bool_and(code_hash like '$2a$08$%'),
       bool_and(code_hash not in (select code from codes)) from private.second_factor_recovery_codes
     where profile_id = pg_temp.v('marta') $$,
  $$ values (10, 1, true, true) $$,
  'only bcrypt hashes are kept, in one batch'
);
select is(
  (select count(*)::int from public.audit_log where action = 'second_factor.enrolled' and record_id = pg_temp.v('marta')),
  1, 'creating them is in the history'
);
select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  $$ select count(*) from private.second_factor_recovery_codes $$,
  '42501', null, 'no one reads the codes through the API'
);
select ok(
  not exists (
    select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'private') and p.prosrc ilike '%code_hash%'
      and p.proname not in ('create_recovery_codes', 'use_recovery_code')
  ),
  'no other function touches the hash'
);

-- ---------------------------------------------------------------------------
-- One use each; a new batch deletes the old (FR-024)
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
select is(
  private.use_recovery_code(pg_temp.v('marta'), upper(replace((select code from codes where i = 3), '-', ' '))),
  true, 'a code works, typed in capitals or with a space'
);
select is(private.use_recovery_code(pg_temp.v('marta'), (select code from codes where i = 3)), false, 'and only once');
select is(private.use_recovery_code(pg_temp.v('julia'), (select code from codes where i = 4)), false, 'never for another account');
select is(private.use_recovery_code(pg_temp.v('marta'), 'abcde-fghjk'), false, 'a code that does not exist does not work');
select is(
  (select count(*)::int from public.audit_log where action = 'second_factor.recovery_used' and record_id = pg_temp.v('marta')),
  1, 'the use is in the history'
);
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid(), 'aal2', tests.totp_amr(0));
insert into codes select 2, x.i, x.code from unnest(public.create_recovery_codes()) with ordinality as x (code, i);
select tests.act_as_postgres();
select is(private.use_recovery_code(pg_temp.v('marta'), (select code from codes where batch = 1 and i = 5)), false, 'a new batch deletes the old');
select is(private.use_recovery_code(pg_temp.v('marta'), (select code from codes where batch = 2 and i = 5)), true, 'and its codes work');

-- ---------------------------------------------------------------------------
-- Five errors, fifteen minutes (FR-025, research R4)
-- ---------------------------------------------------------------------------

select is(
  array[private.record_second_step_attempt(pg_temp.v('julia'), false), private.record_second_step_attempt(pg_temp.v('julia'), false),
        private.record_second_step_attempt(pg_temp.v('julia'), false), private.record_second_step_attempt(pg_temp.v('julia'), false)],
  array[null, null, null, null]::timestamptz[],
  'four errors do not lock'
);
select ok(
  private.record_second_step_attempt(pg_temp.v('julia'), false) between now() + interval '14 minutes 59 seconds' and now() + interval '15 minutes 1 second',
  'the fifth locks for 15 minutes'
);
select ok(private.second_step_locked_until(pg_temp.v('julia')) > now(), 'the lock is in force');
select ok(
  private.record_second_step_attempt(pg_temp.v('julia'), false) = private.second_step_locked_until(pg_temp.v('julia')),
  'an error while locked does not stretch the lock'
);
update private.second_factor_attempts set locked_until = now() - interval '1 second' where profile_id = pg_temp.v('julia');
select is(private.second_step_locked_until(pg_temp.v('julia')), null, 'a lock that passed is gone');
select is(private.record_second_step_attempt(pg_temp.v('julia'), false), null, 'and the count starts again');
select is(private.record_second_step_attempt(pg_temp.v('julia'), true), null, 'a success clears the count');
select is((select count(*)::int from private.second_factor_attempts where profile_id = pg_temp.v('julia')), 0, 'with nothing left');

-- ---------------------------------------------------------------------------
-- The reset by Horélia (FR-026) and by a recovery code
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('julia'));
select throws_ok(
  $$ select public.admin_reset_second_factor('marta@codigos.test', 'Conferido pelo WhatsApp') $$,
  '42501', null, 'nobody of a team resets the factor of another person'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  $$ select public.admin_reset_second_factor('marta@codigos.test', ' ') $$,
  'P0001', 'reason_required', 'Horélia gives the reason'
);
insert into v select 'request', public.admin_reset_second_factor('Marta@Codigos.test', 'Conferido pelo WhatsApp e pelo e-mail do salão');
select is(
  public.get_second_factor_reset_request(pg_temp.v('request')),
  jsonb_build_object('state', 'pending', 'profile_id', pg_temp.v('marta'), 'reason', 'Conferido pelo WhatsApp e pelo e-mail do salão'),
  'the function second-step reads the request'
);
-- The function second-step deletes the factors in Auth, then closes it.
select tests.act_as_postgres();
set local role service_role;
select public.reset_second_factor(pg_temp.v('marta'), 'Conferido pelo WhatsApp e pelo e-mail do salão', pg_temp.v('admin'));
reset role;
select results_eq(
  $$ select (select count(*)::int from private.second_factor_recovery_codes where profile_id = pg_temp.v('marta')),
       (select done_at is not null from private.second_factor_reset_requests where id = pg_temp.v('request')),
       (select actor_capacity || ':' || reason from public.audit_log where action = 'second_factor.reset' and record_id = pg_temp.v('marta')) $$,
  $$ values (0, true, 'platform_admin:Conferido pelo WhatsApp e pelo e-mail do salão') $$,
  'her codes are gone, the request is closed, the history has who and why'
);
select results_eq(
  $$ select audience::text, recipient_profile_id, establishment_id, payload,
       private.delivery_address(n, 'email') from public.notifications n where kind = 'second_factor_reset' $$,
  $$ values ('invitee', pg_temp.v('marta'), null::uuid, '{}'::jsonb, 'marta@codigos.test') $$,
  'she gets the e-mail at her account, with nothing else'
);
select tests.act_as(pg_temp.v('admin'));
select is(public.get_second_factor_reset_request(pg_temp.v('request')) ->> 'state', 'done', 'a second call sees it done');
select tests.act_as_postgres();
select public.reset_second_factor(pg_temp.v('julia'), 'recovery_code', pg_temp.v('julia'));
select is(
  (select count(*)::int from public.notifications where kind = 'second_factor_reset' and recipient_profile_id = pg_temp.v('julia')),
  0, 'a reset by her own recovery code sends no e-mail'
);
select ok(
  has_function_privilege('service_role', 'public.second_step_locked_until(uuid)', 'execute')
    and has_function_privilege('service_role', 'public.record_second_step_attempt(uuid, boolean)', 'execute')
    and has_function_privilege('service_role', 'public.use_recovery_code(uuid, text)', 'execute')
    and has_function_privilege('service_role', 'public.reset_second_factor(uuid, text, uuid)', 'execute')
    and not has_function_privilege('authenticated', 'public.use_recovery_code(uuid, text)', 'execute')
    and not has_function_privilege('authenticated', 'public.reset_second_factor(uuid, text, uuid)', 'execute')
    and not has_function_privilege('anon', 'public.record_second_step_attempt(uuid, boolean)', 'execute'),
  'the function second-step calls its four functions with the service role; nobody else'
);

select * from finish();
rollback;
