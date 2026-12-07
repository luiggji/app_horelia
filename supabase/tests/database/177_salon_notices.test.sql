-- The notices when the salon acts (spec 008, M7; US-085; contracts/avisos.md;
-- FR-026 to FR-029): booking and rescheduling by the salon tell the client
-- with an account and never the salon (the promise to spec 010); without an
-- account, nothing; the reminder as any time (none under 30 minutes);
-- e-mail and push by the keys of channel; "Confirmações e lembretes" always
-- on; no text with the internal note, the note of the record, a reason or the
-- name of who acted.
begin;

select plan(19);

select tests.create_user('dona@avisos8.test', 'Dona Avisos', '17700000-0000-4000-8000-000000000001');
select tests.create_user('carla@avisos8.test', 'Carla Recepção', '17700000-0000-4000-8000-000000000002');
select tests.create_client('livia@avisos8.test', 'Lívia Santos', '+5543999990000', '17700000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('17700000-0000-4000-8000-000000000001', '177a0000-0000-4000-8000-00000000000a', 'Studio Bela Flor');
select tests.add_member('177a0000-0000-4000-8000-00000000000a', '17700000-0000-4000-8000-000000000002', 'manager');
update private.notification_channels set enabled = true where channel in ('email', 'push');
insert into public.push_devices (profile_id, token, platform, app_flavor) values ('17700000-0000-4000-8000-000000000003', 'token-livia-0000000000000000', 'android', 'dev');

create temp table v (k text primary key, id uuid);
grant all on v to public;
insert into v values
  ('salon', '177a0000-0000-4000-8000-00000000000a'),
  ('owner', '17700000-0000-4000-8000-000000000001'),
  ('manager', '17700000-0000-4000-8000-000000000002'),
  ('livia', '17700000-0000-4000-8000-000000000003'),
  ('ana', tests.ref('177a0000-0000-4000-8000-00000000000a', 'ana')),
  ('juliana', tests.ref('177a0000-0000-4000-8000-00000000000a', 'juliana')),
  ('escova', tests.ref('177a0000-0000-4000-8000-00000000000a', 'escova'));
insert into v values ('cida', tests.add_salon_client('177a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'));
insert into public.clients (establishment_id, profile_id) values ('177a0000-0000-4000-8000-00000000000a', '17700000-0000-4000-8000-000000000003');
insert into v select 'livia_record', c.id from public.clients c
  where c.establishment_id = '177a0000-0000-4000-8000-00000000000a' and c.profile_id = '17700000-0000-4000-8000-000000000003';
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
create function pg_temp.escova(p_staff text) returns jsonb language sql stable as $$
  select jsonb_build_array(jsonb_build_object('service_id', pg_temp.v('escova'), 'staff_member_id', pg_temp.v(p_staff))) $$;
grant execute on function pg_temp.escova(text) to public;

-- The manager books for Lívia (account) and for Dona Cida (no account), with
-- an internal note.
select tests.claims_as(pg_temp.v('manager'));
insert into v select 'appt', (private.salon_book_at(pg_temp.v('salon'), pg_temp.v('livia_record'), pg_temp.escova('ana'), null,
  tests.agenda_day(2), '10:00', true, true, gen_random_uuid(), 'Pediu desconto, não comentar', now()) -> 'appointment' ->> 'id')::uuid;
insert into v select 'cida_appt', (private.salon_book_at(pg_temp.v('salon'), pg_temp.v('cida'), pg_temp.escova('juliana'), null,
  tests.agenda_day(2), '10:00', true, true, gen_random_uuid(), 'Pediu desconto, não comentar', now()) -> 'appointment' ->> 'id')::uuid;
select tests.act_as_postgres();

select results_eq(
  $$ select n.kind::text, n.audience::text, n.recipient_profile_id from public.notifications n
     where n.appointment_id = pg_temp.v('appt') and n.kind <> 'appointment_reminder' $$,
  $$ values ('appointment_booked_by_establishment', 'client', pg_temp.v('livia')) $$,
  'booked by the salon: the client with an account gets "Horário marcado pelo salão", and only she'
);
select is(
  (select count(*)::int from public.notifications n where n.establishment_id = pg_temp.v('salon')
     and n.kind in ('establishment_new_appointment', 'appointment_confirmed')),
  0,
  'neither "Novo horário marcado" to the salon nor "Horário confirmado" (FR-029)'
);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = pg_temp.v('cida_appt')),
  0,
  'without an account, nothing'
);
select results_eq(
  $$ select n.status::text, n.audience::text from public.notifications n
     where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_reminder' $$,
  $$ values ('scheduled', 'client') $$,
  'the reminder is scheduled as for any time (FR-027)'
);
-- Delivered at once when it is daytime in the salon (or for the same day):
-- the text, the channels and the push.
select private.deliver_notification(n.id, n.deliver_at) from public.notifications n
where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_booked_by_establishment' and n.status = 'scheduled';
select results_eq(
  $$ select n.title, n.body from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_booked_by_establishment' $$,
  $$ values ('Horário marcado pelo salão',
             'Studio Bela Flor marcou um horário para você: Escova com Ana Paula, ' || private.format_local_when(tests.at(tests.agenda_day(2), '10:00'), 'America/Sao_Paulo') || '.') $$,
  'the text opens with the name of the salon, without an article'
);
select results_eq(
  $$ select d.channel::text, d.status::text from public.notification_deliveries d
     join public.notifications n on n.id = d.notification_id
     where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_booked_by_establishment' order by 1 $$,
  $$ values ('email', 'queued'), ('push', 'queued') $$,
  'it goes by e-mail and by push, by the keys of channel of the client'
);
select results_eq(
  $$ select x ->> 'appointment_id', x ->> 'starts_at', x ->> 'expires_at', x ->> 'kind'
     from (select private.push_data(n) as x from public.notifications n
           where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_booked_by_establishment') as y $$,
  $$ values (pg_temp.v('appt')::text, private.utc_text(tests.at(tests.agenda_day(2), '10:00')), private.utc_text(tests.at(tests.agenda_day(2), '10:00')),
             'appointment_booked_by_establishment') $$,
  'the push carries the appointment and its start'
);

-- "Confirmações e lembretes" never turns off: the e-mail follows only the
-- key of the channel.
update public.profile_notification_preferences set email_enabled = false where profile_id = pg_temp.v('livia');
insert into public.profile_notification_preferences (profile_id, email_enabled, waitlist_opening, review_invitation)
values (pg_temp.v('livia'), false, false, false)
on conflict (profile_id) do update set email_enabled = false, waitlist_opening = false, review_invitation = false;

-- ---------------------------------------------------------------------------
-- The salon reschedules
-- ---------------------------------------------------------------------------
select tests.claims_as(pg_temp.v('owner'));
select private.salon_reschedule_at(pg_temp.v('appt'),
  jsonb_build_array(jsonb_build_object('item_id', (select i.id from public.appointment_items i where i.appointment_id = pg_temp.v('appt')),
    'staff_member_id', pg_temp.v('juliana'))),
  null, tests.agenda_day(3), '11:00', true, now()) is not null;
select tests.act_as_postgres();
select results_eq(
  $$ select n.kind::text, n.recipient_profile_id, (n.payload ->> 'old_starts_at')::timestamptz, n.payload ->> 'appointment_id'
     from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_rescheduled_by_establishment' $$,
  $$ values ('appointment_rescheduled_by_establishment', pg_temp.v('livia'), tests.at(tests.agenda_day(2), '10:00'), pg_temp.v('appt')::text) $$,
  'rescheduled by the salon: the client gets "Seu horário mudou", with the time before'
);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'establishment_appointment_rescheduled'),
  0,
  'and the salon gets nothing'
);
select private.deliver_notification(n.id, n.deliver_at) from public.notifications n
where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_rescheduled_by_establishment' and n.status = 'scheduled';
select results_eq(
  $$ select n.title, n.body from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_rescheduled_by_establishment' $$,
  $$ values ('Seu horário mudou',
             'Studio Bela Flor mudou o seu horário para ' || private.format_local_when(tests.at(tests.agenda_day(3), '11:00'), 'America/Sao_Paulo')
             || ' com Juliana. Antes era ' || private.format_local_when(tests.at(tests.agenda_day(2), '10:00'), 'America/Sao_Paulo') || '.') $$,
  'the text says the new time, the professional and the time before'
);
select results_eq(
  $$ select d.channel::text from public.notification_deliveries d join public.notifications n on n.id = d.notification_id
     where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_rescheduled_by_establishment' order by 1 $$,
  $$ values ('push') $$,
  'with the e-mail off, only the push (the type itself is always on)'
);
select ok(
  exists (select 1 from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_reminder'
    and n.status = 'scheduled' and n.payload ->> 'professionals' = 'Juliana'),
  'the reminder was made again with the new time and professional'
);

