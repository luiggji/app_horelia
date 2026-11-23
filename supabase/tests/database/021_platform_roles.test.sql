-- platform_roles (spec 001, FR-019): Horélia admin and support, apart from
-- the establishments' roles.
begin;

select plan(11);

select tests.create_user('admin@horelia.dev', 'Admin', 'b0000000-0000-4000-8000-000000000001');
select tests.create_user('suporte@horelia.dev', 'Suporte', 'b0000000-0000-4000-8000-000000000002');
select tests.create_user('cliente@exemplo.com', 'Cliente', 'b0000000-0000-4000-8000-000000000003');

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

select * from finish();
rollback;
