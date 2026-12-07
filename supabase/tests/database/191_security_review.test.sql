-- The corrections of the security review of the database of spec 010
-- (F94; specs/010-negocios-acesso-e-publicacao/checklists/
-- revisao-seguranca-banco.md), one block per group.
--
-- M1 and B3: the second step of a session is the mark of the function
-- second-step (record_second_step_session, only the service role); a token
-- aal2 with a totp obtained from Auth straight does not open the salon; the
-- mark goes on signing out everywhere, on the factor zeroed and with the
-- account (summary and copy); the daily job removes the marks of sessions
-- Auth no longer has.
--
-- M2 and B2: "Sair de todos os lugares" holds at the next call in the admin,
-- the recovery codes (which also ask the second step of the session), the
-- computer of the salon and accepting an invitation; it deletes her
-- browsers; the notices in the browser go only to whoever passes the door.
-- The client app keeps its hour (owner, 07/12/2026).
--
-- M3 and B1: a browser registers only an address https of a known push
-- service, at most 10 per person; an address of another person changes of
-- owner only with the same keys; a session ended registers nothing.
--
-- M4: the history of the private data of a salon keeps the e-mail masked
-- and the phone with its last two digits; the lines written before are
-- masked once by the migration.
--
-- B6: the photo of a review taken down is read by the team only through
-- the door of the salon.
begin;

select plan(50);

select tests.create_user('marta@revisao.test', 'Marta Souza', '19100000-0000-4000-8000-000000000001');
select tests.create_user('socia@revisao.test', 'Sócia Souza', '19100000-0000-4000-8000-000000000002');
select tests.create_user('fora@revisao.test', 'De Fora', '19100000-0000-4000-8000-000000000003');
select tests.create_user('pri@revisao.test', 'Pri Nunes', '19100000-0000-4000-8000-000000000004');
select tests.create_user('adm@revisao.test', 'Admin', '19100000-0000-4000-8000-0000000000a1');
select tests.create_client('livia@revisao.test', 'Lívia Santos', '+5543999990000', '19100000-0000-4000-8000-000000000005');
select tests.add_platform_role('19100000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_agenda_salon('19100000-0000-4000-8000-000000000001', '191e0000-0000-4000-8000-000000000001');
select tests.add_member('191e0000-0000-4000-8000-000000000001', '19100000-0000-4000-8000-000000000002', 'owner');
select tests.link_staff_login(tests.ref('191e0000-0000-4000-8000-000000000001', 'ana'), '19100000-0000-4000-8000-000000000004');
update private.security_switches set enabled = true where key = 'salon_second_step';
insert into auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret)
values (gen_random_uuid(), '19100000-0000-4000-8000-000000000001', 'app', 'totp', 'verified', now(), now(), 'segredo');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '19100000-0000-4000-8000-000000000001'),
  ('socia', '19100000-0000-4000-8000-000000000002'),
  ('fora', '19100000-0000-4000-8000-000000000003'),
  ('pri', '19100000-0000-4000-8000-000000000004'),
  ('admin', '19100000-0000-4000-8000-0000000000a1'),
  ('livia', '19100000-0000-4000-8000-000000000005'),
  ('s5', '191f0000-0000-4000-8000-000000000005'),
  ('s6', '191f0000-0000-4000-8000-000000000006'),
  ('s7', '191f0000-0000-4000-8000-000000000007'),
  ('s8', '191f0000-0000-4000-8000-000000000008'),
  ('s9', '191f0000-0000-4000-8000-000000000009'),
  ('salon', '191e0000-0000-4000-8000-000000000001'),
  ('s1', '191f0000-0000-4000-8000-000000000001'),
  ('s2', '191f0000-0000-4000-8000-000000000002'),
  ('s3', '191f0000-0000-4000-8000-000000000003'),
  ('s4', '191f0000-0000-4000-8000-000000000004');
create function pg_temp.summary(p_salon uuid) returns text language sql as $$
  select tests.error_message(format('select public.get_salon_summary(%L, 2026, 12)', p_salon));
$$;
grant execute on function pg_temp.summary(uuid) to public;
create function pg_temp.key(p_seed text) returns text language sql as $$
  select rpad(translate(encode(sha256(convert_to(p_seed, 'UTF8')), 'base64'), '+/=', '-_'), 87, 'A');
$$;
grant execute on function pg_temp.key(text) to public;
create function pg_temp.sub(p_who text) returns jsonb language sql as $$
  select public.register_web_push_subscription('https://fcm.googleapis.com/fcm/send/' || p_who,
    pg_temp.key(p_who), 'YXV0aHNlY3JldDEy', 'Chrome');
