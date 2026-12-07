-- Live sync (spec 005, US-044, FR-030, FR-033, FR-034; ADR-0029; research
-- R13): who listens to each topic, the policy on realtime.messages, and the
-- signals written after each action, with no personal data.
begin;

select plan(23);

select tests.create_user('dona@aovivo.test', 'Dona Ao Vivo', '12900000-0000-4000-8000-000000000001');
select tests.create_user('gerente@aovivo.test', 'Gerente', '12900000-0000-4000-8000-000000000002');
select tests.create_user('ana@aovivo.test', 'Ana Paula', '12900000-0000-4000-8000-000000000003');
select tests.create_user('juliana@aovivo.test', 'Juliana', '12900000-0000-4000-8000-000000000004');
select tests.create_user('dona@dalia.test', 'Dona Dália', '12900000-0000-4000-8000-000000000005');
select tests.create_client('maria@aovivo.test', 'Maria Souza', '+5543990000071', '12900000-0000-4000-8000-000000000006');
select tests.create_client('joana@aovivo.test', 'Joana Lima', '+5543990000072', '12900000-0000-4000-8000-000000000007');
select tests.create_agenda_salon('12900000-0000-4000-8000-000000000001', '129a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('12900000-0000-4000-8000-000000000005', '129a0000-0000-4000-8000-00000000000b', 'Espaço Dália');
select tests.add_member('129a0000-0000-4000-8000-00000000000a', '12900000-0000-4000-8000-000000000002', 'manager');
select tests.link_staff_login(tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana'), '12900000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('129a0000-0000-4000-8000-00000000000b', 'ana'), '12900000-0000-4000-8000-000000000003');
select tests.link_staff_login(tests.ref('129a0000-0000-4000-8000-00000000000a', 'juliana'), '12900000-0000-4000-8000-000000000004');

create function pg_temp.can(p_who uuid, p_topic text) returns boolean language plpgsql as $$
  begin
    perform tests.claims_as(p_who);
    return private.can_listen_topic(p_topic);
  end $$;

-- client:<profile_id>
select ok(pg_temp.can('12900000-0000-4000-8000-000000000006', 'client:12900000-0000-4000-8000-000000000006'), 'a client listens to her own topic');
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000007', 'client:12900000-0000-4000-8000-000000000006'), 'never to another client''s');
-- agenda:<establishment_id>
select ok(pg_temp.can('12900000-0000-4000-8000-000000000001', 'agenda:129a0000-0000-4000-8000-00000000000a'), 'the owner listens to the agenda of her salon');
select ok(pg_temp.can('12900000-0000-4000-8000-000000000002', 'agenda:129a0000-0000-4000-8000-00000000000a'), 'the manager too');
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000003', 'agenda:129a0000-0000-4000-8000-00000000000a'), 'a professional does not hear the whole salon');
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000005', 'agenda:129a0000-0000-4000-8000-00000000000a'), 'the owner of B does not hear A');
-- agenda:<establishment_id>:<staff_member_id>
select ok(pg_temp.can('12900000-0000-4000-8000-000000000003',
  'agenda:129a0000-0000-4000-8000-00000000000a:' || tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana')), 'Ana hears her own agenda');
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000004',
  'agenda:129a0000-0000-4000-8000-00000000000a:' || tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana')), 'Juliana does not hear Ana''s');
select ok(pg_temp.can('12900000-0000-4000-8000-000000000001',
  'agenda:129a0000-0000-4000-8000-00000000000a:' || tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana')), 'the owner hears each professional');
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000001',
  'agenda:129a0000-0000-4000-8000-00000000000a:' || tests.ref('129a0000-0000-4000-8000-00000000000b', 'ana')), 'never a professional of another salon under hers');
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000006', 'clients:12900000-0000-4000-8000-000000000006')
  and not pg_temp.can('12900000-0000-4000-8000-000000000006', 'client:not-a-uuid')
  and not pg_temp.can('12900000-0000-4000-8000-000000000006', 'client:12900000-0000-4000-8000-000000000006:x'),
  'any other format is refused');
-- Deactivated membership and deleted account.
update public.memberships set status = 'inactive'
where establishment_id = '129a0000-0000-4000-8000-00000000000a' and profile_id = '12900000-0000-4000-8000-000000000002';
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000002', 'agenda:129a0000-0000-4000-8000-00000000000a'), 'a deactivated membership hears nothing');
select tests.act_as_postgres();
update public.profiles set deleted_at = now(), full_name = null, phone_e164 = null, terms_version = null, terms_accepted_at = null,
  privacy_version = null, privacy_accepted_at = null
where id = '12900000-0000-4000-8000-000000000007';
select ok(not pg_temp.can('12900000-0000-4000-8000-000000000007', 'client:12900000-0000-4000-8000-000000000007'), 'a deleted account does not hear even its own topic');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- The signals of an action, with no personal data
-- ---------------------------------------------------------------------------
create temp table sig on commit drop as select now() as since;
create temp table ap on commit drop as
select tests.add_appointment('12900000-0000-4000-8000-000000000006', tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana'),
  tests.at(tests.agenda_day(2), '10:00'), null, null, 'confirmed', 'RECADO_ISCA_7f3a') as id;
select tests.add_busy(tests.ref('129a0000-0000-4000-8000-00000000000b', 'ana'), tests.at(tests.agenda_day(3), '15:00'), tests.at(tests.agenda_day(3), '16:00'));
select ok(
  exists (select 1 from realtime.messages m where m.topic = 'client:12900000-0000-4000-8000-000000000006'
    and m.event = 'appointments_changed' and m.payload ->> 'appointment_id' = (select id::text from ap)),
  'booking signals the client topic with the appointment id'
);
select ok(
  exists (select 1 from realtime.messages m where m.topic = 'agenda:129a0000-0000-4000-8000-00000000000a'
    and m.event = 'agenda_changed' and m.payload -> 'dates' ? tests.agenda_day(2)::text),
  'and the agenda of the salon with the local day'
);
select ok(
  exists (select 1 from realtime.messages m
    where m.topic = 'agenda:129a0000-0000-4000-8000-00000000000a:' || tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana')),
  'and the topic of the professional'
);
select ok(
  exists (select 1 from realtime.messages m
    where m.topic = 'agenda:129a0000-0000-4000-8000-00000000000a:' || tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana')
      and m.payload -> 'dates' ? tests.agenda_day(3)::text),
  'a block of Ana in Espaço Dália also signals her agenda in Studio Bela Flor, with the day only'
);
select is(
  (select count(*)::int from realtime.messages m
   where (m.topic like 'client:%' or m.topic like 'agenda:%')
     and (m.payload::text ~* '(maria|souza|recado_isca|escova|ana paula|\+55)'
       or exists (select 1 from jsonb_object_keys(m.payload) as k
                  where k not in ('id', 'appointment_id', 'entry_id', 'dates', 'staff_member_ids')))),
  0,
  'no signal carries a name, a phone, a service or a note (FR-034)'
);

-- The policy: a listener reads only her topics; nobody sends from the app.
select tests.act_as('12900000-0000-4000-8000-000000000006');
select set_config('realtime.topic', 'client:12900000-0000-4000-8000-000000000006', true);
select ok(
  (select count(*) from realtime.messages where topic = 'client:12900000-0000-4000-8000-000000000006') > 0,
  'through the policy, the client reads the messages of her topic'
);
select set_config('realtime.topic', 'agenda:129a0000-0000-4000-8000-00000000000a', true);
select is(
  (select count(*)::int from realtime.messages),
  0,
  'and none of a topic she may not hear'
);
select throws_ok(
  $$ insert into realtime.messages (topic, extension, payload, event, private)
     values ('client:12900000-0000-4000-8000-000000000006', 'broadcast', '{}', 'appointments_changed', true) $$,
  '42501', null,
  'the app cannot send a signal'
);

-- Spec 008, M3: an appointment of a record without an account signals only
-- the agenda (a null topic of the client made realtime.send fail).
select tests.act_as_postgres();
create temp table r008 on commit drop as
select tests.add_record_appointment(
  tests.add_salon_client('129a0000-0000-4000-8000-00000000000a', 'Dona Cida', '+5543998765432'),
  tests.ref('129a0000-0000-4000-8000-00000000000a', 'ana'), tests.at(tests.agenda_day(6), '15:00'), null,
  '12900000-0000-4000-8000-000000000001') as id;
select ok(
  exists (select 1 from realtime.messages m where m.topic = 'agenda:129a0000-0000-4000-8000-00000000000a'
    and m.payload ->> 'dates' is not null),
  'spec 008: the time of a record without an account signals the agenda'
);
select is(
  (select count(*)::int from realtime.messages m where m.topic is null or m.topic = 'client:'),
  0,
  'spec 008: and no signal goes to a topic of a client'
);

select * from finish();
rollback;
