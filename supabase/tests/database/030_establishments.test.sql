-- establishments (spec 001, FR-003 to FR-009, FR-017): direct edits by the
-- owner, validation codes, status cycle, read-only when closed, and the
-- last owner. The functions of migration 7 are tested at the end.
begin;

select plan(31);

select tests.create_user('ana@exemplo.com', 'Ana Dona', 'c0000000-0000-4000-8000-000000000001');
select tests.create_user('mia@exemplo.com', 'Mia Gerente', 'c0000000-0000-4000-8000-000000000002');
select tests.create_user('pri@exemplo.com', 'Pri Profissional', 'c0000000-0000-4000-8000-000000000003');
select tests.create_user('cli@exemplo.com', 'Cli Cliente', 'c0000000-0000-4000-8000-000000000004');
select tests.create_user('bea@exemplo.com', 'Bea Sócia', 'c0000000-0000-4000-8000-000000000005');

select tests.create_establishment(
  'c0000000-0000-4000-8000-000000000001', 'Studio Bela Flor', 'studio',
  'ca000000-0000-4000-8000-000000000001'
);
select tests.create_establishment(
  'c0000000-0000-4000-8000-000000000005', 'Espaço Bea', 'salon',
  'ca000000-0000-4000-8000-000000000002'
);
update public.establishments set slug = 'espaco-bea' where id = 'ca000000-0000-4000-8000-000000000002';
select tests.add_member('ca000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000002', 'manager');
select tests.add_member('ca000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000003', 'professional');

-- Defaults (FR-004, FR-007, FR-008).
select results_eq(
  $$ select status::text, listed, timezone from public.establishments where id = 'ca000000-0000-4000-8000-000000000001' $$,
  $$ values ('draft', true, 'America/Sao_Paulo') $$,
  'a new establishment is a draft, listed, in America/Sao_Paulo'
);

-- Who reads the establishment.
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select results_eq(
  $$ select id from public.establishments $$,
  $$ values ('ca000000-0000-4000-8000-000000000001'::uuid) $$,
  'the owner reads her establishment and no other'
);
select tests.act_as('c0000000-0000-4000-8000-000000000002');
select is((select count(*)::int from public.establishments), 1, 'the manager reads it too');
select tests.act_as('c0000000-0000-4000-8000-000000000003');
select is((select count(*)::int from public.establishments), 1, 'the professional reads it too');
select tests.act_as('c0000000-0000-4000-8000-000000000004');
select is_empty($$ select * from public.establishments $$, 'a client reads no establishment from the table');

-- The owner edits the common data directly; the team does not.
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select is(
  tests.affected($$
    update public.establishments
    set name = '  Studio Bela Flor Centro ', whatsapp_e164 = '+5543991234567',
      accent_color = '#b63b64', tagline = 'Beleza no seu tempo', listed = false
    where id = 'ca000000-0000-4000-8000-000000000001'
  $$),
  1,
  'the owner edits name, WhatsApp, color, tagline and listing'
);
select results_eq(
  $$ select name, accent_color from public.establishments where id = 'ca000000-0000-4000-8000-000000000001' $$,
  $$ values ('Studio Bela Flor Centro', '#B63B64') $$,
  'the name is trimmed and the color stored in upper case'
);
select throws_ok(
  $$ update public.establishments set status = 'approved' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null,
  'the status is not editable directly'
);
select throws_ok(
  $$ update public.establishments set organization_id = gen_random_uuid() where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null,
  'the organization is not editable'
);
select throws_ok(
  $$ insert into public.establishments (organization_id, slug, name, kind) values (gen_random_uuid(), 'novo-salao', 'Novo', 'salon') $$,
  '42501', null,
  'nobody inserts an establishment directly'
);
select throws_ok(
  $$ delete from public.establishments where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '42501', null,
  'nobody deletes an establishment'
);