$$;
grant execute on function pg_temp.sub(text) to public;
create function pg_temp.targets(p_notification uuid) returns text[] language sql as $$
  select coalesce(array_agg(split_part(t ->> 'endpoint', '/', 6) order by split_part(t ->> 'endpoint', '/', 6)), '{}')
  from private.web_push_targets(p_notification) t;
$$;
grant execute on function pg_temp.targets(uuid) to public;
create function pg_temp.as_service(p_sql text) returns text language plpgsql as $$
begin
  perform set_config('role', 'service_role', true);
  begin
    execute p_sql;
  exception when others then
    perform set_config('role', 'none', true);
    return sqlerrm;
  end;
  perform set_config('role', 'none', true);
  return null;
end $$;

-- ===========================================================================
-- M1: the mark of the function
-- ===========================================================================

select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s1'), 'aal2', tests.totp_amr(0));
select is(pg_temp.summary(pg_temp.v('salon')), null, 'the second step done through the function opens the salon');
select tests.act_as_postgres();
select tests.forget_second_step(pg_temp.v('s1'));
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s1'), 'aal1');
select set_config('request.jwt.claims', (current_setting('request.jwt.claims')::jsonb
  || jsonb_build_object('aal', 'aal2', 'amr', tests.totp_amr(0)))::text, true);
select is(pg_temp.summary(pg_temp.v('salon')), 'second_step_required',
  'a token aal2 with a totp obtained from Auth straight, with no mark, is refused (FR-025)');
select is(public.get_my_access(pg_temp.v('salon')) ->> 'second_step', 'verify', 'and the panel asks the code again');
select is(
  (select count(*)::int from public.clients where establishment_id = pg_temp.v('salon')), 0,
  'the policies of the salon give nothing either'
);
select throws_ok(
  format('select public.record_second_step_session(%L, %L)', pg_temp.v('marta'), pg_temp.v('s1')),
  '42501', null, 'the person cannot write the mark herself'
);
select tests.act_as_postgres();
select is(
  pg_temp.as_service(format('select public.record_second_step_session(%L, %L)', pg_temp.v('marta'), pg_temp.v('s1'))),
  null, 'the function second-step (service role) writes it after a right code'
);
select is(
  pg_temp.as_service(format('select public.record_second_step_session(%L, %L)', pg_temp.v('fora'), pg_temp.v('s1'))),
  'not_found', 'only for a session of that account'
);
select is(
  pg_temp.as_service('select public.record_second_step_session(null, null)'),
  'invalid_request', 'and with the account and the session'
);
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s1'), 'aal1');
select set_config('request.jwt.claims', (current_setting('request.jwt.claims')::jsonb
  || jsonb_build_object('aal', 'aal2', 'amr', tests.totp_amr(0)))::text, true);
select is(pg_temp.summary(pg_temp.v('salon')), null, 'with the mark, the same token passes');
select tests.act_as_postgres();
update private.second_step_sessions set profile_id = pg_temp.v('socia') where session_id = pg_temp.v('s1');
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s1'), 'aal1');
select set_config('request.jwt.claims', (current_setting('request.jwt.claims')::jsonb
  || jsonb_build_object('aal', 'aal2', 'amr', tests.totp_amr(0)))::text, true);
select is(pg_temp.summary(pg_temp.v('salon')), 'second_step_required', 'the mark of a session is only of its account');
select tests.act_as_postgres();
update private.second_step_sessions set profile_id = pg_temp.v('marta') where session_id = pg_temp.v('s1');
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s2'), 'aal2', tests.totp_amr(31));
select is(pg_temp.summary(pg_temp.v('salon')), 'second_step_required', 'with the mark, a TOTP of 31 days still asks again');

-- ===========================================================================
-- The marks go: signing out everywhere, the factor zeroed (B3), the job
-- ===========================================================================

select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s3'), 'aal2', tests.totp_amr(0));
select public.sign_out_everywhere();
select tests.act_as_postgres();
select is(
  (select count(*)::int from private.second_step_sessions where profile_id = pg_temp.v('marta')), 0,
  '"Sair de todos os lugares" removes her marks'
);
select tests.act_as_session(pg_temp.v('socia'), pg_temp.v('s4'), 'aal2', tests.totp_amr(0));
select is(pg_temp.summary(pg_temp.v('salon')), null, 'the other owner passes');
select tests.act_as_postgres();
select private.reset_second_factor(pg_temp.v('socia'), 'Celular perdido', pg_temp.v('socia'));
select tests.act_as_session(pg_temp.v('socia'), pg_temp.v('s4'), 'aal1');
select set_config('request.jwt.claims', (current_setting('request.jwt.claims')::jsonb
  || jsonb_build_object('aal', 'aal2', 'amr', tests.totp_amr(0)))::text, true);
