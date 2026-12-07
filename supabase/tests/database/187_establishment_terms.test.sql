-- The terms of the establishment (spec 010, M6; US-100, FR-006, FR-007,
-- FR-022; research R13): with no version published nothing is asked; the
-- owner accepts the version in force, per salon; a new version is asked
-- again with the summary of what changed; a version changed between opening
-- and accepting is refused; the rest of the team accepts the terms of the
-- account of spec 003; only Horélia publishes.
begin;

select plan(21);

-- The test version of the local seed goes: here the versions are the test's.
delete from private.legal_document_versions where kind = 'establishment_terms';
select tests.create_user('marta@termos.test', 'Marta Souza', '18700000-0000-4000-8000-000000000001');
select tests.create_user('julia@termos.test', 'Júlia Lima', '18700000-0000-4000-8000-000000000002');
select tests.create_user('adm@termos.test', 'Admin', '18700000-0000-4000-8000-0000000000a1');
select tests.add_platform_role('18700000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('18700000-0000-4000-8000-000000000001', 'Studio Bela Flor', 'salon', '187e0000-0000-4000-8000-000000000001');
select tests.create_establishment('18700000-0000-4000-8000-000000000001', 'Studio Bela Flor 2', 'salon', '187e0000-0000-4000-8000-000000000002');
select tests.add_member('187e0000-0000-4000-8000-000000000001', '18700000-0000-4000-8000-000000000002', 'manager');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('marta', '18700000-0000-4000-8000-000000000001'),
  ('julia', '18700000-0000-4000-8000-000000000002'),
  ('admin', '18700000-0000-4000-8000-0000000000a1'),
  ('a', '187e0000-0000-4000-8000-000000000001'),
  ('b', '187e0000-0000-4000-8000-000000000002');
create function pg_temp.terms(p_salon uuid) returns jsonb language sql as $$
  select jsonb_build_object('terms', x -> 'terms', 'terms_version', x -> 'terms_version',
    'privacy_version', x -> 'privacy_version', 'change_summary', x -> 'change_summary')
  from (select public.get_my_access(p_salon) as x) s;
$$;
grant execute on function pg_temp.terms(uuid) to public;

-- ---------------------------------------------------------------------------
-- No version published: nothing is asked
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select is(
  pg_temp.terms(pg_temp.v('a')),
  '{"terms": "ok", "terms_version": null, "privacy_version": null, "change_summary": null}'::jsonb,
  'with no version of the terms of the establishment, the owner is asked nothing'
);
select throws_ok(
  format('select public.accept_establishment_terms(%L, %L, %L)', pg_temp.v('a'), '2027-01', '2026-11-rascunho'),
  'P0001', 'terms_version_outdated', 'and there is nothing to accept'
);

-- ---------------------------------------------------------------------------
-- Only Horélia publishes
-- ---------------------------------------------------------------------------

select throws_ok(
  $$ select public.admin_publish_legal_version('establishment_terms', '2027-01', 'Primeira versão') $$,
  '42501', null, 'the owner does not publish'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  $$ select public.admin_publish_legal_version('establishment_terms', '2027-01', ' ') $$,
  'P0001', 'invalid_request', 'with the summary of what changed'
);
select throws_ok(
  $$ select public.admin_publish_legal_version('contrato', '2027-01', 'Primeira versão') $$,
  'P0001', 'invalid_request', 'only the three kinds'
);
select lives_ok(
  $$ select public.admin_publish_legal_version('establishment_terms', '2027-01', 'Primeira versão dos termos do estabelecimento.') $$,
  'Horélia publishes the terms of the establishment'
);
select throws_ok(
  $$ select public.admin_publish_legal_version('establishment_terms', '2027-01', 'De novo') $$,
  'P0001', 'invalid_request', 'a version is published once'
);

-- ---------------------------------------------------------------------------
-- The owner accepts, per salon (FR-006)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select is(
  pg_temp.terms(pg_temp.v('a')),
  '{"terms": "accept", "terms_version": "2027-01", "privacy_version": "2026-11-rascunho",
    "change_summary": "Primeira versão dos termos do estabelecimento."}'::jsonb,
  'the owner is asked the terms in force and the privacy, with the summary'
);
select throws_ok(
  format('select public.accept_establishment_terms(%L, %L, %L)', pg_temp.v('a'), '2026-12', '2026-11-rascunho'),
  'P0001', 'terms_version_outdated', 'a version that is not the one in force is refused'
);
select is(
  public.accept_establishment_terms(pg_temp.v('a'), '2027-01', '2026-11-rascunho') ->> 'terms',
  'ok', 'she accepts the version in force'
);
select is(pg_temp.terms(pg_temp.v('a')) ->> 'terms', 'ok', 'and is no longer asked in salon A');
select is(pg_temp.terms(pg_temp.v('b')) ->> 'terms', 'accept', 'but is asked in her other salon');
select lives_ok(
  format('select public.accept_establishment_terms(%L, %L, %L)', pg_temp.v('a'), '2027-01', '2026-11-rascunho'),
  'accepting twice does no harm'
);
select tests.act_as_postgres();
select results_eq(
  $$ select document_kind, document_version, profile_id from public.establishment_terms_acceptances
     where establishment_id = pg_temp.v('a') order by document_kind $$,
  $$ values ('establishment_terms', '2027-01', pg_temp.v('marta')), ('privacy', '2026-11-rascunho', pg_temp.v('marta')) $$,
  'the acceptance keeps the version and who accepted it, once'
);
select results_eq(
  $$ select actor_capacity, new_data from public.audit_log
     where establishment_id = pg_temp.v('a') and action = 'establishment_terms.accepted' $$,
  $$ values ('owner', '{"terms_version": "2027-01", "privacy_version": "2026-11-rascunho"}'::jsonb) $$,
  'and is in the history of the salon'
);

