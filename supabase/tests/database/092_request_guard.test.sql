-- Spec 003, migration 13: the API pre-request refuses a deleted account
-- (FR-024, FR-030; research R9).
begin;

select plan(6);

select tests.create_user('ana@example.com', 'Ana Souza', '92000000-0000-4000-8000-000000000001');
select tests.create_user('bia@example.com', 'Bia Lima', '92000000-0000-4000-8000-000000000002');
-- Bia's account is deleted on the panel; her old token still names her.
delete from auth.users where id = '92000000-0000-4000-8000-000000000002';

select tests.act_as('92000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ select public.guard_request() $$,
  'P0001', 'account_deleted',
  'a request from a deleted account is refused'
);

select tests.act_as('92000000-0000-4000-8000-000000000001');
select lives_ok($$ select public.guard_request() $$, 'an active account passes');

select tests.act_as_anon();
select lives_ok($$ select public.guard_request() $$, 'a visitor passes');

select tests.act_as_postgres();
set local role service_role;
select lives_ok($$ select public.guard_request() $$, 'the service role passes');
reset role;

select ok(
  exists (
    select 1
    from pg_catalog.pg_db_role_setting s
    where s.setrole = 'authenticator'::regrole
      and 'pgrst.db_pre_request=public.guard_request' = any (s.setconfig)
  ),
  'PostgREST runs the guard before every request'
);
select ok(
  has_function_privilege('anon', 'public.guard_request()', 'execute')
    and has_function_privilege('authenticated', 'public.guard_request()', 'execute')
    and has_function_privilege('service_role', 'public.guard_request()', 'execute'),
  'every role of the API can run the guard'
);

select * from finish();
rollback;
