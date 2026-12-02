-- The reply of the salon (spec 007, M6; US-075; FR-029 to FR-031): owner and
-- manager publish, edit and delete; the same text again changes nothing; the
-- professional reads without replying; the salon A neither reads the
-- internal reviews nor replies to the ones of the salon B; a reply only to a
-- live review; the history in audit_log; nothing of the author's account in
-- what the team reads.
begin;

select plan(28);

select tests.create_user('dona@resposta.test', 'Dona Resposta', '15600000-0000-4000-8000-000000000001');
select tests.create_user('gerente@resposta.test', 'Gerente Resposta', '15600000-0000-4000-8000-000000000002');
select tests.create_user('pro@resposta.test', 'Pro Resposta', '15600000-0000-4000-8000-000000000003');
select tests.create_user('donab@resposta.test', 'Dona B Resposta', '15600000-0000-4000-8000-000000000004');
select tests.create_client('lia@resposta.test', 'Lia Campos', '+5543990000201', '15600000-0000-4000-8000-000000000005');
select tests.create_client('mel@resposta.test', 'Mel Duarte', '+5543990000202', '15600000-0000-4000-8000-000000000006');
select tests.create_agenda_salon('15600000-0000-4000-8000-000000000001', '156a0000-0000-4000-8000-00000000000a', 'Studio Resposta');
select tests.create_agenda_salon('15600000-0000-4000-8000-000000000004', '156a0000-0000-4000-8000-00000000000b', 'Ateliê Outro');
select tests.add_member('156a0000-0000-4000-8000-00000000000a', '15600000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('156a0000-0000-4000-8000-00000000000a', 'bianca'), '15600000-0000-4000-8000-000000000003');

-- Two reviews in A (one live, one taken down) and one in B, sent by the
-- clients through submit_review.
create temp table rv (label text primary key, id uuid);
grant select on rv to authenticated;
create function tests.send156(p_label text, p_client uuid, p_salon uuid, p_days int)
returns void
language plpgsql
as $$
declare
  v_appointment uuid := tests.add_appointment(p_client, tests.ref(p_salon, 'bianca'),
    tests.at(private.local_date(now(), 'America/Sao_Paulo') - p_days, '10:00'), null, null, 'completed');
begin
  perform tests.claims_as(p_client);
  insert into rv select p_label, (private.submit_review_at(v_appointment, 5, array['service'], 'Atendimento ótimo', '[]', false,
    null, now() - make_interval(days => p_days - 1)) ->> 'id')::uuid;
  perform tests.act_as_postgres();
end;
$$;
select tests.send156('a_live', '15600000-0000-4000-8000-000000000005', '156a0000-0000-4000-8000-00000000000a', 3);
select tests.send156('a_down', '15600000-0000-4000-8000-000000000006', '156a0000-0000-4000-8000-00000000000a', 4);
select tests.send156('b_live', '15600000-0000-4000-8000-000000000005', '156a0000-0000-4000-8000-00000000000b', 2);
update public.reviews set status = 'taken_down', taken_down_reason = 'Texto ofensivo contra a equipe'
where id = (select id from rv where label = 'a_down');
create function tests.r156(p_label text) returns uuid language sql stable as $$ select id from rv where label = p_label $$;
grant execute on function tests.r156(text) to authenticated;

-- ---------------------------------------------------------------------------
-- Owner and manager publish, edit and delete
-- ---------------------------------------------------------------------------
select tests.act_as('15600000-0000-4000-8000-000000000001');
select is(
  public.save_review_reply(tests.r156('a_live'), '  Obrigada pelo carinho, Lia!  ') -> 'reply' ->> 'body',
  'Obrigada pelo carinho, Lia!', 'the owner publishes a reply, without the spaces around it'
);
select is(public.save_review_reply(tests.r156('a_live'), 'Obrigada pelo carinho, Lia!') -> 'reply' ->> 'body',
  'Obrigada pelo carinho, Lia!', 'the same text again answers the same');
select tests.act_as_postgres();
select is((select count(*)::int from public.audit_log where table_name = 'review_replies' and record_id = tests.r156('a_live')), 1,
  'and changes nothing (one line of history)');
update public.review_replies set created_at = now() - interval '1 hour' where review_id = tests.r156('a_live');
select tests.act_as('15600000-0000-4000-8000-000000000002');
select is(public.save_review_reply(tests.r156('a_live'), 'Obrigada, Lia! Volte sempre.') -> 'reply' ->> 'body',
  'Obrigada, Lia! Volte sempre.', 'the manager edits it');
select is((public.save_review_reply(tests.r156('a_live'), 'Obrigada, Lia! Volte sempre.') -> 'reply' ->> 'edited')::boolean, true,
  'and it says edited');
select tests.act_as_postgres();
select results_eq(
  $$ select action, actor_capacity, old_data ->> 'body', new_data ->> 'body' from public.audit_log
     where table_name = 'review_replies' and record_id = tests.r156('a_live') order by created_at, action desc $$,
  $$ values ('review_reply.published'::text, 'owner'::text, null::text, 'Obrigada pelo carinho, Lia!'::text),
            ('review_reply.edited', 'manager', 'Obrigada pelo carinho, Lia!', 'Obrigada, Lia! Volte sempre.') $$,
  'the history has the old and the new text and the role (FR-030)'
);
select tests.act_as_anon();
select is(
  (public.get_public_place_reviews('156a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 -> 'reply') - 'updated_at',
  '{"establishment_name": "Studio Resposta", "body": "Obrigada, Lia! Volte sempre.", "edited": true}'::jsonb,
  'the public read shows the reply with the name of the salon'
);
select tests.act_as('15600000-0000-4000-8000-000000000001');
select is(public.delete_review_reply(tests.r156('a_live')) -> 'reply', 'null'::jsonb, 'the owner deletes the reply');
select is(public.delete_review_reply(tests.r156('a_live')) -> 'reply', 'null'::jsonb, 'deleting again answers the same');
select tests.act_as_postgres();
select is(
  (select old_data ->> 'body' from public.audit_log where table_name = 'review_replies' and action = 'review_reply.deleted'
   and record_id = tests.r156('a_live')),
  'Obrigada, Lia! Volte sempre.', 'the history keeps the deleted text'
);

-- ---------------------------------------------------------------------------
-- Refusals
-- ---------------------------------------------------------------------------
select tests.act_as('15600000-0000-4000-8000-000000000001');
select throws_ok(format($$ select public.save_review_reply(%L, 'Resposta') $$, tests.r156('a_down')), 'P0001', 'review_not_published',
  'a reply only to a live review');
select throws_ok(format($$ select public.save_review_reply(%L, '   ') $$, tests.r156('a_live')), 'P0001', 'invalid_request',
  'an empty reply is refused');
select throws_ok(format($$ select public.save_review_reply(%L, repeat('a', 501)) $$, tests.r156('a_live')), 'P0001', 'invalid_request',
  'a reply above 500 characters is refused');
select tests.act_as('15600000-0000-4000-8000-000000000003');
select throws_ok(format($$ select public.save_review_reply(%L, 'Obrigada!') $$, tests.r156('a_live')), '42501', null,
  'the professional cannot reply (forbidden)');
select throws_ok(format($$ select public.delete_review_reply(%L) $$, tests.r156('a_live')), '42501', null, 'nor delete a reply');

-- ---------------------------------------------------------------------------
-- What the team reads
-- ---------------------------------------------------------------------------
select tests.act_as('15600000-0000-4000-8000-000000000001');
select is(
  public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') - 'reviews' - 'next_cursor',
  '{"role": "owner", "can_reply": true, "summary": {"average": null, "count": 1, "unanswered": 1, "public_threshold": 3}}'::jsonb,
  'the owner reads the summary: the average by the rule of 3, the live count and the unanswered ones'
);
select is(
  (select array_agg(r ->> 'status' order by n) from jsonb_array_elements(public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') -> 'reviews') with ordinality as x (r, n)),
  array['published', 'taken_down'], 'the live and the taken down, the newest first');
select is(
  public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 1 ->> 'taken_down_reason',
  'Texto ofensivo contra a equipe', 'with the reason of the decision');
select ok(public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 ? 'report', 'the owner sees the request field');
select is(jsonb_array_length(public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a', 'unanswered') -> 'reviews'), 1,
  'the filter of the unanswered ones');
select tests.act_as('15600000-0000-4000-8000-000000000003');
select is(public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') ->> 'can_reply', 'false', 'the professional reads without can_reply');
select ok(not (public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') -> 'reviews' -> 0 ? 'report'), 'and without the request');
select throws_ok($$ select public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a', 'nada') $$, 'P0001', 'invalid_filter',
  'an unknown filter is refused');
select tests.act_as_postgres();
create temp table team on commit drop as
select public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a')::text as j from (select tests.claims_as('15600000-0000-4000-8000-000000000001')) as x;
select tests.act_as_postgres();
select is(
  (select count(*)::int from team where j like '%15600000-0000-4000-8000-000000000005%' or j like '%15600000-0000-4000-8000-000000000006%'
     or j like '%@resposta.test%' or j like '%+55439900002%' or j like '%author_profile_id%'),
  0, 'no account id, e-mail or phone of an author in what the team reads'
);

-- ---------------------------------------------------------------------------
-- The salon A and the salon B (US-075, scenario 7)
-- ---------------------------------------------------------------------------
select tests.act_as('15600000-0000-4000-8000-000000000001');
select throws_ok($$ select public.list_salon_reviews('156a0000-0000-4000-8000-00000000000b') $$, '42501', null,
  'the owner of A cannot read the internal reviews of B');
select throws_ok(format($$ select public.save_review_reply(%L, 'Invasão') $$, tests.r156('b_live')), 'P0002', 'not_found',
  'nor reply to a review of B (not_found, as an unknown id)');
select throws_ok(format($$ select public.delete_review_reply(%L) $$, tests.r156('b_live')), 'P0002', 'not_found',
  'nor delete its reply');
select tests.act_as_anon();
select throws_ok($$ select public.list_salon_reviews('156a0000-0000-4000-8000-00000000000a') $$, '42501', null, 'visitors cannot call it');

select * from finish();
rollback;
