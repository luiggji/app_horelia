-- platform_roles (spec 001, FR-019): Horélia admin and support, apart from
-- the establishments' roles.
begin;

select plan(29);

select tests.create_user('admin@horelia.test', 'Admin', 'b0000000-0000-4000-8000-000000000001');
select tests.create_user('suporte@horelia.test', 'Suporte', 'b0000000-0000-4000-8000-000000000002');
select tests.create_user('cliente@example.com', 'Cliente', 'b0000000-0000-4000-8000-000000000003');

insert into public.platform_roles (profile_id, role)
values ('b0000000-0000-4000-8000-000000000001', 'admin'),
  ('b0000000-0000-4000-8000-000000000002', 'support');

-- Who reads what.
select tests.act_as('b0000000-0000-4000-8000-000000000003');
select is_empty(
  $$ select * from public.platform_roles $$,
  'a person without a platform role reads no role'
);
select ok(
  not private.is_platform_admin() and not private.is_platform_support(),
  'and the helpers say so'
);

select tests.act_as('b0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select profile_id from public.platform_roles $$,
  $$ values ('b0000000-0000-4000-8000-000000000002'::uuid) $$,
  'support reads only its own role'
);
select ok(
  private.is_platform_support() and not private.is_platform_admin(),
  'support is support, not admin'
);

select tests.act_as('b0000000-0000-4000-8000-000000000001');
select is(
  (select count(*)::int from public.platform_roles),
  2,
  'the admin reads every role'
);

-- Nobody writes directly, not even the admin.
select throws_ok(
  $$ insert into public.platform_roles (profile_id, role) values ('b0000000-0000-4000-8000-000000000003', 'admin') $$,
  '42501',
  null,
  'nobody grants a platform role directly'
);
select throws_ok(
  $$ update public.platform_roles set revoked_at = now() $$,
  '42501',
  null,
  'nobody revokes a platform role directly'
);
select throws_ok(
  $$ delete from public.platform_roles $$,
  '42501',
  null,
  'nobody deletes a platform role directly'
);

-- One active role of each kind per person.
select tests.act_as_postgres();
select throws_ok(
  $$ insert into public.platform_roles (profile_id, role) values ('b0000000-0000-4000-8000-000000000001', 'admin') $$,
  '23505',
  null,
  'the same active role cannot be granted twice'
);

-- A revoked role stops working on the next query.
update public.platform_roles
set revoked_at = now(), revoked_by = 'b0000000-0000-4000-8000-000000000001'
where profile_id = 'b0000000-0000-4000-8000-000000000002';
select tests.act_as('b0000000-0000-4000-8000-000000000002');
select ok(not private.is_platform_support(), 'a revoked role no longer counts');

-- Visitors read nothing.
select tests.act_as_anon();
select throws_ok(
  $$ select * from public.platform_roles $$,
  '42501',
  null,
  'a visitor cannot read platform roles'
);

-- ---------------------------------------------------------------------------
-- Functions of migration 9: only an admin grants and revokes (FR-019).
-- ---------------------------------------------------------------------------
select tests.act_as('b0000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select public.grant_platform_role('cliente@example.com', 'admin') $$,
  '42501', null, 'a person without a platform role cannot grant one'
);
select tests.act_as('b0000000-0000-4000-8000-000000000001');
select lives_ok(
  $$ select public.grant_platform_role(' Cliente@Example.com ', 'support') $$,
  'the admin grants support by e-mail'
);
select throws_ok(
  $$ select public.grant_platform_role('cliente@example.com', 'support') $$,
  'P0001', 'role_already_granted', 'the same role is not granted twice'
);
select throws_ok(
  $$ select public.grant_platform_role('ninguem@example.com', 'support') $$,
  'P0002', 'not_found', 'an e-mail without an account is not found'
);
select tests.act_as('b0000000-0000-4000-8000-000000000003');
select ok(private.is_platform_support(), 'the new support role works on the next query');
select throws_ok(
  $$ select public.revoke_platform_role('b0000000-0000-4000-8000-000000000001', 'admin') $$,
  '42501', null, 'support cannot revoke a role'
);
select tests.act_as('b0000000-0000-4000-8000-000000000001');
select lives_ok(
  $$ select public.revoke_platform_role('b0000000-0000-4000-8000-000000000003', 'support') $$,
  'the admin revokes it'
);
select throws_ok(
  $$ select public.revoke_platform_role('b0000000-0000-4000-8000-000000000003', 'support') $$,
  'P0001', 'role_not_granted', 'a role already revoked cannot be revoked again'
);
select tests.act_as_postgres();
select results_eq(
  $$ select action, actor_capacity from public.audit_log
     where table_name = 'platform_roles' and actor_capacity = 'platform_admin' order by action $$,
  $$ values ('platform_role.granted', 'platform_admin'), ('platform_role.revoked', 'platform_admin') $$,
  'granting and revoking are logged as admin actions'
);

