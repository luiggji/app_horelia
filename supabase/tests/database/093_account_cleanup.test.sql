-- Spec 003, migration 14: the queue of the steps outside Horélia and the
-- daily purge (FR-029, FR-030, Q4, P6; research R6, R7).
begin;

select plan(31);

select tests.create_user('ana@example.com', 'Ana Souza', '93000000-0000-4000-8000-000000000001');
select tests.create_user('bia@example.com', 'Bia Lima', '93000000-0000-4000-8000-000000000002');
select tests.create_user('cy@example.com', 'Cy Rocha', '93000000-0000-4000-8000-000000000003');
delete from auth.users where id in (
  '93000000-0000-4000-8000-000000000001',
  '93000000-0000-4000-8000-000000000002',
  '93000000-0000-4000-8000-000000000003'
);
-- Cy's step is not due yet.
update private.account_deletions set next_attempt_at = now() + interval '1 hour'
where profile_id = '93000000-0000-4000-8000-000000000003';

-- The ids of the three deletions, readable by the service role in a setting.
select set_config('tests.del_a', (select id::text from private.account_deletions where profile_id = '93000000-0000-4000-8000-000000000001'), true);
select set_config('tests.del_b', (select id::text from private.account_deletions where profile_id = '93000000-0000-4000-8000-000000000002'), true);
select set_config('tests.del_c', (select id::text from private.account_deletions where profile_id = '93000000-0000-4000-8000-000000000003'), true);

-- ---------------------------------------------------------------------------
-- claim_account_cleanups
-- ---------------------------------------------------------------------------
set local role service_role;
select results_eq(
  $$ select profile_id, analytics_pending, apple_pending, apple_refresh_token_ciphertext
     from public.claim_account_cleanups(10) order by profile_id $$,
  $$ values
       ('93000000-0000-4000-8000-000000000001'::uuid, true, false, null::text),
       ('93000000-0000-4000-8000-000000000002'::uuid, true, false, null::text) $$,
  'claim takes only the deletions with a step due'
);
select is_empty(
  $$ select * from public.claim_account_cleanups(10) $$,
  'a second claim does not take the same rows again'
);
reset role;
select results_eq(
  $$ select attempts, next_attempt_at from private.account_deletions
     where profile_id = '93000000-0000-4000-8000-000000000001' $$,
  $$ values (1, now() + interval '10 minutes') $$,
  'the first claim counts one attempt and waits 10 minutes'
);

update private.account_deletions set next_attempt_at = now() - interval '1 minute'
where profile_id = '93000000-0000-4000-8000-000000000002';
set local role service_role;
select is(
  (select count(*)::int from public.claim_account_cleanups(1)),
  1,
  'claim respects the limit'
);
reset role;
select results_eq(
  $$ select attempts, next_attempt_at from private.account_deletions
     where profile_id = '93000000-0000-4000-8000-000000000002' $$,
  $$ values (2, now() + interval '30 minutes') $$,
  'the second attempt waits 30 minutes'
);
select is(
  private.cleanup_backoff(3) || ' ' || private.cleanup_backoff(4) || ' ' || private.cleanup_backoff(9),
  '02:00:00 06:00:00 24:00:00',
  'then 2 hours, 6 hours and one day'
);

-- ---------------------------------------------------------------------------
-- finish_account_cleanup
-- ---------------------------------------------------------------------------
set local role service_role;
select public.finish_account_cleanup(current_setting('tests.del_a')::uuid, 'analytics', 'done');
select public.finish_account_cleanup(current_setting('tests.del_a')::uuid, 'analytics', 'failed', 'posthog_500');
select public.finish_account_cleanup(current_setting('tests.del_b')::uuid, 'analytics', 'failed', 'posthog_500');
reset role;
select results_eq(
  $$ select analytics_status, last_error_code from private.account_deletions
     where profile_id = '93000000-0000-4000-8000-000000000001' $$,
  $$ values ('done', null::text) $$,
  'a done step never goes back to failed'
);
select results_eq(
  $$ select analytics_status, last_error_code, needs_attention from private.account_deletions
     where profile_id = '93000000-0000-4000-8000-000000000002' $$,
  $$ values ('pending', 'posthog_500', false) $$,
  'a failure keeps the step pending with its code'
);

