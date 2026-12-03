-- Public read (spec 001, US-004, FR-010, FR-011, SC-002, Q2): visitors and
-- clients list only approved and listed establishments, open an approved one
-- by its web address, see only public columns, and a home service shows
-- only district, city and an approximate point.
begin;

select plan(21);

select tests.create_user('dona@example.com', 'Dona', 'e0000000-0000-4000-8000-000000000001');
select tests.create_user('cli@example.com', 'Cliente', 'e0000000-0000-4000-8000-000000000002');

-- One establishment in each status, all complete.
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Aprovado Listado', 'salon', 'ea000000-0000-4000-8000-000000000001');
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Aprovado Oculto', 'salon', 'ea000000-0000-4000-8000-000000000002');
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Em Analise', 'salon', 'ea000000-0000-4000-8000-000000000003');
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Rascunho', 'salon', 'ea000000-0000-4000-8000-000000000004');
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Suspenso', 'salon', 'ea000000-0000-4000-8000-000000000005');
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Encerrado', 'salon', 'ea000000-0000-4000-8000-000000000006');
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Casa da Lu', 'home_service', 'ea000000-0000-4000-8000-000000000007');

select tests.complete_establishment(id) from public.establishments where name <> 'Encerrado' and status <> 'closed';
-- Spec 004: the lists require a visible service (FR-040, Q9d).
select tests.complete_catalog(id) from public.establishments where id::text like 'ea000000-%' and name <> 'Encerrado';
select tests.create_establishment('e0000000-0000-4000-8000-000000000001', 'Sem Servico', 'salon', 'eb000000-0000-4000-8000-000000000008');
select tests.complete_establishment('eb000000-0000-4000-8000-000000000008');
select tests.set_establishment_status('eb000000-0000-4000-8000-000000000008', 'approved');
update public.establishments
set slug = lower(replace(name, ' ', '-')), address_complement = 'Sala 2'
where id::text like 'ea000000-%';
update public.establishments set listed = false where id = 'ea000000-0000-4000-8000-000000000002';
select tests.set_establishment_status('ea000000-0000-4000-8000-000000000001', 'approved');
select tests.set_establishment_status('ea000000-0000-4000-8000-000000000002', 'approved');
select tests.set_establishment_status('ea000000-0000-4000-8000-000000000003', 'pending_review');
select tests.set_establishment_status('ea000000-0000-4000-8000-000000000005', 'suspended');
select tests.set_establishment_status('ea000000-0000-4000-8000-000000000006', 'closed');
select tests.set_establishment_status('ea000000-0000-4000-8000-000000000007', 'approved');

-- The list (FR-010).
select tests.act_as_anon();
select results_eq(
  $$ select slug from public.list_public_establishments() where id::text like 'ea000000-%' order by slug $$,
  $$ values ('aprovado-listado'), ('casa-da-lu') $$,
  'a visitor lists only approved and listed establishments'
);
select ok(
  not exists (select 1 from public.list_public_establishments() where id = 'eb000000-0000-4000-8000-000000000008'),
  'an approved and listed establishment without a visible service is out of the list (spec 004)'
);
select tests.act_as('e0000000-0000-4000-8000-000000000002');
select results_eq(
  $$ select slug from public.list_public_establishments() where id::text like 'ea000000-%' order by slug $$,
  $$ values ('aprovado-listado'), ('casa-da-lu') $$,
  'a client lists the same'
);

-- By web address (FR-011).
select tests.act_as_anon();
select is(
  (select name from public.get_public_establishment('aprovado-oculto')),
  'Aprovado Oculto',
  'an approved establishment out of the search opens by its web address'
);
select is(
  (select name from public.get_public_establishment(' Aprovado-Listado ')),
  'Aprovado Listado',
  'the web address is matched without case or spaces'
);
select is_empty(
  $$
    select * from public.get_public_establishment('em-analise')
    union all select * from public.get_public_establishment('rascunho')
    union all select * from public.get_public_establishment('suspenso')
    union all select * from public.get_public_establishment('encerrado')
    union all select * from public.get_public_establishment('nao-existe')
  $$,
  'in review, draft, suspended, closed and unknown look the same: nothing'
);

-- Visitors read no table directly; clients read no other establishment.
select throws_ok($$ select * from public.establishments $$, '42501', null, 'a visitor cannot read establishments directly');
select throws_ok($$ select * from public.organizations $$, '42501', null, 'nor organizations');
select throws_ok($$ select * from public.memberships $$, '42501', null, 'nor memberships');
select throws_ok($$ select * from public.support_access_grants $$, '42501', null, 'nor support access grants');
select tests.act_as('e0000000-0000-4000-8000-000000000002');
select is_empty($$ select * from public.establishments $$, 'a client reads no establishment from the table');

