-- The request for analysis and the decisions of the admin (spec 007, M6;
-- US-076; FR-033 to FR-035): only the owner and the manager ask, one open
-- request per review, the salon A neither reads nor creates requests about
-- the reviews of B, the admin takes down (out of the public read and of the
-- rating), restores (back, or replaced), takes down and restores a photo,
-- dismisses a request; others get forbidden; short reasons are refused; a
-- request open when the author deletes closes as dismissed; the history says
-- who, when and why.
begin;

select plan(66);

select tests.create_user('dona@moderacao.test', 'Dona Moderacao', '15700000-0000-4000-8000-000000000001');
select tests.create_user('gerente@moderacao.test', 'Gerente Moderacao', '15700000-0000-4000-8000-000000000002');
select tests.create_user('pro@moderacao.test', 'Pro Moderacao', '15700000-0000-4000-8000-000000000003');
select tests.create_user('donab@moderacao.test', 'Dona B Moderacao', '15700000-0000-4000-8000-000000000004');
select tests.create_user('admin@moderacao.test', 'Admin Moderacao', '15700000-0000-4000-8000-000000000005');
select tests.add_platform_role('15700000-0000-4000-8000-000000000005', 'admin');
select tests.create_client('rita@moderacao.test', 'Rita Souza', '+5543990000211', '15700000-0000-4000-8000-000000000006');
select tests.create_client('sara@moderacao.test', 'Sara Lima', '+5543990000212', '15700000-0000-4000-8000-000000000007');
select tests.create_client('tais@moderacao.test', 'Tais Melo', '+5543990000213', '15700000-0000-4000-8000-000000000008');
select tests.create_client('ursula@moderacao.test', 'Ursula Nunes', '+5543990000214', '15700000-0000-4000-8000-000000000009');
select tests.create_agenda_salon('15700000-0000-4000-8000-000000000001', '157a0000-0000-4000-8000-00000000000a', 'Studio Moderado');
select tests.create_agenda_salon('15700000-0000-4000-8000-000000000004', '157a0000-0000-4000-8000-00000000000b', 'Ateliê Vizinho');
select tests.add_member('157a0000-0000-4000-8000-00000000000a', '15700000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('157a0000-0000-4000-8000-00000000000a', 'bianca'), '15700000-0000-4000-8000-000000000003');

create temp table rv (label text primary key, id uuid);
grant select on rv to authenticated;
create function tests.send157(p_label text, p_client uuid, p_salon uuid, p_days int, p_rating int default 5)
returns void
language plpgsql
as $$
declare
  v_appointment uuid := tests.add_appointment(p_client, tests.ref(p_salon, 'bianca'),
    tests.at(private.local_date(now(), 'America/Sao_Paulo') - p_days, '10:00'), null, null, 'completed');
begin
  insert into storage.objects (bucket_id, name, owner_id, metadata)
  select 'review-media', tests.ref(v_appointment, 'photo')::text || x, p_client::text, '{"mimetype": "image/jpeg", "size": 1000}'
  from unnest(array['.jpg', '.sm.jpg']) as x;
  perform tests.claims_as(p_client);
  insert into rv select p_label, (private.submit_review_at(v_appointment, p_rating, '{}', 'Texto da cliente',
    jsonb_build_array(jsonb_build_object('path', tests.ref(v_appointment, 'photo')::text || '.jpg', 'width', 100, 'height', 100)),
    true, null, now() - make_interval(days => p_days - 1)) ->> 'id')::uuid;
  perform tests.act_as_postgres();
end;
$$;
select tests.send157('rita', '15700000-0000-4000-8000-000000000006', '157a0000-0000-4000-8000-00000000000a', 2, 1);
select tests.send157('sara', '15700000-0000-4000-8000-000000000007', '157a0000-0000-4000-8000-00000000000a', 3, 5);
select tests.send157('tais', '15700000-0000-4000-8000-000000000008', '157a0000-0000-4000-8000-00000000000a', 4, 5);
select tests.send157('rita_b', '15700000-0000-4000-8000-000000000006', '157a0000-0000-4000-8000-00000000000b', 2, 2);
create function tests.r157(p_label text) returns uuid language sql stable as $$ select id from rv where label = p_label $$;
grant execute on function tests.r157(text) to authenticated;
create temp table photo on commit drop as
select p.id from public.review_photos p where p.review_id = (select id from rv where label = 'sara');
grant select on photo to authenticated;

-- ---------------------------------------------------------------------------
-- The request of the salon
-- ---------------------------------------------------------------------------
select tests.act_as('15700000-0000-4000-8000-000000000001');
create temp table first_report on commit drop as
select public.request_review_analysis(tests.r157('rita'), 'offensive') as j;
grant select on first_report to authenticated;
select is((select j -> 'report' ->> 'status' from first_report), 'open', 'the owner asks for an analysis');
select tests.act_as('15700000-0000-4000-8000-000000000002');
select is(public.request_review_analysis(tests.r157('rita'), 'advertising') -> 'report' ->> 'id',
  (select j -> 'report' ->> 'id' from first_report), 'with one open, a second request answers the open one');
select tests.act_as_postgres();
select is((select count(*)::int from public.review_reports where review_id = tests.r157('rita')), 1, 'one open request per review');
select tests.act_as('15700000-0000-4000-8000-000000000002');
select throws_ok(format($$ select public.request_review_analysis(%L, 'other') $$, tests.r157('sara')), 'P0001', 'invalid_request',
  '"other" needs a note');
select throws_ok(format($$ select public.request_review_analysis(%L, 'other', 'curta') $$, tests.r157('sara')), 'P0001', 'invalid_request',
  'of 10 characters at least');
select is(public.request_review_analysis(tests.r157('sara'), 'other', 'Cliente nunca veio ao salão') -> 'report' ->> 'reason', 'other',
  'the manager asks with a note');
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.audit_log where action = 'review_report.requested'
   and (new_data ? 'note' or new_data::text like '%nunca veio%')),
  0, 'the free note of the request is not copied into the history (finding 6)'
);
select tests.act_as('15700000-0000-4000-8000-000000000003');
select throws_ok(format($$ select public.request_review_analysis(%L, 'offensive') $$, tests.r157('tais')), '42501', null,
  'the professional cannot ask (forbidden)');
