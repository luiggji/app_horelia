-- The life of a review (spec 007, M3 and M4; US-072; FR-011, FR-013,
-- FR-020, FR-021; answers 2 and P3): replaced by the review of a newer
-- visit, deleted by the author, cancelled when the salon corrects the visit
-- to "faltou" and back when it goes back to "concluído", the send and the
-- correction in either order, the frozen columns and the transitions, and
-- the cards of "Anteriores" in each situation. Days are local days of the
-- salon; the clock is passed as p_now where a rule reads it.
begin;

select plan(37);

select tests.create_user('dona@ciclo.test', 'Dona Ciclo', '15200000-0000-4000-8000-000000000001');
select tests.create_client('maria@ciclo.test', 'Maria Ciclo Lima', '+5543990000181', '15200000-0000-4000-8000-000000000002');
select tests.create_client('joana@ciclo.test', 'Joana Ciclo', '+5543990000182', '15200000-0000-4000-8000-000000000003');
select tests.create_user('admin@ciclo.test', 'Admin Ciclo', '15200000-0000-4000-8000-000000000004');
select tests.add_platform_role('15200000-0000-4000-8000-000000000004', 'admin');
select tests.create_agenda_salon('15200000-0000-4000-8000-000000000001', '152a0000-0000-4000-8000-00000000000a');

