-- A deleted account, a suspended salon and a closed salon on the agenda
-- (spec 005, FR-059, FR-060, FR-064; research R20; CLAUDE.md, section 7,
-- rule 12). The deletion runs private.erase_account of spec 003.
begin;

select plan(49);

select tests.create_user('dona@efeitos.test', 'Dona Efeitos', '13100000-0000-4000-8000-000000000001');
select tests.create_user('dona@fecha.test', 'Dona Fecha', '13100000-0000-4000-8000-000000000002');
select tests.create_user('ana@efeitos.test', 'Ana Paula', '13100000-0000-4000-8000-000000000003');
select tests.create_client('maria@efeitos.test', 'Maria Souza', '+5543990000091', '13100000-0000-4000-8000-000000000004');
select tests.create_client('joana@efeitos.test', 'Joana Lima', '+5543990000092', '13100000-0000-4000-8000-000000000005');
select tests.create_agenda_salon('13100000-0000-4000-8000-000000000001', '131a0000-0000-4000-8000-00000000000a');
select tests.create_agenda_salon('13100000-0000-4000-8000-000000000002', '131a0000-0000-4000-8000-00000000000b', 'Studio Fecha');
insert into public.establishment_holiday_openings (establishment_id, holiday_id)
select e.id, h.id from public.holidays h
cross join (values ('131a0000-0000-4000-8000-00000000000a'::uuid), ('131a0000-0000-4000-8000-00000000000b'::uuid)) as e (id);
create function pg_temp.id(p_label text, p_salon text default '131a0000-0000-4000-8000-00000000000a') returns uuid
  language sql as $$ select tests.ref(p_salon::uuid, p_label) $$;

-- ---------------------------------------------------------------------------
-- A deleted account (FR-064)
-- ---------------------------------------------------------------------------
create temp table m on commit drop as
select tests.add_appointment('13100000-0000-4000-8000-000000000004', pg_temp.id('juliana'),
    tests.at(tests.agenda_day(2), '10:00'), null, null, 'confirmed', 'RECADO_ISCA_7f3a') as future,
  tests.add_appointment('13100000-0000-4000-8000-000000000004', pg_temp.id('bianca'),
    now() - interval '10 minutes', now() + interval '50 minutes', null, 'confirmed', 'Recado do atendimento de agora') as started,
  tests.add_appointment('13100000-0000-4000-8000-000000000004', pg_temp.id('bianca'),
    now() - interval '10 days', now() - interval '10 days' + interval '1 hour', null, 'confirmed', 'Recado antigo') as done;
update public.appointments set status = 'completed' where id = (select done from m);
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values ('131a0000-0000-4000-8000-00000000000a', '13100000-0000-4000-8000-000000000004', tests.agenda_day(3), '{morning}',
        jsonb_build_array(jsonb_build_object('service_id', pg_temp.id('escova'))));
insert into public.profile_notification_preferences (profile_id, reminder_lead) values ('13100000-0000-4000-8000-000000000004', 'hours_6');

select is(private.count_upcoming_appointments('13100000-0000-4000-8000-000000000004'), 1,
  'the summary of the deletion (CLI-64) counts her times still to come');
select tests.act_as('13100000-0000-4000-8000-000000000004');
select is((public.get_account_deletion_summary() ->> 'upcoming_appointments')::int, 1, 'and so does the function of spec 003');
select tests.act_as_postgres();
select results_eq(
  $$ select jsonb_array_length(x -> 'appointments'), jsonb_array_length(x -> 'waitlist'), x -> 'notification_preferences' ->> 'reminder_lead'
     from private.export_agenda_data('13100000-0000-4000-8000-000000000004') as x $$,
  $$ values (3, 1, 'hours_6') $$,
  'the copy of her data has her appointments, waitlist and lead'
);

select private.erase_account('13100000-0000-4000-8000-000000000004', 'admin');
select is((select status::text from public.appointments where id = (select future from m)), 'cancelled_by_client',
  'her time still to come is cancelled');