-- A new version is asked again, with what changed (the first one was
-- published the day before).
update private.legal_document_versions set published_at = now() - interval '1 day' where version = '2027-01';
select tests.act_as(pg_temp.v('admin'));
select public.admin_publish_legal_version('establishment_terms', '2027-02', 'O prazo de aviso mudou para 30 dias.');
select tests.act_as(pg_temp.v('marta'));
select is(
  pg_temp.terms(pg_temp.v('a')) - 'privacy_version',
  '{"terms": "accept", "terms_version": "2027-02", "change_summary": "O prazo de aviso mudou para 30 dias."}'::jsonb,
  'a new version is asked again, with the summary of what changed'
);
select throws_ok(
  format('select public.accept_establishment_terms(%L, %L, %L)', pg_temp.v('a'), '2027-01', '2026-11-rascunho'),
  'P0001', 'terms_version_outdated', 'the version changed between opening and accepting'
);

-- ---------------------------------------------------------------------------
-- The rest of the team: the terms of the account (FR-007)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('julia'));
select is(pg_temp.terms(pg_temp.v('a')) ->> 'terms', 'accept', 'the manager is asked the terms of the account');
select throws_ok(
  format('select public.accept_establishment_terms(%L, %L, %L)', pg_temp.v('a'), '2027-02', '2026-11-rascunho'),
  '42501', null, 'and never the terms of the establishment'
);
select public.accept_legal_terms();
select is(pg_temp.terms(pg_temp.v('a')) ->> 'terms', 'ok', 'accepting the terms of the account is enough for her');
select ok(
  has_function_privilege('authenticated', 'public.accept_establishment_terms(uuid, text, text)', 'execute')
    and not has_function_privilege('anon', 'public.accept_establishment_terms(uuid, text, text)', 'execute')
    and not has_function_privilege('anon', 'public.admin_publish_legal_version(text, text, text)', 'execute')
    and not has_function_privilege('authenticated', 'private.terms_state(uuid, uuid, public.membership_role)', 'execute'),
  'the terms are for signed-in people; their pieces for nobody'
);

select * from finish();
rollback;