-- Salon: the full public address. Home service: district and city, and an
-- approximate point (Q2).
select tests.act_as_anon();
select results_eq(
  $$ select street, street_number, address_complement, postal_code, latitude, longitude
     from public.get_public_establishment('aprovado-listado') $$,
  $$ values ('Rua das Flores', '100', 'Sala 2', '86430000', -23.295123::double precision, -50.076789::double precision) $$,
  'a salon shows its full address and exact point'
);
select results_eq(
  $$ select street, street_number, address_complement, postal_code, district, city, state
     from public.get_public_establishment('casa-da-lu') $$,
  $$ values (null::text, null::text, null::text, null::text, 'Centro', 'Santo Antônio da Platina', 'PR') $$,
  'a home service shows only district, city and state'
);
select results_eq(
  $$ select latitude, longitude from public.list_public_establishments() where slug = 'casa-da-lu' $$,
  $$ values (-23.30::double precision, -50.08::double precision) $$,
  'and a point rounded to two decimals, in the list too'
);

select tests.act_as_postgres();
select results_eq(
  $$ select round(extensions.st_y(location::extensions.geometry)::numeric, 6),
       round(extensions.st_x(location::extensions.geometry)::numeric, 6)
     from public.establishments where slug in ('aprovado-listado', 'casa-da-lu') order by slug $$,
  $$ values (-23.295123::numeric, -50.076789::numeric), (-23.30, -50.08) $$,
  'location, used for distances, is the public point'
);
select is(
  (select latitude from public.establishments where slug = 'casa-da-lu'),
  -23.295123::double precision,
  'the team still has the exact point in the table'
);

-- No private column anywhere (SC-002). A new column fails these tests
-- until it is classified in contracts/data-api.md.
select columns_are(
  'public', 'establishments',
  array[
    'id', 'organization_id', 'slug', 'name', 'kind', 'status', 'listed', 'timezone',
    'postal_code', 'street', 'street_number', 'address_complement', 'district', 'city',
    'state', 'latitude', 'longitude', 'location', 'whatsapp_e164', 'accent_color',
    'tagline', 'logo_path', 'cover_path', 'created_at', 'updated_at',
    -- Spec 004 (C3): the public profile, read only through the public reads.
    'description', 'instagram_handle', 'amenities', 'payment_methods', 'goes_to_client',
    'initials'
  ],
  'establishments has only the columns of the contract'
);
select is(
  (
    select array_agg(a.name order by a.ord)
    from pg_catalog.pg_proc p,
      unnest(p.proargnames, p.proargmodes) with ordinality as a(name, mode, ord)
    where p.oid = 'public.list_public_establishments()'::regprocedure and a.mode = 't'
  ),
  array[
    'id', 'slug', 'name', 'kind', 'timezone', 'postal_code', 'street', 'street_number',
    'address_complement', 'district', 'city', 'state', 'latitude', 'longitude',
    'whatsapp_e164', 'accent_color', 'tagline', 'logo_path', 'cover_path'
  ]::text[],
  'the public list returns only the public columns'
);
select is(
  (
    select array_agg(a.name order by a.ord)
    from pg_catalog.pg_proc p,
      unnest(p.proargnames, p.proargmodes) with ordinality as a(name, mode, ord)
    where p.oid = 'public.get_public_establishment(text)'::regprocedure and a.mode = 't'
  ),
  (
    select array_agg(a.name order by a.ord)
    from pg_catalog.pg_proc p,
      unnest(p.proargnames, p.proargmodes) with ordinality as a(name, mode, ord)
    where p.oid = 'public.list_public_establishments()'::regprocedure and a.mode = 't'
  ),
  'the read by web address returns the same columns'
);

-- ---------------------------------------------------------------------------
-- Through the admin functions of migration 9 (SC-006).
-- ---------------------------------------------------------------------------
select tests.create_user('adm@horelia.test', 'Admin', 'e0000000-0000-4000-8000-000000000003');
select tests.add_platform_role('e0000000-0000-4000-8000-000000000003', 'admin');
select tests.act_as('e0000000-0000-4000-8000-000000000003');
select public.approve_establishment('ea000000-0000-4000-8000-000000000003');
select tests.act_as_anon();
select ok(
  exists (select 1 from public.list_public_establishments() where slug = 'em-analise'),
  'an establishment approved by the admin is listed on the next query'
);
select tests.act_as('e0000000-0000-4000-8000-000000000003');
select public.suspend_establishment('ea000000-0000-4000-8000-000000000001', 'Em análise');
select tests.act_as_anon();
select ok(
  not exists (select 1 from public.list_public_establishments() where slug = 'aprovado-listado'),
  'an establishment suspended by the admin leaves the list on the next query'
);

select * from finish();
rollback;