-- A platform role goes only to one confirmed, non-SSO account.
select tests.act_as_postgres();
select tests.create_user('pendente@example.test', 'Pendente', 'b0000000-0000-4000-8000-000000000004');
update auth.users set email_confirmed_at = null where id = 'b0000000-0000-4000-8000-000000000004';
select tests.create_user('sso@example.test', 'SSO', 'b0000000-0000-4000-8000-000000000005');
update auth.users set is_sso_user = true where id = 'b0000000-0000-4000-8000-000000000005';
select tests.create_user('duplo@example.test', 'Duplo Um', 'b0000000-0000-4000-8000-000000000006');
select tests.create_user('duplo2@example.test', 'Duplo Dois', 'b0000000-0000-4000-8000-000000000007');
update auth.users set email = 'Duplo@example.test' where id = 'b0000000-0000-4000-8000-000000000007';
select tests.act_as('b0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ select public.grant_platform_role('pendente@example.test', 'support') $$,
  'P0001', 'account_not_eligible', 'an account with an unconfirmed e-mail gets no platform role'
);
select throws_ok(
  $$ select public.grant_platform_role('sso@example.test', 'support') $$,
  'P0001', 'account_not_eligible', 'nor a single sign-on account'
);
select throws_ok(
  $$ select public.grant_platform_role('duplo@example.test', 'support') $$,
  'P0001', 'account_ambiguous', 'nor an e-mail that matches two accounts'
);

-- The first admin, once, outside the app (quickstart.md).
select tests.act_as('b0000000-0000-4000-8000-000000000003');
select throws_ok(
  $$ select private.bootstrap_platform_admin('cliente@example.com') $$,
  '42501', null, 'no API role can run the first-admin command'
);
select tests.act_as_postgres();
select throws_ok(
  $$ select private.bootstrap_platform_admin('cliente@example.com') $$,
  'P0001', 'platform_admin_exists', 'the command refuses when there is an active admin'
);
update public.platform_roles set revoked_at = now() where role = 'admin';
select throws_ok(
  $$ select private.bootstrap_platform_admin('ninguem@example.com') $$,
  'P0002', 'not_found', 'the command needs an existing account'
);
select throws_ok(
  $$ select private.bootstrap_platform_admin('pendente@example.test') $$,
  'P0001', 'account_not_eligible', 'the first admin needs a confirmed e-mail too'
);
select lives_ok(
  $$ select private.bootstrap_platform_admin('Cliente@Example.com') $$,
  'with no active admin, the command makes the first one'
);
select results_eq(
  $$ select r.granted_by, l.actor_capacity
     from public.platform_roles r
     join public.audit_log l on l.record_id = r.id and l.action = 'platform_role.granted'
     where r.profile_id = 'b0000000-0000-4000-8000-000000000003' and r.role = 'admin' $$,
  $$ values (null::uuid, 'system') $$,
  'granted by nobody, and logged as the system'
);

select * from finish();
rollback;