select is(pg_temp.summary(pg_temp.v('salon')), 'second_step_required',
  'after her factor is zeroed, the session aal2 she had no longer passes (B3)');
select tests.act_as_postgres();
insert into private.second_step_sessions (session_id, profile_id) values (gen_random_uuid(), pg_temp.v('socia'));
select is(private.purge_second_step_sessions(), 1, 'the daily job removes the mark of a session Auth no longer has');
select ok(
  (select count(*) = 1 from cron.job where jobname = 'second-step-sessions-purge' and schedule = '41 5 * * *'),
  'daily, at 05:41 UTC'
);

-- ===========================================================================
-- M2: "Sair de todos os lugares" in the rest of the panel
-- ===========================================================================

-- The admin.
select tests.act_as_session(pg_temp.v('admin'), pg_temp.v('s7'));
select ok(
  (select count(*) > 0 from public.audit_log),
  'the admin with a live session reads the history'
);
select tests.end_session(pg_temp.v('s7'));
select is(
  (select count(*)::int from public.audit_log), 0,
  'with the session ended, the admin reads nothing at the next call'
);
select throws_ok(
  format('select public.admin_extend_trial(%L, 7, %L)', pg_temp.v('salon'), 'Pedido da dona'),
  '42501', null, 'and no admin function passes'
);

-- The recovery codes ask a live session with the second step of this
-- session.
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s6'), 'aal2', tests.totp_amr(0));
select is(cardinality(public.create_recovery_codes()), 10, 'a live session with the second step creates the codes');
select tests.act_as_postgres();
select tests.forget_second_step(pg_temp.v('s6'));
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s6'), 'aal1');
select set_config('request.jwt.claims', (current_setting('request.jwt.claims')::jsonb
  || jsonb_build_object('aal', 'aal2', 'amr', tests.totp_amr(0)))::text, true);
select is(tests.error_message('select public.create_recovery_codes()'), 'second_step_required',
  'aal2 from Auth straight, with no mark, creates nothing');
select tests.end_session(pg_temp.v('s6'));
select is(tests.error_message('select public.create_recovery_codes()'), 'session_ended',
  'nor a session ended, which would have erased her codes');
select is(tests.error_message('select public.mark_shared_device_session()'), 'session_ended',
  'nor does a session ended mark the computer of the salon');

-- Accepting an invitation.
select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s5'), 'aal2', tests.totp_amr(0));
insert into v select 'to_fora', c.invitation_id from public.create_invitation(pg_temp.v('salon'), 'manager', 'fora@revisao.test') c;
select tests.act_as_session(pg_temp.v('fora'), pg_temp.v('s8'));
select tests.end_session(pg_temp.v('s8'));
select is(tests.error_message(format('select public.accept_invitation(%L)', pg_temp.v('to_fora'))), 'session_ended',
  'a session ended does not join a salon');

-- ===========================================================================
-- B2: the notices in the browser
-- ===========================================================================

select tests.act_as_session(pg_temp.v('marta'), pg_temp.v('s5'), 'aal2', tests.totp_amr(0));
select pg_temp.sub('marta');
select tests.act_as_session(pg_temp.v('pri'), pg_temp.v('s9'));
select pg_temp.sub('pri');
select tests.act_as_postgres();
update private.notification_channels set enabled = true where channel = 'web_push';
insert into v select 'appt', tests.add_appointment(pg_temp.v('livia'), tests.ref(pg_temp.v('salon'), 'ana'),
  tests.at(tests.agenda_day(1), '10:00'));
insert into v select 'n', n.id from public.notifications n
  where n.appointment_id = pg_temp.v('appt') and n.kind = 'establishment_new_appointment';
select is(pg_temp.targets(pg_temp.v('n')), array['marta', 'pri'],
  'the owner with a live session that did the second step and the professional of the time get the notice');
select tests.forget_second_step(pg_temp.v('s5'));
select is(pg_temp.targets(pg_temp.v('n')), array['pri'],
  'the owner with no session that passes the second step does not (B2)');
update private.security_switches set enabled = false where key = 'salon_second_step';
select is(pg_temp.targets(pg_temp.v('n')), array['marta', 'pri'], 'with the second step off, she does again');
update private.security_switches set enabled = true where key = 'salon_second_step';
select tests.act_as_session(pg_temp.v('pri'), pg_temp.v('s9'));
select public.sign_out_everywhere();
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.web_push_subscriptions where profile_id = pg_temp.v('pri')), 0,
  '"Sair de todos os lugares" deletes her browsers'
);
select is(pg_temp.targets(pg_temp.v('n')), '{}'::text[], 'and nobody is left for the notice');