update private.account_deletions set attempts = 20 where profile_id = '93000000-0000-4000-8000-000000000002';
set local role service_role;
select public.finish_account_cleanup(current_setting('tests.del_b')::uuid, 'analytics', 'failed', 'posthog_503');
select throws_ok(
  format($$ select public.finish_account_cleanup(%L, 'analytics', 'failed', 'Bad Code!') $$,
    current_setting('tests.del_b')::uuid),
  'P0001', 'invalid_request',
  'an error code is short, lower case, digits and underscores'
);
select throws_ok(
  format($$ select public.finish_account_cleanup(%L, 'email', 'done') $$,
    current_setting('tests.del_b')::uuid),
  'P0001', 'invalid_request',
  'the step is analytics or apple'
);
select throws_ok(
  format($$ select public.finish_account_cleanup(%L, 'apple', 'not_configured') $$,
    current_setting('tests.del_b')::uuid),
  'P0001', 'invalid_request',
  'each step has its own outcomes'
);
select throws_ok(
  $$ select public.finish_account_cleanup(gen_random_uuid(), 'analytics', 'done') $$,
  'P0002', null,
  'an unknown deletion is not found'
);
select public.finish_account_cleanup(current_setting('tests.del_c')::uuid, 'analytics', 'not_configured');
reset role;
select results_eq(
  $$ select needs_attention, last_error_code from private.account_deletions
     where profile_id = '93000000-0000-4000-8000-000000000002' $$,
  $$ values (true, 'posthog_503') $$,
  'from the 20th attempt on, the row asks for the owner''s attention'
);
select results_eq(
  $$ select analytics_status, last_error_code from private.account_deletions
     where profile_id = '93000000-0000-4000-8000-000000000003' $$,
  $$ values ('pending', 'posthog_not_configured') $$,
  'without PostHog, the step stays pending and is tried again once the secrets exist'
);