select results_eq(
  $$ select actor_capacity, reason from public.audit_log
     where record_id = (select future from m) and action = 'appointment.status_changed' $$,
  $$ values ('system', 'account_deleted') $$,
  'as the system, with the reason account_deleted in the history'
);
select is((select count(*)::int from public.agenda_blocks where appointment_id = (select future from m) and active), 0,
  'and the agenda is free again');
select ok(
  exists (select 1 from public.notifications where appointment_id = (select future from m) and kind = 'establishment_appointment_cancelled'),
  'the salon is told'
);
select is((select status::text from public.appointments where id = (select started from m)), 'confirmed',
  'the one already started stays for the salon to close');
select is((select count(*)::int from public.appointments where client_profile_id = '13100000-0000-4000-8000-000000000004' and note is not null), 0,
  'the note is gone from all her appointments');
select is((select status::text from public.appointments where id = (select done from m)), 'completed',
  'the services done stay (legal keeping)');
select is((select status::text from public.waitlist_entries where client_profile_id = '13100000-0000-4000-8000-000000000004'), 'removed',
  'her waitlist entry is removed');
select is((select count(*)::int from public.notifications where recipient_profile_id = '13100000-0000-4000-8000-000000000004'), 0,
  'her notices are deleted');
select is((select count(*)::int from public.profile_notification_preferences where profile_id = '13100000-0000-4000-8000-000000000004'), 0,
  'her preference is deleted');
select tests.claims_as('13100000-0000-4000-8000-000000000001');
select results_eq(
  format($$ select e -> 'client' ->> 'name', e -> 'flags' ? 'account_deleted'
            from jsonb_array_elements(private.salon_agenda_at(%L, %L, 1, null, now()) -> 'entries') as e
            where e ->> 'appointment_id' = %L $$,
    -- Today in the salon's zone, the day of the time that started 10 min ago.
    '131a0000-0000-4000-8000-00000000000a', (now() at time zone 'America/Sao_Paulo')::date, (select started from m)),
  $$ values (null::text, true) $$,
  'the agenda shows the time with no name and the mark account_deleted'
);
select tests.act_as_postgres();

-- A professional with a login whose account is deleted: her blocks go back to
-- the record, without conflict.
select tests.link_staff_login(pg_temp.id('ana'), '13100000-0000-4000-8000-000000000003');
select tests.add_busy(pg_temp.id('ana'), tests.at(tests.agenda_day(2), '14:00'), tests.at(tests.agenda_day(2), '15:00'));
select lives_ok($$ select private.erase_account('13100000-0000-4000-8000-000000000003', 'admin') $$,
  'deleting the account of a professional with times booked works');
select is(
  (select agenda_owner_id from public.agenda_blocks where staff_member_id = pg_temp.id('ana') and active limit 1),
  pg_temp.id('ana'),
  'and her blocks belong to her record again'
);

-- ---------------------------------------------------------------------------
-- A suspended salon (Q6, FR-059)
-- ---------------------------------------------------------------------------
create temp table s on commit drop as
select tests.add_appointment('13100000-0000-4000-8000-000000000005', pg_temp.id('juliana'), tests.at(tests.agenda_day(4), '10:00')) as a1,
  tests.add_appointment('13100000-0000-4000-8000-000000000005', pg_temp.id('bianca'), tests.at(tests.agenda_day(4), '10:00')) as a2;
update public.establishments set status = 'suspended' where id = '131a0000-0000-4000-8000-00000000000a';
grant select on s to authenticated;
grant execute on all functions in schema pg_temp to authenticated;
select tests.act_as('13100000-0000-4000-8000-000000000005');
select is((public.get_my_appointment((select a1 from s)) -> 'place' ->> 'accepts_bookings')::boolean, false,
  'suspended: the detail says it takes no booking, so "Remarcar" hides');
