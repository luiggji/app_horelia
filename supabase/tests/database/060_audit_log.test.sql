-- audit_log (spec 001, US-006, FR-022 to FR-024, SC-003; ADR-0025): one
-- record per action, the document masked, read by the owner and the admin
-- only, and never changed by the API roles. The functions of migrations 7 to 9 add
-- their cases below.
begin;

select plan(42);

select tests.create_user('ana@example.com', 'Ana Dona', '20000000-0000-4000-8000-000000000001');
select tests.create_user('mia@example.com', 'Mia Gerente', '20000000-0000-4000-8000-000000000002');
select tests.create_user('bob@example.com', 'Bob Dono', '20000000-0000-4000-8000-000000000003');
select tests.create_user('adm@horelia.test', 'Admin', '20000000-0000-4000-8000-000000000004');
select tests.create_user('sup@horelia.test', 'Suporte', '20000000-0000-4000-8000-000000000005');
select tests.add_platform_role('20000000-0000-4000-8000-000000000004', 'admin');
select tests.add_platform_role('20000000-0000-4000-8000-000000000005', 'support');

select tests.create_establishment('20000000-0000-4000-8000-000000000001', 'Studio Ana', 'studio', '2a000000-0000-4000-8000-000000000001');
select tests.create_establishment('20000000-0000-4000-8000-000000000003', 'Salao Bob', 'salon', '2a000000-0000-4000-8000-000000000002');
select tests.add_member('2a000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000002', 'manager');
select tests.add_support_access('2a000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000005');

-- What the setup above wrote, as the system.
select results_eq(
  $$ select action, actor_capacity from public.audit_log
     where establishment_id = '2a000000-0000-4000-8000-000000000001' order by created_at, action $$,
  $$ values
       ('establishment.created', 'system'),
       ('membership.created', 'system'),
       ('membership.created', 'system'),
       ('support_access.opened', 'system') $$,
  'creating the establishment, the memberships and the support access are logged'
);
select is(
  (select reason from public.audit_log where action = 'support_access.opened'),
  'Ajuda pedida pela dona',
  'the support access keeps its reason'
);
select is(
  (select count(*)::int from public.audit_log where action = 'platform_role.granted' and establishment_id is null),
  2,
  'platform roles are logged without an establishment'
);

-- An edit by the owner (through the function of the registration, spec
-- 010, note R-N2): one record of the row, with her as actor and the
-- document masked.
select tests.act_as('20000000-0000-4000-8000-000000000001');
select public.save_establishment_registration('2a000000-0000-4000-8000-000000000001', null,
  '{"document_type": "cpf", "document_number": "52998224725", "contact_email": "ana@example.com"}', gen_random_uuid());
select tests.act_as_postgres();
select results_eq(
  $$ select actor_id, actor_capacity, new_data ->> 'document_number', new_data ->> 'document_type'
     from public.audit_log where action = 'establishment_private.updated' $$,
  $$ values ('20000000-0000-4000-8000-000000000001'::uuid, 'owner', '***25', 'cpf') $$,
  'a change in the private data is logged once, by the owner, with the document masked'
);
select is(
  (select count(*)::int from public.audit_log where old_data::text like '%52998224725%' or new_data::text like '%52998224725%'),
  0,
  'the full document appears nowhere in the log'
);

-- Editing the public data is logged with only the columns that changed;
-- the color and the tagline are not logged.
-- The WhatsApp goes through the screen "Dados do salão" (spec 010, note
-- R-N6), whose record is apart.
select tests.act_as('20000000-0000-4000-8000-000000000001');
select public.save_establishment_registration('2a000000-0000-4000-8000-000000000001',
  '{"whatsapp_e164": "+5543900000001"}', null, gen_random_uuid());
update public.establishments set tagline = 'Nova frase' where id = '2a000000-0000-4000-8000-000000000001';
update public.establishments set accent_color = '#6B3B52' where id = '2a000000-0000-4000-8000-000000000001';
select tests.act_as_postgres();
select results_eq(
  $$ select actor_capacity, old_data, new_data from public.audit_log
     where action = 'establishment.updated' and establishment_id = '2a000000-0000-4000-8000-000000000001' $$,
  $$ values ('owner', '{"whatsapp_e164": null}'::jsonb, '{"whatsapp_e164": "+5543900000001"}'::jsonb) $$,
  'an edit of the public data is one record with only the columns that changed'
);
select is(
  (select count(*)::int from public.audit_log where establishment_id = '2a000000-0000-4000-8000-000000000001'
     and action <> 'establishment.registration_updated'),
  6,
  'and editing only the color or the tagline adds no record'
);

