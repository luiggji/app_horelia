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
begin;

select plan(19);

select tests.create_user('marta@revisao.test', 'Marta Souza', '19100000-0000-4000-8000-000000000001');
select tests.create_user('socia@revisao.test', 'Sócia Souza', '19100000-0000-4000-8000-000000000002');
select tests.create_user('fora@revisao.test', 'De Fora', '19100000-0000-4000-8000-000000000003');
select tests.create_agenda_salon('19100000-0000-4000-8000-000000000001', '191e0000-0000-4000-8000-000000000001');
select tests.add_member('191e0000-0000-4000-8000-000000000001', '19100000-0000-4000-8000-000000000002', 'owner');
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
  ('salon', '191e0000-0000-4000-8000-000000000001'),
  ('s1', '191f0000-0000-4000-8000-000000000001'),
  ('s2', '191f0000-0000-4000-8000-000000000002'),
  ('s3', '191f0000-0000-4000-8000-000000000003'),
  ('s4', '191f0000-0000-4000-8000-000000000004');
create function pg_temp.summary(p_salon uuid) returns text language sql as $$
  select tests.error_message(format('select public.get_salon_summary(%L, 2026, 12)', p_salon));
$$;
grant execute on function pg_temp.summary(uuid) to public;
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