-- Only the Edge Function calls them.
select tests.act_as('93000000-0000-4000-8000-000000000001');
select throws_ok($$ select * from public.claim_account_cleanups(10) $$, '42501', null, 'a signed-in person cannot claim');
select tests.act_as_anon();
select throws_ok(
  $$ select public.finish_account_cleanup(gen_random_uuid(), 'analytics', 'done') $$,
  '42501', null,
  'a visitor cannot finish'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- kick_account_cleanup
-- ---------------------------------------------------------------------------
update private.account_deletions set next_attempt_at = now() - interval '1 minute'
where profile_id = '93000000-0000-4000-8000-000000000002';
select set_config('tests.queue_before', (select count(*)::text from net.http_request_queue), true);
select is(private.kick_account_cleanup(), null, 'without the secrets in the Vault, nothing is called');

select vault.create_secret('http://127.0.0.1:54321/functions/v1/account-cleanup', 'account_cleanup_url');
select vault.create_secret('local-test-secret', 'account_cleanup_secret');
update private.account_deletions set next_attempt_at = now() + interval '1 hour'
where profile_id = '93000000-0000-4000-8000-000000000002';
select is(private.kick_account_cleanup(), null, 'without a step due, nothing is called');

update private.account_deletions set next_attempt_at = now() - interval '1 minute'
where profile_id = '93000000-0000-4000-8000-000000000002';
select isnt(private.kick_account_cleanup(), null, 'with a step due and the secrets, the function is called');
select results_eq(
  format($$ select url, headers ->> 'x-horelia-cleanup-secret' from net.http_request_queue
            order by id offset %s $$, current_setting('tests.queue_before')),
  $$ values ('http://127.0.0.1:54321/functions/v1/account-cleanup', 'local-test-secret') $$,
  'one call is queued, with the secret in its header'
);

-- ---------------------------------------------------------------------------
-- purge_expired_access_logs
-- ---------------------------------------------------------------------------
insert into private.deleted_account_access_logs (profile_id, occurred_at, ip_address, action, purge_after)
values
  ('93000000-0000-4000-8000-000000000001', now() - interval '7 months', '203.0.113.1', 'login', now() - interval '1 day'),
  ('93000000-0000-4000-8000-000000000001', now() - interval '1 month', '203.0.113.2', 'login', now() + interval '5 months');
insert into auth.audit_log_entries (instance_id, id, payload, created_at, ip_address)
values
  ('00000000-0000-0000-0000-000000000000', '93e00000-0000-4000-8000-000000000001',
   json_build_object('actor_id', '00000000-0000-0000-0000-000000000000', 'actor_username', 'service_role',
     'action', 'user_deleted', 'log_type', 'team',
     'traits', json_build_object('user_email', 'gone@example.com', 'user_id', gen_random_uuid())),
   now(), ''),
  ('00000000-0000-0000-0000-000000000000', '93e00000-0000-4000-8000-000000000002',
   json_build_object('action', 'login', 'actor_username', 'old@example.com'),
   now() - interval '7 months', '203.0.113.3'),
  ('00000000-0000-0000-0000-000000000000', '93e00000-0000-4000-8000-000000000003',
   json_build_object('action', 'login', 'actor_username', 'recent@example.com'),
   now() - interval '5 months', '203.0.113.4');
select private.purge_expired_access_logs();
select is(
  (select count(*)::int from private.account_deletions where access_logs_moved_at is null),
  0,
  'the daily job moves the access records of every deletion still pending'
);
select results_eq(
  $$ select ip_address from private.deleted_account_access_logs
     where profile_id = '93000000-0000-4000-8000-000000000001' and ip_address << '203.0.113.0/29' $$,
  $$ values ('203.0.113.2'::inet) $$,
  'only the access records past their 6 months go'
);
select is(
  (select payload::jsonb from auth.audit_log_entries where id = '93e00000-0000-4000-8000-000000000001'),
  '{"action": "user_deleted", "log_type": "team"}'::jsonb,
  'the user_deleted record keeps only its action'
);
select results_eq(
  $$ select id from auth.audit_log_entries
     where id in ('93e00000-0000-4000-8000-000000000002', '93e00000-0000-4000-8000-000000000003') $$,
  $$ values ('93e00000-0000-4000-8000-000000000003'::uuid) $$,
  'the Auth records older than 6 months go, for every account (P6)'
);

select results_eq(
  $$ select jobname, schedule from cron.job
     where jobname in ('account-cleanup', 'purge-access-logs') order by jobname $$,
  $$ values ('account-cleanup', '*/10 * * * *'), ('purge-access-logs', '17 3 * * *') $$,
  'both jobs are scheduled'
);

-- Spec 007, M8: the function is also called when a file of a review is due
-- to leave the storage, and not when the queue has nothing due.
update private.account_deletions set next_attempt_at = now() + interval '1 day';
select is(private.kick_account_cleanup(), null, 'spec 007: with nothing due at all, nothing is called');
insert into private.review_media_purges (bucket, name, reason, next_attempt_at)
values ('review-media', 'aaaaaaaa-0000-4000-8000-000000000093.jpg', 'deleted', now() + interval '1 hour');
select is(private.kick_account_cleanup(), null, 'spec 007: a file not due yet calls nothing');
update private.review_media_purges set next_attempt_at = now() - interval '1 minute' where name = 'aaaaaaaa-0000-4000-8000-000000000093.jpg';
select isnt(private.kick_account_cleanup(), null, 'spec 007: a file of a review due calls the function');
update private.review_media_purges set done_at = now() where name = 'aaaaaaaa-0000-4000-8000-000000000093.jpg';
select is(private.kick_account_cleanup(), null, 'spec 007: and once it is done, nothing is called');

-- Spec 010, M9: the step second_factor of a deletion whose account had a
-- TOTP factor: claimed, kicked and closed like the others.
update private.account_deletions set analytics_status = 'done', apple_status = 'not_needed',
  second_factor_status = 'pending', next_attempt_at = now() - interval '1 minute'
where id = (select id from private.account_deletions order by created_at, id limit 1);
select isnt(private.kick_account_cleanup(), null, 'spec 010: a pending second factor calls the function');
select throws_ok(
  $$ select public.finish_account_cleanup((select id from private.account_deletions order by created_at, id limit 1), 'second_factor', 'no_token') $$,
  'P0001', 'invalid_request', 'spec 010: the step second_factor ends done, not_configured or failed'
);

select * from finish();
rollback;