-- Nothing of the team goes to a text.
select is(
  (select count(*)::int from public.notifications n where n.establishment_id = pg_temp.v('salon')
     and (coalesce(n.body, '') || n.payload::text) ~* 'desconto|Carla|Dona Avisos|comentar'),
  0,
  'no notice carries the internal note nor the name of who acted'
);
select ok(
  'appointment_booked_by_establishment' = any (private.push_kinds())
    and 'appointment_rescheduled_by_establishment' = any (private.push_kinds())
    and 'client_merge_request' = any (private.push_kinds()),
  'the three new kinds go by push'
);

-- The client herself, when she reschedules, still tells the salon (spec
-- 005): the context of the salon is only its own.
select tests.claims_as(pg_temp.v('livia'));
select private.reschedule_appointment_at(pg_temp.v('appt'), tests.at(tests.agenda_day(4), '15:00'), true, now()) is not null;
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'establishment_appointment_rescheduled'),
  1,
  'the client rescheduling tells the salon as before'
);
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = pg_temp.v('appt') and n.kind = 'appointment_rescheduled_by_establishment'),
  1,
  'and is not told of her own action'
);

-- ---------------------------------------------------------------------------
-- The list of the client (T123; contracts/rpc-cliente.md, "Avisos novos na
-- lista do app"): "Juntar o seu histórico" carries its request in the
-- payload, so the list opens CLI-47; the other kinds carry no payload.
-- ---------------------------------------------------------------------------
insert into v values ('paper', tests.add_salon_client('177a0000-0000-4000-8000-00000000000a', 'Lívia (caderno)', '+5543999990000'));
select tests.claims_as(pg_temp.v('owner'));
select private.request_client_merge_at(pg_temp.v('paper'), pg_temp.v('livia_record'), now()) is not null;
select tests.act_as_postgres();
insert into v select 'merge', r.id from public.client_merge_requests r where r.unlinked_client_id = pg_temp.v('paper');
select private.deliver_notification(n.id, n.deliver_at) from public.notifications n
where n.recipient_profile_id = pg_temp.v('livia') and n.kind = 'client_merge_request' and n.status = 'scheduled';
-- In the quiet hours it waits for 8h: the list only shows it delivered.
update public.notifications set status = 'delivered', delivered_at = coalesce(delivered_at, now())
where recipient_profile_id = pg_temp.v('livia') and kind = 'client_merge_request';
select tests.claims_as(pg_temp.v('livia'));
select results_eq(
  $$ select x -> 'payload' from jsonb_array_elements(public.list_my_notifications()) as x where x ->> 'kind' = 'client_merge_request' $$,
  $$ values (jsonb_build_object('merge_request_id', pg_temp.v('merge')::text)) $$,
  'the notice "Juntar o seu histórico" in the list carries merge_request_id in its payload'
);
select is(
  (select count(*)::int from jsonb_array_elements(public.list_my_notifications()) as x
   where x ->> 'kind' <> 'client_merge_request' and x ? 'payload'),
  0,
  'the other notices of the list carry no payload'
);
select is(
  (select count(*)::int from jsonb_array_elements(public.list_my_notifications()) as x
   where x ->> 'kind' = 'client_merge_request' and (x -> 'payload') ?| array['completed_count', 'upcoming_count', 'establishment_name']),
  0,
  'and the payload of the list is only the request'
);
select tests.act_as_postgres();

select * from finish();
rollback;
