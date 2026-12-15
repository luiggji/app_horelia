-- The invitation of the owner (spec 010, M2; US-100, FR-001 to FR-005;
-- research R1 and R2): Horélia opens a draft with no owner and invites her
-- by e-mail; the invitation shows only the name of the salon outside of
-- "pending"; the owner who accepts becomes an active owner at once; another
-- e-mail, expired, cancelled, used and closed; the import with an e-mail
-- with no account; only the admin opens a salon.
begin;

select plan(42);

select tests.create_user('adm@horelia.test', 'Admin Horélia', '18100000-0000-4000-8000-0000000000a1');
select tests.create_user('marta@belaflor.test', 'Marta Souza', '18100000-0000-4000-8000-000000000001');
select tests.create_user('outra@belaflor.test', 'Outra Pessoa', '18100000-0000-4000-8000-000000000002');
select tests.create_user('dona@existente.test', 'Dona Existente', '18100000-0000-4000-8000-000000000003');
select tests.add_platform_role('18100000-0000-4000-8000-0000000000a1', 'admin');
select tests.create_establishment('18100000-0000-4000-8000-000000000003', 'Salão Existente', 'salon', '181e0000-0000-4000-8000-000000000009');

create temp table v (k text primary key, id uuid) on commit drop;
grant all on v to public;
create function pg_temp.v(p_k text) returns uuid language sql stable as $$ select id from v where k = p_k $$;
grant execute on function pg_temp.v(text) to public;
insert into v values
  ('admin', '18100000-0000-4000-8000-0000000000a1'),
  ('marta', '18100000-0000-4000-8000-000000000001'),
  ('outra', '18100000-0000-4000-8000-000000000002'),
  ('existing_owner', '18100000-0000-4000-8000-000000000003'),
  ('existing', '181e0000-0000-4000-8000-000000000009');

-- ---------------------------------------------------------------------------
-- Only the admin opens a salon
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select throws_ok(
  $$ select * from public.admin_create_establishment_draft('Studio Bela Flor', 'salon', 'marta@belaflor.test') $$,
  '42501', null, 'an account that is not an admin does not open a salon'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  $$ select * from public.admin_create_establishment_draft('S', 'salon', 'marta@belaflor.test') $$,
  'P0001', 'invalid_name', 'the name has 2 to 80 characters'
);
select throws_ok(
  $$ select * from public.admin_create_establishment_draft('Studio Bela Flor', 'salon', 'marta@') $$,
  'P0001', 'invalid_email', 'the e-mail of the owner is checked'
);
insert into v select 'salon', d.establishment_id
  from public.admin_create_establishment_draft('Studio Bela Flor', 'salon', ' Marta@BelaFlor.test ') d;
insert into v select 'invitation', i.id from public.invitations i where i.establishment_id = pg_temp.v('salon');

select tests.act_as_postgres();
select results_eq(
  $$ select e.status::text, e.listed, e.slug, o.owner_profile_id is null,
       (select count(*)::int from public.memberships m where m.establishment_id = e.id)
     from public.establishments e join public.organizations o on o.id = e.organization_id
     where e.id = pg_temp.v('salon') $$,
  $$ values ('draft', false, 'studio-bela-flor', true, 0) $$,
  'the draft is born with no owner, out of the search, with an address on the web'
);
select results_eq(
  $$ select role::text, email, email_masked, issued_by_platform, status::text, invited_by,
       expires_at between now() + interval '6 days 23 hours' and now() + interval '7 days 1 minute'
     from public.invitations where id = pg_temp.v('invitation') $$,
  $$ values ('owner', 'marta@belaflor.test', 'm***@belaflor.test', true, 'pending', '18100000-0000-4000-8000-0000000000a1'::uuid, true) $$,
  'the invitation of the owner is Horélia''s, by e-mail, for 7 days, with the e-mail masked beside it'
);
select results_eq(
  $$ select audience::text, kind::text, payload - 'expires_at', payload ? 'expires_at', dedupe_key
     from public.notifications where establishment_id = pg_temp.v('salon') $$,
  $$ values ('invitee', 'invitation_sent', jsonb_build_object(
       'invitation_id', pg_temp.v('invitation'), 'establishment_name', 'Studio Bela Flor',
       'invited_by_name', null, 'issued_by_platform', true, 'role', 'owner'),
       true, 'invitation_sent:' || pg_temp.v('invitation')) $$,
  'the e-mail of the invitation goes to the queue with the fields of the function, never the e-mail itself'
);
select ok(
  (select last_email_at is not null from public.invitations where id = pg_temp.v('invitation')),
  'the invitation keeps when its e-mail was asked'
);
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, email, invited_by)
     values (pg_temp.v('existing'), 'owner', 'x@y.test', pg_temp.v('existing_owner')) $$,
  '23514', null, 'nobody else invites an owner'
);
select throws_ok(
  $$ insert into public.invitations (establishment_id, role, token_hash, invited_by, issued_by_platform)
     values (pg_temp.v('salon'), 'owner', 'abc', pg_temp.v('admin'), true) $$,
  '23514', null, 'the invitation of an owner never goes by link'
);