-- ===========================================================================
-- M3 and B1: the subscriptions of the browsers
-- ===========================================================================

select tests.act_as_session(pg_temp.v('fora'), gen_random_uuid());
select results_eq(
  $$ select tests.error_message(format('select public.register_web_push_subscription(%L, %L, %L, %L)',
       e, pg_temp.key('x'), 'YXV0aHNlY3JldDEy', 'Chrome'))
     from unnest(array[
       'https://atacante.tld/x', 'https://169.254.169.254/latest', 'https://fcm.googleapis.com.atacante.tld/x',
       'https://user@fcm.googleapis.com/x', 'https://fcm.googleapis.com:8443/x', 'https://notify.windows.com.atacante.tld/x'
     ]) with ordinality as u (e, i) order by i $$,
  $$ values ('invalid_push_endpoint'), ('invalid_push_endpoint'), ('invalid_push_endpoint'),
            ('invalid_push_endpoint'), ('invalid_push_endpoint'), ('invalid_push_endpoint') $$,
  'an address that is not of a known push service is refused (M3)'
);
select results_eq(
  $$ select tests.error_message(format('select public.register_web_push_subscription(%L, %L, %L, %L)',
       e, pg_temp.key(e), 'YXV0aHNlY3JldDEy', 'Navegador'))
     from unnest(array[
       'https://fcm.googleapis.com/fcm/send/fora-1', 'https://updates.push.services.mozilla.com/wpush/v2/fora-2',
       'https://web.push.apple.com/fora-3', 'https://wns2-by3p.notify.windows.com/w/?token=fora-4'
     ]) with ordinality as u (e, i) order by i $$,
  $$ values (null::text), (null::text), (null::text), (null::text) $$,
  'the push services of Chrome, Firefox, Safari and Edge are accepted'
);
select tests.act_as_postgres();
update public.web_push_subscriptions set created_at = now() - interval '1 day' * (5 - position(right(endpoint, 1) in '1234'))
where profile_id = pg_temp.v('fora');
select tests.act_as_session(pg_temp.v('fora'), gen_random_uuid());
select pg_temp.sub('fora-extra-' || n) from generate_series(1, 7) as n;
select tests.act_as_postgres();
select is(
  (select count(*)::int from public.web_push_subscriptions where profile_id = pg_temp.v('fora')), 10,
  'at most 10 browsers per person'
);
select is(
  (select count(*)::int from public.web_push_subscriptions where endpoint = 'https://fcm.googleapis.com/fcm/send/fora-1'), 0,
  'the oldest leaves'
);

-- B1: an address of another person.
select tests.act_as_session(pg_temp.v('pri'), gen_random_uuid());
select is(
  tests.error_message(format('select public.register_web_push_subscription(%L, %L, %L, %L)',
    'https://web.push.apple.com/fora-3', pg_temp.key('outra chave'), 'b3V0cmFjaGF2ZTEy', 'Safari')),
  'push_subscription_taken', 'an address of another person with other keys is refused (B1)'
);
select tests.act_as_postgres();
select is(
  (select profile_id from public.web_push_subscriptions where endpoint = 'https://web.push.apple.com/fora-3'),
  pg_temp.v('fora'), 'and the address stays with its owner'
);
select tests.act_as_session(pg_temp.v('pri'), gen_random_uuid());
select lives_ok(
  format('select public.register_web_push_subscription(%L, %L, %L, %L)',
    'https://web.push.apple.com/fora-3', pg_temp.key('https://web.push.apple.com/fora-3'), 'YXV0aHNlY3JldDEy', 'Safari'),
  'with the same keys (the same browser), it passes to the person of now'
);
select tests.act_as_postgres();
select is(
  (select profile_id from public.web_push_subscriptions where endpoint = 'https://web.push.apple.com/fora-3'),
  pg_temp.v('pri'), 'as before'
);

-- M2: a session ended registers nothing.
select tests.act_as_session(pg_temp.v('pri'), pg_temp.v('s9'));
select is(
  tests.error_message($$ select pg_temp.sub('pri-depois') $$), 'session_ended',
  'a session ended by "Sair de todos os lugares" registers no browser'
);
select tests.act_as_postgres();
select ok(
  not private.is_known_push_endpoint('http://fcm.googleapis.com/x')
    and not private.is_known_push_endpoint('https://fcm.googleapis.com')
    and private.is_known_push_endpoint('https://FCM.googleapis.com/fcm/send/x'),
  'the host is read without a path, in any case, and only with https'
);
select ok(
  not has_function_privilege('authenticated', 'private.is_known_push_endpoint(text)', 'execute'),
  'the check is private'
);