select tests.act_as('15700000-0000-4000-8000-000000000001');
select throws_ok(format($$ select public.request_review_analysis(%L, 'offensive') $$, tests.r157('rita_b')), 'P0002', 'not_found',
  'the salon A cannot ask about a review of B');
select is(
  public.list_salon_reviews('157a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 -> 'report' ->> 'status', 'open',
  'the owner sees the open request in the list');
select tests.act_as('15700000-0000-4000-8000-000000000004');
select is(
  (select count(*)::int from jsonb_array_elements(public.list_salon_reviews('157a0000-0000-4000-8000-00000000000b') -> 'reviews') as r
   where r -> 'report' <> 'null'::jsonb),
  0, 'the owner of B sees no request in her list (none is hers)');
select throws_ok($$ select public.list_salon_reviews('157a0000-0000-4000-8000-00000000000a') $$, '42501', null,
  'and cannot read the requests of A');

-- ---------------------------------------------------------------------------
-- The admin decides
-- ---------------------------------------------------------------------------
select tests.act_as('15700000-0000-4000-8000-000000000001');
select throws_ok($$ select public.admin_list_review_reports() $$, '42501', null, 'the owner is not the admin');
select throws_ok(format($$ select public.admin_take_down_review(%L, 'Texto ofensivo demais') $$, tests.r157('rita')), '42501', null,
  'and cannot take down');
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is(jsonb_array_length(public.admin_list_review_reports()), 2, 'the admin lists the open requests');
select is(public.admin_list_review_reports() -> 0 -> 'review' ->> 'body', 'Texto da cliente', 'with the review to read');
select throws_ok(format($$ select public.admin_take_down_review(%L, 'curto') $$, tests.r157('rita')), 'P0001', 'reason_too_short',
  'a short reason is refused');
select tests.act_as_anon();
select is((public.get_public_place_reviews('157a0000-0000-4000-8000-00000000000a') -> 'summary' ->> 'average')::numeric, 3.7,
  'before: the average with the three reviews');
select tests.act_as('15700000-0000-4000-8000-000000000005');
create temp table down on commit drop as
select public.admin_take_down_review(tests.r157('rita'), 'Texto ofensivo contra a equipe') as j;
grant select on down to authenticated, anon;
select is((select j ->> 'status' from down), 'taken_down', 'the admin takes the review down');
select ok((select j -> 'photos' -> 0 ->> 'path' from down) ~ '\.jpg$' and (select j -> 'photos' -> 0 ? 'small_path' from down),
  'with the addresses of its photos (the read policy closes them; nothing moves)');
select tests.act_as_anon();
select is((select count(*)::int from storage.objects where name = (select j -> 'photos' -> 0 ->> 'path' from down)), 0,
  'visitors cannot read nor list the files of a review taken down');
select tests.act_as('15700000-0000-4000-8000-000000000007');
select is((select count(*)::int from storage.objects where name = (select j -> 'photos' -> 0 ->> 'path' from down)), 0,
  'nor another account');
select tests.act_as_anon();
select is(
  (select count(*)::int from jsonb_array_elements(public.get_public_place_reviews('157a0000-0000-4000-8000-00000000000a') -> 'reviews') as r,
     jsonb_array_elements(r -> 'photos') as p
   where p ->> 'path' = (select j -> 'photos' -> 0 ->> 'path' from down)),
  0, 'and no public read gives its photo address');
select tests.act_as('15700000-0000-4000-8000-000000000005');
select tests.act_as_anon();
select is((public.get_public_place_reviews('157a0000-0000-4000-8000-00000000000a') -> 'summary' ->> 'total_live')::int, 2,
  'it leaves the public read');
select tests.act_as_postgres();
select results_eq(
  $$ select status::text, decision_reason, decided_by from public.review_reports where review_id = tests.r157('rita') $$,
  $$ values ('upheld'::text, 'Texto ofensivo contra a equipe'::text, '15700000-0000-4000-8000-000000000005'::uuid) $$,
  'the open request closes as upheld, with the reason and who decided'
);
select tests.act_as('15700000-0000-4000-8000-000000000006');
select is(
  (select r ->> 'taken_down_reason' from jsonb_array_elements(public.list_my_appointments('past') -> 'appointments') as a,
     lateral (select a -> 'review' as r) as x
   where a -> 'review' ->> 'id' = tests.r157('rita')::text),
  'Texto ofensivo contra a equipe', 'the author sees the reason on her card (FR-020)'
);
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is(public.admin_restore_review(tests.r157('rita')) ->> 'status', 'published', 'the admin restores it');
select tests.act_as_postgres();
select is((select status::text from public.review_reports where review_id = tests.r157('rita')), 'upheld', 'the decision stays');

-- A photo alone.
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is((public.admin_take_down_review_photo((select id from photo), 'Foto com dados pessoais') ->> 'taken_down')::boolean, true,
  'the admin takes a photo down');
select tests.act_as_anon();
select is(
  (select jsonb_array_length(r -> 'photos') from jsonb_array_elements(public.get_public_place_reviews('157a0000-0000-4000-8000-00000000000a') -> 'reviews') as r
   where r ->> 'author_name' = 'Sara L.'),
  0, 'the photo leaves the public read and the review stays');
select tests.act_as_postgres();
select is((select status::text from public.review_reports where review_id = tests.r157('sara')), 'upheld',
  'and the open request of that review closes as upheld');
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is((public.admin_restore_review_photo((select id from photo)) ->> 'taken_down')::boolean, false, 'the admin restores the photo');

-- Dismissing a request: the review stays live.
select tests.act_as('15700000-0000-4000-8000-000000000001');
create temp table third on commit drop as select public.request_review_analysis(tests.r157('tais'), 'wrong_place') as j;
grant select on third to authenticated;
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is(public.admin_dismiss_review_report((select (j -> 'report' ->> 'id')::uuid from third), 'A avaliação segue as regras')
  -> 'report' ->> 'status', 'dismissed', 'the admin dismisses a request');
select throws_ok(format($$ select public.admin_dismiss_review_report(%L, 'Outra decisão qualquer') $$, (select j -> 'report' ->> 'id' from third)),
  'P0001', 'report_not_open', 'a decided request is not decided again');

-- Asking again after a dismissal (decision of the owner, 02/12/2026,
-- option A): refused for the same review; a newer review that replaced it is
-- another review.
select tests.act_as('15700000-0000-4000-8000-000000000001');
select throws_ok(format($$ select public.request_review_analysis(%L, 'offensive') $$, tests.r157('tais')), 'P0001', 'report_already_decided',
  'after a dismissal, the salon cannot ask again about the same review');
select tests.act_as('15700000-0000-4000-8000-000000000002');
select throws_ok(format($$ select public.request_review_analysis(%L, 'personal_data') $$, tests.r157('tais')), 'P0001',
  'report_already_decided', 'nor another member of the team, with another reason');
select tests.act_as_postgres();
select tests.send157('tais2', '15700000-0000-4000-8000-000000000008', '157a0000-0000-4000-8000-00000000000a', 5, 2);
select tests.act_as('15700000-0000-4000-8000-000000000001');
select is(public.request_review_analysis(tests.r157('tais2'), 'offensive') -> 'report' ->> 'status', 'open',
  'a newer review that replaced it may be reported');

-- The author deletes with a request open.
select tests.act_as('15700000-0000-4000-8000-000000000002');
create temp table fourth on commit drop as select public.request_review_analysis(tests.r157('tais2'), 'personal_data') as j;
grant select on fourth to authenticated;
select tests.act_as('15700000-0000-4000-8000-000000000008');
select public.delete_my_review(tests.r157('tais2'));
select tests.act_as_postgres();
select results_eq(
  $$ select status::text, decision_reason, review_id from public.review_reports where id = (select (j -> 'report' ->> 'id')::uuid from fourth) $$,
  $$ values ('dismissed'::text, 'A autora apagou a avaliação'::text, null::uuid) $$,
  'the request open when the author deletes closes as dismissed by the system, and stays'
);
select is(
  (select count(*)::int from public.audit_log where table_name = 'review_reports' and action = 'review_report.decided'
   and actor_id = '15700000-0000-4000-8000-000000000005' and reason is not null),
  3, 'the history keeps each decision of the admin with who, when and why (FR-035)'
);

-- ---------------------------------------------------------------------------
-- "Faltou" after a published review (decision of the owner, 02/12/2026,
-- finding 7, option A): the review leaves the public view as before, and an
-- entry of the system opens in the list of the admin (reason
-- no_show_after_review, no note, no author in the salon), without a notice
-- and without anything for the client or another salon; the correction back
-- closes it with a decision of the system.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
create function tests.ap157(p_label text) returns uuid language sql stable security definer set search_path = ''
  as $$ select r.appointment_id from public.reviews r where r.id = (select id from rv where label = p_label) $$;
grant execute on function tests.ap157(text) to authenticated;
create function tests.system157(p_label text) returns setof public.review_reports language sql stable
  as $$ select * from public.review_reports x where x.review_id = (select id from rv where label = p_label)
          and x.reason = 'no_show_after_review' order by x.created_at, x.id $$;
select tests.send157('ursula', '15700000-0000-4000-8000-000000000009', '157a0000-0000-4000-8000-00000000000a', 1, 1);
create temp table notices_before on commit drop as select count(*)::int as n from public.notifications;
select tests.act_as('15700000-0000-4000-8000-000000000001');
select public.close_appointment(tests.ap157('ursula'), 'no_show');
select tests.act_as_postgres();
select is((select status::text from public.reviews where id = tests.r157('ursula')), 'cancelled_no_show',
  'the salon marks "faltou" after the review: it leaves the public view, as before');
select results_eq(
  $$ select status::text, note, requested_by, decided_at from tests.system157('ursula') $$,
  $$ values ('open'::text, null::text, null::uuid, null::timestamptz) $$,
  'an entry of the system opens: no note, no member of the salon as its author'
);
select is((select count(*)::int from public.notifications), (select n from notices_before), 'and nobody is told');
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is(
  (select x - 'id' - 'created_at' - 'review' || jsonb_build_object('review_id', x -> 'review' ->> 'id', 'review_status', x -> 'review' ->> 'status')
   from jsonb_array_elements(public.admin_list_review_reports()) as x where x ->> 'reason' = 'no_show_after_review'),
  jsonb_build_object('establishment', jsonb_build_object('id', '157a0000-0000-4000-8000-00000000000a', 'slug',
      (select slug from public.establishments where id = '157a0000-0000-4000-8000-00000000000a'), 'name', 'Studio Moderado'),
    'reason', 'no_show_after_review', 'source', 'system', 'note', null, 'status', 'open', 'decided_at', null,
    'decision_reason', null, 'review_id', tests.r157('ursula')::text, 'review_status', 'cancelled_no_show'),
  'the admin sees it in the list of requests, with the review and the salon, marked as of the system'
);
select is(
  (select array_agg(distinct x ->> 'source' order by x ->> 'source') from jsonb_array_elements(public.admin_list_review_reports('dismissed')) as x),
  array['salon'], 'the requests of the salons are marked as of the salon');
select tests.act_as('15700000-0000-4000-8000-000000000009');
select is(position('no_show_after_review' in public.list_my_appointments('past')::text), 0, 'the client sees nothing of it');
select tests.act_as('15700000-0000-4000-8000-000000000004');
select is(position('no_show_after_review' in public.list_salon_reviews('157a0000-0000-4000-8000-00000000000b')::text), 0,
  'nor another salon');
select throws_ok($$ select public.admin_list_review_reports() $$, '42501', null, 'which cannot read the list of the admin');
select tests.act_as('15700000-0000-4000-8000-000000000001');
select throws_ok(format($$ select public.request_review_analysis(%L, 'no_show_after_review') $$, tests.r157('sara')), 'P0001',
  'invalid_request', 'a salon cannot choose the reason of the system');

-- A photo taken down meanwhile does not decide the entry of the system.
select tests.act_as_postgres();
create temp table ursula_photo on commit drop as
select p.id from public.review_photos p where p.review_id = tests.r157('ursula');
grant select on ursula_photo to authenticated;
select tests.act_as('15700000-0000-4000-8000-000000000005');
select public.admin_take_down_review_photo((select id from ursula_photo), 'Foto com dados pessoais da cliente');
select tests.act_as_postgres();
select is((select status::text from tests.system157('ursula')), 'open', 'a photo taken down does not close the entry of the system');

-- The correction back closes it with a decision of the system.
select tests.act_as('15700000-0000-4000-8000-000000000002');
select public.close_appointment(tests.ap157('ursula'), 'completed');
select tests.act_as_postgres();
select is((select status::text from public.reviews where id = tests.r157('ursula')), 'published', 'the salon corrects: the review comes back');
select ok(
  (select status = 'dismissed' and decided_by is null and decided_at is not null and decision_reason is not null from tests.system157('ursula')),
  'and the entry closes by itself with a decision of the system');
select tests.act_as('15700000-0000-4000-8000-000000000001');
select is(
  (select r -> 'report' from jsonb_array_elements(public.list_salon_reviews('157a0000-0000-4000-8000-00000000000a') -> 'reviews') as r
   where r ->> 'id' = tests.r157('ursula')::text),
  'null'::jsonb, 'the salon never sees the entry of the system');
select is(public.request_review_analysis(tests.r157('ursula'), 'offensive') -> 'report' ->> 'status', 'open',
  'and an entry of the system closed as dismissed does not keep the salon from asking');

-- "Faltou" again, while the salon has a request open about another review.
select tests.act_as('15700000-0000-4000-8000-000000000001');
select public.request_review_analysis(tests.r157('sara'), 'advertising');
select public.close_appointment(tests.ap157('sara'), 'no_show');
select public.close_appointment(tests.ap157('ursula'), 'no_show');
select tests.act_as_postgres();
select is((select count(*)::int from tests.system157('ursula')), 2, '"faltou" again opens a new entry');
select is(
  (select array_agg(reason::text order by reason::text) from public.review_reports where review_id = tests.r157('sara') and status = 'open'),
  array['advertising', 'no_show_after_review'], 'the entry of the system and an open request of the salon live side by side');
select tests.act_as('15700000-0000-4000-8000-000000000001');
select public.close_appointment(tests.ap157('sara'), 'completed');
select tests.act_as_postgres();
select is(
  (select array_agg(reason::text || ':' || status::text order by reason::text) from public.review_reports
   where review_id = tests.r157('sara') and reason in ('advertising', 'no_show_after_review')),
  array['advertising:open', 'no_show_after_review:dismissed'], 'the correction closes only the entry of the system');
create temp table ursula_open on commit drop as select id from tests.system157('ursula') where status = 'open';
grant select on ursula_open to authenticated;
select tests.act_as('15700000-0000-4000-8000-000000000005');
select is(public.admin_dismiss_review_report((select id from ursula_open), 'A falta foi confirmada pelo salão')
  -> 'report' ->> 'status', 'dismissed', 'the admin can decide the entry of the system');

-- A review already taken down when "faltou" is marked opens nothing.
select tests.act_as('15700000-0000-4000-8000-000000000001');
select public.close_appointment(tests.ap157('ursula'), 'completed');
select tests.act_as('15700000-0000-4000-8000-000000000005');
select public.admin_take_down_review(tests.r157('ursula'), 'Texto ofensivo contra a equipe');
select tests.act_as('15700000-0000-4000-8000-000000000001');
select public.close_appointment(tests.ap157('ursula'), 'no_show');
select tests.act_as_postgres();
select is((select count(*)::int from tests.system157('ursula') where status = 'open'), 0,
  'a review taken down before "faltou" opens no entry (it was not public)');

-- The history of the entries of the system (recheck of 02/12/2026, finding
-- 1): no row of their life carries the salon, so nobody of the salon reads
-- them; the admin reads all of them, opened and closed by the system.
create temp table system_ids on commit drop as
select id from public.review_reports where requested_by is null;
grant select on system_ids to authenticated;
create function tests.audit157() returns int language sql stable as $$
  select count(*)::int from public.audit_log where table_name = 'review_reports' and record_id in (select id from system_ids) $$;
grant execute on function tests.audit157() to authenticated;
select is((select count(*)::int from system_ids), 3, 'three entries of the system were opened');
select tests.act_as('15700000-0000-4000-8000-000000000001');
select is(tests.audit157(), 0, 'the owner reads no audit row of the entries of the system');
select tests.act_as('15700000-0000-4000-8000-000000000002');
select is(tests.audit157(), 0, 'nor the manager');
select tests.act_as('15700000-0000-4000-8000-000000000003');
select is(tests.audit157(), 0, 'nor the professional');
select tests.act_as('15700000-0000-4000-8000-000000000004');
select is(tests.audit157(), 0, 'nor the owner of another salon');
select tests.act_as('15700000-0000-4000-8000-000000000005');
select results_eq(
  $$ select action, actor_capacity, actor_id, establishment_id, count(*)::int from public.audit_log
     where table_name = 'review_reports' and record_id in (select id from system_ids)
     group by 1, 2, 3, 4 order by 1, 2 $$,
  $$ values ('review_report.decided'::text, 'platform_admin'::text, '15700000-0000-4000-8000-000000000005'::uuid, null::uuid, 1),
            ('review_report.decided', 'system', null, null, 2),
            ('review_report.requested', 'system', null, null, 3) $$,
  'the admin reads every row: opened and closed by the system, one decided by the admin, none with the salon'
);
select tests.act_as('15700000-0000-4000-8000-000000000001');
select ok(
  (select count(*) from public.audit_log where table_name = 'review_reports' and action = 'review_report.requested'
     and new_data ->> 'reason' = 'advertising' and actor_capacity = 'owner') = 1,
  'the requests of the salon stay in its history, as before');
select tests.act_as_postgres();
select is(
  (select decision_reason from public.review_reports where review_id = tests.r157('sara') and requested_by is null),
  'O salão desfez a falta e a avaliação voltou ao ar', 'the closing of the system says how the review came back');

select * from finish();
rollback;