-- ---------------------------------------------------------------------------
-- What the screen of the invitation shows (FR-005)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select is(
  public.get_invitation(pg_temp.v('invitation')) - 'expires_at',
  jsonb_build_object('state', 'pending', 'establishment_name', 'Studio Bela Flor', 'role', 'owner',
    'expires_on_local', (select (i.expires_at at time zone 'America/Sao_Paulo')::date from public.invitations i where i.id = pg_temp.v('invitation')),
    'invited_by_name', null, 'issued_by_platform', true, 'email_masked', 'm***@belaflor.test'),
  'pending, she sees the salon, the role, the day in the time zone of the salon and Horélia as who invited'
);
select tests.act_as(pg_temp.v('outra'));
select is(
  public.get_invitation(pg_temp.v('invitation')),
  jsonb_build_object('state', 'other_email', 'establishment_name', 'Studio Bela Flor', 'email_masked', 'm***@belaflor.test'),
  'another e-mail sees only the name of the salon and the e-mail masked'
);
select throws_ok(
  format('select public.accept_invitation(%L)', pg_temp.v('invitation')),
  'P0001', 'invitation_email_mismatch', 'another e-mail does not accept'
);
select throws_ok(
  $$ select public.get_invitation('181f0000-0000-4000-8000-000000000000') $$,
  'P0002', 'not_found', 'an id that does not exist is not found'
);
select throws_ok(
  $$ select public.get_invitation_by_token('nada') $$,
  'P0002', 'not_found', 'a token that does not exist is not found'
);
select tests.act_as_anon();
select throws_ok(
  format('select public.get_invitation(%L)', pg_temp.v('invitation')),
  '42501', null, 'a visitor does not read an invitation'
);

-- The day of the end in the time zone of the salon: 02:30 UTC on the 10th
-- is still the 9th in Brasília.
select tests.act_as_postgres();
update public.invitations set expires_at = now() + interval '3 days' where id = pg_temp.v('invitation');
update public.establishments set timezone = 'America/Sao_Paulo' where id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('marta'));
select is(
  (public.get_invitation(pg_temp.v('invitation')) ->> 'expires_on_local')::date,
  ((select expires_at from public.invitations where id = pg_temp.v('invitation')) at time zone 'America/Sao_Paulo')::date,
  'the day of the end is the day in the salon'
);

-- ---------------------------------------------------------------------------
-- Expired, then sent again by Horélia
-- ---------------------------------------------------------------------------