-- ===========================================================================
-- M4: the e-mail of contact in the history
-- ===========================================================================

select tests.act_as_postgres();
update public.establishments_private
set contact_email = 'dona.pessoal@gmail.com', contact_phone_e164 = '+5543999887766'
where establishment_id = pg_temp.v('salon');
select results_eq(
  $$ select new_data ->> 'contact_email', new_data ->> 'contact_phone_e164' from public.audit_log
     where action = 'establishment_private.updated' and establishment_id = pg_temp.v('salon')
       and new_data ->> 'contact_phone_e164' is not null $$,
  $$ values ('d***@gmail.com', '***66') $$,
  'a change of the contact is logged with the e-mail masked and the last two digits of the phone'
);
-- A line as the old trigger wrote it, masked by the function of the
-- migration (the guard of the log is off only inside it).
insert into public.audit_log (establishment_id, actor_capacity, action, table_name, record_id, old_data, new_data)
values (pg_temp.v('salon'), 'system', 'establishment_private.updated', 'establishments_private', pg_temp.v('salon'),
  '{"contact_email": null, "document_type": null}',
  '{"contact_email": "antiga@example.com", "contact_phone_e164": "+5543911112233", "document_type": "cpf"}');
select ok(private.mask_contact_in_audit_log() >= 1, 'the lines written before are masked once');
select is(
  (select count(*)::int from public.audit_log
   where table_name = 'establishments_private'
     and (old_data::text ~ '[A-Za-z0-9._-]+@' and old_data::text !~ '\*\*\*@'
       or new_data::text ~ '"contact_email": "[^"*]+@' or new_data::text ~ '\+55[0-9]{8,}')),
  0, 'no e-mail nor phone in clear is left in the history of the private data'
);
select throws_ok(
  $$ update public.audit_log set reason = 'x' where table_name = 'establishments_private' $$,
  'P0001', 'audit_log_immutable', 'and the log is immutable again'
);

-- ===========================================================================
-- B6: the photos of the reviews, through the door
-- ===========================================================================

select tests.act_as_postgres();
insert into v values ('review', gen_random_uuid());
insert into public.reviews (id, establishment_id, appointment_id, author_profile_id, author_name, rating, service_names, niche_codes)
values (pg_temp.v('review'), pg_temp.v('salon'), pg_temp.v('appt'), pg_temp.v('livia'), 'Lívia S.', 5, '{"Corte"}', '{"hair"}');
insert into v values ('photo', gen_random_uuid());
insert into public.review_photos (establishment_id, review_id, position, path, width, height, byte_size, taken_down_at, taken_down_reason)
values (pg_temp.v('salon'), pg_temp.v('review'), 1, pg_temp.v('photo')::text || '.jpg', 100, 100, 1000, now(), 'Rosto de outra pessoa');
select tests.act_as_session(pg_temp.v('pri'), gen_random_uuid());
select is(public.can_read_review_media(pg_temp.v('photo')::text || '.jpg', null), true,
  'the professional of the salon, through the door, reads the photo taken down');
select tests.act_as_session(pg_temp.v('pri'), pg_temp.v('s9'));
select is(public.can_read_review_media(pg_temp.v('photo')::text || '.jpg', null), false,
  'with her session ended, no longer (B6)');
select tests.act_as_session(pg_temp.v('marta'), gen_random_uuid());
select is(public.can_read_review_media(pg_temp.v('photo')::text || '.jpg', null), false,
  'nor the owner without the second step, with its switch on');

-- ===========================================================================
-- With the account (rule 12)
-- ===========================================================================

select tests.act_as_session(pg_temp.v('socia'), pg_temp.v('s4'), 'aal2', tests.totp_amr(0));
select tests.act_as_postgres();
select is(
  jsonb_array_length(private.account_data_export(pg_temp.v('socia')) -> 'negocios_access' -> 'second_step_sessions'), 1,
  'the copy of her data says when she did the second step, with no id of a session'
);
select tests.act_as(pg_temp.v('socia'), tests.email_code_amr(0));
select is((public.get_account_deletion_summary() ->> 'second_factor')::boolean, true,
  'the summary says her second factor goes with the account');
select public.delete_my_account();
select tests.act_as_postgres();
select is(
  (select count(*)::int from private.second_step_sessions where profile_id = pg_temp.v('socia')), 0,
  'and her marks go with it'
);

select * from finish();
rollback;