select throws_ok(
  format('select public.reschedule_appointment(%L, %L)', (select a1 from s), tests.at(tests.agenda_day(4), '15:00')),
  'P0001', 'establishment_unavailable', 'suspended: no reschedule'
);
select throws_ok(
  format('select public.join_waitlist(%L, %L, %L, %L)', '131a0000-0000-4000-8000-00000000000a',
    jsonb_build_array(jsonb_build_object('service_id', pg_temp.id('escova'))), array[tests.agenda_day(4)], '{morning}'),
  'P0001', 'establishment_unavailable', 'suspended: no waitlist'
);
select is(public.cancel_appointment((select a1 from s)) ->> 'display_status', 'cancelled_by_client',
  'suspended: the client still cancels');
select tests.act_as('13100000-0000-4000-8000-000000000001');
select is(public.cancel_appointment_by_establishment((select a2 from s), 'Salão em pausa') -> 'appointment' ->> 'status', 'cancelled_by_establishment',
  'suspended: the team still sees and cancels');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- A closed salon (Q6, NEG-08)
-- ---------------------------------------------------------------------------
create temp table c on commit drop as
select tests.add_appointment('13100000-0000-4000-8000-000000000005', pg_temp.id('juliana', '131a0000-0000-4000-8000-00000000000b'),
    tests.at(tests.agenda_day(5), '10:00')) as future,
  tests.add_appointment('13100000-0000-4000-8000-000000000005', pg_temp.id('bianca', '131a0000-0000-4000-8000-00000000000b'),
    now() - interval '10 minutes', now() + interval '50 minutes') as started;
insert into public.waitlist_entries (establishment_id, client_profile_id, local_date, periods, lines)
values ('131a0000-0000-4000-8000-00000000000b', '13100000-0000-4000-8000-000000000005', tests.agenda_day(6), '{morning}',
        jsonb_build_array(jsonb_build_object('service_id', pg_temp.id('escova', '131a0000-0000-4000-8000-00000000000b'))));
select tests.act_as('13100000-0000-4000-8000-000000000002');
select lives_ok($$ select public.close_establishment('131a0000-0000-4000-8000-00000000000b') $$, 'the owner closes the salon');
select tests.act_as_postgres();
select results_eq(
  $$ select a.status::text, l.actor_capacity, l.reason from public.appointments a
     join public.audit_log l on l.record_id = a.id and l.action = 'appointment.status_changed'
     where a.id = (select future from c) $$,
  $$ values ('cancelled_by_establishment', 'owner', 'establishment_closed') $$,
  'closing cancels the times still to come, as the owner, with establishment_closed'
);
select ok(
  exists (select 1 from public.notifications where appointment_id = (select future from c)
    and kind = 'appointment_cancelled_by_establishment' and status in ('scheduled', 'delivered')),
  'and the clients are told'
);
select results_eq(
  $$ select status::text, closed_automatically from public.appointments where id = (select started from c) $$,
  $$ values ('completed', true) $$,
  'what already started is completed by the rule of Q4'
);
select is((select status::text from public.waitlist_entries where establishment_id = '131a0000-0000-4000-8000-00000000000b'), 'removed',
  'the waitlist is removed');
select throws_ok(
  format($$ insert into public.agenda_blocks (establishment_id, staff_member_id, period, kind)
            values (%L, %L, tstzrange(now() + interval '2 days', now() + interval '49 hours'), 'block') $$,
    '131a0000-0000-4000-8000-00000000000b', pg_temp.id('juliana', '131a0000-0000-4000-8000-00000000000b')),
  'P0001', 'establishment_closed',
  'and the salon is read-only afterwards'
);