create temp table v on commit drop as select private.local_date(now(), 'America/Sao_Paulo') as today;
create temp table appt (label text primary key, id uuid);
insert into appt
select 'old', tests.add_appointment('15200000-0000-4000-8000-000000000002', tests.ref('152a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 9, '10:00'), null, null, 'completed') from v
union all
select 'new', tests.add_appointment('15200000-0000-4000-8000-000000000002', tests.ref('152a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '10:00'), null, null, 'completed') from v
union all
select 'race_a', tests.add_appointment('15200000-0000-4000-8000-000000000003', tests.ref('152a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 3, '10:00'), null, null, 'completed') from v
union all
select 'race_b', tests.add_appointment('15200000-0000-4000-8000-000000000003', tests.ref('152a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 4, '10:00'), null, null, 'completed') from v
union all
select 'down', tests.add_appointment('15200000-0000-4000-8000-000000000003', tests.ref('152a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 5, '10:00'), null, null, 'completed') from v;
grant select on appt, v to authenticated;
create function tests.a152(p_label text) returns uuid language sql stable as $$ select id from appt where label = p_label $$;
grant execute on function tests.a152(text) to authenticated;
create function tests.r152(p_label text) returns public.reviews language sql stable security definer set search_path = ''
  as $$ select r.* from public.reviews r where r.appointment_id = tests.a152(p_label) $$;
grant execute on function tests.r152(text) to authenticated;
create function tests.rating152() returns public.establishment_ratings language sql stable security definer set search_path = ''
  as $$ select r.* from public.establishment_ratings r where r.establishment_id = '152a0000-0000-4000-8000-00000000000a' $$;

-- ---------------------------------------------------------------------------
-- A newer visit replaces the live review in the same salon (answer 2)
-- ---------------------------------------------------------------------------
-- Sent a day ago (the clock of the send is its publication date).
select tests.claims_as('15200000-0000-4000-8000-000000000002');
select private.submit_review_at(tests.a152('old'), 2, array['service'], null, '[]', false, null, now() - interval '1 day');
select tests.act_as_postgres();
select is(((tests.rating152()).live_count, (tests.rating152()).rating_sum)::text, '(1,2)', 'the first review counts in the rating');
select tests.act_as('15200000-0000-4000-8000-000000000002');
create temp table second on commit drop as select public.submit_review(tests.a152('new'), 5, array['result']) as j;
grant select on second to authenticated;
select is((select (j ->> 'replaced_review_id')::uuid from second), (tests.r152('old')).id, 'the new review says which one it replaced');
select tests.act_as_postgres();
select is((tests.r152('old')).status::text, 'replaced', 'the old review is replaced');
select is((tests.r152('old')).replaced_by_review_id, (tests.r152('new')).id, 'and points to the new one');
select is(((tests.rating152()).live_count, (tests.rating152()).rating_sum)::text, '(1,5)', 'the rating counts only the new one');
select is((tests.rating152()).highlight_counts, '{"result": 1}'::jsonb, 'and only its highlights');
select tests.claims_as('15200000-0000-4000-8000-000000000002');
select is(
  private.appointment_json(tests.a152('old'), now()) -> 'review' ->> 'status', 'replaced', 'the old card says replaced'
);
select is(
  (private.appointment_json(tests.a152('old'), now()) -> 'review' ->> 'replaced_by_published_at')::timestamptz,
  (tests.r152('new')).published_at, 'with the date of the new review ("Substituída pela sua avaliação de…")'
);
select is(private.appointment_json(tests.a152('old'), now()) -> 'rating', 'null'::jsonb, 'and no rating, which only a live review shows');
select is((private.appointment_json(tests.a152('new'), now()) ->> 'rating')::int, 5, 'the new card has the rating');
select is((private.appointment_json(tests.a152('new'), now()) ->> 'can_review')::boolean, false, 'and cannot be reviewed again');

-- ---------------------------------------------------------------------------
-- The author deletes (FR-021): the row goes, "Avaliar" comes back in the
-- window and not after it
-- ---------------------------------------------------------------------------
select tests.act_as('15200000-0000-4000-8000-000000000002');
select is(
  public.delete_my_review((tests.r152('new')).id),
  jsonb_build_object('appointment_id', tests.a152('new'), 'can_review', true),
  'deleting answers the visit and that it can be reviewed again'
);
select tests.act_as_postgres();
select is((tests.r152('new')).id, null, 'the row is gone');
select is(((tests.rating152()).live_count, (tests.rating152()).rating_sum)::text, '(0,0)', 'and leaves the rating');
select is((tests.r152('old')).status::text, 'replaced', 'the one it replaced stays replaced');
select is((tests.r152('old')).replaced_by_review_id, null, 'without the pointer to the deleted one');
select is(
  (select count(*)::int from public.audit_log where table_name = 'reviews' and action = 'review.deleted'
   and old_data = jsonb_build_object('status', 'published', 'rating', 5)),
  1, 'the history keeps the deletion with the situation and the rating only'
);
select is(
  (select count(*)::int from public.audit_log where table_name = 'reviews' and (old_data::text || coalesce(new_data::text, '')) like '%Maria%'),
  0, 'and never the name of the author'
);
select tests.claims_as('15200000-0000-4000-8000-000000000002');
select is((private.appointment_json(tests.a152('new'), now()) ->> 'can_review')::boolean, true, 'the card offers "Avaliar" again');
select is(
  (private.appointment_json(tests.a152('new'), (select private.local_day_start(today - 2 + 31, 'America/Sao_Paulo') from v)) ->> 'can_review')::boolean,
  false, 'but not after the 30 days'
);
select is(
  (private.appointment_json(tests.a152('new'), now()) ->> 'review_deadline')::timestamptz,
  (select private.local_day_start(today - 2 + 31, 'America/Sao_Paulo') from v),
  'the card has the deadline'
);
select tests.act_as('15200000-0000-4000-8000-000000000003');
select throws_ok(format($$ select public.delete_my_review(%L) $$, (tests.r152('old')).id), 'P0002', 'not_found',
  'another account cannot delete her review');

-- ---------------------------------------------------------------------------
-- The salon corrects to "faltou" and back (FR-013; answer P3), in either
-- order with the send
-- ---------------------------------------------------------------------------
select public.submit_review(tests.a152('race_a'), 4, array['ambience']);
select tests.act_as_postgres();
select is(((tests.rating152()).live_count, (tests.rating152()).rating_sum)::text, '(1,4)', 'a live review of Joana');
update public.appointments set status = 'no_show' where id = tests.a152('race_a');
select is((tests.r152('race_a')).status::text, 'cancelled_no_show', 'the send first, then "faltou": the review is cancelled');
select is(((tests.rating152()).live_count, (tests.rating152()).rating_sum)::text, '(0,0)', 'and leaves the rating in the same transaction');
select tests.claims_as('15200000-0000-4000-8000-000000000003');
select is(private.appointment_json(tests.a152('race_a'), now()) -> 'review' ->> 'status', 'cancelled_no_show',
  'the card knows the review was cancelled by the no show');
select tests.act_as_postgres();
update public.appointments set status = 'completed' where id = tests.a152('race_a');
select is((tests.r152('race_a')).status::text, 'published', 'back to "concluído": the review is published again');
select is(((tests.rating152()).live_count, (tests.rating152()).rating_sum)::text, '(1,4)', 'and counts again');

-- "Faltou" first, then the send: refused.
update public.appointments set status = 'no_show' where id = tests.a152('race_b');
select tests.act_as('15200000-0000-4000-8000-000000000003');
select throws_ok(format($$ select public.submit_review(%L, 5) $$, tests.a152('race_b')), 'P0001', 'review_not_allowed',
  '"faltou" first, then the send: refused');
select tests.act_as_postgres();
update public.appointments set status = 'completed' where id = tests.a152('race_b');
select tests.act_as('15200000-0000-4000-8000-000000000003');
select public.submit_review(tests.a152('race_b'), 3);
select tests.act_as_postgres();
select is((tests.r152('race_a')).status::text, 'replaced', 'a newer review of the same author in the salon replaces it');
-- race_a back and forth while race_b is live: replaced, never two live.
update public.appointments set status = 'no_show' where id = tests.a152('race_b');
update public.appointments set status = 'completed' where id = tests.a152('race_b');
select is((tests.r152('race_b')).status::text, 'published', 'race_b back to published when there is no other live review');

-- A review taken down by the admin stays taken down across the correction.
select tests.act_as_postgres();
insert into public.reviews (establishment_id, appointment_id, author_profile_id, author_name, rating, service_names, niche_codes,
  status, taken_down_reason, taken_down_by)
values ('152a0000-0000-4000-8000-00000000000a', tests.a152('down'), null, 'Cliente da Horélia', 1, '{"Manicure"}', '{"unhas"}',
  'taken_down', 'Texto ofensivo contra a equipe', '15200000-0000-4000-8000-000000000004');
update public.appointments set status = 'no_show' where id = tests.a152('down');
select is((tests.r152('down')).status::text, 'cancelled_no_show', 'a review taken down is cancelled by the no show');
update public.appointments set status = 'completed' where id = tests.a152('down');
select is((tests.r152('down')).status::text, 'taken_down', 'and comes back taken down, never published, with "concluído"');

-- ---------------------------------------------------------------------------
-- Frozen columns and transitions
-- ---------------------------------------------------------------------------
select throws_ok(format($$ update public.reviews set rating = 1 where id = %L $$, (tests.r152('race_b')).id), 'P0001', 'frozen_column',
  'the rating never changes (no edit)');
select throws_ok(format($$ update public.reviews set body = 'Outro texto' where id = %L $$, (tests.r152('race_b')).id), 'P0001', 'frozen_column',
  'nor the text');
select throws_ok(format($$ update public.reviews set author_name = 'Outra P.' where id = %L $$, (tests.r152('race_b')).id), 'P0001', 'frozen_column',
  'nor the name, outside the deletion of the account');
select throws_ok(format($$ update public.reviews set status = 'published' where id = %L $$, (tests.r152('old')).id), 'P0001',
  'invalid_status_transition', 'a replaced review never comes back');

select * from finish();
rollback;
