-- Reviewing a completed visit (spec 007, M3; US-072; FR-010 to FR-012,
-- FR-014 to FR-016, FR-044; SC-001; contracts/rpc-cliente.md, "Avaliar"):
-- every refusal of review_eligibility, the 30 days in the time zone of the
-- salon with a fixed clock (also across a change of daylight saving time),
-- the double tap by request_id, two sends of the same visit, a suspended
-- salon, invalid content, the frozen name and the context in each state.
-- Every instant is built in the time zone of the salon; nothing depends on
-- the hour the tests run.
begin;

select plan(49);

select tests.create_user('dona@avaliar.test', 'Dona Avaliar', '15100000-0000-4000-8000-000000000001');
select tests.create_client('juliana@avaliar.test', 'Juliana Martins Souza', '+5543990000161', '15100000-0000-4000-8000-000000000002');
select tests.create_client('livia@avaliar.test', 'Lívia', '+5543990000162', '15100000-0000-4000-8000-000000000003');
select tests.create_user('incompleta@avaliar.test', 'Sem Celular', '15100000-0000-4000-8000-000000000004');
select tests.create_client('apagada@avaliar.test', 'Conta Apagada', '+5543990000164', '15100000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('15100000-0000-4000-8000-000000000001', '151a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('15100000-0000-4000-8000-000000000001', '151a0000-0000-4000-8000-00000000000b', 'Ateliê Fecha');
select tests.create_agenda_salon('15100000-0000-4000-8000-000000000001', '151a0000-0000-4000-8000-00000000000c', 'Studio Santiago', 'America/Santiago');
select tests.create_agenda_salon('15100000-0000-4000-8000-000000000001', '151a0000-0000-4000-8000-00000000000d', 'Espaço Suspenso');

-- The visits, by the local day of the salon (never current_date): two days
-- ago, completed; still to be closed by the salon; cancelled; no show; in the
-- future; and one per other salon.
create temp table v on commit drop as
select x.today,
  private.local_day_start(x.today - 2 + 31, 'America/Sao_Paulo') as deadline_done,
  private.local_day_start(x.today - 6 + 31, 'America/Sao_Paulo') as deadline_six
from (select private.local_date(now(), 'America/Sao_Paulo') as today) as x;
create temp table appt (label text primary key, id uuid);
insert into appt
select 'done', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '10:00'), null, null, 'completed') from v
union all
select 'open', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 3, '10:00')) from v
union all
select 'cancelled', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 4, '10:00'), null, null, 'cancelled_by_client') from v
union all
select 'no_show', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 5, '10:00'), null, null, 'no_show') from v
union all
select 'future', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today + 9, '10:00')) from v
union all
select 'other_account', tests.add_appointment('15100000-0000-4000-8000-000000000003', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '14:00'), null, null, 'completed') from v
union all
select 'closed_salon', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000b', 'bianca'),
  tests.at(today - 2, '10:00'), null, null, 'completed') from v
union all
select 'suspended_salon', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000d', 'bianca'),
  tests.at(today - 2, '11:00'), null, null, 'completed') from v
union all
-- 10 August 2026 in Santiago: the 31st local day after it starts after the
-- change to daylight saving time of 6 September.
select 'santiago', tests.add_appointment('15100000-0000-4000-8000-000000000002', tests.ref('151a0000-0000-4000-8000-00000000000c', 'bianca'),
  tests.at('2026-08-10', '10:00', 'America/Santiago'), null, null, 'completed')
union all
select 'deadline', tests.add_appointment('15100000-0000-4000-8000-000000000003', tests.ref('151a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 6, '10:00'), null, null, 'completed') from v;
grant select on appt, v to authenticated, anon;
select tests.set_establishment_status('151a0000-0000-4000-8000-00000000000b', 'closed');
select tests.set_establishment_status('151a0000-0000-4000-8000-00000000000d', 'suspended');
create function tests.a151(p_label text) returns uuid language sql stable as $$ select id from appt where label = p_label $$;
grant execute on function tests.a151(text) to authenticated, anon;

-- ---------------------------------------------------------------------------
-- The context (get_review_context) in each state, never a refusal by state
-- ---------------------------------------------------------------------------
select tests.act_as('15100000-0000-4000-8000-000000000002');
select is(public.get_review_context(tests.a151('done')) ->> 'state', 'can_review', 'a completed visit of hers can be reviewed');
select is(public.get_review_context(tests.a151('open')) ->> 'state', 'not_yet', 'one the salon has not closed yet: not yet');
select is(public.get_review_context(tests.a151('future')) ->> 'state', 'not_yet', 'a future one: not yet');
select is(public.get_review_context(tests.a151('cancelled')) ->> 'state', 'not_allowed', 'a cancelled one: not allowed');
select is(public.get_review_context(tests.a151('no_show')) ->> 'state', 'not_allowed', 'a no show: not allowed');
select is(public.get_review_context(tests.a151('closed_salon')) ->> 'state', 'not_allowed', 'a visit of a closed salon: not allowed');
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_review_context(tests.a151('done'))) as k),
  array['appointment_id', 'deadline', 'place', 'review', 'services', 'state'],
  'the context has the keys of the contract'
);
select is(public.get_review_context(tests.a151('done')) -> 'services', '["Manicure"]'::jsonb, 'with the services of the visit');
select is(
  (public.get_review_context(tests.a151('done')) ->> 'deadline')::timestamptz,
  (select deadline_done from v),
  'and the deadline at the end of the 30th day after it, in the time zone of the salon'
);
select throws_ok(format($$ select public.get_review_context(%L) $$, tests.a151('other_account')), 'P0002', 'not_found',
  'the visit of another account answers not_found');