-- ---------------------------------------------------------------------------
-- The weekly reports (SC-011, SC-012)
-- ---------------------------------------------------------------------------
select is(
  private.agenda_consistency_report(tests.agenda_day(2) - 3) -> 'issues',
  '[]'::jsonb,
  'the consistency report of a sound week has no issue (SC-012)'
);
create temp table broken on commit drop as
select tests.add_appointment('13100000-0000-4000-8000-000000000005', pg_temp.id('juliana'), tests.at(tests.agenda_day(2), '16:00')) as id;
update public.agenda_blocks set active = false where appointment_id = (select id from broken);
select is(
  private.agenda_consistency_report(tests.agenda_day(2) - 3) -> 'issues',
  jsonb_build_array(jsonb_build_object('issue', 'missing_block', 'record_id', (select id from broken))),
  'and finds an open time whose block went away'
);
select ok(
  jsonb_array_length(private.attendance_metrics_all(extract(year from tests.agenda_day(2))::int, extract(month from tests.agenda_day(2))::int)) >= 1,
  'the attendance report lists the salons (SC-011)'
);
select ok(
  not has_function_privilege('authenticated', 'private.agenda_consistency_report(date)', 'execute')
    and not has_function_privilege('authenticated', 'private.attendance_metrics_all(int, int)', 'execute'),
  'the reports are for the owner of Horélia only, in the SQL Editor'
);

-- ---------------------------------------------------------------------------
-- Spec 006, M4: the copy has the four choices in place of reminder_lead, and
-- the summary counts the devices that receive push.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select is(
  (select array_agg(k order by k) from jsonb_object_keys(
    private.export_agenda_data('13100000-0000-4000-8000-000000000005') -> 'notification_preferences') as k),
  array['email', 'push', 'reminder_lead', 'review_invitation', 'waitlist_opening'],
  'the copy has notification_preferences with the four choices'
);
select ok(not (private.export_agenda_data('13100000-0000-4000-8000-000000000005') ? 'reminder_lead'),
  'and no longer the key reminder_lead');
select tests.act_as('13100000-0000-4000-8000-000000000005');
select is(public.get_account_deletion_summary() -> 'push_devices', '0'::jsonb, 'the summary has push_devices, zero with no device');
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Spec 007, M8: the summary gains live_reviews and review_photos, and the
-- copy the parts favorites and reviews, with every key of 003, 005 and 006
-- still there.
-- ---------------------------------------------------------------------------
select tests.act_as('13100000-0000-4000-8000-000000000005');
select is(
  (select array_agg(k order by k) from jsonb_object_keys(public.get_account_deletion_summary()) as k),
  array['blocking_establishments', 'drafts_to_close', 'first_name', 'kept_invitations', 'live_reviews', 'push_devices', 'review_photos',
        'second_factor', 'staff_profiles', 'upcoming_appointments', 'web_push_devices'],
  'the summary keeps the keys of 003, 005 and 006 and gains live_reviews, review_photos (007), staff_profiles (009), second_factor, web_push_devices and kept_invitations (010)'
);
select tests.act_as_postgres();
select is(
  (select array_agg(k order by k) from jsonb_object_keys(private.account_data_export('13100000-0000-4000-8000-000000000005')) as k),
  array['account', 'agenda', 'client_merge_requests', 'data_copy_requests', 'favorites', 'generated_at', 'memberships', 'negocios_access',
        'onboarding_skips', 'platform_roles', 'profile', 'review_photo_authorizations', 'review_reports', 'reviews', 'salon_records',
        'staff_profiles', 'store_review_prompt'],
  'the copy keeps its parts and gains favorites and reviews (007), staff_profiles (009), salon_records (008), negocios_access (010) and the five records of the audit F105'
);
select is(
  (select array_agg(k order by k) from jsonb_object_keys(private.account_data_export('13100000-0000-4000-8000-000000000005') -> 'agenda') as k),
  array['appointments', 'notification_preferences', 'notifications', 'push_devices', 'waitlist'],
  'the agenda part of the copy is the one of 005 and 006'
);