-- Status changes carry the capacity and the reason of the context.
select private.set_audit_context('platform_admin', 'Faltam fotos');
select tests.set_establishment_status('2a000000-0000-4000-8000-000000000001', 'pending_review');
select private.clear_audit_context();
select results_eq(
  $$ select actor_capacity, reason, old_data ->> 'status', new_data ->> 'status'
     from public.audit_log
     where action = 'establishment.status_changed'
       and establishment_id = '2a000000-0000-4000-8000-000000000001' $$,
  $$ values ('platform_admin', 'Faltam fotos', 'draft', 'pending_review') $$,
  'a status change is logged once, with the capacity and reason of its context'
);

-- Memberships: role and status changes.
update public.memberships set role = 'professional' where profile_id = '20000000-0000-4000-8000-000000000002';
update public.memberships set status = 'inactive' where profile_id = '20000000-0000-4000-8000-000000000002';
update public.memberships set status = 'active' where profile_id = '20000000-0000-4000-8000-000000000002';
select results_eq(
  $$ select action from public.audit_log
     where table_name = 'memberships' and record_id =
       (select id from public.memberships where profile_id = '20000000-0000-4000-8000-000000000002')
     order by created_at, action $$,
  $$ values ('membership.created'), ('membership.deactivated'), ('membership.reactivated'), ('membership.role_changed') $$,
  'each membership change is one record of its kind'
);

-- The API roles never change the log; the triggers also refuse plain writes
-- by postgres (the database owner could still disable them: ADR-0025).
select throws_ok($$ update public.audit_log set reason = 'x' $$, 'P0001', 'audit_log_immutable', 'the trigger refuses a plain update, even by postgres');
select throws_ok($$ delete from public.audit_log $$, 'P0001', 'audit_log_immutable', 'the trigger refuses a plain delete, even by postgres');
select throws_ok($$ truncate public.audit_log $$, 'P0001', 'audit_log_immutable', 'the trigger refuses a plain truncate, even by postgres');
set local role service_role;
select throws_ok($$ delete from public.audit_log $$, '42501', null, 'service_role cannot delete from the log');
reset role;
select set_config('tests.audit_total', (select count(*) from public.audit_log)::text, true);
select tests.act_as('20000000-0000-4000-8000-000000000004');
select throws_ok($$ update public.audit_log set reason = 'x' $$, '42501', null, 'the admin cannot change the log');
select throws_ok(
  $$ insert into public.audit_log (actor_capacity, action, table_name, record_id) values ('system', 'x', 'x', gen_random_uuid()) $$,
  '42501', null, 'nobody writes the log directly'
);

-- Who reads (FR-024).
select is(
  (select count(*)::int from public.audit_log),
  current_setting('tests.audit_total')::int,
  'the admin reads the whole log'
);
select ok(
  exists (select 1 from public.audit_log where establishment_id is null),
  'including the platform records'
);
select tests.act_as('20000000-0000-4000-8000-000000000001');
select is_empty(
  $$ select * from public.audit_log where establishment_id is distinct from '2a000000-0000-4000-8000-000000000001' $$,
  'the owner reads only the log of her establishment'
);
select ok(
  exists (select 1 from public.audit_log where action = 'support_access.opened'),
  'and sees that support opened an access (FR-021)'
);
select tests.act_as('20000000-0000-4000-8000-000000000002');
select is_empty($$ select * from public.audit_log $$, 'the team does not read the log');
select tests.act_as('20000000-0000-4000-8000-000000000005');
select is_empty($$ select * from public.audit_log $$, 'support does not read the log, even with an open access');