select throws_ok($$ select public.get_review_context(gen_random_uuid()) $$, 'P0002', 'not_found',
  'the same as one that does not exist');

-- ---------------------------------------------------------------------------
-- Each refusal of the send (SC-001)
-- ---------------------------------------------------------------------------
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('open')), 'P0001', 'review_not_allowed',
  'a visit the salon has not closed is refused');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('future')), 'P0001', 'review_not_allowed',
  'a future one is refused');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('cancelled')), 'P0001', 'review_not_allowed',
  'a cancelled one is refused');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('no_show')), 'P0001', 'review_not_allowed',
  'a no show is refused');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('closed_salon')), 'P0001', 'review_not_allowed',
  'a visit of a closed salon is refused (FR-014)');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('other_account')), 'P0002', 'not_found',
  'the visit of another account answers not_found');
select throws_ok($$ select public.submit_review(gen_random_uuid(), 5) $$, 'P0002', 'not_found', 'and one that does not exist');
select throws_ok(format($$ select public.submit_review(%L, 0) $$, tests.a151('done')), 'P0001', 'invalid_request', 'a rating of 0 is refused');
select throws_ok(format($$ select public.submit_review(%L, 6) $$, tests.a151('done')), 'P0001', 'invalid_request', 'a rating of 6 is refused');
select throws_ok(format($$ select public.submit_review(%L, 5, array['result', 'result']) $$, tests.a151('done')), 'P0001', 'invalid_request',
  'a repeated highlight is refused');
select throws_ok(format($$ select public.submit_review(%L, 5, array['magic']) $$, tests.a151('done')), 'P0001', 'invalid_request',
  'an unknown highlight is refused');
select throws_ok(format($$ select public.submit_review(%L, 5, '{}', repeat('a', 501)) $$, tests.a151('done')), 'P0001', 'invalid_request',
  'a text of 501 characters is refused');

-- ---------------------------------------------------------------------------
-- The send: published at once, the name frozen, the double tap
-- ---------------------------------------------------------------------------
-- A "Como foi?" scheduled for the visit, to be cancelled by the send. The
-- one the completion scheduled is delivered at once by day and held by night
-- (quiet hours): it goes first, so the test never depends on the hour.
select tests.act_as_postgres();
delete from public.notifications where dedupe_key = 'review_invitation:' || tests.a151('done');
select private.notify('review_invitation', '151a0000-0000-4000-8000-00000000000a', '15100000-0000-4000-8000-000000000002',
  tests.a151('done'), null, now() + interval '1 day', '{}'::jsonb, 'review_invitation:' || tests.a151('done'), now());
select tests.act_as('15100000-0000-4000-8000-000000000002');
create temp table sent on commit drop as
select public.submit_review(tests.a151('done'), 5, array['result', 'punctuality'], '  Amei o resultado!  ', '[]',
  false, '151c0000-0000-4000-8000-000000000001') as j;