select tests.act_as_postgres();
update public.invitations set expires_at = now() - interval '1 minute' where id = pg_temp.v('invitation');
select tests.act_as(pg_temp.v('marta'));
select is(
  public.get_invitation(pg_temp.v('invitation')),
  jsonb_build_object('state', 'expired', 'establishment_name', 'Studio Bela Flor', 'invited_by_name', null, 'issued_by_platform', true),
  'expired, only the name of the salon and who to ask for a new one'
);
select throws_ok(
  format('select public.accept_invitation(%L)', pg_temp.v('invitation')),
  'P0001', 'invitation_expired', 'an expired invitation is not accepted'
);
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('invitation')),
  'P0002', 'not_found', 'the owner-to-be does not send her own invitation again'
);
-- Past the pace of 2 minutes per e-mail (audit A3, 20261205122600).
select tests.act_as_postgres();
update public.invitations set created_at = created_at - interval '3 minutes' where establishment_id = pg_temp.v('salon');
select tests.act_as(pg_temp.v('admin'));
insert into v select 'invitation2', r.invitation_id from public.resend_invitation(pg_temp.v('invitation')) r;
select tests.act_as_postgres();
select results_eq(
  $$ select status::text, replaced_by from public.invitations where id = pg_temp.v('invitation') $$,
  $$ values ('cancelled', pg_temp.v('invitation2')) $$,
  'sending again cancels the old one and points to the new'
);
select results_eq(
  $$ select role::text, email, issued_by_platform, status::text, expires_at > now() + interval '6 days' from public.invitations where id = pg_temp.v('invitation2') $$,
  $$ values ('owner', 'marta@belaflor.test', true, 'pending', true) $$,
  'the new one has the same e-mail and role, with 7 more days'
);
select is(
  (select count(*)::int from public.audit_log where record_id = pg_temp.v('invitation2') and action = 'invitation.resent'),
  1, 'sending again is in the history'
);
select tests.act_as(pg_temp.v('marta'));
select is(
  public.get_invitation(pg_temp.v('invitation')),
  jsonb_build_object('state', 'cancelled', 'establishment_name', 'Studio Bela Flor'),
  'cancelled, only the name of the salon'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select * from public.resend_invitation(%L)', pg_temp.v('invitation')),
  'P0001', 'invitation_not_pending', 'an invitation already replaced is not sent again'
);
select throws_ok(
  format('select * from public.admin_invite_owner(%L, %L)', pg_temp.v('salon'), 'marta@belaflor.test'),
  'P0001', 'already_invited', 'one pending invitation per e-mail'
);

-- ---------------------------------------------------------------------------
-- Accepted: an active owner at once (FR-002)
-- ---------------------------------------------------------------------------

select tests.act_as(pg_temp.v('marta'));
select lives_ok(
  format('select public.accept_invitation(%L)', pg_temp.v('invitation2')),
  'Marta accepts the invitation of her e-mail'
);
select tests.act_as_postgres();
select results_eq(
  $$ select m.role::text, m.status::text, o.owner_profile_id
     from public.memberships m
     join public.establishments e on e.id = m.establishment_id
     join public.organizations o on o.id = e.organization_id
     where m.establishment_id = pg_temp.v('salon') $$,
  $$ values ('owner', 'active', pg_temp.v('marta')) $$,
  'she is the active owner of the salon, and its organization is hers'
);
select results_eq(
  $$ select action, actor_capacity from public.audit_log
     where establishment_id = pg_temp.v('salon') and action in ('invitation.accepted', 'membership.created')
     order by action $$,
  $$ values ('invitation.accepted', 'self'), ('membership.created', 'self') $$,
  'the history has the acceptance and the membership, by her'
);
select is(
  (select count(*)::int from public.audit_log
   where establishment_id = pg_temp.v('salon') and (old_data::text ilike '%marta@%' or new_data::text ilike '%marta@%')),
  0, 'the history never has the e-mail in clear'
);
select tests.act_as(pg_temp.v('marta'));
select is(
  public.get_invitation(pg_temp.v('invitation2')),
  jsonb_build_object('state', 'used', 'establishment_name', 'Studio Bela Flor'),
  'used, only the name of the salon'
);
select throws_ok(
  format('select public.accept_invitation(%L)', pg_temp.v('invitation2')),
  'P0001', 'invitation_not_pending', 'accepting twice is refused'
);
select ok(
  (public.list_my_establishments() -> 'establishments') @> jsonb_build_array(jsonb_build_object('id', pg_temp.v('salon'), 'role', 'owner')),
  'the salon is in her list as owner'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select * from public.admin_invite_owner(%L, %L)', pg_temp.v('salon'), 'outra@belaflor.test'),
  'P0001', 'invalid_role', 'a salon with an owner gets no second one by invitation (a partner is a change of role)'
);

-- ---------------------------------------------------------------------------
-- A closed salon
-- ---------------------------------------------------------------------------

insert into v select 'closed', d.establishment_id
  from public.admin_create_establishment_draft('Salão Fechado', 'studio', 'outra@belaflor.test') d;