-- ---------------------------------------------------------------------------
-- Spec 009, M6: the summary and the copy name her professional profiles; the
-- deletion unlinks the record, which stays in the salon with its name; an
-- account with no record has an empty list.
-- ---------------------------------------------------------------------------
select tests.create_user('dona@p131.test', 'Dona Perfil', '13100000-0000-4000-8000-0000000009a1');
select tests.create_user('lara@p131.test', 'Lara Profissional', '13100000-0000-4000-8000-0000000009a2');
select tests.create_agenda_salon('13100000-0000-4000-8000-0000000009a1', '131a0000-0000-4000-8000-0000000009e1', 'Studio Perfil');
select tests.link_staff_login(tests.ref('131a0000-0000-4000-8000-0000000009e1', 'juliana'), '13100000-0000-4000-8000-0000000009a2');
update public.staff_members set role_short = 'Cabeleireira', bio = 'Cachos e cor.'
where id = tests.ref('131a0000-0000-4000-8000-0000000009e1', 'juliana');
select tests.act_as('13100000-0000-4000-8000-0000000009a2', tests.email_code_amr(0));
select is(public.get_account_deletion_summary() -> 'staff_profiles', '["Studio Perfil"]'::jsonb,
  'the summary names the salon where her professional profile stays');
select tests.act_as_postgres();
select is(
  private.account_data_export('13100000-0000-4000-8000-0000000009a2') -> 'staff_profiles',
  '[{"establishment": "Studio Perfil", "display_name": "Juliana", "role_short": "Cabeleireira", "role_long": null,
     "bio": "Cachos e cor.", "active": true, "photos": 0}]'::jsonb,
  'the copy has her professional profile in each salon'
);
select is(private.account_data_export('13100000-0000-4000-8000-000000000005') -> 'staff_profiles', '[]'::jsonb,
  'an account with no professional record has an empty list');
select tests.act_as('13100000-0000-4000-8000-0000000009a2', tests.email_code_amr(0));
select public.delete_my_account();
select tests.act_as_postgres();
select is(
  (select array[(profile_id is null)::text, display_name, active::text] from public.staff_members
   where id = tests.ref('131a0000-0000-4000-8000-0000000009e1', 'juliana')),
  array['true', 'Juliana', 'true'], 'the deletion unlinks the record, which stays in the salon with its name'
);
select tests.act_as('13100000-0000-4000-8000-0000000009a1');
select is(
  public.get_salon_team('131a0000-0000-4000-8000-0000000009e1', tests.ref('131a0000-0000-4000-8000-0000000009e1', 'juliana')) -> 'staff' ->> 'access',
  'none', 'and the owner sees it without a login, ready to erase its data'
);
select tests.act_as_postgres();

-- ---------------------------------------------------------------------------
-- Spec 009 (security review, N3): who last edited a salon and who kept a
-- time to decide go to null when the account is deleted.
-- ---------------------------------------------------------------------------
select tests.create_user('gerente@p131.test', 'Gerente Marca', '13100000-0000-4000-8000-0000000009a3');
select tests.add_member('131a0000-0000-4000-8000-0000000009e1', '13100000-0000-4000-8000-0000000009a3', 'manager');
select tests.create_client('cliente@p131.test', 'Cliente Marca', '+5543990001319', '13100000-0000-4000-8000-0000000009a4');
select set_config('test.n3_time', tests.add_appointment('13100000-0000-4000-8000-0000000009a4',
  tests.ref('131a0000-0000-4000-8000-0000000009e1', 'ana'), tests.at(tests.agenda_day(3), '10:00'))::text, true);
insert into private.salon_catalog_edits (establishment_id, last_edited_at, last_edited_by)
values ('131a0000-0000-4000-8000-0000000009e1', now(), '13100000-0000-4000-8000-0000000009a3');
insert into public.appointment_flag_reviews (appointment_id, establishment_id, flags, kept_by)
values (current_setting('test.n3_time')::uuid, '131a0000-0000-4000-8000-0000000009e1', '{outside_schedule}',
  '13100000-0000-4000-8000-0000000009a3');