grant select on sent to authenticated;
select is((select j ->> 'status' from sent), 'published', 'the review is published at once (answer 3)');
select is((select j ->> 'author_name' from sent), 'Juliana S.', 'with the first name and the initial of the last surname');
select is((select j ->> 'body' from sent), 'Amei o resultado!', 'the text without the spaces around it');
select is((select j -> 'highlights' from sent), '["result", "punctuality"]'::jsonb, 'the highlights in her order');
select is((select j -> 'service_names' from sent), '["Manicure"]'::jsonb, 'the services of the visit');
select is((select (j ->> 'store_prompt_eligible')::boolean from sent), true, 'a 5 can ask for the store review');
select is(
  (select array_agg(k order by k) from sent, jsonb_object_keys(j) as k),
  array['appointment_id', 'author_name', 'body', 'highlights', 'id', 'photos', 'published_at', 'rating',
        'replaced_by_published_at', 'replaced_review_id', 'reply', 'service_names', 'status', 'store_prompt_eligible',
        'taken_down_reason'],
  'the answer has the keys of the author shape'
);
select is(
  public.submit_review(tests.a151('done'), 1, '{}', null, '[]', false, '151c0000-0000-4000-8000-000000000001') ->> 'id',
  (select j ->> 'id' from sent),
  'the same request_id gives back the same review (double tap)'
);
select throws_ok(format($$ select public.submit_review(%L, 4, '{}', null, '[]', false, '151c0000-0000-4000-8000-000000000002') $$,
  tests.a151('done')), 'P0001', 'review_already_exists', 'a second send of the same visit is refused');
select is(public.get_review_context(tests.a151('done')) ->> 'state', 'reviewed', 'the context then says reviewed');
select is(public.get_review_context(tests.a151('done')) -> 'review' ->> 'id', (select j ->> 'id' from sent),
  'with her review in the author shape');
select tests.act_as_postgres();
select is(
  (select status::text from public.notifications where dedupe_key = 'review_invitation:' || tests.a151('done')),
  'cancelled', 'the scheduled "Como foi?" is cancelled by the send'
);
select is((select count(*)::int from public.reviews where appointment_id = tests.a151('done')), 1, 'one review for the visit');

-- Only the first name when there is no surname (answer 4).
select tests.act_as('15100000-0000-4000-8000-000000000003');
select is(public.submit_review(tests.a151('other_account'), 3) ->> 'author_name', 'Lívia', 'only the first name when there is no surname');
select throws_ok(format($$ select public.submit_review(%L, 3) $$, tests.a151('other_account')), 'P0001', 'review_already_exists',
  'without a request_id, a second send is refused');

-- A suspended salon accepts; the review waits out of the public reads
-- (FR-014; 154 proves the public side).
select tests.act_as('15100000-0000-4000-8000-000000000002');
select is(public.submit_review(tests.a151('suspended_salon'), 4) ->> 'status', 'published', 'a suspended salon accepts the review');

-- ---------------------------------------------------------------------------
-- The 30 days in the time zone of the salon, with a fixed clock
-- ---------------------------------------------------------------------------
select tests.claims_as('15100000-0000-4000-8000-000000000003');
select is(
  private.review_eligibility(tests.a151('deadline'), '15100000-0000-4000-8000-000000000003',
    (select deadline_six - interval '1 minute' from v)),
  'ok', 'the last minute of the 30th day accepts'
);
select is(
  private.review_eligibility(tests.a151('deadline'), '15100000-0000-4000-8000-000000000003',
    (select deadline_six from v)),
  'review_window_closed', 'the first minute of the 31st day refuses'
);
select throws_ok(
  format($$ select private.submit_review_at(%L, 5, '{}', null, '[]', false, null, %L) $$, tests.a151('deadline'),
    (select deadline_six + interval '1 hour' from v)),
  'P0001', 'review_window_closed', 'and the send after the deadline is refused'
);
select is(
  private.get_review_context_at(tests.a151('deadline'), (select deadline_six from v)) ->> 'state',
  'window_closed', 'the context says window_closed after the deadline'
);
select tests.claims_as('15100000-0000-4000-8000-000000000002');
select is(
  private.review_eligibility(tests.a151('santiago'), '15100000-0000-4000-8000-000000000002', '2026-09-10 02:59:00+00'),
  'ok', 'Santiago, after the change to daylight saving time: 23:59 of the 30th day accepts'
);
select is(
  private.review_eligibility(tests.a151('santiago'), '15100000-0000-4000-8000-000000000002', '2026-09-10 03:00:00+00'),
  'review_window_closed', 'and its local midnight (03:00 UTC, not 04:00) refuses'
);

-- ---------------------------------------------------------------------------
-- A deleted account, an incomplete sign-up, visitors
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select private.erase_account('15100000-0000-4000-8000-000000000005', 'admin');
select tests.act_as('15100000-0000-4000-8000-000000000005');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('done')), 'P0001', 'account_deleted',
  'a deleted account cannot send (FR-044)');
select throws_ok(format($$ select public.get_review_context(%L) $$, tests.a151('done')), 'P0001', 'account_deleted',
  'nor read the context');
select tests.act_as('15100000-0000-4000-8000-000000000004');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('done')), 'P0001', 'profile_incomplete',
  'an incomplete sign-up cannot send');
select tests.act_as_anon();
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a151('done')), '42501', null, 'visitors cannot send');

select * from finish();
rollback;
