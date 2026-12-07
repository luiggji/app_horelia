-- The notices of the reviews (spec 007, M7; FR-032, FR-036; contracts/
-- avisos.md): "Como foi?" is born when a visit becomes completed (by the
-- salon, by the automatic close, back from "faltou"), two hours after the
-- end, out of the quiet hours of the salon, one per visit, cancelled by the
-- review, the no show and the deletion of the account, never after the
-- window; the delivery and the claim check it again; the choice "Como foi o
-- atendimento" turns off the e-mail and the push and keeps the list; "O
-- salão respondeu" goes only to the list, once per review; the texts and the
-- short data of the push. Every clock is a local time of the salon, passed
-- as p_now; what runs through a trigger (now()) is checked only for what
-- does not depend on the hour.
begin;

select plan(34);

select tests.create_user('dona@avisos7.test', 'Dona Avisos', '15800000-0000-4000-8000-000000000001');
select tests.create_client('nina@avisos7.test', 'Nina Ramos', '+5543990000221', '15800000-0000-4000-8000-000000000002');
select tests.create_client('olga@avisos7.test', 'Olga Pires', '+5543990000222', '15800000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('15800000-0000-4000-8000-000000000001', '158a0000-0000-4000-8000-00000000000a', 'Studio Avisos');

create temp table v on commit drop as select private.local_date(now(), 'America/Sao_Paulo') as today;
create temp table appt (label text primary key, id uuid);
-- Open visits of Nina, still to be closed (completed later in the test).
insert into appt
select 'by_salon', tests.add_appointment('15800000-0000-4000-8000-000000000002', tests.ref('158a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '10:00')) from v
union all
select 'auto', tests.add_appointment('15800000-0000-4000-8000-000000000002', tests.ref('158a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 3, '10:00')) from v
union all
select 'clock', tests.add_appointment('15800000-0000-4000-8000-000000000002', tests.ref('158a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 4, '10:00')) from v
union all
select 'late', tests.add_appointment('15800000-0000-4000-8000-000000000002', tests.ref('158a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 4, '19:00')) from v
union all
select 'olga', tests.add_appointment('15800000-0000-4000-8000-000000000003', tests.ref('158a0000-0000-4000-8000-00000000000a', 'bianca'),
  tests.at(today - 2, '14:00')) from v;
create function tests.a158(p_label text) returns uuid language sql stable as $$ select id from appt where label = p_label $$;
create function tests.n158(p_label text) returns public.notifications language sql stable
  as $$ select n.* from public.notifications n where n.dedupe_key = 'review_invitation:' || tests.a158(p_label) $$;

-- ---------------------------------------------------------------------------
-- Born when the visit becomes completed (answer P2)
-- ---------------------------------------------------------------------------
select is(tests.n158('by_salon'), null::public.notifications, 'no invitation while the visit is open');
update public.appointments set status = 'completed', closed_at = now() where id = tests.a158('by_salon');
select ok((tests.n158('by_salon')).status in ('scheduled', 'delivered'), 'the salon marks it completed: the invitation is born');
select is((tests.n158('by_salon')).recipient_profile_id, '15800000-0000-4000-8000-000000000002'::uuid, 'for the client of the visit');
select ok(private.auto_close_appointments(now()) >= 1, 'the automatic close completes the visit left open');
select ok((tests.n158('auto')).status in ('scheduled', 'delivered'), 'and the invitation is born');

-- The moment, with a fixed clock: two hours after the end, out of 21h to 8h.
delete from public.notifications where dedupe_key like 'review_invitation:%';
update public.appointments set status = 'completed' where id in (tests.a158('clock'), tests.a158('late'));
delete from public.notifications where dedupe_key like 'review_invitation:%';
select private.schedule_review_invitation(tests.a158('clock'), (select tests.at(today - 4, '11:30') from v));
select is((tests.n158('clock')).deliver_at, (select tests.at(today - 4, '13:00') from v), 'two hours after the end (FR-036)');
select is((tests.n158('clock')).status::text, 'scheduled', 'scheduled until then');
select private.schedule_review_invitation(tests.a158('late'), (select tests.at(today - 4, '20:30') from v));
select is((tests.n158('late')).deliver_at, (select tests.at(today - 3, '08:00') from v),
  'an end at 20h would make it 22h: it goes at 8h of the next day, in the time zone of the salon');
select private.schedule_review_invitation(tests.a158('clock'), (select tests.at(today - 4, '12:00') from v));
select is((select count(*)::int from public.notifications where dedupe_key = 'review_invitation:' || tests.a158('clock')), 1,
  'one per visit');
select is((tests.n158('clock')).deliver_at, (select tests.at(today - 4, '13:00') from v), 'a second call does not move it');
-- The closing much later, in the night: at 8h.
delete from public.notifications where dedupe_key = 'review_invitation:' || tests.a158('clock');
select private.schedule_review_invitation(tests.a158('clock'), (select tests.at(today - 2, '00:07') from v));
select is((tests.n158('clock')).deliver_at, (select tests.at(today - 2, '08:00') from v),
  'completed at midnight by the automatic close: at 8h, not two hours after the end');
-- Never after the window: the last half hour of the 30th day goes past it.
delete from public.notifications where dedupe_key = 'review_invitation:' || tests.a158('clock');
select is(
  private.schedule_review_invitation(tests.a158('clock'),
    (select private.local_day_start(today - 4 + 31, 'America/Sao_Paulo') - interval '30 minutes' from v)),
  null, 'an invitation that would leave after the window is not born');

-- ---------------------------------------------------------------------------
-- Cancelled: by the no show, back from "faltou", by the review, by the
-- deletion of the account
-- ---------------------------------------------------------------------------
select private.schedule_review_invitation(tests.a158('clock'), (select tests.at(today - 4, '11:30') from v));
update public.appointments set status = 'no_show' where id = tests.a158('clock');
select is((tests.n158('clock')).status::text, 'cancelled', 'the salon corrects to "faltou": the invitation is cancelled');
update public.appointments set status = 'completed' where id = tests.a158('clock');
select ok((tests.n158('clock')).status in ('scheduled', 'delivered'), 'back to "concluído": the same invitation comes back');
select is((select count(*)::int from public.notifications where dedupe_key = 'review_invitation:' || tests.a158('clock')), 1,
  'still one for the visit');
-- Delivered, it is never repeated.
select private.deliver_notification((tests.n158('clock')).id, now());
update public.appointments set status = 'no_show' where id = tests.a158('clock');
update public.appointments set status = 'completed' where id = tests.a158('clock');
select is((tests.n158('clock')).status::text, 'delivered', 'one already delivered is not repeated by "faltou" and back');

-- The delivery checks it: reviewed before it was due, it is cancelled.
select private.schedule_review_invitation(tests.a158('late'), (select tests.at(today - 4, '20:30') from v));
select tests.claims_as('15800000-0000-4000-8000-000000000002');
select private.submit_review_at(tests.a158('late'), 5, '{}', null, '[]', false, null, (select tests.at(today - 4, '21:00') from v));
select tests.act_as_postgres();
select is((tests.n158('late')).status::text, 'cancelled', 'the review cancels the scheduled invitation');
update public.notifications set status = 'scheduled' where id = (tests.n158('late')).id;
select private.deliver_notification((tests.n158('late')).id, (select tests.at(today - 3, '08:00') from v));
select is((tests.n158('late')).status::text, 'cancelled', 'and the delivery refuses one of a visit already reviewed');

-- ---------------------------------------------------------------------------
-- The channels: the choice, the claim, the quiet hours at the claim
-- ---------------------------------------------------------------------------
select private.set_notification_channel('email', true);
select private.set_notification_channel('push', true);
select tests.act_as('15800000-0000-4000-8000-000000000003');
select public.register_push_device('codigo-falso-158-olga-aparelho', 'prod');
select tests.act_as_postgres();
update public.appointments set status = 'completed' where id = tests.a158('olga');
delete from public.notifications where dedupe_key = 'review_invitation:' || tests.a158('olga');
select private.schedule_review_invitation(tests.a158('olga'), (select tests.at(today - 2, '15:00') from v));
select private.deliver_notification((tests.n158('olga')).id, (select tests.at(today - 2, '17:00') from v));
select is(
  (select array_agg(channel::text || ':' || status::text order by channel) from public.notification_deliveries where notification_id = (tests.n158('olga')).id),
  array['email:queued', 'push:queued'], 'delivered: an e-mail and a push are queued'
);
select is(
  (select array_agg(i ->> 'channel' order by i ->> 'channel')
   from jsonb_array_elements(private.claim_notification_deliveries_at(50, (select tests.at(today - 2, '22:00') from v))) as i
   where i ->> 'kind' = 'review_invitation'),
  null, 'claimed at 22h, neither goes'
);
select is(
  (select array_agg(distinct next_attempt_at) from public.notification_deliveries where notification_id = (tests.n158('olga')).id),
  (select array[tests.at(today - 1, '08:00')] from v), 'both wait for 8h of the salon, the e-mail too'
);
select is(
  (select i -> 'push' from jsonb_array_elements(private.claim_notification_deliveries_at(50, (select tests.at(today - 1, '09:00') from v))) as i
   where i ->> 'kind' = 'review_invitation' and i ->> 'channel' = 'push'),
  (select jsonb_build_object('notification_id', (tests.n158('olga')).id, 'kind', 'review_invitation', 'establishment_name', 'Studio Avisos',
     'timezone', 'America/Sao_Paulo', 'appointment_id', tests.a158('olga'),
     'expires_at', private.utc_text(private.local_day_start(today - 2 + 31, 'America/Sao_Paulo'))) from v),
  'at 9h the push goes with the visit and the end of the window, never the service (Q7)'
);
-- Stale at the claim: reviewed after the delivery, before the e-mail went.
update public.notification_deliveries set status = 'queued', next_attempt_at = (select tests.at(today - 1, '09:00') from v)
where notification_id = (tests.n158('olga')).id;
select tests.claims_as('15800000-0000-4000-8000-000000000003');
select private.submit_review_at(tests.a158('olga'), 4, '{}', null, '[]', false, null, (select tests.at(today - 1, '09:30') from v));
select tests.act_as_postgres();
select private.claim_notification_deliveries_at(50, (select tests.at(today - 1, '10:00') from v));
select is(
  (select array_agg(channel::text || ':' || status::text || ':' || last_error_code order by channel) from public.notification_deliveries
   where notification_id = (tests.n158('olga')).id),
  array['email:skipped:stale', 'push:skipped:stale'], 'the claim skips the e-mail and the push of a visit already reviewed'
);
-- The choice "Como foi o atendimento" off: no e-mail, no push, the list keeps it.
select tests.act_as('15800000-0000-4000-8000-000000000002');
select is((public.set_notification_preference('review_invitation', false) ->> 'review_invitation')::boolean, false,
  'the client turns off "Como foi o atendimento"');
select tests.act_as_postgres();
delete from public.notifications where dedupe_key = 'review_invitation:' || tests.a158('by_salon');
select private.schedule_review_invitation(tests.a158('by_salon'), (select tests.at(today - 2, '11:30') from v));
select private.deliver_notification((tests.n158('by_salon')).id, (select tests.at(today - 2, '13:00') from v));
select is((tests.n158('by_salon')).status::text, 'delivered', 'the invitation is still in the list of the app');
select is((select count(*)::int from public.notification_deliveries where notification_id = (tests.n158('by_salon')).id), 0,
  'with no e-mail and no push');

-- ---------------------------------------------------------------------------
-- "O salão respondeu": only in the list, once per review
-- ---------------------------------------------------------------------------
create temp table olga_review on commit drop as select id from public.reviews where appointment_id = tests.a158('olga');
grant select on olga_review to authenticated;
select tests.act_as('15800000-0000-4000-8000-000000000001');
select public.save_review_reply((select id from olga_review), 'Obrigada, Olga!');
select public.save_review_reply((select id from olga_review), 'Obrigada, Olga! Volte logo.');
select public.delete_review_reply((select id from olga_review));
select public.save_review_reply((select id from olga_review), 'Obrigada de novo!');
select tests.act_as_postgres();
select results_eq(
  $$ select status::text, title, body, recipient_profile_id from public.notifications where kind = 'review_replied' $$,
  $$ values ('delivered'::text, 'Resposta do salão'::text, 'Studio Avisos respondeu à sua avaliação.'::text,
             '15800000-0000-4000-8000-000000000003'::uuid) $$,
  'the first reply tells the author once, at once; editing, deleting and publishing again do not tell her again'
);
select is(
  (select count(*)::int from public.notification_deliveries d join public.notifications n on n.id = d.notification_id where n.kind = 'review_replied'),
  0, 'with no e-mail and no push, even with both channels on (answer 6)'
);
select is(
  (select payload - 'review_id' - 'appointment_id' - 'establishment_id' from public.notifications where kind = 'review_replied'),
  '{"establishment_slug": null, "establishment_name": "Studio Avisos"}'::jsonb || jsonb_build_object('establishment_slug',
    (select slug from public.establishments where id = '158a0000-0000-4000-8000-00000000000a')),
  'its data: the review, the visit and the salon with the slug to open the tab'
);

-- ---------------------------------------------------------------------------
-- The texts (contracts/avisos.md, "Textos")
-- ---------------------------------------------------------------------------
select is(
  (private.notification_text('review_invitation', '{"establishment_name": "Studio Bela Flor", "services": ["Manicure em gel"]}', 'America/Sao_Paulo')).body,
  'Studio Bela Flor: como foi o seu atendimento de manicure em gel? Conte em poucos toques.', 'the text with one service'
);
select is(
  (private.notification_text('review_invitation', '{"establishment_name": "Studio Bela Flor", "services": ["Manicure", "Escova"]}', 'America/Sao_Paulo')).body,
  'Studio Bela Flor: como foi o seu atendimento? Conte em poucos toques.', 'with more than one, only "o seu atendimento"'
);
select is((private.notification_text('review_invitation', '{}', 'America/Sao_Paulo')).title, 'Como foi?', 'the title');

-- ---------------------------------------------------------------------------
-- The deletion of the account takes her invitations
-- ---------------------------------------------------------------------------
select private.erase_account('15800000-0000-4000-8000-000000000002', 'admin');
select is((select count(*)::int from public.notifications where recipient_profile_id = '15800000-0000-4000-8000-000000000002'), 0,
  'the deletion of the account takes her invitations');

-- Spec 008, M3: a completed visit of a record without an account never asks
-- "Como foi?" (no account to ask).
select tests.act_as_postgres();
create temp table r008 on commit drop as
select tests.add_record_appointment(
  tests.add_salon_client('158a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'),
  tests.ref('158a0000-0000-4000-8000-00000000000a', 'bianca'), (select tests.at(today - 2, '16:00') from v), null,
  '15800000-0000-4000-8000-000000000001') as id;
update public.appointments set status = 'completed', closed_at = now() where id = (select id from r008);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = (select id from r008) and n.kind = 'review_invitation'),
  0,
  'spec 008: no invitation for a visit of a record without an account'
);

select * from finish();
rollback;