-- ---------------------------------------------------------------------------
-- Functions of migration 7.
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('lia@example.com', 'Lia Dona', '21000000-0000-4000-8000-000000000001');
-- create_establishment is closed to accounts since the audit before the beta
-- (A3): its rules are checked as postgres, with the token of the person.
select tests.claims_as('21000000-0000-4000-8000-000000000001');
select set_config('tests.lia', public.create_establishment('Lia Studio', 'studio')::text, true);
select is(
  current_setting('horelia.actor_capacity', true),
  '',
  'the audit context ends with the function'
);
select tests.act_as_postgres();
select results_eq(
  $$ select action, actor_id, actor_capacity from public.audit_log
     where establishment_id = current_setting('tests.lia')::uuid order by action $$,
  $$ values
       ('establishment.created', '21000000-0000-4000-8000-000000000001'::uuid, 'owner'),
       ('membership.created', '21000000-0000-4000-8000-000000000001'::uuid, 'owner') $$,
  'creating an establishment writes exactly establishment.created and membership.created'
);
select tests.complete_establishment(current_setting('tests.lia')::uuid);
select tests.complete_catalog(current_setting('tests.lia')::uuid);
select tests.act_as('21000000-0000-4000-8000-000000000001');
select public.submit_establishment_for_review(current_setting('tests.lia')::uuid);
select public.close_establishment(current_setting('tests.lia')::uuid);
select tests.act_as_postgres();
select results_eq(
  $$ select old_data ->> 'status', new_data ->> 'status', actor_capacity from public.audit_log
     where establishment_id = current_setting('tests.lia')::uuid
       and action = 'establishment.status_changed'
     order by new_data ->> 'status' $$,
  $$ values ('pending_review', 'closed', 'owner'), ('draft', 'pending_review', 'owner') $$,
  'sending for review and closing write one status change each, as owner'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 8: one record per action, with its capacity.
-- ---------------------------------------------------------------------------
select tests.create_user('tea@example.com', 'Tea Dona', '22000000-0000-4000-8000-000000000001');
select tests.create_user('eva@example.com', 'Eva Convidada', '22000000-0000-4000-8000-000000000002');
select tests.create_user('liz@example.com', 'Liz do Link', '22000000-0000-4000-8000-000000000003');
select tests.create_user('rex@example.com', 'Rex Recusado', '22000000-0000-4000-8000-000000000004');
select tests.create_establishment('22000000-0000-4000-8000-000000000001', 'Salao Tea', 'salon', '2b000000-0000-4000-8000-000000000001');
-- Spec 004: a professional is invited for her record (inactive: no plan limit).
select tests.add_staff('2b000000-0000-4000-8000-000000000001', 'Eva', null, false, '2b000000-0000-4000-8000-00000000f001');
select tests.add_staff('2b000000-0000-4000-8000-000000000001', 'Rex', null, false, '2b000000-0000-4000-8000-00000000f002');
-- Only what the functions write below counts.
select set_config('tests.audit_before', (select count(*) from public.audit_log)::text, true);

select tests.act_as('22000000-0000-4000-8000-000000000001');
select set_config('tests.eva_invitation',
  (select invitation_id::text from public.create_invitation('2b000000-0000-4000-8000-000000000001', 'professional', 'eva@example.com', '2b000000-0000-4000-8000-00000000f001')), true);
select set_config('tests.liz_token',
  (select token from public.create_invitation('2b000000-0000-4000-8000-000000000001', 'manager')), true);
select set_config('tests.rex_token',
  (select token from public.create_invitation('2b000000-0000-4000-8000-000000000001', 'professional', null, '2b000000-0000-4000-8000-00000000f002')), true);
select public.cancel_invitation(
  (select invitation_id from public.create_invitation('2b000000-0000-4000-8000-000000000001', 'manager', 'nunca@example.com')));
select tests.act_as('22000000-0000-4000-8000-000000000002');
select set_config('tests.eva_membership', public.accept_invitation(current_setting('tests.eva_invitation')::uuid)::text, true);
select tests.act_as('22000000-0000-4000-8000-000000000003');
select set_config('tests.liz_invitation', public.accept_invitation_link(current_setting('tests.liz_token'))::text, true);
select tests.act_as('22000000-0000-4000-8000-000000000004');
select set_config('tests.rex_invitation', public.accept_invitation_link(current_setting('tests.rex_token'))::text, true);
select tests.act_as('22000000-0000-4000-8000-000000000001');
select public.confirm_invitation(current_setting('tests.liz_invitation')::uuid);
select public.decline_invitation(current_setting('tests.rex_invitation')::uuid);
select public.change_membership_role(current_setting('tests.eva_membership')::uuid, 'manager');
select public.deactivate_membership(current_setting('tests.eva_membership')::uuid, 'Pediu para sair');
select public.reactivate_membership(current_setting('tests.eva_membership')::uuid);
select tests.act_as('22000000-0000-4000-8000-000000000002');
select public.leave_establishment('2b000000-0000-4000-8000-000000000001');

select tests.act_as_postgres();
select results_eq(
  $$ select action, actor_capacity, count(*)::int from public.audit_log
     where establishment_id = '2b000000-0000-4000-8000-000000000001'
       and action not in ('establishment.created')
       and not (action = 'membership.created' and actor_capacity = 'system')
     group by action, actor_capacity order by action, actor_capacity $$,
  $$ values
       ('invitation.accepted', 'self', 3),
       ('invitation.cancelled', 'owner', 1),
       ('invitation.confirmed', 'owner', 1),
       ('invitation.created', 'owner', 4),
       ('invitation.declined', 'owner', 1),
       ('membership.created', 'owner', 1),
       ('membership.created', 'self', 1),
       ('membership.deactivated', 'owner', 1),
       ('membership.deactivated', 'self', 1),
       ('membership.reactivated', 'owner', 1),
       ('membership.role_changed', 'owner', 1),
       -- Spec 004: accepting the invitation links Eva's record.
       ('staff_member.linked', 'self', 1) $$,
  'each team action writes exactly one record of its kind, with the capacity of who acted'
);
select is(
  (select count(*)::int from public.audit_log) - current_setting('tests.audit_before')::int,
  17,
  'and nothing else'
);
select is(
  (select reason from public.audit_log
   where action = 'membership.deactivated' and actor_capacity = 'owner'
     and establishment_id = '2b000000-0000-4000-8000-000000000001'),
  'Pediu para sair',
  'deactivating keeps the reason given'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 9: one record per action, as platform_admin or
-- platform_support (SC-003 for the whole FR-022 list).
-- ---------------------------------------------------------------------------
select tests.act_as_postgres();
select tests.create_user('ola@example.com', 'Ola Dona', '23000000-0000-4000-8000-000000000001');
select tests.create_user('nova@horelia.test', 'Nova Suporte', '23000000-0000-4000-8000-000000000002');
select tests.create_establishment('23000000-0000-4000-8000-000000000001', 'Salao Ola', 'salon', '2c000000-0000-4000-8000-000000000001');
select tests.complete_establishment('2c000000-0000-4000-8000-000000000001');
select tests.complete_catalog('2c000000-0000-4000-8000-000000000001');
select tests.set_establishment_status('2c000000-0000-4000-8000-000000000001', 'pending_review');
select set_config('tests.audit_before', (select count(*) from public.audit_log)::text, true);

select tests.act_as('20000000-0000-4000-8000-000000000004');
select public.return_establishment_to_draft('2c000000-0000-4000-8000-000000000001', 'Falta a foto');
select tests.act_as('23000000-0000-4000-8000-000000000001');
select public.submit_establishment_for_review('2c000000-0000-4000-8000-000000000001');
select tests.act_as('20000000-0000-4000-8000-000000000004');
select public.approve_establishment('2c000000-0000-4000-8000-000000000001');
select public.suspend_establishment('2c000000-0000-4000-8000-000000000001', 'Denúncia');
select public.reactivate_establishment('2c000000-0000-4000-8000-000000000001');
select public.grant_platform_role('nova@horelia.test', 'support');
select tests.act_as('23000000-0000-4000-8000-000000000002');
select set_config('tests.nova_grant', public.open_support_access('2c000000-0000-4000-8000-000000000001', 'Ajuda com a agenda')::text, true);
select * from public.read_establishment_private('2c000000-0000-4000-8000-000000000001');
select public.close_support_access(current_setting('tests.nova_grant')::uuid);
select tests.act_as('20000000-0000-4000-8000-000000000004');
select public.revoke_platform_role('23000000-0000-4000-8000-000000000002', 'support');

select tests.act_as_postgres();
select bag_eq(
  $$ select action, actor_capacity, coalesce(reason, ''), count(*)::int from public.audit_log
     where created_at = now()
       and (establishment_id = '2c000000-0000-4000-8000-000000000001' or table_name = 'platform_roles')
       and actor_capacity in ('owner', 'platform_admin', 'platform_support')
       and (table_name <> 'platform_roles' or record_id in (
         select id from public.platform_roles where profile_id = '23000000-0000-4000-8000-000000000002'))
     group by 1, 2, 3 $$,
  $$ values
       ('establishment.status_changed', 'owner', '', 1),
       -- Spec 010 (M4): sending for review has its own record too.
       ('establishment.submitted', 'owner', '', 1),
       ('establishment.status_changed', 'platform_admin', '', 2),
       ('establishment.status_changed', 'platform_admin', 'Denúncia', 1),
       ('establishment.status_changed', 'platform_admin', 'Falta a foto', 1),
       ('establishment_private.read', 'platform_support', '', 1),
       ('platform_role.granted', 'platform_admin', '', 1),
       -- Spec 010 (M7): the first approval gives the salon its plan and trial.
       ('subscription.plan_set', 'platform_admin', '', 1),
       ('subscription.trial_started', 'platform_admin', '', 1),
       ('platform_role.revoked', 'platform_admin', '', 1),
       ('support_access.closed', 'platform_support', '', 1),
       ('support_access.opened', 'platform_support', 'Ajuda com a agenda', 1) $$,
  'each platform action writes exactly one record, with its capacity and reason'
);
select is(
  (select count(*)::int from public.audit_log) - current_setting('tests.audit_before')::int,
  13,
  'and nothing else'
);

-- Spec 003 (P2, research R5): the log keeps the invitee's e-mail masked.
select results_eq(
  $$ select new_data ->> 'email' from public.audit_log
     where action = 'invitation.created' and new_data ->> 'channel' = 'email'
       -- Spec 010: the seed has invitations of its own; only this file's.
       and created_at = now()
     order by 1 $$,
  $$ values ('e***@example.com'), ('n***@example.com') $$,
  'invitation.created keeps the e-mail masked'
);
select is(
  (select count(*)::int from public.audit_log where new_data::text like '%eva@example.com%' or new_data::text like '%nunca@example.com%'),
  0,
  'no invitee e-mail appears in full in the log'
);

-- Records written before spec 003 with the full e-mail are masked once by
-- migration 12 (security review, item 13), whose function is dropped right
-- after it runs. The masking below is the same statement, run on an old
-- style record, and the log stays immutable after.
select hasnt_function(
  'private', 'mask_invitation_emails_in_audit_log', array[]::text[],
  'the one-time masking function is gone after migration 12'
);
create function pg_temp.mask_invitation_emails_in_audit_log()
returns integer
language plpgsql
as $$
declare
  v_count integer;
begin
  alter table public.audit_log disable trigger audit_log_refuse_update_delete;
  update public.audit_log a
  set new_data = jsonb_set(a.new_data, '{email}', to_jsonb(private.mask_email(a.new_data ->> 'email')))
  where a.action = 'invitation.created'
    and a.new_data ->> 'email' like '%@%'
    and a.new_data ->> 'email' not like '%***@%';
  get diagnostics v_count = row_count;
  alter table public.audit_log enable trigger audit_log_refuse_update_delete;
  return v_count;
end;
$$;
insert into public.audit_log (establishment_id, actor_capacity, action, table_name, record_id, new_data)
values (
  '2b000000-0000-4000-8000-000000000001', 'owner', 'invitation.created', 'invitations',
  gen_random_uuid(), '{"channel": "email", "email": "antiga@example.com", "role": "manager"}'
);
select is(
  pg_temp.mask_invitation_emails_in_audit_log(),
  1,
  'the masking of migration 12 finds the old record with a full e-mail'
);
select is(
  (select count(*)::int from public.audit_log where new_data::text like '%antiga@example.com%'),
  0,
  'and leaves only the masked e-mail'
);
select throws_ok(
  $$ update public.audit_log set reason = 'x' where action = 'invitation.created' $$,
  'P0001', 'audit_log_immutable',
  'the log is immutable again right after'
);

-- Spec 005, M1: the capacity `client` is accepted, and the old records stay.
select tests.act_as_postgres();
select lives_ok(
  $$ select private.set_audit_context('client');
     select private.write_audit(null, 'probe.client', 'probe', gen_random_uuid(), null, null);
     select private.clear_audit_context() $$,
  'the capacity client is accepted (FR-056)'
);
select throws_ok(
  $$ insert into public.audit_log (actor_capacity, action, table_name, record_id)
     values ('cliente', 'probe', 'probe', gen_random_uuid()) $$,
  '23514', null,
  'a capacity outside the list is still refused'
);

-- Spec 005, M2: one record per block of the salon created and released;
-- the time off mirrored as a block writes none here (research R12).
select tests.create_user('dona@blocos.test', 'Dona Blocos', '20000000-0000-4000-8000-000000000051');
select tests.create_agenda_salon('20000000-0000-4000-8000-000000000051', '2a000000-0000-4000-8000-000000000051');
insert into public.agenda_blocks (id, establishment_id, staff_member_id, period, kind, note)
values ('2a000000-0000-4000-8000-0000000000b1', '2a000000-0000-4000-8000-000000000051',
        tests.ref('2a000000-0000-4000-8000-000000000051', 'bianca'),
        tstzrange(tests.at(tests.agenda_day(3), '09:00'), tests.at(tests.agenda_day(3), '10:00')), 'block', 'Maria, pelo WhatsApp');
update public.agenda_blocks set active = false where id = '2a000000-0000-4000-8000-0000000000b1';
insert into public.staff_time_off (establishment_id, staff_member_id, kind, starts_at, ends_at, created_by)
values ('2a000000-0000-4000-8000-000000000051', tests.ref('2a000000-0000-4000-8000-000000000051', 'ana'), 'day_off',
        tests.at(tests.agenda_day(3), '09:00'), tests.at(tests.agenda_day(3), '18:00'), '20000000-0000-4000-8000-000000000051');
select results_eq(
  $$ select action from public.audit_log where table_name = 'agenda_blocks'
       and establishment_id = '2a000000-0000-4000-8000-000000000051' order by created_at, action $$,
  $$ values ('agenda_block.created'), ('agenda_block.released') $$,
  'a block of the salon is logged once when created and once when released, the time off not at all'
);
select is(
  (select count(*)::int from public.audit_log where table_name = 'agenda_blocks' and (new_data ? 'note' or old_data ? 'note')),
  0,
  'the note of the block never goes to the log'
);

-- Spec 005, M3: one record per change of an appointment; a reschedule that
-- also resets the status writes one; the note never goes to the log.
select tests.create_client('cliente@historico.test', 'Cliente Histórico', '+5543990000003', '20000000-0000-4000-8000-000000000052');
create temp table ap060 on commit drop as
select tests.add_appointment('20000000-0000-4000-8000-000000000052',
  tests.ref('2a000000-0000-4000-8000-000000000051', 'bianca'), tests.at(tests.agenda_day(4), '09:00'),
  null, null, 'confirmed', 'RECADO_ISCA_7f3a') as id;
update public.appointments set status = 'attendance_confirmed' where id = (select id from ap060);
update public.appointments set status = 'confirmed', starts_at = starts_at + interval '2 hours', ends_at = ends_at + interval '2 hours'
where id = (select id from ap060);
update public.appointments set reminder_lead = 'hours_2' where id = (select id from ap060);
select results_eq(
  $$ select action from public.audit_log where record_id = (select id from ap060) order by action $$,
  $$ values ('appointment.created'), ('appointment.reminder_changed'), ('appointment.rescheduled'), ('appointment.status_changed') $$,
  'each change of an appointment is logged once'
);
select is(
  (select old_data ->> 'status' || '>' || (new_data ->> 'status') from public.audit_log
   where record_id = (select id from ap060) and action = 'appointment.rescheduled'),
  'attendance_confirmed>confirmed',
  'the reschedule carries the status before and after in one record'
);
select is(
  (select count(*)::int from public.audit_log
   where record_id = (select id from ap060) and (coalesce(old_data::text, '') || coalesce(new_data::text, '')) like '%RECADO_ISCA_7f3a%'),
  0,
  'the note of the client never goes to the log'
);

select * from finish();
rollback;