insert into v select 'closed_invitation', i.id from public.invitations i where i.establishment_id = pg_temp.v('closed');
select tests.act_as_postgres();
update public.establishments set status = 'closed' where id = pg_temp.v('closed');
select tests.act_as(pg_temp.v('outra'));
select is(
  public.get_invitation(pg_temp.v('closed_invitation')),
  jsonb_build_object('state', 'establishment_closed', 'establishment_name', 'Salão Fechado'),
  'a closed salon shows only its name'
);
select throws_ok(
  format('select public.accept_invitation(%L)', pg_temp.v('closed_invitation')),
  'P0001', 'establishment_closed', 'and its invitation is not accepted'
);
select tests.act_as(pg_temp.v('admin'));
select throws_ok(
  format('select * from public.admin_invite_owner(%L, %L)', pg_temp.v('closed'), 'outra@belaflor.test'),
  'P0001', 'establishment_closed', 'no invitation for a closed salon'
);
select throws_ok(
  $$ select * from public.admin_invite_owner('181f0000-0000-4000-8000-000000000000', 'outra@belaflor.test') $$,
  'P0002', 'not_found', 'a salon that does not exist is not found'
);

-- ---------------------------------------------------------------------------
-- The import with an e-mail with no account (FR-003)
-- ---------------------------------------------------------------------------

create function pg_temp.doc181(p_staff jsonb default '[]') returns jsonb language sql as $$
  select jsonb_build_object(
    'format_version', 1, 'file_name', 'catalogo.xlsx', 'document_hash', repeat('e', 64),
    'establishment', jsonb_build_object(
      'id', '181e0000-0000-4000-8000-000000000001', 'slug', 'salao-da-planilha',
      'owner_email', 'nova.dona@planilha.test', 'name', 'Salão da Planilha', 'kind', 'salon', 'plan_code', 'jardim',
      'source', jsonb_build_object('sheet', 'Salão', 'row', 2)),
    'services', '[]'::jsonb, 'staff', p_staff, 'photos', '[]'::jsonb);
$$;
grant execute on function pg_temp.doc181(jsonb) to public;
select tests.act_as(pg_temp.v('admin'));
select is(
  (public.admin_import_salon_catalog(pg_temp.doc181(jsonb_build_array(
    jsonb_build_object('key', 'P01', 'display_name', 'Dona', 'is_owner', true, 'source', jsonb_build_object('sheet', 'Equipe', 'row', 2)),
    jsonb_build_object('key', 'P02', 'display_name', 'Iris', 'email', 'iris@planilha.test', 'role', 'professional',
      'source', jsonb_build_object('sheet', 'Equipe', 'row', 3))))) -> 'summary') @> '{"owner_invitations_created": 1, "invitations_waiting_owner": 1, "invitations_created": 0}',
  true, 'the import with no account opens the salon and invites the owner; the team waits for her'
);
select tests.act_as_postgres();
select results_eq(
  $$ select (select count(*)::int from public.memberships m where m.establishment_id = '181e0000-0000-4000-8000-000000000001'),
       (select string_agg(i.role || ':' || i.email || ':' || i.issued_by_platform, ',') from public.invitations i
        where i.establishment_id = '181e0000-0000-4000-8000-000000000001'),
       (select count(*)::int from public.staff_members s where s.establishment_id = '181e0000-0000-4000-8000-000000000001' and s.profile_id is not null) $$,
  $$ values (0, 'owner:nova.dona@planilha.test:true', 0) $$,
  'no owner, no team invitation, no record linked: only the invitation of the owner'
);
select tests.act_as(pg_temp.v('admin'));
select lives_ok(
  format('select public.admin_import_salon_catalog(%L)', pg_temp.doc181()),
  'importing again while she has not come in is fine'
);
select is(
  (select count(*)::int from public.invitations where establishment_id = '181e0000-0000-4000-8000-000000000001'),
  1, 'and does not invite her twice'
);
select throws_ok(
  format('select public.admin_import_salon_catalog(%L, true)', pg_temp.doc181()),
  'P0001', 'submit_is_owner_only', 'the import never sends for review (FR-003)'
);

select * from finish();
rollback;