select tests.act_as('c0000000-0000-4000-8000-000000000002');
select is(
  tests.affected($$ update public.establishments set name = 'Outro nome' where id = 'ca000000-0000-4000-8000-000000000001' $$),
  0,
  'the manager cannot edit the establishment'
);
select tests.act_as('c0000000-0000-4000-8000-000000000003');
select is(
  tests.affected($$ update public.establishments set name = 'Outro nome' where id = 'ca000000-0000-4000-8000-000000000001' $$),
  0,
  'the professional cannot edit the establishment'
);

-- Validation codes (ADR-0019).
select tests.act_as('c0000000-0000-4000-8000-000000000001');
select throws_ok(
  $$ update public.establishments set slug = 'Bela Flor' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'slug_invalid', 'a web address with spaces is refused'
);
select throws_ok(
  $$ update public.establishments set slug = 'admin' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'slug_reserved', 'a reserved word is refused'
);
select throws_ok(
  $$ update public.establishments set slug = 'espaco-bea' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  '23505', null, 'a web address already in use is refused'
);
select throws_ok(
  $$ update public.establishments set name = 'A' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_name', 'the name needs 2 to 80 characters'
);
select throws_ok(
  $$ update public.establishments set timezone = 'America/Atlantida' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_timezone', 'the time zone must exist'
);
select throws_ok(
  $$ update public.establishments set accent_color = '#C9A1D9' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_accent_color', 'a color without AA contrast is refused'
);
select throws_ok(
  $$ update public.establishments set whatsapp_e164 = '43991234567' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_phone', 'the WhatsApp must be in E.164'
);
select throws_ok(
  $$ update public.establishments set latitude = -23.3 where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_address', 'latitude without longitude is refused'
);
select throws_ok(
  $$ update public.establishments set state = 'XX' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_address', 'the state must be a UF'
);
select throws_ok(
  format($$ update public.establishments set tagline = %L where id = 'ca000000-0000-4000-8000-000000000001' $$, repeat('a', 81)),
  'P0001', 'invalid_tagline', 'the tagline has at most 80 characters'
);

-- Status cycle (FR-004), whoever writes.
select tests.act_as_postgres();
select throws_ok(
  $$ update public.establishments set status = 'approved' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'invalid_status_transition', 'a draft cannot jump to approved'
);
select tests.set_establishment_status('ca000000-0000-4000-8000-000000000002', 'approved');
select throws_ok(
  $$ update public.establishments set status = 'draft' where id = 'ca000000-0000-4000-8000-000000000002' $$,
  'P0001', 'invalid_status_transition', 'an approved establishment cannot go back to draft'
);

-- Always one active owner (FR-017).
select throws_ok(
  $$ update public.memberships set status = 'inactive'
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and establishment_id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'last_owner', 'the last owner cannot be deactivated'
);
select throws_ok(
  $$ update public.memberships set role = 'manager'
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and establishment_id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'last_owner', 'the last owner cannot be demoted'
);
update public.memberships set role = 'owner'
where profile_id = 'c0000000-0000-4000-8000-000000000002' and establishment_id = 'ca000000-0000-4000-8000-000000000001';
select lives_ok(
  $$ update public.memberships set status = 'inactive'
     where profile_id = 'c0000000-0000-4000-8000-000000000001' and establishment_id = 'ca000000-0000-4000-8000-000000000001' $$,
  'with a second owner, the first one can leave'
);

-- Closed is read-only (edge case "Salão encerrado").
select tests.set_establishment_status('ca000000-0000-4000-8000-000000000001', 'closed');
select tests.act_as('c0000000-0000-4000-8000-000000000002');
select throws_ok(
  $$ update public.establishments set name = 'Reaberto' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'establishment_closed', 'a closed establishment cannot be edited'
);
select tests.act_as_postgres();
select throws_ok(
  $$ update public.establishments set status = 'approved' where id = 'ca000000-0000-4000-8000-000000000001' $$,
  'P0001', 'establishment_closed', 'a closed establishment never comes back'
);
select throws_ok(
  $$ update public.memberships set role = 'manager' where profile_id = 'c0000000-0000-4000-8000-000000000003' $$,
  'P0001', 'establishment_closed', 'its memberships are read-only too'
);

select * from finish();
rollback;