select tests.act_as('13100000-0000-4000-8000-0000000009a3', tests.email_code_amr(0));
select public.delete_my_account();
select tests.act_as_postgres();
select is(
  (select array[(select last_edited_by::text from private.salon_catalog_edits where establishment_id = '131a0000-0000-4000-8000-0000000009e1'),
     (select kept_by::text from public.appointment_flag_reviews where appointment_id = current_setting('test.n3_time')::uuid)]),
  array[null, null]::text[], 'the deletion forgets who edited the salon and who kept the time'
);
select is(
  (select count(*)::int from public.appointment_flag_reviews where appointment_id = current_setting('test.n3_time')::uuid),
  1, 'and keeps the decision itself, which belongs to the salon'
);

-- Spec 008, M3: closing a salon with a future time of a record without an
-- account cancels it like any other, telling nobody.
select tests.act_as_postgres();
select tests.create_user('dona@fecha8.test', 'Dona Fecha Oito', '13100000-0000-4000-8000-000000000008');
select tests.create_agenda_salon('13100000-0000-4000-8000-000000000008', '131a0000-0000-4000-8000-0000000000c8', 'Studio Fecha Oito');
create temp table r008 on commit drop as
select tests.add_record_appointment(
  tests.add_salon_client('131a0000-0000-4000-8000-0000000000c8', 'Dona Cida', '+5543998765432'),
  pg_temp.id('bianca', '131a0000-0000-4000-8000-0000000000c8'), tests.at(tests.agenda_day(5), '10:00'), null,
  '13100000-0000-4000-8000-000000000008') as id;
select tests.act_as('13100000-0000-4000-8000-000000000008');
select lives_ok($$ select public.close_establishment('131a0000-0000-4000-8000-0000000000c8') $$,
  'spec 008: the owner closes a salon with a time of a record without an account');
select tests.act_as_postgres();
select is((select status::text from public.appointments where id = (select id from r008)), 'cancelled_by_establishment',
  'spec 008: the time of the record without an account is cancelled');
select is(
  (select count(*)::int from public.notifications n where n.appointment_id = (select id from r008) and n.audience = 'client'),
  0,
  'spec 008: and nobody is told'
);

-- Spec 008, M9: a deleted account keeps no note of a salon nor internal
-- note, and the summary keeps its count of the times the salon booked.
select tests.act_as_postgres();
select tests.create_client('nina8@efeitos.test', 'Nina Oito', '+5543990000098', '13100000-0000-4000-8000-000000000098');
insert into public.clients (establishment_id, profile_id) values ('131a0000-0000-4000-8000-00000000000a', '13100000-0000-4000-8000-000000000098');
create temp table r008n on commit drop as
select c.id as client from public.clients c where c.establishment_id = '131a0000-0000-4000-8000-00000000000a' and c.profile_id = '13100000-0000-4000-8000-000000000098';
select tests.add_record_appointment((select client from r008n), pg_temp.id('bianca'), tests.at(tests.agenda_day(7), '10:00'), null,
  '13100000-0000-4000-8000-000000000001', 'confirmed', 'Nota interna');
insert into public.client_notes (client_id, establishment_id, body) values ((select client from r008n), '131a0000-0000-4000-8000-00000000000a', 'Nota do salão');
select tests.claims_as('13100000-0000-4000-8000-000000000098');
select is((public.get_account_deletion_summary() ->> 'upcoming_appointments')::int, 1,
  'spec 008: the summary counts the time the salon booked for her');
select tests.act_as_postgres();
select private.erase_account('13100000-0000-4000-8000-000000000098', 'admin');
select is(
  (select count(*)::int from public.client_notes where client_id = (select client from r008n))
  + (select count(*)::int from public.appointments where client_id = (select client from r008n) and staff_note is not null),
  0,
  'spec 008: the deletion takes the note of the salon and the internal notes'
);

select * from finish();
rollback;
